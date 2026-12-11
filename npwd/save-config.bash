#! /usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT_DIR=$(dirname "${BASH_SOURCE[0]}")/..

TARGET_ENV=${TARGET_ENV:-cosmic}

TARGET=${TARGET:-neovim}

echo -n "saving ${TARGET} configuration ... "
if [[ $TARGET = "neovim" ]]; then
  source_dir="$HOME/.config/nvim"
  dest_dir="${ROOT_DIR}/env/${TARGET_ENV}/.config/nvim"
  cp -r ${source_dir}/ftplugin/* ${dest_dir}/ftplugin/
  cp -r ${source_dir}/lua/* ${dest_dir}/lua/
  cp ${source_dir}/.neoconf.json ${dest_dir}/.neoconf.json
  cp ${source_dir}/stylua.toml ${dest_dir}/stylua.toml
  cp ${source_dir}/lazyvim.json ${dest_dir}/lazyvim.json
  cp ${source_dir}/lazy-lock.json ${dest_dir}/lazy-lock.json
  cp ${source_dir}/stylua.toml ${dest_dir}/stylua.toml
  echo "ok."
fi
