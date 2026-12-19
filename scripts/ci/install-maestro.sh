#!/usr/bin/env bash
set -euo pipefail

version="${MAESTRO_VERSION:-2.12.1}"
install_dir="${HOME}/.maestro/bin"

read_maestro_version() {
  "${install_dir}/maestro" --version 2>/dev/null | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -1
}

if [[ -x "${install_dir}/maestro" ]]; then
  installed="$(read_maestro_version)"
  if [[ "$installed" == "$version" ]]; then
    echo "Maestro already installed at ${install_dir}/maestro ($version)"
    exit 0
  fi
  echo "Maestro ${installed:-unknown} installed; installing requested $version"
fi

MAESTRO_VERSION="$version" curl -Ls "https://get.maestro.mobile.dev" | MAESTRO_VERSION="$version" bash

installed="$(read_maestro_version)"
if [[ "$installed" != "$version" ]]; then
  echo "Maestro install left ${installed:-none}, wanted $version" >&2
  exit 1
fi

if [[ -n "${GITHUB_PATH:-}" ]]; then
  echo "${install_dir}" >> "${GITHUB_PATH}"
fi

if [[ -x "${install_dir}/maestro" ]]; then
  "${install_dir}/maestro" --version
else
  echo "Maestro install did not place the binary at ${install_dir}/maestro" >&2
  exit 1
fi