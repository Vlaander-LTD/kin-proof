#!/usr/bin/env bash
# Placeholder case: the target the suite runs against exists. Replace it with real black-box cases for
# KIN (one file per behaviour, named NNN-what-it-checks.sh).
set -euo pipefail

if [[ -n "${ACCEPTANCE_BASE_URL:-}" ]]; then
  curl -fsS --max-time 10 -o /dev/null "$ACCEPTANCE_BASE_URL"
else
  # Inside the evaluation image the engine's entrypoint sits next to the suite.
  command -v kin-eval >/dev/null 2>&1 || exit 77
fi
