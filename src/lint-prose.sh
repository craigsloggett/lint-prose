#!/bin/sh
#
# src/lint-prose.sh
#
# Lint the prose in the tracked files of the repository with Vale, using the
# configuration the configure step chose.

set -euf

: "${CONFIG:?the configure step must set a configuration}"

for tool in git vale; do
  command -v "${tool}" >/dev/null 2>&1 || {
    printf '%s\n' "lint-prose.sh: ${tool} is not installed" >&2
    exit 1
  }
done

vale --config "${CONFIG}" sync
git ls-files -z | xargs -0 vale --config "${CONFIG}"
