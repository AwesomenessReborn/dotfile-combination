# Proposed: move Miniconda from `~/miniconda3` to the Homebrew cask

Status: **proposal, not executed.** Prerequisite: `docs/conda-decoupling.md` (done 2026-12-07).

## Adopt or reinstall?

**Reinstall.** Homebrew can't adopt the existing install:
- The cask runs Anaconda's installer with `-b -p /opt/homebrew/Caskroom/miniconda/base`.
- `brew install --adopt` only adopts files that already sit at the cask's target paths.
- A conda prefix can't be moved either: scripts carry absolute shebangs,
  e.g. `condabin/conda` → `#!/Users/hareee234/miniconda3/bin/python`.

Right now the cost is close to zero: `base` is the only env, and the cask version (py314_26.9.4-1)
matches the installed conda 26.9.4.

## Cask facts that shape this plan (from `brew info --cask --json=v2 miniconda`)

- Install prefix: `/opt/homebrew/Caskroom/miniconda/base`. `/opt/homebrew/bin/conda` → `base/condabin/conda`.
- `auto_updates: true`: `brew upgrade` skips it unless you pass `--greedy`, and conda updates itself
  (`conda self update`). A Brewfile therefore guarantees *presence*, not a version.
- Reinstall and upgrade **preserve** `base/envs`: it is moved to `/private/tmp/miniconda-envs` and back.
- A plain `brew uninstall` deletes `base`, and its preflight moves `base/envs` to `/private/tmp/miniconda-envs`,
  which macOS can clear.
- `brew uninstall --zap` also trashes `~/.conda`, `~/.condarc` and `~/.continuum`. **Never use `--zap`.**

That is why envs should live outside both the Caskroom and `~/.conda`.

## Plan

### 1. Export what exists (per env)
```bash
CE=~/.local/bin/conda-exec
mkdir -p ~/conda-migration
"$CE" env list --json > ~/conda-migration/envs.json
for env in $("$CE" env list --json | python3 -c 'import json,sys,os; print(" ".join(os.path.basename(p) for p in json.load(sys.stdin)["envs"][1:]))'); do
  "$CE" env export -n "$env" --no-builds > ~/conda-migration/"$env".yml   # portable
  "$CE" list -n "$env" --explicit --md5 > ~/conda-migration/"$env".lock.txt # exact
  "$CE" run -n "$env" python -m pip freeze > ~/conda-migration/"$env".pip.txt
done
"$CE" config --show-sources > ~/conda-migration/condarc-sources.txt
cp ~/.condarc ~/conda-migration/ 2>/dev/null; cp ~/.conda/environments.txt ~/conda-migration/
```
Back these exports up to `My Drive/` (they're data) or commit the `.yml` files to the repo that owns each env.

### 2. Put envs outside the Caskroom
Now tracked as `conda/condarc` (symlinked to `~/.condarc`; also sets conda-forge-only
channels — see README step 4 for removing `defaults` from the cask's own `.condarc`). Key part:
```yaml
envs_dirs:
  - ~/.local/share/conda/envs
pkgs_dirs:
  - ~/.local/share/conda/pkgs
```
Then `brew uninstall`, a reinstall, or a stray `--zap` can't take the envs with them.

### 3. Install the cask, keeping the old install
```bash
brew install --cask miniconda
echo 'cask "miniconda"' >> ~/Dev/dotfile-combination/Brewfile   # new file; review first
```
Don't run the cask's suggested `conda init`. `.zshrc` already sources `conda.sh` through `conda-exec`.

### 4. Prevent PATH conflicts
- Open a **new** terminal. Old shells keep `CONDA_EXE` pointing at `~/miniconda3`.
- `which -a conda` should list `/opt/homebrew/bin/conda` and, after `conda.sh` is sourced, `…/Caskroom/miniconda/base/condabin/conda`.
- `~/.local/bin/conda-exec --print` should give a Homebrew path.
- `conda info --base` should be `/opt/homebrew/Caskroom/miniconda/base`.
- No `conda init` block may exist in `~/.zshrc` or `~/.bash_profile`; `conda init --reverse` cleans one up.

### 5. Recreate envs on the new base
```bash
"$CE" env create -f ~/conda-migration/torch-default.yml   # or: create --file torch-default.lock.txt
```
Keep the env names (`torch-default`, plus `agent-tools` if you ever create it). The Python versions
come from the exports, so nothing gets upgraded implicitly.

### 6. Verify
Re-run the checks in `docs/conda-decoupling.md` → "Validation results":
- interactive `conda activate`
- `conda-exec run -n <env> python -c 'import sys; print(sys.executable)'` (must show the new prefix)
- non-interactive `env -i` runs
- exit codes and streaming
- statusline (the `torch-default` entry in `~/.conda/environments.txt` must point at the new prefix)
- a minimal import smoke test per env, e.g. `python -c 'import torch, numpy, pandas'`

### 7. Retire the old install (only after a few days of normal use)
```bash
mv ~/miniconda3 ~/miniconda3.retired   # reversible first
# …later…
rm -rf ~/miniconda3.retired
```
Prune stale `~/miniconda3/...` lines from `~/.conda/environments.txt`.

## Rollback

- Before step 7: `brew uninstall --cask miniconda` (**no** `--zap`), then open a new terminal.
  `conda-exec` falls back to `~/miniconda3/bin/conda` automatically. Restore `~/.condarc` from `~/conda-migration/`.
- After step 7: `mv ~/miniconda3.retired ~/miniconda3`.
- After deletion: reinstall the standalone Miniconda to `~/miniconda3`, then recreate envs from the exports in step 1.

## What does not need to change

`.zshrc`, the statusline, `claude/CLAUDE.md`, `opencode/AGENTS.md` and `conda-exec` itself.
The candidate list already includes `/opt/homebrew/bin/conda`.
