#!/usr/bin/env bash
set -euo pipefail

sha="${1:?usage: pin-self-refs.sh <40-char commit sha of the action code>}"
[[ "$sha" =~ ^[0-9a-f]{40}$ ]] || { echo "not a full sha: $sha" >&2; exit 1; }

file=".github/workflows/ci.yml"

sed -i -E \
  -e "s#(uses: )(Taure|kivra)/erlang-ci(/[a-z]+)?@[^ ]+( \# .*)?\$#\1kivra/erlang-ci\3@${sha} \# kivra-pin#" \
  -e "s#^( +repository: )(Taure|kivra)/erlang-ci\$#\1kivra/erlang-ci#" \
  -e "s#^( +ref: )(main|[0-9a-f]{40})\$#\1${sha}#" \
  "$file"

grep -nE "erlang-ci" "$file"
