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

echo "removing unused packages ..."

sudo apt remove -y thunderbird firefox

echo "installing fixed nvidia drivers ..."

sudo add-apt-repository multiverse
sudo apt update -y && sudo apt upgrade -y
sudo apt purge '~nnvidia'
sudo apt autoremove -y
sudo apt install -y nvidia-driver-615-open

echo "installing core packages ..."

sudo apt update -y && sudo apt install -y \
  ack \
  blueman \
  build-essential \
  git

echo "installing brave ..."
curl -fsS https://dl.brave.com/install.sh | sh

echo "installing slack ..."
flatpak install -y flathub com.slack.Slack

echo "installing zoom ..."
flatpak install -y --app us.zoom.Zoom

# the zoom flatpak is buggy on COSMIC. This fixes a bug where the Zoom
# window sometimes just is invisible or blacked out.
mkdir -p ~/.var/app/us.zoom.Zoom/config
echo -e "[General]\nenableAlphaBuffer=false\nenableWaylandShare=true" >~/.var/app/us.zoom.Zoom/config/zoomus.conf

echo "installing terminal fonts ..."
mkdir -p ~/.local/share/fonts
cd ~/.local/share/fonts
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip JetBrainsMono.zip
rm JetBrainsMono.zip
fc-cache -fv

echo "installing gh cli ..."
(type -p wget >/dev/null || (sudo apt update && sudo apt install wget -y) ) &&
  sudo mkdir -p -m 755 /etc/apt/keyrings &&
  out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg &&
  cat $out | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null &&
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg &&
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null &&
  sudo apt update &&
  sudo apt install gh -y

# Fetch the current stable version tag automatically
GO_VERSION=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)

echo "installing latest Go toolchain (${GO_VERSION}) ..."

# Download the tarball
curl -fLO "https://go.dev/dl/${GO_VERSION}.linux-amd64.tar.gz"
sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf ${GO_VERSION}.linux-amd64.tar.gz
sudo rm -f ${GO_VERSION}.linux-amd64.tar.gz

go install golang.org/x/tools/gopls@latest
go install github.com/go-delve/delve/cmd/dlv@latest
go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
go install mvdan.cc/gofumpt@latest

echo "copying configuration files ..."
source_dir="${ROOT_DIR}/env/${TARGET_ENV}/.config"
dest_dir="$HOME/.config"
cp -r ${source_dir}/* ${dest_dir}/

mkdir -p "$HOME/.config/npwd"
echo $(date) >$initialized_path
echo "initialized ${TARGET_ENV} environment"
