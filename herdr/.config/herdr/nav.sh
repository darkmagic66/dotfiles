#!/bin/sh
# tmux-style bare Ctrl-h/j/k/l pane navigation — vim-tmux-navigator parity.
# Bound from config.toml via [[keys.command]] (type = "shell"):
#
#   nav.sh <direction> <key>          e.g.  nav.sh left h
#
# Forwards the chord to nvim when the focused pane runs nvim — tmux's is_vim
# check, reproduced with `herdr pane process-info` — so nvim window movement
# keeps priority, and nvim hands the chord back to `herdr pane focus` when it
# has no window in that direction (see nvim's lua/mappings.lua). Every other
# pane (shell, agent TUI) moves the herdr focus directly, prefix-free.

set -u

direction="$1"   # left|down|up|right   — herdr pane focus --direction
key="$2"         # h|j|k|l              — chord to forward: ctrl+<key>

pane="${HERDR_ACTIVE_PANE_ID:-}"

# Fallback when the keybinding context is missing: the server's focused pane.
if [ -z "$pane" ]; then
  pane="$(herdr pane current 2>/dev/null \
    | sed -n 's/.*"pane_id":"\([^"]*\)".*/\1/p')"
fi

if [ -z "$pane" ]; then
  herdr pane focus --direction "$direction"
  exit 0
fi

# nvim in the foreground → let nvim decide: window first, pane as fallback.
if herdr pane process-info --pane "$pane" 2>/dev/null \
   | grep -Eq '"name": *"(n?vim|view)"'; then
  herdr pane send-keys "$pane" "ctrl+$key"
else
  herdr pane focus --direction "$direction" --pane "$pane"
fi
