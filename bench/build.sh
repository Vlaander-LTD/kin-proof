#!/usr/bin/env bash
# Extracts the sealed archive into ./src and builds KIN into ./build. Workflows send this
# script's output to a file that is deleted afterwards: build logs from the sealed source are never
# printed, uploaded or attested.
set -euo pipefail
umask 077

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
archive="${1:-src.tar.gz}"

rm -rf src build
mkdir -p src build
tar -xzf "$archive" -C src --no-same-owner
# shellcheck source=bench/harness/engine.sh
. "$here/harness/engine.sh"
engine_build "$PWD/src" "$PWD/build"
