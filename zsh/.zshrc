[[ -r ~/.zprofile ]] && source ~/.zprofile

# Conda: the install location is resolved by conda-exec (scripts/conda-exec.sh,
# deployed to ~/.local/bin), so this works for standalone and Homebrew installs.
# ${exe:A:h:h} resolves symlinks (Homebrew's /opt/homebrew/bin/conda) to the base
# prefix. Sourcing conda.sh defines `conda activate` without auto-activating base
# and without the Python startup cost of `eval "$(conda shell.zsh hook)"`.
# No conda found -> skip silently (no fallback Python is put on PATH).
_conda_exe=$CONDA_EXE
[[ -x "$_conda_exe" ]] || _conda_exe=$(conda-exec --print 2>/dev/null)
[[ -n "$_conda_exe" && -r "${_conda_exe:A:h:h}/etc/profile.d/conda.sh" ]] \
  && . "${_conda_exe:A:h:h}/etc/profile.d/conda.sh"
unset _conda_exe

command -v oh-my-posh >/dev/null 2>&1 && eval "$(oh-my-posh init zsh --config ~/.config/ohmyposh/default.json)"

# Keep enough command history for long-term Ctrl-R searches.
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000

# Treat / as a word boundary, so ⌥←/→ and ⌥⌫ (iTerm2 Natural Text Editing) stop
# at each path component instead of jumping over or deleting the whole path.
WORDCHARS=${WORDCHARS//\/}

# Show more matches in the Ctrl-R history picker (fzf defaults to 40%).
FZF_CTRL_R_OPTS='--height 70%'
command -v fzf >/dev/null 2>&1 && source <(fzf --zsh)

# fnm (node version manager) — macOS via brew, Linux via ~/.local/bin
FNM_PATH="/opt/homebrew/opt/fnm/bin"
[[ -d "$FNM_PATH" ]] && export PATH="$FNM_PATH:$PATH"
command -v fnm >/dev/null 2>&1 && eval "$(fnm env --use-on-cd --shell zsh)"

# ST ISPU toolchain (pinned for reproducible builds)
if [[ -d "$HOME/Dev/tools/ispu-toolchain-1.6.0-universal2-mac/bin" ]]; then
  export ISPU_TOOLCHAIN="$HOME/Dev/tools/ispu-toolchain-1.6.0-universal2-mac"
  export PATH="$ISPU_TOOLCHAIN/bin:$PATH"
fi

# zsh-autosuggestions — brew (macOS) or system/user paths (Linux)
for _zsh_autosuggest in \
  "${HOMEBREW_PREFIX:-/opt/homebrew}/share/zsh-autosuggestions/zsh-autosuggestions.zsh" \
  /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh \
  "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"; do
  [[ -r "$_zsh_autosuggest" ]] && source "$_zsh_autosuggest" && break
done
unset _zsh_autosuggest

# Linux disk display (per-partition — commented; enable on Linux via ~/.zshrc.local)
# _print_disk() {
#   local mount=$1 label=$2
#   local dim='\033[2m' nc='\033[0m'
#   df -B1 "$mount" | awk -v label="$label" -v dim="$dim" -v nc="$nc" 'NR==2 {
#     used=$3/1073741824; total=$2/1073741824; pct=int($3/$2*100)
#     filled=int(pct/10); empty=10-filled
#     bar=""; for(i=0;i<filled;i++) bar=bar"█"; for(i=0;i<empty;i++) bar=bar"░"
#     printf "  %s󰋊 %-6s %5.1fG / %5.1fG  (%3d%%)  [%s]%s\n", dim, label, used, total, pct, bar, nc
#   }'
# }
# _print_disk /     "/"
# _print_disk /home "/home"


# STM32CubeProgrammer CLI — only when the app is installed
_stm32_prg="/Applications/STMicroelectronics/STM32Cube/STM32CubeProgrammer/STM32CubeProgrammer.app/Contents/MacOs/bin"
[[ -d "$_stm32_prg" ]] && export STM32_PRG_PATH="$_stm32_prg"
unset _stm32_prg

# mactop built from a local checkout of the fork (override with MACTOP_SRC)
MACTOP_SRC="${MACTOP_SRC:-$HOME/Dev/projects/public/mactop/mactop}"

mactopb() {
  if [[ -t 2 ]]; then
    printf "\n⚠️  Using build-from-source mactop\n" >&2
    sleep 1.5
  fi
  "$MACTOP_SRC/mactop" "$@"
}

mactop_build_if_needed() {
  local repo="$MACTOP_SRC"
  local bin="$repo/mactop"
  local newest_source=""
  local src
  local -a build_inputs

  build_inputs=(
    "$repo"/**/*.go(N)
    "$repo"/go.mod(N)
    "$repo"/go.sum(N)
    "$repo"/Makefile(N)
  )

  if [[ ! -x "$bin" ]]; then
    if [[ -t 2 ]]; then
      printf "Binary missing; building mactop from source...\n" >&2
    fi
  else
    for src in "${build_inputs[@]}"; do
      if [[ -z "$newest_source" || "$src" -nt "$newest_source" ]]; then
        newest_source="$src"
      fi
    done

    if [[ -n "$newest_source" && ! "$bin" -nt "$newest_source" ]]; then
      if [[ -t 2 ]]; then
        printf "Source changes detected; rebuilding mactop...\n" >&2
      fi
    else
      if [[ -t 2 ]]; then
        printf "Build is up to date; skipping rebuild.\n" >&2
      fi
      return 0
    fi
  fi

  (
    cd "$repo" || exit 1
    go build -o mactop main.go
  )
}

mactopbr() {
  if [[ -t 2 ]]; then
    printf "\n⚠️  Using smart rebuild for source mactop\n" >&2
    sleep 1.5
  fi
  mactop_build_if_needed || return 1
  "$MACTOP_SRC/mactop" "$@"
}

# Login banner: fastfetch (config: fastfetch/config.jsonc, mirrors the old neofetch one).
# Interactive terminal shells only, and not in tmux panes or agent/IDE subshells.
if [[ -o interactive && -t 1 && -z "${TMUX:-}" ]] && command -v fastfetch >/dev/null 2>&1; then
  fastfetch
fi

# mac-health: low-noise system health check (throttled to once per 3h, skips tmux)
if [[ -o interactive && -z "${TMUX:-}" ]] && command -v mac-health >/dev/null 2>&1; then
  MAC_HEALTH_LAST="/tmp/.mac_health_last_run_${USER}"
  MAC_HEALTH_NOW="$(date +%s)"
  MAC_HEALTH_INTERVAL=$((3 * 60 * 60))

  if [[ ! -f "$MAC_HEALTH_LAST" ]] || (( MAC_HEALTH_NOW - $(cat "$MAC_HEALTH_LAST" 2>/dev/null || echo 0) > MAC_HEALTH_INTERVAL )); then
    echo "$MAC_HEALTH_NOW" > "$MAC_HEALTH_LAST"
    mac-health
  fi
fi

# Per-machine overrides (not tracked in dotfiles) — Linux paths, work-box tweaks, etc.
if [[ -r "$HOME/.zshrc.local" ]]; then
  source "$HOME/.zshrc.local"
fi

# iTerm2 shell integration. An if-block rather than `test && source`, so a missing
# file doesn't leave startup exiting 1 (oh-my-posh would show xERROR on the first prompt).
if [[ -r "$HOME/.iterm2_shell_integration.zsh" ]]; then
  source "$HOME/.iterm2_shell_integration.zsh"
fi
