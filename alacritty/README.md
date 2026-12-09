# Alacritty

Cross-platform terminal emulator config, shared between macOS and Ubuntu.

The design goal is one config that behaves identically on both machines, with
platform differences isolated to two small files. Alacritty is treated as a dumb
renderer — `tmux` is the actual workspace layer, so there are no tabs/panes/session
features configured here on purpose.

## Files

| File | Purpose |
|---|---|
| `alacritty.toml` | Entry point. **Imports only — no settings.** |
| `common.toml` | Shared base: window, font, scrolling, cursor, selection, keybindings |
| `colors-iterm2-dark.toml` | Active palette — iTerm2 "Default" dark, same as `../iterm2/` |
| `colors-catppuccin-mocha.toml` | Alternate palette, not active |
| `linux.toml` | Ubuntu only — `zsh` path, `Full` decorations, Hack font override, `xdg-open` URL hints |
| `macos.toml` | macOS only — `option_as_alt`, `Buttonless` decorations, Command bindings, `open` URL hints |

## How the layering works

Two Alacritty behaviors drive the whole structure. Both were verified against
0.18.0-dev rather than assumed:

1. **The importing file overrides its imports.** A key set in `alacritty.toml`
   could not be overridden by `linux.toml`/`macos.toml`. This is why
   `alacritty.toml` contains nothing but the import list.
2. **Later imports override earlier ones.** Hence the order
   common → colors → platform.

A third behavior makes the platform split work: **a missing import is logged at
INFO and skipped, not treated as an error.** So `alacritty.toml` imports *both*
`linux.toml` and `macos.toml`, and only the relevant one is ever copied onto a
given machine. The other import quietly no-ops.

```
alacritty.toml  (imports only)
  ├── common.toml                 both machines
  ├── colors-iterm2-dark.toml     both machines
  ├── linux.toml                  Ubuntu only  ─┐ exactly one of
  └── macos.toml                  macOS only   ─┘ these two exists
```

## Install — Ubuntu

```bash
mkdir -p ~/.config/alacritty
cd ~/Dev/dotfile-combination/alacritty   # or wherever the repo is cloned
cp alacritty.toml common.toml colors-*.toml linux.toml ~/.config/alacritty/
# macos.toml must NOT be copied here
```

## Install — macOS

```bash
mkdir -p ~/.config/alacritty
cd ~/Dev/dotfile-combination/alacritty
cp alacritty.toml common.toml colors-*.toml macos.toml ~/.config/alacritty/
# linux.toml must NOT be copied here
```

`live_config_reload` is on, so edits apply to open windows without a restart.

## Font

The font is **the one setting that differs by platform**, so it lives in two
places:

| Platform | Family | Size | Set in |
|---|---|---|---|
| Ubuntu | **Hack Nerd Font Mono** | 12 | `linux.toml` (overrides the base) |
| macOS | **JetBrainsMono Nerd Font Mono** | 13 | `common.toml` (the base) |

The `Mono` variant is required on both, not optional: its icon glyphs are
constrained to a single cell, which is what Alacritty's fixed grid needs. The
plain (non-`Mono`) Nerd Font variants have double-width icons that get clipped.
Use the exact family strings above.

### Why Ubuntu diverges

JetBrainsMono has the tallest vertical metrics of every mono Nerd Font measured —
**1.320 em row height**, tied with RobotoMono at the top of a field of 20 — so its
rows read tall on the Linux box. Hack is **1.164 em**. At size 12 on that display
(2560x1440, 96 DPI, scale 1.0, so 12pt = a 16px em) it is **21px → 19px per row**,
about four extra lines in a full-height window.

Hack is a drop-in rather than a redesign:

| | JetBrainsMono | Hack |
|---|---|---|
| row height | 1.320 em | **1.164 em** |
| x-height | 0.550 em | 0.547 em |
| cell width | 0.600 em | 0.602 em |
| ink extent | 1.520 em | 1.250 em |

Glyphs stay the same visual size and the column count does not move — only the
leading shrinks. The smaller ink-vs-row overflow is also why `linux.toml` now
sets `font.offset.y = 0`; the old `-1` existed purely to claw back a pixel of
JetBrainsMono's excess height.

macOS is left on JetBrainsMono deliberately: the complaint was specific to Linux
rendering. To make the Mac match, move the `[font]` block from `linux.toml` up
into `common.toml`.

### Install — Ubuntu

```bash
mkdir -p ~/.local/share/fonts/hack-nerd-font-mono
cd /tmp
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.zip
unzip -o -j Hack.zip 'HackNerdFontMono-*.ttf' \
  -d ~/.local/share/fonts/hack-nerd-font-mono
fc-cache -f ~/.local/share/fonts
fc-match "Hack Nerd Font Mono:style=Regular"   # should NOT report a fallback
```

### Install — macOS

```bash
brew install --cask font-jetbrains-mono-nerd-font
```

> This supersedes the RobotoMono Nerd Font noted in `../iterm2/README.md`, which
> describes the older iTerm2 profile. The *palette* there is still the source of
> truth; only the font changed.

**Alacritty does not render ligatures**, so ligature-bearing faces show `->` `!=`
`===` as separate glyphs. That is a known Alacritty limitation, not a broken
install. (Moot on Ubuntu now — Hack has no ligatures to begin with.)

## Building Alacritty from source (Ubuntu)

There is no official apt package; `cargo install alacritty` does not install the
desktop integration. Built from `~/Dev/tools/alacritty`:

```bash
cargo build --release
sudo install -Dm755 target/release/alacritty /usr/local/bin/alacritty
sudo cp extra/logo/alacritty-term.svg /usr/share/pixmaps/Alacritty.svg
sudo desktop-file-install extra/linux/Alacritty.desktop
sudo update-desktop-database

# completions
sudo install -Dm644 extra/completions/_alacritty     /usr/local/share/zsh/site-functions/_alacritty
sudo install -Dm644 extra/completions/alacritty.bash /usr/share/bash-completion/completions/alacritty

# man pages (needs scdoc)
sudo apt install -y scdoc
scdoc < extra/man/alacritty.1.scd | gzip -c | sudo tee /usr/local/share/man/man1/alacritty.1.gz >/dev/null
scdoc < extra/man/alacritty.5.scd | gzip -c | sudo tee /usr/local/share/man/man5/alacritty.5.gz >/dev/null

# default terminal
sudo update-alternatives --install /usr/bin/x-terminal-emulator x-terminal-emulator \
  /usr/local/bin/alacritty 50
```

Terminfo (`alacritty`, `alacritty-direct`) already ships in Ubuntu's
`ncurses-term`, so `extra/alacritty.info` does not need installing — check with
`infocmp alacritty` before bothering.

## Verifying a config change

Alacritty has no `--check` flag, but it logs config errors on startup and exits
cleanly with `-e`:

```bash
alacritty --print-events -e /bin/true 2>&1 | grep -iE 'error|Configuration files' -A6
```

That prints every file in the resolved import chain, which is the fastest way to
confirm layering is doing what you think.

## Gotchas hit while setting this up

- Regexes in `[[hints.enabled]]` must use TOML **literal** strings (`'''…'''`).
  A basic `"…"` string mangles the backslash escapes and fails to parse.
- `decorations = "Buttonless"` / `"Transparent"` are macOS-only values and are
  invalid on Linux — another reason the platform files must not cross over.
