#!/usr/bin/env bash
# Runs the KIN workloads against ./build and writes one result file (bench.schema.json).
#   ./bench/run.sh --out results/2026-11-12-bench.json
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
out=""
archive="src.tar.gz"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --out) out="$2"; shift 2 ;;
    --archive) archive="$2"; shift 2 ;;
    *) echo "usage: $0 --out <file> [--archive src.tar.gz]" >&2; exit 2 ;;
  esac
done
[[ -n "$out" ]] || { echo "usage: $0 --out <file>" >&2; exit 2; }

# shellcheck source=bench/harness/engine.sh
. "$here/harness/engine.sh"

started="$(date -u +%FT%TZ)"
results="$(engine_run "$PWD/build" "$here/workloads")"
finished="$(date -u +%FT%TZ)"

mkdir -p "$(dirname "$out")"
jq -n \
  --arg engine "KIN" \
  --arg source_sha256 "$(sha256sum "$archive" | cut -d' ' -f1)" \
  --arg commit "${GITHUB_SHA:-unknown}" \
  --arg run_url "${GITHUB_SERVER_URL:-}/${GITHUB_REPOSITORY:-}/actions/runs/${GITHUB_RUN_ID:-}" \
  --arg started "$started" \
  --arg finished "$finished" \
  --argjson host "$("$here/fingerprint.sh")" \
  --argjson toolchain "$(engine_toolchain)" \
  --argjson results "$results" \
  '{schema_version: "1.0", engine: $engine, source_sha256: $source_sha256,
    proof_repo_commit: $commit, run_url: $run_url, started_at: $started, finished_at: $finished,
    host: $host, toolchain: $toolchain, results: $results}' > "$out"
echo "wrote $out"
