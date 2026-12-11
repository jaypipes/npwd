#! /usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT_DIR=$(dirname "${BASH_SOURCE[0]}")/..

TARGET_ENV=${TARGET_ENV:-cosmic}

src_dir=$HOME/.config
dest_dir=${ROOT_DIR}/env/${TARGET_ENV}/.config

echo -n "saving configuration for ${TARGET_ENV} environment ... "

cp ${src_dir}/mimeapps.list ${dest_dir}/mimeapps.list

mkdir -p ${dest_dir}/nvim
cp -r ${src_dir}/nvim/ftplugin/* ${dest_dir}/nvim/ftplugin/
cp -r ${src_dir}/nvim/lua/* ${dest_dir}/nvim/lua/
cp ${src_dir}/nvim/.neoconf.json ${dest_dir}/nvim/.neoconf.json
cp ${src_dir}/nvim/stylua.toml ${dest_dir}/nvim/stylua.toml
cp ${src_dir}/nvim/lazyvim.json ${dest_dir}/nvim/lazyvim.json
cp ${src_dir}/nvim/lazy-lock.json ${dest_dir}/nvim/lazy-lock.json
cp ${src_dir}/nvim/stylua.toml ${dest_dir}/nvim/stylua.toml

# COSMIC DE stores its configuration in as Rusty Object Notation (RON) files
# in ~/.config/cosmic. Each component has its own subdirectory named by
# reverse-domain AppID (e.g. com.system76.CosmicPanel.Panel/v1/), and
# individual settings are stored as separate single-line files)
cp ${src_dir}/cosmic-mimeapps.list ${dest_dir}/cosmic-mimeapps.list
cp -r ${src_dir}/cosmic ${dest_dir}

echo "ok."
