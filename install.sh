#!/usr/bin/env bash
# Install Powerglide on Arch Linux / Omarchy.
# Intended invocation:
#   curl -fsSL https://powerglide.app/install.sh | bash
#
# Current path: clone the public source tree and build with makepkg.
# A GitHub Release .pkg.tar.zst install path can be added later in
# install_powerglide() without changing the public install URL.

set -euo pipefail

readonly REPO_URL="https://github.com/powerglide-app/omarchy-powerglide.git"
readonly REPO_DIR_NAME="omarchy-powerglide"

# Reserved for a later GitHub Release package URL. Leave empty until that
# path is ready so this script keeps building from source.
readonly RELEASE_PKG_URL=""

WORKDIR=""

log() {
  printf '%s\n' "$*"
}

err() {
  printf '%s\n' "$*" >&2
}

die() {
  err "Error: $*"
  exit 1
}

cleanup() {
  if [[ -n "${WORKDIR}" && -d "${WORKDIR}" ]]; then
    rm -rf "${WORKDIR}"
  fi
}

need_cmd() {
  local cmd="$1"
  if ! command -v "${cmd}" >/dev/null 2>&1; then
    die "Missing required command: ${cmd}"
  fi
}

is_arch_linux() {
  if [[ -f /etc/arch-release ]]; then
    return 0
  fi
  if [[ -f /etc/os-release ]]; then
    # os-release is a system file with ID and ID_LIKE keys.
    # shellcheck disable=SC1091
    . /etc/os-release
    case "${ID:-}" in
      arch|omarchy) return 0 ;;
    esac
    case " ${ID_LIKE:-} " in
      *" arch "*) return 0 ;;
    esac
  fi
  return 1
}

require_unprivileged() {
  if [[ "${EUID}" -eq 0 ]]; then
    die "Do not run this installer as root. makepkg refuses to run as root. Re-run as a regular user."
  fi
}

require_arch_tools() {
  if ! is_arch_linux; then
    die "This installer supports Arch Linux and Omarchy only."
  fi
  need_cmd pacman
  need_cmd makepkg
  need_cmd git
}

# curl | bash leaves stdin at end of file after the script is read.
# Reattach the terminal so makepkg can prompt when a TTY is available.
# /dev/tty can exist and still fail to open without a controlling terminal,
# so probe first and keep going if the redirect cannot be made.
attach_tty() {
  if [[ ! -t 0 ]]; then
    if { true </dev/tty; } 2>/dev/null; then
      exec </dev/tty
    fi
  fi
}

install_from_source() {
  WORKDIR="$(mktemp -d "${TMPDIR:-/tmp}/powerglide-install.XXXXXX")"
  trap cleanup EXIT

  local clone_dir="${WORKDIR}/${REPO_DIR_NAME}"
  local packaging_dir="${clone_dir}/packaging"

  log "Cloning ${REPO_URL}"
  git clone --depth 1 "${REPO_URL}" "${clone_dir}"

  if [[ ! -d "${packaging_dir}" ]]; then
    die "Expected packaging directory was not found in the cloned repository."
  fi

  log "Building and installing the Arch package with makepkg"
  (
    cd "${packaging_dir}"
    makepkg -si
  )
}

install_from_release() {
  # Future GitHub Release path:
  # download the published .pkg.tar.zst from RELEASE_PKG_URL and install it
  # with pacman, still using this same public install URL.
  die "Release package install is not available yet."
}

install_powerglide() {
  if [[ -n "${RELEASE_PKG_URL}" ]]; then
    install_from_release
  else
    install_from_source
  fi
}

print_next_steps() {
  log ""
  log "Powerglide is installed."
  log "Next steps: launch Powerglide to run first-time Setup."
}

main() {
  require_unprivileged
  require_arch_tools
  attach_tty
  install_powerglide
  print_next_steps
}

main "$@"
