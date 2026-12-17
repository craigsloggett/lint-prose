#!/bin/sh
#
# src/lint-prose.sh
#
# Lint the prose in the tracked files of the repository with Vale. A repository
# with its own `.vale.ini` keeps its configuration. Any other repository gets a
# generated configuration that loads the package, so it can lint without
# committing Vale files.

set -euf

: "${PACKAGE:?package input is required}"
: "${RUNNER_TEMP:?RUNNER_TEMP is required}"

for tool in git vale; do
  command -v "${tool}" >/dev/null 2>&1 || {
    printf '%s\n' "lint-prose.sh: ${tool} is not installed" >&2
    exit 1
  }
done

# write_config writes a configuration that loads the package to the given file.
write_config() (
  file="${1:?file is required}"
  config_dir="$(dirname "${file}")"

  mkdir -p "${config_dir}"
  printf '%s\n' "StylesPath = ${config_dir}/styles" "Packages = ${PACKAGE}" >"${file}"
)

main() {
  config=".vale.ini"

  if [ ! -f "${config}" ]; then
    config="${RUNNER_TEMP}/lint-prose/.vale.ini"
    write_config "${config}"
  fi

  vale --config "${config}" sync
  git ls-files -z | xargs -0 vale --config "${config}"
}

main "$@"
