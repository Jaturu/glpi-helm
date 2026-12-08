# Rebuilding a release

Each image release can be rebuilt and compared with what was published. This works
for images from 12.0.3 on. The examples use `12.0.3-1`.

| What | Compared by | Needs |
|------|-------------|-------|
| [The GLPI apk from source](#the-apk-from-source) | data hash | network |
| [The GLPI apk offline](#the-apk-offline) | data hash | the inputs archive |
| [The images](#the-images) | image digest | the inputs archive |

All of them need Docker, Git and a Linux machine with an x86_64 or aarch64
processor. The archive also needs `oras` and `jq`.

```console
git clone https://github.com/Jaturu/glpi-wolfi
cd glpi-wolfi
git checkout image-12.0.3-1
```

## What should match

The image is made of the GLPI apk and Wolfi's own packages.

- **The data hash** is the sha256 of the apk's data section. It covers every file
  in the package: GLPI, its PHP libraries, the PHP configuration and the scripts.
  It is the same in every build.
- **The apk file** has a different sha256 in every build. Each build signs the apk
  with a new key and deletes the private half with the runner.
- **The image digest** is the same when the image is assembled from the published
  apks. An image made with your own apk has another digest, because the public key
  is part of the image.

GLPI is not compiled here. The apk is made from the GLPI project's release archive,
which already has the PHP libraries and front-end files. Its checksum is pinned in
[`image/glpi.yaml`](../image/glpi.yaml). Wolfi's packages are not rebuilt either.
The lock file has the checksum of each one.

## The apk from source

Builds the apk for your machine's architecture from GLPI's release archive and
compares its data hash with the release's `SHA256SUMS`:

```console
curl -fLO https://github.com/Jaturu/glpi-wolfi/releases/download/image-12.0.3-1/SHA256SUMS
image/rebuild.sh source SHA256SUMS
```

The last line starts with `MATCH` or `DIFFERENT`. The build packages are pinned in
`image/glpi.yaml`. If Wolfi no longer has one of them, use the archive.

## The inputs archive

`ghcr.io/jaturu/glpi-inputs` has everything the build downloaded, for both
architectures. Its tags are the fixed image tags.

```console
cosign verify ghcr.io/jaturu/glpi-inputs:12.0.3-1 \
  --certificate-identity https://github.com/Jaturu/glpi-wolfi/.github/workflows/image.yaml@refs/heads/main \
  --certificate-oidc-issuer https://token.actions.githubusercontent.com
oras pull ghcr.io/jaturu/glpi-inputs:12.0.3-1 -o inputs
```

| Path | Contents |
|------|----------|
| `apks/<arch>/` | Wolfi's packages for the build and the images, as Wolfi signed them |
| `build-packages.<arch>.txt` | The packages the apk was built with |
| `glpi-<version>.tgz` | GLPI's release archive |
| `image/` | The published apks, public keys, apko configuration, lock files and image digests |
| `SHA256SUMS` | Checksums of all of the above |

melange and apko are not in it. They run from Chainguard's images, pinned by digest
in [`image/build.sh`](../image/build.sh).

## The apk offline

The same build and comparison without network access:

```console
image/rebuild.sh offline inputs
```

## The images

Assembles the image and its `-dev` variant for both architectures without network
access, then compares their digests with the published ones:

```console
image/rebuild.sh image inputs
```

The digests in the archive are the ones the tags point to:

```console
crane digest ghcr.io/jaturu/glpi:12.0.3-1
crane digest ghcr.io/jaturu/glpi:12.0.3-1-dev
```

## In the release pipeline

The `image` workflow runs the offline rebuild of the apk on a second runner for each
architecture, and of the images on one of them. It publishes nothing unless they
match. Each run uses the archive that is published with the release, so the archive
is known to be complete.
