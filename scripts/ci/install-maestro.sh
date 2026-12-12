#!/usr/bin/env bash
set -euo pipefail

version="${MAESTRO_VERSION:-2.12.1}"
install_dir="${HOME}/.maestro/bin"

if [[ -x "${install_dir}/maestro" ]]; then
  installed="$("${install_dir}/maestro" --version 2>/dev/null | awk '{print $NF}')"
  if [[ "$installed" == "$version" ]]; then
    echo "Maestro already installed at ${install_dir}/maestro ($version)"
    exit 0
  fi
  echo "Maestro $installed installed; installing requested $version"
fi

MAESTRO_VERSION="$version" curl -Ls "https://get.maestro.mobile.dev" | MAESTRO_VERSION="$version" bash

installed="$("${install_dir}/maestro" --version 2>/dev/null | awk '{print $NF}')"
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