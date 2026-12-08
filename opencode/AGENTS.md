# Personal Working Style

- Be direct and practical.
- For non-trivial tasks, inspect the relevant files before proposing changes.
- Prefer the smallest correct change over broad refactors.
- State the plan briefly before editing.
- After changes, run the narrowest useful verification first.
- Call out risks, tradeoffs, and uncertainty explicitly.
- Do not make unrelated cleanup changes unless asked.
- Prefer repo-specific instructions over global defaults when they conflict.

# Shell / Environment Constraints

- Agent shells may be non-interactive and may not source `.zshrc`.
- Do not assume `python`, `conda activate`, `node`, `npm`, or `npx` are available in PATH.

## Python
- Prefer the repo's own environment if one is defined.
- If no project-specific environment exists, use:
  `~/.local/bin/conda-exec run --no-capture-output -n torch-default python`
  (`conda-exec` locates the conda install; never hardcode its path).
- Install packages with
  `~/.local/bin/conda-exec run --no-capture-output -n torch-default python -m pip install <pkg>`.
- If a tool needs an absolute interpreter path, resolve it:
  `~/.local/bin/conda-exec run -n torch-default python -c 'import sys; print(sys.executable)'`.
- If `conda-exec` or `torch-default` is missing, stop and report it; never fall back to
  system or Homebrew Python.
- Do not rely on bare `python` or `conda activate`.

## Node
- Prefer the repo's declared Node version (`.nvmrc`, `.node-version`, tool config) if present.
- If no project-specific version is declared, use the fnm-installed binaries directly.
- Do not rely on bare `node`, `npm`, or `npx`.

# Data / Code Separation

- When working in `~/Dev` projects that separate code and data:
  - keep code local and under git
  - keep large datasets / recordings in Google Drive streamed storage
  - never store important data in `.tmp` under the Google Drive mount
  - **never commit data files to git** — all data lives in Drive, code lives in the repo
  - use a config module (e.g. `config.py`) that reads data paths from a `.env` file
  - provide a `.env.example` template so teammates can set their own local paths
  - personal/local paths must never appear in committed files
- `~/Dev` is synced by Google Drive for desktop (appears under Drive →
  Computers). It mirrors deletions, so it is a safety net for uncommitted
  work, not a point-in-time backup — git/GitHub remains the source of truth.
- `My Drive/backups/dev/` is the legacy rclone archive (replaced 2026-12).
  It appears in the streamed mount but takes negligible local disk — files are
  metadata-only until opened. Treat it as read-only; don't run the old rclone
  backup scripts.
- `st-work` has two distinct roles: `My Drive/st-work/` is the data archive
  (CSVs, recordings, shareable via Drive links), while
  `~/Dev/projects/st-work/` is the code home (repos on GitHub, synced via
  Google Drive for desktop). Same folder names appear in both but contain
  different content — this is by design.
