#!/usr/bin/env bash

set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]] || [[ ! -f /etc/os-release ]]; then
  echo "This installer supports Fedora Linux." >&2
  exit 1
fi

# shellcheck disable=SC1091
source /etc/os-release
if [[ "${ID:-}" != "fedora" ]]; then
  echo "Unsupported distribution: ${ID:-unknown}. Use Fedora." >&2
  exit 1
fi

if [[ $EUID -eq 0 ]]; then
  dnf=(dnf)
else
  command -v sudo >/dev/null 2>&1 || {
    echo "sudo is required when this script is not run as root." >&2
    exit 1
  }
  dnf=(sudo dnf)
fi

packages=(
  aria2
  bat
  boxes
  btop
  ca-certificates
  cmake
  ctags
  curl
  eza
  file
  fzf
  gcc
  gcc-c++
  gh
  git
  glibc-langpack-en
  golang
  htop
  just
  keychain
  make
  neovim
  parallel
  pngcrush
  procps-ng
  progress
  python3
  python3-tmuxp
  ripgrep
  ShellCheck
  stow
  tar
  tmux
  tree
  tree-sitter-cli
  unzip
  util-linux
  util-linux-script
  util-linux-user
  uv
  wget2-wget
  wl-clipboard
  xclip
  xdg-utils
  zsh
)

"${dnf[@]}" install -y --setopt=install_weak_deps=False "${packages[@]}"

# Everything below is not packaged in the Fedora repositories

mkdir -p "$HOME/.local/bin"

machine="$(uname -m)"
case "$machine" in
  x86_64|amd64)
    tealdeer_arch="x86_64"
    rs_fortune_target="x86_64-unknown-linux-gnu"
    ;;
  aarch64|arm64)
    tealdeer_arch="aarch64"
    rs_fortune_target="aarch64-unknown-linux-gnu"
    ;;
  *)
    echo "Unsupported CPU architecture: $machine" >&2
    exit 1
    ;;
esac

tealdeer_version="$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/tealdeer-rs/tealdeer/releases/latest | sed 's#.*/v##')"
curl -fsSL "https://github.com/tealdeer-rs/tealdeer/releases/download/v${tealdeer_version}/tealdeer-linux-${tealdeer_arch}-musl" \
  -o "$HOME/.local/bin/tldr"
chmod +x "$HOME/.local/bin/tldr"

curl -fsSL "https://github.com/zuisong/rs-fortune/releases/latest/download/rs-fortune-${rs_fortune_target}.tar.gz" \
  | tar -xz -C "$HOME/.local/bin" rs-fortune

if ! command -v starship >/dev/null 2>&1; then
  curl -fsSL https://starship.rs/install.sh \
    | sh -s -- --yes --bin-dir "$HOME/.local/bin"
fi

if ! command -v herdr >/dev/null 2>&1; then
  curl -fsSL https://herdr.dev/install.sh | sh
fi

# Also replaces an existing OpenCode 1 install, which lives at the same path
opencode_version="$("$HOME/.opencode/bin/opencode" --version 2>/dev/null || true)"
opencode_version="${opencode_version##* }"
if [[ "${opencode_version#v}" != 2.* ]]; then
  curl -fsSL https://opencode.ai/v2/install | bash -s -- --no-modify-path
fi

fnm_bin="$HOME/.local/share/fnm/fnm"
if [[ ! -x "$fnm_bin" ]]; then
  curl -fsSL https://fnm.vercel.app/install | bash -s -- --skip-shell
fi
"$fnm_bin" install --lts
"$fnm_bin" default lts-latest

# Cloudflare CLI (`cf`). Installed outside fnm's per-version global directory so
# it survives Node upgrades.
"$fnm_bin" exec --using=lts-latest npm install -g --prefix "$HOME/.local" cf@latest

echo
echo "Fedora terminal dependencies installed. Run 'make linux-configure' from the dotfiles repository."
