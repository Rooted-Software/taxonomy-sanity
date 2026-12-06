#!/usr/bin/env bash
set -euo pipefail

port="${TAXONOMY_SMOKE_PORT:-39871}"
origin="http://127.0.0.1:$port"
mode="${TAXONOMY_SMOKE_MODE:-start}"
server_log="$(mktemp)"
node node_modules/next/dist/bin/next "$mode" --hostname 127.0.0.1 --port "$port" >"$server_log" 2>&1 &
server=$!
trap 'kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; rm -f "$server_log"' EXIT

for attempt in {1..30}; do
  if curl -fsS --max-time 3 "$origin/login" >/dev/null 2>&1; then
    break
  fi
  if ! kill -0 "$server" 2>/dev/null; then
    cat "$server_log" >&2
    exit 1
  fi
  sleep 1
done

status() {
  curl -sS --max-time 10 -o /dev/null -w '%{http_code}' "$origin$1"
}

test "$(status /login)" = 200
test "$(status /features)" = 200
test "$(status /docs)" = 404
target="$(curl -sS --max-time 10 -o /dev/null -w '%{http_code} %{redirect_url}' "$origin/dashboard?tab=fixture")"
test "$target" = "307 $origin/login?from=%2Fdashboard%3Ftab%3Dfixture"
echo "Guest sign-in, dashboard return destination, and empty CMS pages verified."
