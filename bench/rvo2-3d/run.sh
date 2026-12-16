#!/bin/sh
# Rebuild and rerun the RVO2-3D side of Vlaander's KIN vs RVO2-3D head-to-head.
#
# Fetches RVO2-3D (Apache-2.0, https://github.com/snape/RVO2-3D) at the commit pinned in the KIN
# archive's scripts/bench_rvo2.sh, into a scratch directory; nothing from RVO2-3D is copied into
# this repository. Compiles it the way the KIN archive's CMake does for its kin-vs-rvo2 target
# (C++20, -O3 -DNDEBUG, -fPIC, OpenMP; RVO2-3D's own hardening flags are not used), then builds
# and runs rvo2_side.cpp against it.
#
# Usage: bench/rvo2-3d/run.sh [work-dir] [rvo2-side args...]
#   work-dir defaults to a fresh `mktemp -d`. CXX defaults to g++ (Vlaander used GCC 14.3).
#   Example: bench/rvo2-3d/run.sh "" --scenario swap --threads 1
set -eu
RVO2_URL=https://github.com/snape/RVO2-3D.git
RVO2_COMMIT=c726b3c537639ca2cf202c49bcae0f6b7889f344
HERE=$(cd "$(dirname "$0")" && pwd)
CXX=${CXX:-g++}

WORK=${1:-}
[ $# -gt 0 ] && shift
[ -n "$WORK" ] || WORK=$(mktemp -d "${TMPDIR:-/tmp}/rvo2-side.XXXXXX")
mkdir -p "$WORK"
REPO="$WORK/RVO2-3D"

if [ -d "$REPO/.git" ]; then
  origin=$(git -C "$REPO" remote get-url origin)
  if [ "$origin" != "$RVO2_URL" ]; then
    echo "run.sh: $REPO has origin '$origin', expected $RVO2_URL" >&2
    exit 2
  fi
  if [ -n "$(git -C "$REPO" status --porcelain --untracked-files=all)" ]; then
    echo "run.sh: $REPO has local modifications or untracked files; use a fresh work-dir" >&2
    exit 2
  fi
else
  git clone --quiet "$RVO2_URL" "$REPO"
fi
git -C "$REPO" checkout --quiet --detach "$RVO2_COMMIT"
if [ "$(git -C "$REPO" rev-parse HEAD)" != "$RVO2_COMMIT" ]; then
  echo "run.sh: could not check out $RVO2_COMMIT" >&2
  exit 2
fi
echo "RVO2-3D $RVO2_COMMIT in $REPO"

BUILD="$WORK/build"
mkdir -p "$BUILD/gen"
# RVO2-3D's CMake generates Export.h; for a static build the macro is empty.
printf '#pragma once\n#define RVO3D_EXPORT\n' > "$BUILD/gen/Export.h"

RVO2_FLAGS="-std=c++20 -O3 -DNDEBUG -fPIC -fopenmp"
HARNESS_FLAGS="-std=c++20 -O3 -DNDEBUG -fopenmp -ffp-contract=off -fno-math-errno"
objs=""
for src in "$REPO"/src/*.cc; do
  obj="$BUILD/$(basename "$src" .cc).o"
  # shellcheck disable=SC2086
  "$CXX" $RVO2_FLAGS -I"$REPO/src" -I"$BUILD/gen" -c "$src" -o "$obj"
  objs="$objs $obj"
done
# shellcheck disable=SC2086
"$CXX" $HARNESS_FLAGS -I"$REPO/src" -I"$BUILD/gen" "$HERE/rvo2_side.cpp" $objs -o "$BUILD/rvo2-side"

echo "# $(date -u +%Y-%m-%dT%H:%M:%SZ) load before: $(cat /proc/loadavg 2>/dev/null || echo n/a)"
echo "# compiler: $("$CXX" --version | head -n 1)"
"$BUILD/rvo2-side" "$@"
echo "# load after: $(cat /proc/loadavg 2>/dev/null || echo n/a)"
