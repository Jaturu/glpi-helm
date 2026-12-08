# Testing

Layers from fastest to most complete. Each catches a different class of
mistake.

| Layer | Command | Needs | Checks |
|-------|---------|-------|--------|
| Template unit tests | `make test-unit` | helm, helm-unittest plugin | Rendering logic: validation guards, derived limits, DB wiring, mounts, env, probes, security contexts, routes |
| Schema validation | `make test-schema` | helm, kubeconform | Rendered manifests are valid Kubernetes / Gateway API objects, across several values scenarios |
| File lint | `make lint-files` | shellcheck | Test, scan and image build scripts |
| Report scripts | `make test-scripts` | python3, pytest, ruff | The release report, security status and release watch scripts |
| nginx config | `make test-nginx` | helm, docker, python3 + PyYAML | The rendered nginx config passes `nginx -t` in the nginx image, and what PHP receives for each `remoteUserAuth` mode, including the startup key checks |
| Image contract | `make test-image` | docker | The image and its `-dev` variant provide what the chart relies on, and the Compose example works |
| Install test | `make test-install` | docker, kind, kubectl, helm | A real install works end to end on a throwaway cluster |
| Upgrade test | `make test-upgrade` | as above | The latest published chart and image upgrade cleanly to this checkout |
| Vulnerability report | `make scan` | docker, syft, grype, trivy | Fixable findings in the local image. Never fails on one |

`make test` runs lint + unit + schema (seconds, no image). `make test-all`
runs everything except `scan`.

## Tool setup

The Makefile needs GNU make 3.82 or newer. macOS ships 3.81, so install a
current one (`brew install make`, then use `gmake`).

```console
# helm-unittest (Helm 4 requires --verify=false for unsigned plugins)
helm plugin install https://github.com/helm-unittest/helm-unittest --version v1.0.3 --verify=false
# Helm 3:
helm plugin install https://github.com/helm-unittest/helm-unittest --version v1.0.3

brew install kubeconform kind shellcheck syft grype trivy

# Report-script tooling, hash-pinned
python3 -m venv .venv && .venv/bin/pip install --require-hashes -r requirements-dev.txt
```

## Template unit tests

Suites live in [`charts/glpi/tests/`](../charts/glpi/tests) and are excluded
from the packaged chart by `.helmignore`.

| Suite | Covers |
|-------|--------|
| `validation_test.yaml` | Every render-time guard fails with its message, and valid input renders |
| `deployment_test.yaml` | Images and digests, init container order, mounts, database env, the cron container, ports, probes, security contexts |
| `configmaps_test.yaml` | `local_define.php` constants and their escaping, derived PHP and nginx limits, nginx routing and hardening |
| `secrets_test.yaml` | Generated database passwords, reuse of existing values on upgrade (simulated cluster), existingSecret handling |
| `mariadb_test.yaml` | StatefulSet, Service, config, retention, security |
| `networking_test.yaml` | Service, PVC, HTTPRoute, Ingress |
| `test-connection_test.yaml` | The `helm test` hook pod |

Run one suite with `helm unittest -f 'tests/secrets_test.yaml' charts/glpi`.

When you change a template, add or update the test that covers it. When you
fix a bug, add a test that fails without the fix.

## Schema validation

[`tests/schema.sh`](../tests/schema.sh) renders the chart once per file in
[`tests/values/`](../tests/values) and validates the output with
`kubeconform -strict`, using the Kubernetes schemas plus the Gateway API CRD
schemas.

| Scenario | Exercises |
|----------|-----------|
| `default.yaml` | Minimal install |
| `full.yaml` | HTTPRoute + Ingress, trusted proxies, constants, extra env, PHP ini, scheduling |
| `external-db.yaml` | External database, existing Secret and PVC, migrations and cron off |
| `ephemeral.yaml` | No persistence |

Add a scenario file when you add a feature that changes which objects render.
`KUBE_VERSION=1.33.0 tests/schema.sh` pins the schema version.

## Image contract

