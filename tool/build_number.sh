#!/usr/bin/env bash
set -euo pipefail

tag="${1:-}"
pattern='^v([0-9]+)\.([0-9]+)\.([0-9]+)-rc\.([0-9]+)$'

if ! [[ "$tag" =~ $pattern ]]; then
  echo "::error::«${tag}» is not a test release tag: it must read vX.Y.Z-rc.N." >&2
  exit 1
fi
major=$((10#${BASH_REMATCH[1]}))
minor=$((10#${BASH_REMATCH[2]}))
patch=$((10#${BASH_REMATCH[3]}))
rc=$((10#${BASH_REMATCH[4]}))
if [ "$minor" -gt 99 ] || [ "$patch" -gt 99 ] || [ "$rc" -gt 99 ] || [ "$rc" -lt 1 ]; then
  echo "::error::«${tag}» cannot be a build number: Y, Z and N go up to 99, and N starts at 1." >&2
  exit 1
fi
echo $((major * 1000000 + minor * 10000 + patch * 100 + rc))
