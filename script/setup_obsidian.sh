#!/usr/bin/env bash
# setup_obsidian.sh - apply the shared Vim + theme setup to every vault.
#
# Obsidian stores plugins and .obsidian.vimrc per vault, so this links the
# dotfiles copies into each vault found in obsidian.json:
#   - .obsidian.vimrc
#   - .obsidian/plugins/obsidian-vimrc-support/{main.js,manifest.json}
#   - .obsidian/plugins/vim-sidebar/{main.js,manifest.json}
#   - .obsidian/plugins/obsidian-style-settings/{main.js,manifest.json,styles.css}
#   - .obsidian/themes/AnuPpuccin/{theme.css,manifest.json}
#   - enables those plugins in community-plugins.json
#   - sets app.json vimMode=true
#   - sets appearance.json cssTheme=AnuPpuccin, theme=moonstone (light base;
#     Obsidian 1.15 light value is "moonstone", dark is "obsidian", and
#     "dark"/"light" are not valid modes. Light flavor is Rosé Pine Dawn
#     via Style Settings data.json — warm cream like the theme's hero
#     preview; switch anuppuccin-theme-light to ctp-latte for cool Latte.)
#
# Usage: setup_obsidian.sh [--dry-run]
# Idempotent. Never replaces a real file or directory; warns and skips instead.

set -euo pipefail

DOTFILES_DIR="${DOTFILES_DIR:-$HOME/dotfiles}"
SRC="$DOTFILES_DIR/obsidian/note/yuki's note"
PLUGINS=(obsidian-vimrc-support vim-sidebar obsidian-style-settings)
PLUGIN_FILES=(main.js manifest.json styles.css data.json)
THEME="AnuPpuccin"
THEME_FILES=(theme.css manifest.json)
ENABLE_JSON='["obsidian-vimrc-support","vim-sidebar","obsidian-style-settings"]'
DRY_RUN=0
[[ "${1:-}" == "--dry-run" || "${PKG_DRY_RUN:-0}" == "1" ]] && DRY_RUN=1

case "$(uname -s)" in
  Darwin) OBS_JSON="$HOME/Library/Application Support/obsidian/obsidian.json" ;;
  Linux)  OBS_JSON="${XDG_CONFIG_HOME:-$HOME/.config}/obsidian/obsidian.json" ;;
  *)      echo "obsidian: unsupported OS; skipping"; exit 0 ;;
esac

[[ -f "$OBS_JSON" ]] || { echo "obsidian: no vault registry at $OBS_JSON; skipping"; exit 0; }
[[ -d "$SRC" ]] || { echo "obsidian: missing source $SRC"; exit 1; }
command -v jq >/dev/null 2>&1 || { echo "obsidian: jq is required"; exit 1; }

link_file() {
  local src="$1" dest="$2"
  if [[ -L "$dest" ]]; then
    [[ "$(readlink -f "$dest")" == "$(readlink -f "$src")" ]] && return 0
    echo "obsidian: WARN $dest points elsewhere; leaving alone"
    return 0
  fi
  if [[ -e "$dest" ]]; then
    echo "obsidian: WARN $dest exists as a real file; leaving alone"
    return 0
  fi
  if [[ "$DRY_RUN" == "1" ]]; then
    echo "obsidian: [dry-run] link $dest -> $src"
  else
    mkdir -p "$(dirname "$dest")"
    ln -s "$src" "$dest"
  fi
}

# jq write that follows symlinks (the primary vault's config files are stowed).
json_write() {
  local dest="$1"; shift
  if [[ "$DRY_RUN" == "1" ]]; then
    echo "obsidian: [dry-run] update $dest"
    return 0
  fi
  local tmp; tmp="$(mktemp)"
  "$@" > "$tmp"
  cat "$tmp" > "$dest"
  rm -f "$tmp"
}

vaults="$(jq -r '.vaults[].path' "$OBS_JSON" | sort -u)"
while IFS= read -r vault; do
  [[ -n "$vault" && -d "$vault/.obsidian" ]] || continue
  echo "obsidian: $vault"

  link_file "$SRC/.obsidian.vimrc" "$vault/.obsidian.vimrc"

  for p in "${PLUGINS[@]}"; do
    for f in "${PLUGIN_FILES[@]}"; do
      [[ -f "$SRC/.obsidian/plugins/$p/$f" ]] || continue
      link_file "$SRC/.obsidian/plugins/$p/$f" "$vault/.obsidian/plugins/$p/$f"
    done
  done

  for f in "${THEME_FILES[@]}"; do
    [[ -f "$SRC/.obsidian/themes/$THEME/$f" ]] || continue
    link_file "$SRC/.obsidian/themes/$THEME/$f" "$vault/.obsidian/themes/$THEME/$f"
  done

  cj="$vault/.obsidian/community-plugins.json"
  if [[ -f "$cj" ]]; then
    if ! jq -e --argjson add "$ENABLE_JSON" \
        '($add - .) | length == 0' "$cj" >/dev/null 2>&1; then
      json_write "$cj" jq --argjson add "$ENABLE_JSON" \
        '. + $add | unique' "$cj"
    fi
  else
    if [[ "$DRY_RUN" == "1" ]]; then
      echo "obsidian: [dry-run] create $cj"
    else
      printf '[\n  "obsidian-vimrc-support",\n  "vim-sidebar",\n  "obsidian-style-settings"\n]\n' > "$cj"
    fi
  fi

  ap="$vault/.obsidian/appearance.json"
  if [[ -f "$ap" ]]; then
    if ! jq -e --arg t "$THEME" '.cssTheme == $t and .theme == "moonstone"' "$ap" >/dev/null 2>&1; then
      json_write "$ap" jq --arg t "$THEME" '.cssTheme = $t | .theme = "moonstone"' "$ap"
    fi
  else
    if [[ "$DRY_RUN" == "1" ]]; then
      echo "obsidian: [dry-run] create $ap"
    else
      printf '{\n  "theme": "moonstone",\n  "cssTheme": "%s"\n}\n' "$THEME" > "$ap"
    fi
  fi

  aj="$vault/.obsidian/app.json"
  if [[ -f "$aj" ]]; then
    if ! jq -e '.vimMode == true' "$aj" >/dev/null 2>&1; then
      json_write "$aj" jq '.vimMode = true' "$aj"
    fi
  else
    if [[ "$DRY_RUN" == "1" ]]; then
      echo "obsidian: [dry-run] create $aj"
    else
      printf '{\n  "vimMode": true\n}\n' > "$aj"
    fi
  fi
done <<< "$vaults"

echo "obsidian: done. If a vault's plugins do not load, turn off Settings → Community plugins → Restricted mode once."