[`tests/image-test.sh`](../tests/image-test.sh) runs the image the way the
chart does: non-root, read-only root filesystem and a writable `/var/glpi`. The
image has no shell, so the checks inside it are a PHP script,
[`tests/image-test.php`](../tests/image-test.php). They cover:

- uid/gid 33 and the GLPI version against `image/VERSION`
- the required and recommended PHP extensions and the full ICU language data
- the php-fpm config: loopback listener and ping endpoint
- that `bin/console` boots and GLPI's own requirements check passes
- the data paths, and `/etc/glpi/php.d` overrides for CLI and fpm
- file ownership, and that `public/` has one PHP file and no source maps
- that no build tools remain. The minimal image must have no shell or package
  manager, and `-dev` must have both

[`tests/compose-test.sh`](../tests/compose-test.sh) starts the example in
[`compose/`](../compose) with the local image. It checks `/status.php`, static
assets, the nginx rules, the first sign-in, GLPI's source integrity check, that cron
stops cleanly, a second `migrate` run, and that PHP logs no warnings.

## nginx config

[`tests/nginx-test.sh`](../tests/nginx-test.sh) renders the chart's nginx
ConfigMap for each `remoteUserAuth` mode and runs it in the nginx image the
chart deploys, the way the pod does: non-root, read-only root filesystem, and
for the shared key the image's envsubst templates rendered into a tmpfs. A
php-fpm container shares its network namespace, with a stub `index.php` that
reports `REMOTE_USER` and the `HTTP_X_*` parameters PHP receives. It checks
`nginx -t`, `nginx.extraServerConfig`, that PHP never sees the username or key
header, that a wrong, partial, wrong-case or repeated key leaves the request
anonymous, and that nginx refuses to start on an empty, placeholder, short or
malformed key.

## Install and upgrade tests

[`tests/install.sh`](../tests/install.sh) uses a temporary kubeconfig, so it never
touches your current kubectl context. It:

1. creates a kind cluster that pulls the image named by `appVersion`. If that
   version is not published yet, it builds the image and loads it instead
2. installs into a namespace that enforces the `restricted` Pod Security Standard
3. runs `helm test`
4. upgrades with a config change. The encryption key and the database password must
   stay the same, the pod must roll and `migrate` must update the existing database
5. runs `helm test` again
6. uninstalls and checks that the Secret and both PVCs were kept

`make test-upgrade` starts from the latest published chart and its image instead.
`PUBLISHED_VERSION=0.1.0` pins the starting version. `KEEP_CLUSTER=1` keeps the
cluster, and `LOCAL_IMAGE=1` uses the image from `make image` even when that version
is published.

## helm test

The hook pod in
[`templates/test-connection.yaml`](../charts/glpi/templates/test-connection.yaml)
checks a running release through its Service: the login page renders,
`/status.php` reports GLPI and the database OK, legacy script paths reach the
front controller, nginx serves static assets, dotfiles are denied, and config
and data files are not served.

```console
helm test desk -n glpi --logs
```

## CI

[`.github/workflows/ci.yaml`](../.github/workflows/ci.yaml) runs on every pull
request and push to `main`:

| Job | Runs |
|-----|------|
| `lint` | shellcheck, ruff, report-script tests |
| `chart` | lint, unit tests, schema validation, chart README check, Trivy secret/misconfig scan of the tree (renders the chart). On pull requests also `ct lint` (Chart.yaml schema, yamllint, chart version bump required when the chart changed) |
| `image (amd64)`, `image (arm64)` | Native build, image contract tests, the Compose example, an offline rebuild of the apk, then a report of fixable findings from Grype and Trivy that never blocks |

[`.github/workflows/install.yaml`](../.github/workflows/install.yaml) runs the
install and upgrade tests on pull requests and pushes to `main` that touch `charts/`
or the test itself, weekly on Mondays, and by hand.

All actions are pinned by commit SHA with the version in a comment. Dependabot
updates both weekly. `ct.yaml` configures
[chart-testing](https://github.com/helm/chart-testing).
