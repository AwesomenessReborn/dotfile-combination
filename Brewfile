# macOS packages for this dotfiles setup.
# Install everything: brew bundle --file ~/Dev/dotfile-combination/Brewfile
# Check what's missing: brew bundle check --file ~/Dev/dotfile-combination/Brewfile --verbose

tap "typewhisper/tap"

# Core / already part of the base install
brew "git"
brew "gh"
brew "fastfetch"          # neofetch was removed from Homebrew; neofetch/config.conf kept for Linux

# Shell (zsh/.zshrc)
brew "oh-my-posh"
brew "fzf"
brew "fnm"
brew "zsh-autosuggestions"

# Editor / terminal workspace
brew "neovim"
brew "tmux"
brew "ripgrep"            # telescope live_grep
brew "fd"                 # telescope find_files

# Monitoring
brew "btop"
brew "htop"

# Dev tooling
brew "go"                 # mactop source builds (mactopbr), ~/go/bin on PATH
brew "rclone"             # read-only access to the legacy My Drive/backups/dev archive
brew "opencode"

# Python — keep conda envs in ~/.local/share/conda (envs_dirs/pkgs_dirs in ~/.condarc),
# outside the cask prefix, so `brew upgrade` can't remove them. Link conda/condarc and
# scripts/conda-exec.sh first (README manual step 4); configs find conda via conda-exec.
cask "miniconda"

# Apps
cask "tailscale-app"      # tailnet for ssh/config hosts: personal-linux, MEMS, memsmini
cask "iterm2"
cask "claude-code@latest"
cask "claude"             # Claude desktop app
cask "codex"              # OpenAI Codex CLI
cask "typewhisper/tap/typewhisper"
cask "google-drive"       # Drive for desktop: syncs ~/Dev, Documents, Desktop, Downloads (replaces rclone backup)
cask "google-chrome"
cask "discord"
cask "spotify"
cask "notion"
cask "visual-studio-code"  # also links the `code` CLI
cask "android-studio"      # links the `studio` CLI; bundles a JDK (JBR); self-updates

# Fonts (Nerd Font "Mono" variants)
cask "font-roboto-mono-nerd-font"     # iTerm2 profile font
cask "font-jetbrains-mono-nerd-font"  # alacritty/common.toml base font (Alacritty optional on macOS)
