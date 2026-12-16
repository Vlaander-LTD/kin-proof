#!/usr/bin/env bash
# Fails unless the SHA-256 of the archive equals source_sha256 for KIN in the public catalogue,
# i.e. the archive is exactly the one licensees receive. Prints only the two hashes.
set -euo pipefail

archive="${1:-src.tar.gz}"
catalog_url="${CATALOG_URL:-https://www.vlaander.com/catalog.json}"
engine="KIN"

want="$(curl -fsS --proto '=https' --max-time 30 "$catalog_url" |
  jq -er --arg id "$engine" '.engines[] | select(.id == $id) | .source_sha256')"
got="$(sha256sum "$archive" | cut -d' ' -f1)"

echo "catalog: $want"
echo "archive: $got"
if [[ ! "$want" =~ ^[0-9a-f]{64}$ || "$got" != "$want" ]]; then
  echo "SHA-256 of the sealed archive does not match catalog.json for $engine" >&2
  exit 1
fi
