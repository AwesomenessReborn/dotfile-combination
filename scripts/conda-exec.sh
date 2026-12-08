#!/bin/sh
# conda-exec — run conda without knowing where it is installed.
# Deploy: ln -s ~/Dev/dotfile-combination/scripts/conda-exec.sh ~/.local/bin/conda-exec
#
#   conda-exec ARGS...   exec the real conda with ARGS (stdio, cwd, env, exit code pass through)
#   conda-exec --print   print the absolute path of the conda executable and exit
#
# This is the ONLY place that knows conda install layouts. Everything else
# (.zshrc, agent instructions) goes through it, so moving conda (e.g. standalone
# ~/miniconda3 -> Homebrew cask) needs no changes elsewhere — at most an edit here.
#
# Search order (first executable wins):
#   1. $CONDA_EXE                       set by conda's shell hook / an activated shell
#   2. conda on PATH                    e.g. condabin/, or Homebrew's /opt/homebrew/bin/conda
#   3. $HOME/miniconda3/bin/conda       standalone installer default (macOS + Linux)
#   4. /opt/homebrew/bin/conda          Homebrew cask (Apple Silicon), if PATH lacks brew
#   5. /usr/local/bin/conda             Homebrew cask (Intel)
#   6. /opt/miniconda3/bin/conda        system-wide Linux install
# Never falls back to any non-conda Python. Exits 127 if nothing is found.

set -u

find_conda() {
  if [ -n "${CONDA_EXE:-}" ] && [ -x "$CONDA_EXE" ]; then
    printf '%s\n' "$CONDA_EXE"; return 0
  fi
  _p=$(command -v conda 2>/dev/null) && [ -x "$_p" ] && { printf '%s\n' "$_p"; return 0; }
  for _p in "$HOME/miniconda3/bin/conda" /opt/homebrew/bin/conda /usr/local/bin/conda /opt/miniconda3/bin/conda; do
    [ -x "$_p" ] && { printf '%s\n' "$_p"; return 0; }
  done
  return 1
}

if ! conda=$(find_conda); then
  echo "conda-exec: no conda installation found (checked \$CONDA_EXE, PATH, ~/miniconda3, /opt/homebrew, /usr/local, /opt/miniconda3)" >&2
  exit 127
fi

if [ "${1:-}" = "--print" ]; then
  printf '%s\n' "$conda"
  exit 0
fi

exec "$conda" "$@"
