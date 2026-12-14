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

echo "copying common files ..."
cp ${ROOT_DIR}/env/common/.bash_aliases $HOME/.bash_aliases
cp ${ROOT_DIR}/env/common/.bashrc $HOME/.bashrc
cp ${ROOT_DIR}/env/common/.gitignore $HOME/.gitignore
cp ${ROOT_DIR}/env/common/.gitconfig $HOME/.gitconfig
. $HOME/.bashrc

echo "copying configuration files ..."
source_dir="${ROOT_DIR}/env/${TARGET_ENV}/.config"
dest_dir="$HOME/.config"
cp -r ${source_dir}/* ${dest_dir}/

echo "upgrading installed packages ..."

sudo add-apt-repository -y multiverse
sudo apt update -y && sudo apt upgrade -y

if dpkg -l thunderbird 2>/dev/null | grep -q '^ii'; then
  echo "removing thunderbird ..."
  sudo apt remove -y thunderbird
fi

if dpkg -l firefox 2>/dev/null | grep -q '^ii'; then
  echo "removing firefox ..."
  sudo apt remove -y firefox
fi

if (lspci | grep -qi nvidia) && ! (dpkg -l nvidia-driver-615-open 2>/dev/null | grep -q '^ii'); then
  echo "installing fixed nvidia drivers ..."
  sudo apt purge -y '~nnvidia'
  sudo apt autoremove -y
  sudo apt install -y nvidia-driver-615-open
  sudo cp ${ROOT_DIR}/env/${TARGET_ENV}/etc/modprobe.d/nvidia-suspend.conf /etc/modprobe.d/nvidia-suspend.conf
  sudo update-initramfs -u
  sudo reboot
fi

echo "fixing bluetooth system ..."
systemctl --user daemon-reload && sleep 5
systemctl --user restart pipewire pipewire-pulse wireplumber

echo "installing core packages ..."

sudo apt install -y \
  ack \
  bat \
  blueman \
  build-essential \
  neovim \
  wget

if ! (dpkg -l brave-browser 2>/dev/null | grep -q '^ii'); then
  echo "installing brave ..."
  curl -fsS https://dl.brave.com/install.sh | sh
fi

if ! flatpak info dev.edfloreshz.Calculator &>/dev/null; then
  echo "installing cosmic-ext-calculator ..."
  flatpak install -y flathub dev.edfloreshz.Calculator
fi

if ! flatpak info com.slack.Slack &>/dev/null; then
  echo "installing slack ..."
  flatpak install -y flathub com.slack.Slack
fi

if ! flatpak info com.spotify.Client &>/dev/null; then
  echo "installing spotify ..."
  flatpak install -y flathub com.spotify.Client
fi

if ! flatpak info us.zoom.Zoom &>/dev/null; then
  echo "installing zoom ..."
  flatpak install -y --app us.zoom.Zoom
  # the zoom flatpak is buggy on COSMIC. This fixes a bug where the Zoom
  # window sometimes just is invisible or blacked out.
  mkdir -p ~/.var/app/us.zoom.Zoom/config
  echo -e "[General]\nenableAlphaBuffer=false\nenableWaylandShare=true" >~/.var/app/us.zoom.Zoom/config/zoomus.conf
fi

if ! (fc-list | grep -qi "JetBrainsMono") && ! ls ~/.local/share/fonts/JetBrainsMono* &>/dev/null; then
  echo "installing terminal fonts ..."
  mkdir -p ~/.local/share/fonts
  cd ~/.local/share/fonts
  curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
  unzip JetBrainsMono.zip
  rm JetBrainsMono.zip
  fc-cache -fv
  cd -
fi

if ! command -v node &>/dev/null; then
  curl -o- "https://raw.githubusercontent.com/nvm-sh/nvm/$(curl -s https://api.github.com/repos/nvm-sh/nvm/releases/latest | grep 'tag_name' | cut -d'"' -f4)/install.sh" | bash
  source ~/.bashrc
  nvm install --lts
fi

if ! (dpkg -l gh 2>/dev/null | grep -q '^ii'); then
  echo "installing gh cli ..."
  sudo mkdir -p -m 755 /etc/apt/keyrings &&
    out=$(mktemp) && wget -nv -O$out https://cli.github.com/packages/githubcli-archive-keyring.gpg &&
    cat $out | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null &&
    sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg &&
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null &&
    sudo apt update -y &&
    sudo apt install -y gh
fi

if ! command -v go &>/dev/null; then
  GO_VERSION=$(curl -fsSL 'https://go.dev/VERSION?m=text' | head -1)

  echo "installing latest Go toolchain (${GO_VERSION}) ..."

  curl -fLO "https://go.dev/dl/${GO_VERSION}.linux-amd64.tar.gz"
  sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf ${GO_VERSION}.linux-amd64.tar.gz
  sudo rm -f ${GO_VERSION}.linux-amd64.tar.gz

  /usr/local/go/bin/go install golang.org/x/tools/gopls@latest
  /usr/local/go/bin/go install github.com/go-delve/delve/cmd/dlv@latest
  /usr/local/go/bin/go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest
  /usr/local/go/bin/go install mvdan.cc/gofumpt@latest
fi

if ! command -v cargo &>/dev/null; then
  echo "installing latest stable Rust toolchain ..."

  curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --profile minimal --default-toolchain stable
fi

mkdir -p "$HOME/.config/npwd"
echo $(date) >$initialized_path
echo "initialized ${TARGET_ENV} environment"
