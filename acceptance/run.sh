#!/usr/bin/env bash
# Black-box acceptance suite for KIN. Runs every executable in acceptance/cases/ in name
# order and prints TAP. A case gets the target in its environment and exits 0 (pass), 77 (skip) or
# anything else (fail). Cases test behaviour through the public interfaces only.
#
#   Inside the evaluation image:   ./acceptance/run.sh
#   Against a hosted sandbox:      ACCEPTANCE_BASE_URL=https://... ./acceptance/run.sh
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export ENGINE_ID="KIN"
export ACCEPTANCE_BASE_URL="${ACCEPTANCE_BASE_URL:-}"

shopt -s nullglob
cases=()
for f in "$here"/cases/*; do
  [[ -f "$f" && -x "$f" ]] && cases+=("$f")
done

if [[ ${#cases[@]} -eq 0 ]]; then
  echo "acceptance: no cases in $here/cases" >&2
  exit 1
fi

echo "TAP version 13"
echo "1..${#cases[@]}"
n=0
failed=0
for f in "${cases[@]}"; do
  n=$((n + 1))
  name="$(basename "$f")"
  set +e
  "$f"
  rc=$?
  set -e
  case "$rc" in
    0) echo "ok $n - $name" ;;
    77) echo "ok $n - $name # SKIP" ;;
    *) echo "not ok $n - $name (exit $rc)"; failed=$((failed + 1)) ;;
  esac
done

if [[ $failed -gt 0 ]]; then
  echo "# $failed of ${#cases[@]} failed" >&2
  exit 1
fi
