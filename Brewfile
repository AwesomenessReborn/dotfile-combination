# macOS packages for this dotfiles setup, split by machine role.
#
# Each Mac declares its role once:
#   echo client > ~/.config/mac-role   # personal Mac (laptop): everything below
#   echo server > ~/.config/mac-role   # headless Mac (e.g. Mac mini): no desktop apps or fonts
# HOMEBREW_MAC_ROLE=client|server overrides the file for one run (brew only passes HOMEBREW_* vars).
#
# Install missing:     brew bundle --file ~/Dev/dotfile-combination/Brewfile
# Report only:         brew bundle check --file ~/Dev/dotfile-combination/Brewfile --verbose
# Not in this file:    brew bundle cleanup --file ~/Dev/dotfile-combination/Brewfile
#
# On-demand tools (e.g. android-studio, rclone) stay out on purpose: install them by hand
# when needed, and `brew bundle cleanup` will keep listing them as a reminder to remove them.

role_file = File.expand_path("~/.config/mac-role")
role = ENV.fetch("HOMEBREW_MAC_ROLE") { File.exist?(role_file) ? File.read(role_file).strip : "" }
unless %w[client server].include?(role)
  # No default on purpose: guessing "server" on a laptop would make `brew bundle cleanup`
  # offer to remove every desktop app.
  raise "Brewfile: set the machine role first: echo client > ~/.config/mac-role " \
        "(or server). Got: #{role.empty? ? "nothing" : role.inspect}"
end

# -- Every Mac --------------------------------------------

# Core
brew "git"
brew "gh"
brew "fastfetch"          # login banner; neofetch was removed from Homebrew (config kept for Linux)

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
brew "podman"             # containers; first run: podman machine init && podman machine start

# AI tooling
cask "claude-code@latest"
cask "codex"              # OpenAI Codex CLI
brew "opencode"

# Python - keep conda envs in ~/.local/share/conda (envs_dirs/pkgs_dirs in ~/.condarc),
# outside the cask prefix, so `brew upgrade` can't remove them. Link conda/condarc and
# scripts/conda-exec.sh first (README manual step 4); configs find conda via conda-exec.
cask "miniconda"

# Tailnet for ssh/config hosts (personal-linux, MEMS, memsmini)
if role == "client"
  cask "tailscale-app"    # menu-bar app; connects once a user is logged in
else
  brew "tailscale"        # daemon only, so a headless Mac joins the tailnet at boot
                          # (run as a system service: see `brew info tailscale`)
end

# -- Personal Macs only --------------------------------------------

if role == "client"
  tap "typewhisper/tap"

  cask "iterm2"
  cask "claude"             # Claude desktop app
  cask "typewhisper/tap/typewhisper"
  cask "google-drive"       # Drive for desktop: syncs ~/Dev, Documents, Desktop, Downloads
  cask "google-chrome"
  cask "discord"
  cask "spotify"
  cask "notion"
  cask "visual-studio-code" # also links the `code` CLI

  # Fonts (Nerd Font "Mono" variants) - only needed where a terminal draws text
  cask "font-roboto-mono-nerd-font"     # iTerm2 profile font
  cask "font-jetbrains-mono-nerd-font"  # alacritty/common.toml base font (Alacritty optional on macOS)
end
