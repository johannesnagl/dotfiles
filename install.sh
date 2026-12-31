#!/usr/bin/env bash
# Bootstrap a new Mac: Xcode CLT, Homebrew, SSH key, GitHub, chezmoi.
# chezmoi then installs the Brewfile apps and applies the macOS settings.
#
# Usage: bash install.sh <github-user>
set -euo pipefail

GH_USER="${1:-}"
if [[ -z "$GH_USER" ]]; then
  echo "Usage: bash install.sh <github-user>" >&2
  exit 1
fi

MAC_NAME="$(scutil --get ComputerName | tr ' ' '-')"
KEY="$HOME/.ssh/id_ed25519"

step() { printf '\n==> %s\n' "$1"; }

load_brew() {
  if [[ -x /opt/homebrew/bin/brew ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
  elif [[ -x /usr/local/bin/brew ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}

step "Xcode Command Line Tools"
if ! xcode-select -p >/dev/null 2>&1; then
  xcode-select --install
  echo "Finish the installer dialog, then press Enter."
  read -r
fi

step "Homebrew"
load_brew
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew
fi
if ! grep -q "brew shellenv" "$HOME/.zprofile" 2>/dev/null; then
  echo "eval \"\$($(command -v brew) shellenv)\"" >> "$HOME/.zprofile"
fi

step "Base tools"
brew install git gh chezmoi

step "SSH key"
if [[ ! -f "$KEY" ]]; then
  mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"
  ssh-keygen -t ed25519 -a 100 -C "${USER}@${MAC_NAME}" -f "$KEY"
fi
/usr/bin/ssh-add --apple-use-keychain "$KEY"

step "GitHub login and key upload"
if ! gh auth status >/dev/null 2>&1; then
  gh auth login --hostname github.com --git-protocol ssh --web --skip-ssh-key
fi
gh auth refresh --hostname github.com --scopes admin:public_key,admin:ssh_signing_key

PUB="$(cut -d' ' -f2 "$KEY.pub")"
if ! gh api user/keys --jq '.[].key' | grep -qF "$PUB"; then
  gh ssh-key add "$KEY.pub" --type authentication --title "$MAC_NAME"
fi
if ! gh api user/ssh_signing_keys --jq '.[].key' | grep -qF "$PUB"; then
  gh ssh-key add "$KEY.pub" --type signing --title "$MAC_NAME signing"
fi

# Trust GitHub's host keys as published by its API (fetched over authenticated HTTPS)
if ! grep -q "^github.com " "$HOME/.ssh/known_hosts" 2>/dev/null; then
  gh api meta --jq '.ssh_keys[]' | sed 's/^/github.com /' >> "$HOME/.ssh/known_hosts"
fi

step "Code folders"
mkdir -p "$HOME/Code/private"
if [[ ! -e "$HOME/Code/swatio" ]]; then
  # Not fatal: without access to the repo, the rest of the setup should still run
  git clone git@github.com:swatio/swatio.git "$HOME/Code/swatio" ||
    echo "Could not clone swatio/swatio. Check your GitHub access, then run this script again." >&2
fi

step "Dotfiles (chezmoi): also runs brew bundle and macOS settings"
if [[ ! -d "$HOME/.local/share/chezmoi/.git" ]]; then
  chezmoi init --apply "git@github.com:${GH_USER}/dotfiles.git"
else
  chezmoi update
fi

step "Done"
echo "Log out and back in so all macOS settings take effect."
