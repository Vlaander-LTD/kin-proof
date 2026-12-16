#!/usr/bin/env bash
# Builds the KIN evaluation binary inside the Docker build stage (eval/Dockerfile).
#   build-eval.sh <src_dir> <out_dir>
# Must produce <out_dir>/kin-eval that:
#   - refuses to run after EVAL_EXPIRES (Unix seconds, passed as a build argument), checked in the binary;
#   - enforces EVAL_CAP (the engine-specific limit described in eval/README.md);
#   - is stripped of symbols (strip --strip-all, or the language's equivalent).
# Skeleton: fails until it is written for the engine.
set -euo pipefail

: "${EVAL_EXPIRES:?}"
echo "build-eval.sh is not written for KIN yet" >&2
exit 2
