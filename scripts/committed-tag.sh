#!/usr/bin/env bash
set -euo pipefail

readonly ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source "$ROOT/scripts/lib/project.sh"

[[ $# -eq 1 ]] || project_die "usage: ${0##*/} <project>"
readonly MANIFEST="$(project_manifest "$1")"
validate_manifest "$MANIFEST"
readonly FORMULA="$(manifest_read "$MANIFEST" '.formula.path')"
readonly PREFIX="$(manifest_read_raw "$MANIFEST" '.release.tag_prefix')"
readonly REPOSITORY="$(manifest_read "$MANIFEST" '.repository')"
# The formula has no version line (brew audit --strict rejects it as redundant
# with the URL), so the committed tag is the one every download URL names.
tags="$(sed -nE "s#^ +url \"https://github\\.com/${REPOSITORY//./\\.}/releases/download/([^/\"]+)/[^\"]+\"\$#\\1#p" "$ROOT/$FORMULA" | sort -u)"
[[ -n "$tags" && "$tags" != *$'\n'* ]] || project_die "formula URLs do not name one release tag"
version="${tags#"$PREFIX"}"
[[ "$tags" == "$PREFIX$version" && "$version" =~ ^(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$ ]] || project_die "formula has no unique stable semantic version"
printf '%s%s\n' "$PREFIX" "$version"
