#!/usr/bin/env bash
set -euo pipefail

git ls-tree -d --name-only "$1" fastlane/metadata/ | sed 's|^fastlane/metadata/||'
