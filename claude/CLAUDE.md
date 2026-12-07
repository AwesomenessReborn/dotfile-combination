# Global Preferences

## Storage Strategy (apply to any project with data/code separation)

**Code → Local + Git. Data → Google Drive (streamed).**

| Type | Where | How |
|---|---|---|
| Dev code / projects | `~/Dev/projects/` (local) | Git push to GitHub always; `~/Dev` also synced by Google Drive for desktop |
| Build artifacts | Never committed | `.gitignore` (Drive sync copies them too, so prune `node_modules`/`.venv` you don't need) |
| Research data, CSVs, recordings | `My Drive/...` (cloud only) | Google Drive desktop app, streamed on demand |

**Rules:**
- Never mix data files into `/Dev/` — they belong in Google Drive
- Never commit build artifacts (node_modules, .venv, __pycache__, dist, etc.)
- Data recording software should save directly to the Google Drive mount:
  `/Users/hareee234/Library/CloudStorage/GoogleDrive-hareee234@gmail.com/My Drive/...`
- Never save recordings/data to `.tmp/` inside the Google Drive mount — that is an internal staging area, not reliable storage
- Code should be pushed to GitHub regularly (git is version control, not just backup)

**Google Drive mount path on this Mac:**
```
/Users/hareee234/Library/CloudStorage/GoogleDrive-hareee234@gmail.com/My Drive/
```

**Why this works:**
- 512GB SSD — streaming data from Google Drive avoids filling local disk
- Large files (CSVs, recordings) stay in cloud, available on demand
- Code is small, fast to work with locally, and version-controlled via Git
- Google Drive for desktop syncs `~/Dev`, Documents, Desktop and Downloads (Drive → **Computers**,
  not My Drive) as a secondary safety net for uncommitted work. It is a live mirror, not a
  point-in-time backup: deletions and corruption sync too (Drive trash keeps 30 days).
- Each Mac syncs its own `~/Dev`; never point two machines at the same synced Dev folder —
  move code between machines with git.
- `My Drive/backups/dev/` is the **legacy rclone archive** (replaced 2026-12). Read-only
  restore source; don't write to it or run the old rclone scripts.

## Python / Conda Environment

- Miniconda3 at `/Users/hareee234/miniconda3` (Apple Silicon, osx-arm64)
- Default environment for all Python work: **`torch-default`** (Python 3.12.12, PyTorch 2.9.1, NumPy, Pandas, Matplotlib, Jupyter, Google Cloud SDKs, 150+ packages)
- Other envs: `base` (py3.13.9), `sample` (py3.11.14)
- **Claude Code subshells are non-interactive — `.zshrc` is NOT sourced.** `conda activate` and bare `python` will both fail.
- **ALWAYS use one of these patterns:**
  1. Direct path (preferred): `/Users/hareee234/miniconda3/envs/torch-default/bin/python script.py`
  2. conda run: `/Users/hareee234/miniconda3/bin/conda run -n torch-default python script.py`
- Install packages: `/Users/hareee234/miniconda3/bin/conda run -n torch-default pip install <pkg>`
- Never attempt bare `python`, `which python`, or `conda activate` in Bash tool calls

## Oh-My-Posh Prompt Theme

- Config source of truth: `~/.dotfiles/ohmyposh/default.json`
- Deployed to: `~/.config/ohmyposh/default.json` (on both Mac and Linux)
- Detailed segment docs: `~/.dotfiles/ohmyposh/README.md`

**Installation:**
- macOS: `brew install oh-my-posh`
- Linux: `curl -s https://ohmyposh.dev/install.sh | bash -s -- -d ~/.local/bin` (adds to `~/.local/bin`)

**Shell init line** (same on both platforms, lives in `~/.zshrc`):
```
eval "$(oh-my-posh init zsh --config ~/.config/ohmyposh/default.json)"
```

**Applying dotfile changes on Linux after `git pull`:**
```bash
cp ~/.dotfiles/ohmyposh/default.json ~/.config/ohmyposh/default.json
exec zsh   # or source ~/.zshrc
```

**Prompt layout (current):**
```
[15:04] user@hostname  zsh
 x0  123ms   main  ✎ 1 | ✔ 2    3.12.1   v24.11.0
 ~/Dev/projects/my-repo
❯
```
| Line | Content |
|---|---|
| 1 | Time · user@hostname · OS icon · shell name |
| 2 | Exit code · exec time · git status · Python · Node |
| 3 | Full path |
| 4 | Prompt char (`❯`, `!` if root) |

**Auto-upgrade is disabled** — update manually via `brew upgrade oh-my-posh` (Mac) or re-run the curl install (Linux).

## Node.js / fnm Environment

- Node version manager: **fnm** (Fast Node Manager), installed via Homebrew at `/opt/homebrew/opt/fnm/bin/fnm`
- Default Node version: **v24.11.0** (npm 11.6.1)
- fnm only initializes in interactive shells via `.zshrc` — Claude Code subshells do NOT have `node`/`npm`/`npx` in PATH
- **ALWAYS use direct paths:**
  - `node` → `/Users/hareee234/.local/share/fnm/node-versions/v24.11.0/installation/bin/node`
  - `npm` → `/Users/hareee234/.local/share/fnm/node-versions/v24.11.0/installation/bin/npm`
  - `npx` → `/Users/hareee234/.local/share/fnm/node-versions/v24.11.0/installation/bin/npx`
- If a project uses a different Node version (via `.node-version` or `.nvmrc`), check `fnm list` and adjust the version segment in the path above
- Never attempt bare `node`, `npm`, or `npx` in Bash tool calls
