# OpenCode configuration

Portable snapshot of the live OpenCode configuration under `~/.config/opencode/`.

## File mapping

| Repository path | Live destination |
|---|---|
| `opencode/opencode.json` | `~/.config/opencode/opencode.json` |
| `opencode/AGENTS.md` | `~/.config/opencode/AGENTS.md` |
| `opencode/agents/` | `~/.config/opencode/agents/` |
| `opencode/skills/` | `~/.config/opencode/skills/` |

This directory intentionally excludes `node_modules/`, package manifests, lockfiles,
authentication data, caches, and other runtime state.

`favorites.json` is the shared list of model pins. After pulling changes, close
OpenCode clients and run `sh ~/.dotfiles/scripts/sync-opencode-favorites.sh`
(requires `jq`). This replaces only the favorites in local model state. Edit
the repository list to change pins across machines; UI changes stay local.

The OpenCode and Claude smart-commit skills are tracked as separate variants because
their platform-specific frontmatter differs.
