#!/usr/bin/env bash
# Assembles the KIN diligence pack in <dir> for a release: the SBOM (already in <dir>), the
# latest attested benchmark result, CLAIMS.md, OPEN-FINDINGS.md, a pointer to the current Licence
# Agreement, and the security questionnaire if one has been approved and committed. Nothing is zipped.
#   diligence-pack.sh <dir> [<evaluation image reference>]
set -euo pipefail

dir="$1"
image="${2:-}"
version="${VERSION:-unversioned}"
catalog_url="${CATALOG_URL:-https://www.vlaander.com/catalog.json}"
mkdir -p "$dir"

cp CLAIMS.md OPEN-FINDINGS.md "$dir/"

latest="$(find results -maxdepth 1 -name '*-bench.json' | sort | tail -n 1)"
if [[ -n "$latest" ]]; then
  cp "$latest" "$dir/"
fi

# The Licence Agreement is published on vlaander.com; the pack points to the version in force.
catalog="$(curl -fsS --proto '=https' --max-time 30 "$catalog_url")"
jq -r '"# Licence Agreement\n\nCurrent version: \(.licence.version)\n\n\(.licence.agreement_url)\n\nThe executed Licence Agreement supersedes website descriptions and this pack."' \
  <<< "$catalog" > "$dir/LICENCE-AGREEMENT.md"

# Only a questionnaire that counsel has approved is committed to the proof repository.
if [[ -f diligence/security-questionnaire.md ]]; then
  cp diligence/security-questionnaire.md "$dir/"
fi

fence="$(printf '\140\140\140')"
{
  echo "# KIN $version diligence pack"
  echo
  if [[ -n "$image" ]]; then
    echo "Evaluation image: \`$image\`"
    echo
    echo "${fence}bash"
    echo "gh attestation verify oci://$image -R Vlaander-LTD/kin-proof"
    echo "$fence"
    echo
  fi
  echo "Every file below is attested by the release workflow:"
  echo
  echo "${fence}bash"
  echo "gh attestation verify <file> -R Vlaander-LTD/kin-proof"
  echo "$fence"
  echo
  (cd "$dir" && find . -maxdepth 1 -type f ! -name RELEASE-NOTES.md ! -name SHA256SUMS -printf '%P\n' | sort | sed 's/^/- /')
} > "$dir/RELEASE-NOTES.md"

sums="$(cd "$dir" && find . -maxdepth 1 -type f ! -name SHA256SUMS -printf '%P\n' | sort | xargs sha256sum)"
printf '%s\n' "$sums" > "$dir/SHA256SUMS"
