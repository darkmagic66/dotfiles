# dotfiles — keyboard-driven, mouse optional

Personal dotfiles for macOS and Linux. GNU Stow for config, one package
manifest, one idempotent `./bootstrap`.

> Agents: start at [`agent.md`](agent.md) — the executable runbook.

## Install

```bash
git clone --recursive https://github.com/darkmagic66/dotfiles.git ~/dotfiles
cd ~/dotfiles
./bootstrap
```

- Needs: git, internet, `sudo`/admin. macOS gets Homebrew installed if missing.
- New machine? Bootstrap prompts once for its role (`personal`/`company`)
  and remembers it in `~/.config/dotfiles/role`. Or add the hostname to
  `HOST_ROLE` in `bootstrap.d/lib/hosts.sh` first.
- After: `./bootstrap list` (verify), `exec $SHELL`, tmux `prefix+I`,
  nvim `:Mason`.
- Preview only: `PKG_DRY_RUN=1 ./bootstrap`
- Re-running is safe — everything is idempotent, one bad package never
  aborts the run.

What it does: packages → git identity → stow → mac defaults (mac only) →
fonts → zsh → mise toolchains → AI tools (skills, graphify, ocr, pi, rtk).
Detail: [`script/README.md`](script/README.md).

## Commands

| Command | Does |
|---|---|
| `./bootstrap` | Full install |
| `./bootstrap --update` | Fast re-sync (plugins + skills only) |
| `./bootstrap packages` | Packages only, install + upgrade outdated |
| `./bootstrap packages --missing` | Packages only, missing names only |
| `./bootstrap upgrade` | Repo pull, then whole-system upgrade |
| `./bootstrap config` | Stow only, no packages |
| `./bootstrap ai` | Skills + AI tooling (`list`/`update`/`status` manage skills) |
| `./bootstrap list` | What applies to this machine |

`just` mirrors these (`just install`, `just update`, `just plan`, …).
Note: `just update` pulls the repo first; `./bootstrap --update` doesn't.

## Tools by environment

Source of truth: [`packages/manifest.yaml`](packages/manifest.yaml).
`./bootstrap list` shows the exact set for the current machine.

| | macOS | Arch Linux | Debian / Fedora |
|---|---|---|---|
| **Packages** | Homebrew | pacman + AUR | apt / dnf |
| **Window mgr** | AeroSpace¹ | Hyprland + Waybar | — |
| **Terminal** | kitty, ghostty | kitty, ghostty | config only |
| **Launcher** | Raycast | fuzzel | — |
| **Files** | yazi, Finder | yazi | config only |
| **Editors** | Neovim, Zed, VS Code | Neovim, Zed, VS Code | Neovim, Zed, VS Code |
| **GUI apps** | Firefox, Brave, Obsidian, Notion, Bitwarden, Discord, OBS, Steam | Firefox, Brave, Obsidian, Bitwarden, Discord, OBS Studio | — |
| **Extras** | mole, xxh, tldr, asciinema, workmux, OrbStack, JetBrains IDEs, IINA | VS Code + xxh from AUR; brightnessctl, playerctl, blueman, udisks2 | tldr, asciinema; bun, herdr, Zed, VS Code via official installers² |

¹ Personal macs only — a company mac skips AeroSpace, Karabiner, Neru, Aldente.
² No repo package exists there, so upstream installers/repos are used instead.

**Shared everywhere:** zsh, tmux, herdr, git, jq, eza, fd, ripgrep, fzf,
bat, zoxide, atuin, just, lazygit, git-delta, mise (go/java/node/pnpm/rust),
bun, mpv — plus the AI layer: opencode, hermes-agent, pi, graphify, ocr,
rtk, agent skills.

**Windows:** sketch only — winget ids in the manifest, nothing installed.

## Layout

- `bootstrap` + `bootstrap.d/lib/` — entry point, OS adapters
- `packages/manifest.yaml` — every package, every OS
- `mise.toml` — toolchain versions
- `script/` — `setup_*.sh` steps (see `script/README.md`)
- `zsh/ tmux/ herdr/ nvim/ kitty/ …` — config stowed everywhere
- `linux/` — Hyprland stack · `mac/` — AeroSpace/Karabiner/Neru · `roles/` — per-role
- `fonts/ skills/ docs/` — fonts, skill submodules, design docs

Obsidian is special: stowed `--no-folding` into the vault, never as a
whole-tree symlink.

## Keyboard

| Linux (Hyprland) | macOS (AeroSpace) | Action |
|---|---|---|
| `SUPER+T` | `Alt+Enter` | terminal |
| `SUPER+W` | `Alt+W` | close window |
| `SUPER+E` | `Alt+E` | file manager |
| `SUPER+R` | — | launcher (Raycast on mac) |
| `SUPER+H/J/K/L` | `Alt+H/J/K/L` | focus |
| `SUPER+1..0` | `Alt+1..9` | workspaces |

Everywhere: tmux `Ctrl-a`, herdr `Ctrl-s`, nvim `Space` leader + `jk`,
shell vi-mode + atuin (`Ctrl+R`) + zoxide (`z`). macOS: Caps→Ctrl
(Karabiner), Neru pointer hints. Full map: [`agent.md`](agent.md),
[`keymapping.md`](keymapping.md).

## Manual steps

- macOS: grant Accessibility to AeroSpace, Input Monitoring to Karabiner;
  Night Shift/True Tone/scaling stay manual.
- Obsidian: turn off Restricted mode once (Settings → Community plugins).
- Restart opencode/claude/codex for new skills; one-time `ocr`/`pi` login.

## Secrets & docs

Secrets never enter this repo — they live in untracked `~/.config/zsh/.zshrc.local`
and `~/.config/dotfiles/role`.

- [`agent.md`](agent.md) — agent runbook, full keyboard map, change procedures
- [`script/README.md`](script/README.md) — execution order, adapters, per-script reference
- [`docs/M5-RUNBOOK.md`](docs/M5-RUNBOOK.md) — machine runbook
