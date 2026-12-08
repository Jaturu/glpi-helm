# glpi-wolfi

[![CI](https://github.com/Jaturu/glpi-wolfi/actions/workflows/ci.yaml/badge.svg)](https://github.com/Jaturu/glpi-wolfi/actions/workflows/ci.yaml)
[![Vulnerabilities](https://img.shields.io/endpoint?url=https://raw.githubusercontent.com/Jaturu/glpi-wolfi/main/docs/security-status.json)](docs/security-status.md)
[![Rescanned](https://img.shields.io/github/last-commit/Jaturu/glpi-wolfi/main?path=docs%2Fsecurity-status.md&label=rescanned)](docs/security-status.md)
[![Signed](https://img.shields.io/badge/signed-cosign%20keyless-blue)](docs/supply-chain.md#verifying-a-release-by-hand)

A minimal container image for [GLPI](https://glpi-project.org/) on
[Wolfi](https://wolfi.dev), and a Helm chart that runs it on Kubernetes. The image
is built for amd64 and arm64. It runs as a non-root user on a read-only root
filesystem and has no shell or package manager.

| Component | Source | Published as |
|-----------|--------|--------------|
| Image (php-fpm) | [`image/`](image) | `ghcr.io/jaturu/glpi` |
| Helm chart | [`charts/glpi`](charts/glpi) | `oci://ghcr.io/jaturu/charts/glpi` and the Helm repository `https://jaturu.github.io/glpi-wolfi` |

## Image tags

<!-- image-tags:start -->
<!-- image-tags:end -->

A fixed tag never moves. A moving tag follows each rebuild of that GLPI version.
From 12.0.3 on, every tag has a `-dev` variant that adds BusyBox and apk for
debugging, such as `12.0.3-dev`.

## Security

Every release is signed with cosign (keyless) and published with SBOMs, scan
reports and provenance. [Supply chain](docs/supply-chain.md) has the commands to
verify one.

Image releases from 12.0.3 on are reproducible. Each one is rebuilt offline before it
is published. [Rebuilding a release](docs/rebuilding.md) shows how to repeat that
yourself.

<!-- security-table:start -->
<!-- security-table:end -->

## Run it with Docker Compose

[`compose/`](compose) runs GLPI, its scheduled tasks, nginx and MariaDB on one
host. It needs Docker Engine 28 and Compose 2.35 or newer.

```console
git clone https://github.com/Jaturu/glpi-wolfi
cd glpi-wolfi/compose
cp .env.example .env      # set DB_PASSWORD
docker compose up -d
```

Open `http://localhost:8080` and sign in as `glpi` / `glpi`. GLPI has four default
accounts: `glpi`, `tech`, `normal` and `post-only`. Change their passwords or
disable them immediately.

There is no shell in the container, so run GLPI's commands directly:

```console
docker compose exec glpi php bin/console list
```

## Run it on Kubernetes

```console
helm install desk oci://ghcr.io/jaturu/charts/glpi \
  --namespace glpi --create-namespace \
  --set glpi.url=https://glpi.example.com
```

Then expose it with an HTTPRoute or Ingress (see [Exposure](docs/exposure.md)).
The default accounts are the same as above. For a production install, follow
[Installing](docs/installing.md).

Each chart version deploys the GLPI version it was tested with. Images from 12.0.3
on need chart 0.3.0 or later.

## Documentation

Image:

- [Image](docs/image.md): contents, configuration, how it is built and versioned
- [Supply chain](docs/supply-chain.md): release pipeline, tags, signatures, SBOMs and verification
- [Rebuilding a release](docs/rebuilding.md): build it again and compare hashes and digests
- [Security status](docs/security-status.md): findings against the current release, re-scanned weekly

Chart:

- [Chart README and values reference](charts/glpi/README.md)
- [Installing](docs/installing.md): a production install behind a gateway, from namespace to first login
- [Architecture](docs/architecture.md): pod layout, startup, volumes, security model, probes
- [Database](docs/database.md): built-in or external database, secrets and keys, backup and restore
- [Exposure](docs/exposure.md): HTTPRoute, Ingress, TLS, trusted proxies, upload size
- [Email](docs/email.md): sending and receiving mail, configured in the GLPI UI
- [Upgrading](docs/upgrading.md): GLPI and MariaDB upgrades, plugins, uninstalling

## Development

`image/VERSION` is the GLPI version the image is built from. `appVersion` in
`charts/glpi/Chart.yaml` is the published image the chart deploys. The image is
released first and the chart follows.

```console
make test-image   # build the image, run its contract tests and the Compose example
make test         # chart lint, template unit tests, schema validation
make test-nginx   # the chart's nginx configuration in the nginx image
make scan         # vulnerability report, locally
make docs         # regenerate charts/glpi/README.md (needs helm-docs)
```

[Testing](docs/testing.md) describes each layer. On `main`, `image.yaml` releases
the image when `image/` changes and `chart.yaml` releases the chart when its
`version` is bumped. `watch.yaml` opens a pull request for each new GLPI
release. `rescan.yaml` updates the tables above every week and after
each image release.

`charts/glpi/README.md` is generated. Edit `README.md.gotmpl` or the
`# --` comments in `values.yaml`, then run `make docs`.

## License

The chart, image recipes and configuration in this repository are released under
the [MIT License](LICENSE). GLPI itself is a separate project, licensed under
the GPL-3.0-or-later, and the container image carries it under that license.
This repository is not affiliated with or endorsed by the GLPI project or
Teclib'.
