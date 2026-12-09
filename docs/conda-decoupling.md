# Conda decoupling: the install location is now an implementation detail

Date: 2026-12-07 · Branch: `dev/macos-restore` · Machine: Haris-MacBook-Pro (M4 Pro, macOS 26.7.3)

## Summary

Before this change, five configs hardcoded the standalone Miniconda prefix (`~/miniconda3`). Now:
- **One** script, `scripts/conda-exec.sh` (deployed at `~/.local/bin/conda-exec`), knows where conda can be installed.
- `.zshrc` and the agent instructions go through that script.
- The Claude statusline needs no install path at all.

Everything was validated against the existing standalone install. A fake Homebrew-cask
layout was also tested. **Real Homebrew was not installed or tested.**

## Original architecture

| Consumer | How it found conda |
|---|---|
| `zsh/.zshrc` (symlinked to `~/.zshrc`) | Sourced `$HOME/miniconda3/etc/profile.d/conda.sh`. Otherwise it prepended `$HOME/miniconda3/bin` to PATH, which silently made the base `python` the default `python` |
| `claude/statusline-command.sh` (copied to `~/.claude/`) | Built `$HOME/miniconda3/envs/<env>/bin/python` and special-cased `base`. It also hardcoded `…/envs/torch-default/bin/python` |
| `claude/CLAUDE.md` (symlinked to `~/.claude/CLAUDE.md`) | Told agents to run `/Users/hareee234/miniconda3/envs/torch-default/bin/python` and `/Users/hareee234/miniconda3/bin/conda run …` |
| `opencode/AGENTS.md` (symlinked to `~/.config/opencode/AGENTS.md`) | The same two absolute paths |
| `README.md`, `CLAUDE.md`, `HARI-LINUX-PC-SETUP.md` | Described those paths |

State found during the audit:
- Miniconda was reinstalled 2026-12-06 at `~/miniconda3`: conda 26.9.4, `base` = Python 3.14.10.
- **No named envs existed.** `torch-default` (and the `sample` env listed in `claude/CLAUDE.md`) were gone.
- `agent-tools` is not referenced anywhere.
- The Anaconda `defaults` channels' Terms of Service had not been accepted. The user accepted them during validation.

## Audit inventory

Searched: the repo (tracked and untracked files) and the deployed copies under `~/.zshrc`, `~/.zprofile`,
`~/.zshenv`, `~/.bash_profile`, `~/.bashrc`, `~/.profile` and `~/.condarc`. Also searched:
- `~/.claude/{CLAUDE.md,settings.json,statusline-command.sh,skills,hooks}`, and `~/.claude.json` (MCP servers)
- `~/.codex/config.toml` and `~/.codex/skills`
- `~/.config/opencode/`
- `~/Library/LaunchAgents/*.plist`, the user crontab, VS Code and Cursor `settings.json`
- `~/Dev/**` (scripts and configs; `node_modules`, `.venv` and `.git` excluded)

Generated caches, plugin caches and session logs were excluded. (A naive `conda` grep also matches
the word "se**conda**ry" all over those caches.)

