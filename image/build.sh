#!/usr/bin/env bash
# Builds the image on Wolfi: a melange apk per architecture, then apko images,
# minimal and -dev. Usage, from the repository root:
#   image/build.sh apk <x86_64|aarch64>        apk, a throwaway key and SHA256SUMS.<arch> in $OUT
#   image/build.sh publish <arch,...> <repo>   lock files, SBOMs, both pushed to <repo>, digests in $OUT
#   image/build.sh load <tag>...               all for this machine, loaded as each <tag> and <tag>-dev
# INPUTS=<dir> makes apk build offline from a release's inputs archive.
set -euo pipefail

# image/rebuild.sh reads APKO from here too.
MELANGE=cgr.dev/chainguard/melange@sha256:5bfe28fbe3770bdf4c9a953f670f6afa08fbb07f1597a70c255b765e97a60299
APKO=cgr.dev/chainguard/apko@sha256:627d5cb31ef831748e2ae3528a0d7760276f823a6efc4f31b3a4cb87223fee73
OUT="${OUT:-image/out}"
VERSION="$(tr -d '[:space:]' < image/VERSION)"

melange() { docker run --rm --privileged ${INPUTS:+--network none} -e SOURCE_DATE_EPOCH -v "$PWD/$OUT":/work -w /work "$MELANGE" "$@"; }
apko() { docker run --rm --network host -v "$PWD/$OUT":/work -w /work "$APKO" "$@"; }

# Points the recipe at the packages and the GLPI archive in the inputs archive.
offline() {
    local arch="$1" name version
    rm -rf "${OUT:?}/repo"
    mkdir -p "$OUT/repo/$arch" "$OUT/cache"
    while read -r name version; do
        cp "$INPUTS/apks/$arch/$name-$version.apk" "$OUT/repo/$arch/"
    done < "$INPUTS/build-packages.$arch.txt"
    (cd "$OUT" && ls "repo/$arch"/*.apk) | tr '\n' '\0' | xargs -0 docker run --rm -v "$PWD/$OUT":/work -w /work \
        "$MELANGE" index --arch "$arch" --signing-key "melange-$arch.rsa" -o "repo/$arch/APKINDEX.tar.gz"
    sed -i -e "s#https://packages.wolfi.dev/os/wolfi-signing.rsa.pub#/work/melange-$arch.rsa.pub#" \
        -e 's#- https://packages.wolfi.dev/os$#- /work/repo#' "$OUT/glpi.yaml"
    # melange looks for a download under its checksum before it uses the network.
    cp "$INPUTS/glpi-$VERSION.tgz" "$OUT/cache/sha256:$(sed -n 's/^  sha256: //p' image/glpi.yaml)"
}

# The data hash covers every file in the apk. The signature differs in each build.
sums() {
    local arch="$1" apk name
    apk="$OUT/packages/$arch/glpi-$VERSION-r0.apk"
    name="glpi-$VERSION-r0.$arch.apk"
    {
        echo "$(sha256sum < "$apk" | cut -d' ' -f1)  $name"
        echo "$(tar -xzOf "$apk" .PKGINFO 2>/dev/null | sed -n 's/^datahash = //p')  $name:data"
    } | tee "$OUT/SHA256SUMS.$arch"
}

apk() {
    local arch="$1"
    rm -rf "$OUT/src" && mkdir -p "$OUT/packages" "$OUT/src/config"
    cp -R image/php image/glpi "$OUT/src/config/"
    # melange dates every file with it, 1970 when unset.
    SOURCE_DATE_EPOCH="$(date -u -d "$(sed -n '/^  released:/s/[^0-9-]//gp' image/glpi.yaml)" +%s)"
    export SOURCE_DATE_EPOCH
    [ -f "$OUT/melange-$arch.rsa" ] || melange keygen "melange-$arch.rsa"
    sed "s#^  version: .*#  version: \"${VERSION}\"#" image/glpi.yaml > "$OUT/glpi.yaml"
    [ -z "${INPUTS:-}" ] || offline "$arch"
    mkdir -p "$OUT/cache"
    melange build glpi.yaml --arch "$arch" --source-dir src --signing-key "melange-$arch.rsa" \
        --out-dir packages --cache-dir /work/cache 2>&1 | tee "$OUT/build-$arch.log"
    sums "$arch"
}

# <name>.apko.yaml and its lock file, for glpi or glpi-dev.
lock() {
    local name="$1" archs="$2" keys dev=""
    [ "$name" = glpi ] || dev=$'    - apk-tools\n    - busybox\n    - wolfi-keys'
    keys="$(cd "$OUT" && printf '    - /work/%s\n' melange-*.rsa.pub)"
    awk -v keys="$keys" -v dev="$dev" -v version="$VERSION" \
        -v revision="$(git rev-parse HEAD 2>/dev/null || echo unknown)" \
        '/@KEYS@/ { print keys; next }
         /@DEV@/ { if (dev != "") print dev; next }
         { gsub(/@VERSION@/, version); gsub(/@REVISION@/, revision); print }' \
        image/glpi.apko.yaml > "$OUT/$name.apko.yaml"
    mkdir -p "$OUT/sbom-$name"
    apko lock "$name.apko.yaml" --arch "$archs" --output "$name.lock.json"
}

case "${1:-}" in
    apk) apk "${2:?arch}" ;;
    publish)
        for name in glpi glpi-dev; do
            lock "$name" "${2:?arch list}"
            # stdout is the index reference, the per-arch images come first.
            apko publish --lockfile "$name.lock.json" --arch "$2" --sbom-path "sbom-$name" \
                "$name.apko.yaml" "${3:?registry repo}:$name" | sed -n 's/.*@//p' | tail -n1 > "$OUT/$name.digest"
            [ -s "$OUT/$name.digest" ] || { echo "build.sh: no index digest for $name" >&2; exit 1; }
        done ;;
    load)
        shift
        arch="$(uname -m)"
        case "$arch" in x86_64) platform=amd64 ;; aarch64) platform=arm64 ;;
            *) echo "build.sh: unsupported architecture $arch" >&2; exit 1 ;; esac
        apk "$arch"
        for name in glpi glpi-dev; do
            lock "$name" "$arch"
            apko build --lockfile "$name.lock.json" --arch "$arch" --sbom-path "sbom-$name" \
                "$name.apko.yaml" "$name:local" "$name.tar"
            docker load -q -i "$OUT/$name.tar"
            for tag in "$@"; do docker tag "$name:local-$platform" "$tag${name#glpi}"; done
        done ;;
    *) sed -n '2,8p' "$0" >&2; exit 2 ;;
esac
