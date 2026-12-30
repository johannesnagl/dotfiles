# AGENTS.md

Johannes's macOS dotfiles, managed with [chezmoi](https://www.chezmoi.io/). This repo is the chezmoi
**source directory**: files here are rendered into `~` by `chezmoi apply`. Read this before changing anything.

## Layout

| Source file | Becomes / does |
| --- | --- |
| `dot_gitconfig`, `dot_gitconfig-swatio` | `~/.gitconfig`; work email for repos under `~/code/swatio/` |
| `dot_gitignore_global` | `~/.gitignore_global` |
| `dot_zshrc` | `~/.zshrc` (aliases `brewsave`, `dotsave`, helpers `macsnap` / `macdiff`) |
| `dot_Brewfile` | `~/.Brewfile`, all apps and CLIs |
| `private_dot_ssh/private_config` | `~/.ssh/config` (mode 600) |
| `dot_local/bin/executable_macsync` | `~/.local/bin/macsync` (Python 3) |
| `run_onchange_after_macos.sh` | Script: applies macOS `defaults`; reruns on every Mac whenever the file changes |
| `run_onchange_after_brew-bundle.sh.tmpl` | Script: `brew bundle --global` whenever `dot_Brewfile` changes |
| `.chezmoi.toml.tmpl` | Generates `~/.config/chezmoi/chezmoi.toml` (autoCommit, autoPush) |
| `install.sh`, `README.md`, `AGENTS.md` | Repo only; listed in `.chezmoiignore` |

## Hard rules

- **No secrets.** Never add private keys (`id_*` without `.pub`), tokens, passwords or `.env` files.
  Machine-specific or secret SSH hosts go in `~/.ssh/config.local`, which is not in the repo.
- **Edit the source, never the target.** Change files in this repo, not `~/.gitconfig` etc.
- **Do not run** `chezmoi apply`, `chezmoi init`, `chezmoi update`, `git push`, force-push or history
  rewrites unless Johannes asks. Commits are signed with his SSH key, so let him commit unless told otherwise.
- **Keep chezmoi naming:** `dot_` = leading dot, `private_` = mode 600/700, `executable_` = +x,
  `.tmpl` = Go template, `run_onchange_after_` = script run after apply when its content changes.
  Files starting with `.` (other than `.chezmoi*`) are ignored by chezmoi.
- **Repo object format is SHA-1.** Do not convert it. (New repos elsewhere default to SHA-256 via gitconfig.)

## Making changes

**macOS settings** (`run_onchange_after_macos.sh`): one setting per line, exactly
`defaults [-currentHost] write <domain> <key> -<bool|int|float|string> <value>`, optional `# comment` after.
`macsync` parses this format to keep values current, so keep it on one line and never use `$VARS` in a
value you want synced. Find a key with `macsnap`, change it in System Settings, then `macdiff`.
Only add settings Johannes has actually changed; do not add "recommended" defaults.

**Apps** (`dot_Brewfile`): add `brew "…"`, `cask "…"` or `mas "Name", id: 123`. Verify names with
`brew search --cask <name>` / `mas search <name>`. Note that `brewsave` regenerates the whole file from
what is installed, so hand-written comments and order are lost on the next dump. Apps that must never be
in the Brewfile are listed in `BREW_EXCLUDE` in `dot_zshrc`; add them there, not only in the Brewfile.

**Templates:** only `.tmpl` files may use `{{ }}`. After editing `.chezmoi.toml.tmpl`, Johannes must run
`chezmoi init` on each Mac.

**Shell scripts:** bash, `set -euo pipefail`, idempotent (safe to run twice), Apple silicon and Intel
Homebrew paths both handled.

## Verify before handing back

```bash
bash -n install.sh run_onchange_after_macos.sh run_onchange_after_brew-bundle.sh.tmpl dot_zshrc
python3 -m py_compile dot_local/bin/executable_macsync
chezmoi execute-template < run_onchange_after_brew-bundle.sh.tmpl   # templates render
chezmoi diff                                                        # what apply would change
git status && git diff
```

Then summarise what changed and give Johannes the commit command.
