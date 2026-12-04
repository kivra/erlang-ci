#!/usr/bin/env bash
set -euo pipefail

file=".github/workflows/ci.yml"
bad=$(grep -nE "(Taure|kivra)/erlang-ci(/[a-z]+)?@" "$file" | grep -vE "kivra/erlang-ci(/[a-z]+)?@[0-9a-f]{40} " || true)
refs=$(grep -cE "kivra/erlang-ci(/[a-z]+)?@[0-9a-f]{40} " "$file")
if [[ -n "$bad" || "$refs" -eq 0 ]]; then
  echo "self references in $file must be kivra/erlang-ci@<40 hex sha>:" >&2
  echo "$bad" >&2
  exit 1
fi
if grep -nE "repository: Taure/|ref: main" "$file"; then
  exit 1
fi
echo "ok: $refs pinned self references"