| File:line (before) | Reference | Purpose | Execution context | Replacement | Regression risk |
|---|---|---|---|---|---|
| `zsh/.zshrc:3-7` | `$HOME/miniconda3/etc/profile.d/conda.sh`, PATH fallback `$HOME/miniconda3/bin` | defines the `conda` shell function | interactive zsh | discover the executable → source `${exe:A:h:h}/etc/profile.d/conda.sh`; PATH fallback removed | startup latency (measured: none); machines without `conda-exec` skip conda init |
| `claude/statusline-command.sh:77-78` | `$HOME/miniconda3/envs/$CONDA_DEFAULT_ENV/bin/python`, `$HOME/miniconda3/bin/python` | version of the active env | every statusline render | `$CONDA_PREFIX/bin/python` | none: conda always sets `CONDA_PREFIX` together with `CONDA_DEFAULT_ENV` |
| `claude/statusline-command.sh:88` | `$HOME/miniconda3/envs/torch-default/bin/python` | version shown in Python dirs with no env active | every render | prefix from `~/.conda/environments.txt` (conda's env registry; a file read, no subprocess) | env not registered → name shown without version, which matches the old behavior when the env was missing |
| `claude/CLAUDE.md:40-47` | absolute python and conda paths; stale env/version list | agent instructions | non-interactive agent shells | `~/.local/bin/conda-exec run --no-capture-output -n torch-default …` | `conda run` adds about 0.3–0.5 s per call |
| `opencode/AGENTS.md:20-22` | same | agent instructions | non-interactive | same | same |
| `README.md:92,166` | prose `~/miniconda3` | docs | — | point to `conda-exec` | — |
| `CLAUDE.md:91,95` | platform table rows | docs | — | updated; AGENTS.md moved to "safe to copy" | — |
| `HARI-LINUX-PC-SETUP.md:59-60` | rows describing the Mac paths | docs | — | updated | — |
| `opencode/opencode.json:375` | "conda torch-default python" (no path) | agent prompt | — | unchanged | — |
| LaunchAgents, cron, MCP servers, Codex config, IDE settings, `~/Dev/{tools,backup-framework}` | — | — | — | **none found** | — |

## Changes and rationale

### `scripts/conda-exec.sh` → `~/.local/bin/conda-exec` (new, symlinked)
This is the only code that knows install layouts. Agents need *some* stable command that works
without `.zshrc`, and putting the discovery in one script keeps `.zshrc` and the docs free of prefixes.
- `conda-exec ARGS…` → `exec <conda> "$@"`. Because it uses `exec`, stdio, cwd, env and exit codes are the real conda's.
- `conda-exec --print` → prints the resolved executable.
- Order: `$CONDA_EXE` (if executable) → `conda` on PATH → `~/miniconda3/bin/conda` →
  `/opt/homebrew/bin/conda` → `/usr/local/bin/conda` → `/opt/miniconda3/bin/conda`.
- If nothing is found: a message on stderr and exit 127. It never falls back to a non-conda Python.

### `zsh/.zshrc`
```zsh
_conda_exe=$CONDA_EXE
[[ -x "$_conda_exe" ]] || _conda_exe=$(conda-exec --print 2>/dev/null)
[[ -n "$_conda_exe" && -r "${_conda_exe:A:h:h}/etc/profile.d/conda.sh" ]] \
  && . "${_conda_exe:A:h:h}/etc/profile.d/conda.sh"
```
- `:A` resolves Homebrew's `/opt/homebrew/bin/conda` symlink (target: `Caskroom/miniconda/base/condabin/conda`).
  `:h:h` gives the base prefix for both the `bin/` and `condabin/` layouts.
- Sourcing `conda.sh` matches the previous behavior exactly: functions only, base not auto-activated.
- It avoids the Python start-up that `eval "$(conda shell.zsh hook)"` costs.
- The old PATH fallback was removed because it silently exposed base `python`.

### `claude/statusline-command.sh`
Uses `$CONDA_PREFIX` and `~/.conda/environments.txt`. It adds no conda subprocess, and the existing
`python --version` call is kept.

### Agent instructions (`claude/CLAUDE.md`, `opencode/AGENTS.md`)
They name `torch-default`, use `conda-exec run --no-capture-output`, resolve absolute interpreters
dynamically, and say to stop if conda or the env is missing. Stale version lists were dropped.

## Before / after commands

| Task | Before | After |
|---|---|---|
| Run a script in the default env | `/Users/hareee234/miniconda3/envs/torch-default/bin/python s.py` | `~/.local/bin/conda-exec run --no-capture-output -n torch-default python s.py` |
| Install a package | `/Users/hareee234/miniconda3/bin/conda run -n torch-default pip install X` | `~/.local/bin/conda-exec run --no-capture-output -n torch-default python -m pip install X` |
| Absolute interpreter for an IDE | hardcoded path | `~/.local/bin/conda-exec run -n torch-default python -c 'import sys; print(sys.executable)'` |
| Base prefix | `~/miniconda3` | `~/.local/bin/conda-exec info --base` |
| Interactive | `conda activate torch-default` | unchanged |

## Validation results (2026-12-07, standalone install)

Test env: `conda-decouple-test` (python 3.15.2). It was first built from conda-forge; after the user
accepted the defaults ToS it was rebuilt from `defaults`. It was removed afterwards.

| # | Test | Result |
|---|---|---|
| 1 | Interactive zsh: `type conda` | shell function from `…/etc/profile.d/conda.sh` ✅ |
| 1b | Fresh shell, `CONDA_EXE`/`CONDA_*` unset, PATH=`/usr/bin:/bin` | `.zprofile` adds `~/.local/bin`, `conda-exec` finds the install, `conda` is defined ✅; no `python` on PATH (no silent fallback) ✅ |
| 2 | `conda activate conda-decouple-test` / `base` | `which python` and `CONDA_PREFIX` correct for both ✅ |
| 3 | `conda-exec run -n {base,conda-decouple-test} python` | `sys.executable` = the correct prefix for each env (3.14.10 / 3.15.2) ✅ |
| 4 | Non-interactive `env -i HOME=… PATH=/usr/bin:/bin conda-exec --print` and `run` | resolves `~/miniconda3/bin/conda`; runs ✅ |
| 5 | Agent tooling: the documented commands run from Claude Code Bash calls | ✅ (no hooks or MCP servers use conda) |
| 6 | Statusline output vs baseline (Python dir with no env; plain dir; `base` active) | byte-identical apart from the timestamp ✅ |
| 6b | Statusline with the test env active | `conda-decouple-test (3.15.2)` ✅; with a `torch-default` entry in the registry → `torch-default (3.15.2)` ✅ |
| 6c | Statusline latency (20 renders) | before 40.1 / 40.7 ms, after 40.7 / 39.8 ms: no change ✅ |
| 6d | zsh startup (`zsh -i -c exit`, 10 runs) | before 0.04–0.08 s; after 0.04–0.05 s, including runs that force the `conda-exec` fork ✅ |
| 7 | Background services / cron | none reference conda; nothing to test |
| 8 | Exit code `sys.exit(3)` | 3 ✅ (conda also prints its own `ERROR conda.cli.main_run` line to stderr) |
| 8b | stdout and stderr kept separate | ✅ |
| 8c | Streaming (`python -u`, 1 line/s) | lines arrived 1 s apart ✅ |
| 8d | Args `"a b"`, `'c"d'`, `''`; cwd `dir with space` | round-tripped exactly ✅ |
| 8e | stdin piped in; env var with a space | ✅ |
| 9 | Missing env | exit 1, `EnvironmentLocationNotFound` ✅ |
| 9b | No conda anywhere (fake HOME, empty PATH) | stderr message, exit 127 ✅ |
| 10 | **Alternative layout** (fake `…/Caskroom/miniconda/base/{condabin/conda,etc/profile.d/conda.sh}` plus a symlink in a PATH dir whose name contains a space) | found via PATH ✅, via `CONDA_EXE` ✅, stale `CONDA_EXE` falls through ✅, args passed intact (`n=4`) with exit code 42 propagated ✅; the real `.zshrc` resolved the symlink to the fake base and sourced its `conda.sh` ✅ |
| 10b | `.zshrc` with no conda and no `conda-exec` | no output, `conda` undefined, startup continues ✅ |

## Remaining references (second search: `miniconda3|/envs/|Caskroom`)

| Where | Why it stays |
|---|---|
| `scripts/conda-exec.sh` (comments, candidate list, error message) | The designated single discovery point |
| `CLAUDE.md` "Conda" section | Documents which layouts `conda-exec` knows |
| `HARI-LINUX-PC-SETUP.md:32` | Describes that Linux machine's own install |
| `MEMSMINI-SETUP.md:73` | Describes that machine's system-wide `/opt/miniconda3` |

There are none in deployed configs, LaunchAgents or cron.

## Known limitations

- **Real Homebrew was not tested.** The fake layout matches the cask's real artifacts
  (installer `-b -p …/Caskroom/miniconda/base`; binary `base/condabin/conda` → `/opt/homebrew/bin/conda`).
- `conda run` adds roughly 0.3–0.5 s per call compared with calling the env's python directly. This is acceptable for agents.
  When something needs a long-lived absolute path, resolve it once with `sys.executable`.
- `conda run` prints an extra `ERROR conda.cli.main_run…` line to stderr when the child exits non-zero. The exit code itself is correct.
- A shell that already has `CONDA_EXE` exported (an old terminal) keeps using that install until a new shell is opened.
- A `.zshrc` copied to a machine without `conda-exec` skips conda init. That's deliberate: there is no hidden fallback.
- `torch-default` does not exist on this Mac yet. The agent instructions tell agents to stop and report that.

## Homebrew migration readiness

**Ready.** No consumer needs editing to switch installs:
- New shells find `/opt/homebrew/bin/conda` through PATH, before the `~/miniconda3` candidate.
- The statusline only follows `CONDA_PREFIX` and the registry.

See `docs/conda-homebrew-migration.md`.
