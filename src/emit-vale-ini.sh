#!/bin/sh
#
# src/emit-vale-ini.sh
#
# Choose the Vale configuration for the lint step. A repository with its own
# configuration keeps it. Any other repository gets the default below, written
# outside the workspace so the checkout stays clean.

set -euf

: "${RUNNER_TEMP:?RUNNER_TEMP is required}"
: "${GITHUB_OUTPUT:?GITHUB_OUTPUT is required}"

for file in .vale.ini _vale.ini vale.ini .config/vale.ini; do
  if [ -f "${file}" ]; then
    printf '%s\n' "Found an existing Vale configuration: ${file}"
    printf '%s\n' "config=${file}" >>"${GITHUB_OUTPUT}"
    exit 0
  fi
done

config_dir="${RUNNER_TEMP}/lint-prose"
config="${config_dir}/.vale.ini"

printf '%s\n' "No Vale configuration found, writing the default to ${config}"
mkdir -p "${config_dir}"

cat >"${config}" <<EOF
StylesPath = ${config_dir}/styles
Packages = https://github.com/craigsloggett/vale-plain/releases/download/v0.2.2/Plain.zip
EOF

printf '%s\n' "config=${config}" >>"${GITHUB_OUTPUT}"
