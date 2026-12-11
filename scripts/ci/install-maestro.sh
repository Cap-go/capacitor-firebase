#!/usr/bin/env bash
set -euo pipefail

version="${MAESTRO_VERSION:-2.12.1}"
install_dir="${HOME}/.maestro/bin"

if [[ -x "${install_dir}/maestro" ]]; then
  echo "Maestro already installed at ${install_dir}/maestro"
  "${install_dir}/maestro" --version
  exit 0
fi

if [[ ! -x "${install_dir}/maestro" ]]; then
  MAESTRO_VERSION="$version" curl -Ls "https://get.maestro.mobile.dev" | MAESTRO_VERSION="$version" bash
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