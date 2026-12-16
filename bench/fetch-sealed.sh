#!/usr/bin/env bash
# Downloads the sealed KIN source archive to ./src.tar.gz. The URL (and optional token) come
# from repository secrets and are never printed; callers also discard this script's output. The archive
# is never uploaded, attested or cached: workflows delete it in an always() step.
set -euo pipefail
set +x
umask 077

: "${SEALED_SOURCE_URL:?SEALED_SOURCE_URL is not set}"
out="${1:-src.tar.gz}"

args=(-fsS --proto '=https' --tlsv1.2 --retry 3 --max-time 600 -o "$out")
if [[ -n "${SEALED_SOURCE_TOKEN:-}" ]]; then
  # Read the header from stdin so the token never appears in the process list.
  printf 'Authorization: Bearer %s\n' "$SEALED_SOURCE_TOKEN" | curl "${args[@]}" -H @- "$SEALED_SOURCE_URL"
else
  curl "${args[@]}" "$SEALED_SOURCE_URL"
fi
test -s "$out"
