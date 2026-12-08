#!/usr/bin/env bash
# Starts the Compose example with a built or published image, signs in and
# checks what nginx serves, cron and a second migrate run. Needs: docker with
# Compose 2.35 or newer, curl.
#
#   tests/compose-test.sh                                 # tests glpi:local
#   IMAGE=ghcr.io/jaturu/glpi:12.0.3 tests/compose-test.sh
set -euo pipefail

cd "$(dirname "$0")/.."
export GLPI_IMAGE=${IMAGE:-glpi:local} PORT=${PORT:-18080}
export GLPI_URL=http://localhost:$PORT DB_PASSWORD=compose-test
tmp=$(mktemp -d)
compose() { docker compose -p glpi-compose-test --env-file /dev/null -f compose/docker-compose.yaml "$@"; }
cleanup() {
  rc=$?
  [ $rc -eq 0 ] || compose logs --no-color --tail 40 || true
  compose down -v --timeout 5 >/dev/null 2>&1 || true
  rm -rf "$tmp"
  [ $rc -eq 0 ] && echo "COMPOSE TEST PASSED" || echo "COMPOSE TEST FAILED"
  exit $rc
}
trap cleanup EXIT

get() { curl -sS -b "$tmp/jar" -c "$tmp/jar" "$@"; }
code() { get -o /dev/null -w '%{http_code}' "$@"; }
expect() { [ "$2" = "$3" ] && echo "PASS $1" || { echo "FAIL $1: got $2, want $3"; return 1; }; }

compose up -d --quiet-pull
for _ in $(seq 60); do [ "$(code "$GLPI_URL/status.php" 2>/dev/null)" = 200 ] && break; sleep 1; done

expect "/status.php reports GLPI and the database ok" \
  "$(get "$GLPI_URL/status.php" | python3 -c 'import json,sys; s=json.load(sys.stdin); print(s["glpi"]["status"], s["db"]["status"])')" "OK OK"
expect "nginx serves compiled assets" "$(code "$GLPI_URL/lib/base.min.js")" 200
expect "config files are not served" "$(code "$GLPI_URL/config/config_db.php")" 404
expect "dotfiles are denied" "$(code "$GLPI_URL/.htaccess")" 403

rm -f "$tmp/jar"
get -o /dev/null "$GLPI_URL/"
get -o /dev/null --data-urlencode login_name=glpi --data-urlencode login_password=glpi \
  -e "$GLPI_URL/" "$GLPI_URL/front/login.php"
expect "the default admin can sign in" "$(code "$GLPI_URL/front/central.php")" 200

# The image adds inc/downstream.php and changes nothing else that GLPI checks.
changed=$(compose exec -T glpi php bin/console diagnostic:check_source_code_integrity 2>&1 \
  | sed -n 's/^| \([^ ]*\) *| \(Added\|Altered\|Missing\).*/\2 \1/p' || true)
expect "GLPI's integrity check lists only downstream.php" "$changed" "Added inc/downstream.php"

start=$(date +%s)
compose stop --timeout 20 cron >/dev/null 2>&1
expect "cron stops on SIGTERM" "$(docker inspect -f '{{.State.ExitCode}}' "$(compose ps -aq cron)")" 0
[ $(($(date +%s) - start)) -lt 20 ] || { echo "FAIL cron waited for the timeout"; exit 1; }

out=$(compose run --rm -T migrate 2>&1) || { echo "FAIL second migrate run"; echo "$out"; exit 1; }
grep -q 'existing database' <<<"$out" && echo "PASS a second migrate run updates in place"

logs=$(compose logs --no-color glpi migrate cron)
if grep -iE 'deprecated|warning|fatal|cron run failed' <<<"$logs"; then
  echo "FAIL the lines above were logged"; exit 1
fi
echo "PASS no PHP warnings in the logs"
