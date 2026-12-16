#!/usr/bin/env bash
# Refuses to start after the evaluation period. The binary checks the same date itself (build-eval.sh);
# this wrapper only gives a clear message.
set -euo pipefail

expires="$(cat /opt/eval/EXPIRES)"
if [[ "$(date -u +%s)" -ge "$expires" ]]; then
  echo "This KIN evaluation build expired on $(date -u -d "@$expires" +%F). Pull a newer release, or license the source: https://www.vlaander.com/products/kin/" >&2
  exit 3
fi
exec "$@"
