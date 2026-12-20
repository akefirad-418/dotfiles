#!/bin/sh
# chezmoi modify_ script body -> the user settings.json of VS Code and its forks.
#
# The editor owns this file and rewrites it from its settings UI, so only the keys
# below are pinned and everything else passes through. The file is JSONC (comments,
# trailing commas), which jq rejects, hence the text-level edit.
set -eu

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT
cat > "$tmp"

[ -s "$tmp" ] || exit 0

perl -0pe '
  s/^(\s*"extensions\.autoUpdate"\s*:\s*)(?:"[^"]*"|\w+)/${1}false/m
    or s/\A\s*\{\s*\}\s*\z/{\n  "extensions.autoUpdate": false\n}\n/
    or s/\{([ \t]*\n)([ \t]*)/{$1$2"extensions.autoUpdate": false,\n$2/
    or s/\{/{ "extensions.autoUpdate": false,/
' "$tmp"
