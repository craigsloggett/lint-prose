#!/bin/sh
#
# src/setup-vale.sh
#
# Install the requested version of Vale for the lint step. The script verifies
# the download against the release checksums and adds the binary to the path of
# the steps that follow.

set -euf

: "${VALE_VERSION:?vale-version input is required}"
: "${RUNNER_TEMP:?RUNNER_TEMP is required}"
: "${GITHUB_PATH:?GITHUB_PATH is required}"

command -v curl >/dev/null 2>&1 || {
  printf '%s\n' "setup-vale.sh: curl is not installed" >&2
  exit 1
}

# die prints its message to stderr and exits non-zero.
die() {
  printf '%s\n' "setup-vale.sh: $1" >&2
  exit 1
}

# release_platform prints the platform part of a Vale release archive name.
release_platform() (
  case "$(uname -s)" in
    Linux) os="Linux" ;;
    Darwin) os="macOS" ;;
    *) return 1 ;;
  esac

  case "$(uname -m)" in
    x86_64 | amd64) arch="64-bit" ;;
    aarch64 | arm64) arch="arm64" ;;
    *) return 1 ;;
  esac

  printf '%s\n' "${os}_${arch}"
)

# sha256 prints the SHA-256 digest of a file.
sha256() (
  file="${1:?file is required}"

  if command -v sha256sum >/dev/null 2>&1; then
    sha256sum "${file}" | cut -d ' ' -f 1
  else
    shasum -a 256 "${file}" | cut -d ' ' -f 1
  fi
)

cleanup() {
  rm -rf "${download_dir}"
}

main() {
  platform="$(release_platform)" || die "unsupported platform: $(uname -s) $(uname -m)"

  releases_url="https://github.com/vale-cli/vale/releases/download"
  archive="vale_${VALE_VERSION}_${platform}.tar.gz"
  checksums="vale_${VALE_VERSION}_checksums.txt"
  install_dir="${RUNNER_TEMP}/lint-prose/bin"

  download_dir="$(mktemp -d)"
  readonly download_dir
  trap cleanup EXIT INT TERM HUP

  printf '%s\n' "Installing Vale v${VALE_VERSION}"

  curl -fsSL -o "${download_dir}/${archive}" "${releases_url}/v${VALE_VERSION}/${archive}" ||
    die "failed to download ${archive}"
  curl -fsSL -o "${download_dir}/${checksums}" "${releases_url}/v${VALE_VERSION}/${checksums}" ||
    die "failed to download ${checksums}"

  expected="$(
    awk -v archive="${archive}" '
      $2 == archive { print $1 }
    ' "${download_dir}/${checksums}"
  )"
  [ -n "${expected}" ] || die "no checksum listed for ${archive}"

  actual="$(sha256 "${download_dir}/${archive}")"
  [ "${actual}" = "${expected}" ] || die "checksum mismatch for ${archive}"

  mkdir -p "${install_dir}"
  tar -xzf "${download_dir}/${archive}" -C "${install_dir}" vale ||
    die "failed to extract vale from ${archive}"

  printf '%s\n' "${install_dir}" >>"${GITHUB_PATH}"
  "${install_dir}/vale" --version
}

main "$@"
