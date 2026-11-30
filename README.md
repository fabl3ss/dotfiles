# Dotfiles

Portable snapshots of my terminal, shell, Neovim, window-manager, and Pi settings.
Review files before installing them. These are sanitized snapshots, not a full
backup of the live machine. No automatic installer is provided.

## Locations

| Repository | Local destination |
| --- | --- |
| `.zshrc`, `.zprofile`, `.tmux.conf`, `.skhdrc`, `.yabairc` | `$HOME/` |
| `alacritty/alacritty.toml` | `~/.config/alacritty/alacritty.toml` |
| `nvim/` | `~/.config/nvim/` |
| `tmux/tmux.conf` | `~/.config/tmux/tmux.conf` |
| `mc/ini` | `~/.config/mc/ini` |
| `coc/extensions/package.json` | `~/.config/coc/extensions/package.json` |
| `neofetch/`, `spacebar/` | Matching directories under `~/.config/` |
| `pi/agent/` | `~/.pi/agent/` |

The older Alacritty YAML files remain for reference. Current Alacritty uses TOML.
Neovim uses Packer; regenerate its compiled loader locally. Install tmux plugins
with TPM. The tmux config expects TPM at `~/.tmux/plugins/tpm/tpm`.

## Pi

Install Pi and authenticate locally with `/login`. Copy the selected settings and
voice adapter into `~/.pi/agent/`; do not replace the entire agent directory.
Install the public npm packages listed in `settings.json` with Pi's package
manager. The voice package is installed with its own extension disabled because
the adapter loads it once. Download or select the voice model locally.

The snapshot retains model preferences and compaction settings. Model availability
depends on the installed providers. Optional local provider integrations, custom
search/model-menu/usage extensions, the local learning package, agent instructions,
and skills are not included. They can be configured separately on each machine.

Voice adapter tests:

```sh
node --test pi/agent/extensions/voice-everywhere/bridge.test.mjs
```

## Privacy boundary

Do not commit credentials, authentication files, MCP server settings, model stores,
logs, session history, shell history, database connections, machine-specific model
paths, or private workspace configuration. Workspace helper scripts and bindings
are deliberately omitted. Keep local overrides outside this repository.

Ignore rules are only a safety net. Review and scan the exact staged content before
each push. Removing a tracked file does not remove it from earlier Git history.
