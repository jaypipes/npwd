#! /usr/bin/env bash

set -o errexit
set -o nounset
set -o pipefail

ROOT_DIR=$(dirname "${BASH_SOURCE[0]}")/..

TARGET_ENV=${TARGET_ENV:-cosmic}

initialized_path=$HOME/.config/npwd/initialized

if [[ -f $initialized_path ]]; then
  echo "environment ${TARGET_ENV} already initialized."
  echo "to reinitialize, run: rm $initialized_path"
  exit 1
fi

echo -n "copying configuration files ... "
source_dir="${ROOT_DIR}/env/${TARGET_ENV}/.config"
dest_dir="$HOME/.config"
cp -r ${source_dir}/* ${dest_dir}/
echo "ok."

mkdir -p "$HOME/.config/npwd"
echo $(date) >$initialized_path
echo "initialized ${TARGET_ENV} environment"
