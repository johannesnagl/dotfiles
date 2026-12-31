# dotfiles

Managed with [chezmoi](https://www.chezmoi.io/).

## New Mac

1. Download `install.sh` from this repo (github.com → install.sh → "Download raw file").
2. `bash ~/Downloads/install.sh johannesnagl`

It installs Xcode CLT, Homebrew, git/gh/chezmoi, creates an SSH key, uploads it to GitHub,
creates `~/Code/private`, clones `swatio/swatio` into `~/Code/swatio`,
then runs `chezmoi init --apply`, which installs the Brewfile and applies the macOS settings.

## Daily use

- `brewsave`: write installed apps to `~/.Brewfile` and push
- `macsync`: write changed macOS settings to `run_onchange_after_macos.sh` and push
- `dotsave`: `brewsave` + `macsync` in one go
- `macsnap` / `macdiff`: find the `defaults` key of a new setting
- `chezmoi update`: pull and apply on another Mac
