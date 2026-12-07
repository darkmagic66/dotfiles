# Zed cheat sheet (NvChad-style)

Leader is **Space**. After pressing `Space`, wait ~400 ms for the which-key menu.
Most mappings are normal-mode only unless noted.

## Files and search

| Key | Action |
|---|---|
| `Space f f` | Find file |
| `Space f a` | Find file, including ignored files |
| `Space f o` | Recent files |
| `Space f b` | Open buffers / tabs |
| `Space f w` | Project search |
| `Space f z` | Search current buffer |
| `Space f h` | Show default keybindings |
| `Space m a` | Project bookmarks |

## Buffers, tabs, panes

| Key | Action |
|---|---|
| `Space e` / `Ctrl-n` | Toggle project panel (`Ctrl-n` also closes it from inside) |
| `Space b` | New file |
| `Space x` | Close buffer |
| `Tab` / `Shift-Tab` | Next / previous buffer |
| `H` / `L` | Previous / next buffer |
| `Ctrl-h` / `Ctrl-j` / `Ctrl-k` / `Ctrl-l` | Focus pane left / down / up / right |

## Code and diagnostics

| Key | Action |
|---|---|
| `Space f m` | Format buffer or selection |
| `Space d s` | Project diagnostics |
| `Space r n` | Toggle relative line numbers |
| `Space t n` | Toggle line numbers |
| `Space /` | Toggle comment(s) |
| `Space n` | Copy relative path |
| `Space m` | Copy absolute path |
| `Space o b` | Open current file with system app |
| `Space z` | Toggle centered layout |
| `Space t h` | Theme selector |
| `Space c h` / `Space w K` | Keymap editor |
| `Space c m` | View commit |
| `;` | Open command palette (Vim-style `:`) |

## Completion (nvim-cmp style)

| Key | Action |
|---|---|
| `Ctrl-Space` | Trigger completion |
| `Tab` / `Shift-Tab` | Next / previous suggestion |
| `Cmd-j` / `Cmd-k` | Next / previous suggestion |
| `Enter` | Accept suggestion |
| `Ctrl-e` | Cancel suggestion |

## Git

| Key | Action |
|---|---|
| `Space g d` | Project diff |
| `Space g D` | Current file history |
| `Space g t` | Git panel |

## Debug and terminal

| Key | Action |
|---|---|
| `Space d b` | Toggle breakpoint |
| `Space d u s` | Debugger panel |
| `F4` | Contextual debug task list |
| `Space h` / `Space v` | New center terminal |
| `Space p t` | Toggle terminal panel |
| `Alt-h` / `Alt-i` / `Alt-v` | Toggle terminal panel from anywhere, including inside it |

## Markdown

| Key | Action |
|---|---|
| `Space m t` / `Space m s` | Markdown preview to the side |
| `Space m T` / `Space m p` | Markdown preview |

## Insert and visual mode

| Mode | Key | Action |
|---|---|---|
| Insert | `jk` | Escape to normal mode |
| Insert | `Ctrl-s` | Save |
| Visual | `Space f m` | Format selection |
| Visual | `Space /` | Toggle comments |

## Native Vim / ex commands already available

`gd` go to definition · `gD` declaration · `gy` type definition · `gI`
implementation · `cd` rename · `g.` code actions · `gA` references · `]d` /
`[d` next / previous diagnostic · `gc` / `gcc` comment · `ys` / `cs` / `ds`
surround.

In the command palette: `:w`, `:wq`, `:q`, `:bd`, `:vs`, `:sp`, `:E`, `:te`,
`:cl`. Uppercase aliases `W`, `Wq`, and `Q` also work.

## Notes

- `Space m` is both “copy absolute path” and the Markdown prefix; Zed waits
  briefly to see if another key is coming.
- `Space h` and `Space v` open Zed’s center terminal; they do not create
  horizontal/vertical splits.
- Terminal mode keeps normal shell keys; `Ctrl-h/j/k/l` are not forwarded to
  tmux/herdr.
- `Alt-h` / `Alt-i` / `Alt-v` are global terminal-panel toggles, so they still
  close the panel after it takes focus. In the project panel, use `Ctrl-n` to
  close it.
- `close_panel_on_toggle` is on, so a panel's toggle-close chord actually hides
  it instead of only returning focus to the editor.
- Primary LSPs: gopls (Go), jdtls (Java), vtsls (TypeScript/TSX/JavaScript),
  plus the Angular, HTML, and DBML extensions.
