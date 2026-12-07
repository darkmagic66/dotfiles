# Zed, aligned with NvChad

This configuration mirrors the practical parts of `~/.config/nvim` while using
Zed's native Vim mode, language servers, panels, and debugger. It intentionally
has no dependency on Neovim, Mason, or NvChad plugin paths.

For a compact printable reference, see [`CHEATSHEET.md`](CHEATSHEET.md).

## Editor and theme

- Local `NvChad vscode_dark` theme based on `nvim/lua/chadrc.lua` and Base46's
  `vscode_dark` palette.
- Opaque editor/terminal background and italic comments.
- Vim mode, relative line numbers, no cursor blink, 4-space indentation, no code
  wrapping, and Markdown wrapping at 80 columns.
- Format-on-save is off, matching the current Neovim setup. Use `Space f m` to
  format manually.
- Zed's which-key menu opens after 400 ms on a pending prefix.

## Keymaps

Leader is **Space**. Zed's Vim mode already covers the shared NvChad defaults:
`gd`, `gD`, `gy`, `gI`, `cd`, `g.`, `gA`, `]d`, `[d`, `gc`, `gcc`, `ys`, `cs`,
`ds`, and `:w`, `:q`, `:bd`, `:vs`, `:sp`, `:E`, `:te`, `:cl`.

| Key | Zed action |
|---|---|
| `Space f f` | Find file |
| `Space f a` | Find file, including ignored files |
| `Space f o` | Recent files |
| `Space f b` | Open buffers/tabs |
| `Space f w` | Project search |
| `Space f z` | Search current buffer |
| `Space f h` | Default keybindings |
| `Space m a` | Project bookmarks |
| `Space c m` | View commit |
| `Space g t` | Git panel |
| `Space t h` | Theme selector |
| `Space c h` / `Space w K` | Keymap editor |
| `Space e` / `Ctrl-n` | Toggle project panel (`Ctrl-n` also closes it from inside) |
| `Space b` | New file |
| `Tab` / `Shift-Tab` | Next/previous buffer |
| `H` / `L` | Previous/next buffer |
| `Space x` | Close buffer |
| `Space d s` | Project diagnostics |
| `Space f m` | Format buffer/selection |
| `Space r n` | Toggle relative line numbers |
| `Space t n` | Toggle line numbers |
| `Space n` / `Space m` | Copy relative/absolute path |
| `Space o b` | Open current file with system app |
| `Space g d` | Project diff |
| `Space g D` | Current file history |
| `Space d b` | Toggle breakpoint |
| `Space d u s` | Debugger panel |
| `Space z` | Toggle centered layout |
| `Space h` / `Space v` | New center terminal |
| `Space p t` / `Alt-h` / `Alt-i` / `Alt-v` | Toggle terminal panel (Alt keys work from anywhere) |
| `Space /` | Toggle comment(s) |
| `Space m t` / `Space m s` | Markdown preview to the side |
| `Space m T` / `Space m p` | Markdown preview |
| `Ctrl-h/j/k/l` | Focus pane left/down/up/right |
| `j k` in insert mode | Escape to normal mode |
| `Ctrl-Space` | Trigger completion |
| `Tab` / `Shift-Tab` / `Cmd-j` / `Cmd-k` | Next/previous completion suggestion |
| `Enter` / `Ctrl-e` | Accept / cancel completion |

NvChad's Telescope, NvDash, Diffview, Markview, DAP UI, and tmux/herdr integration
do not have exact Zed equivalents. The table above uses the closest native Zed
action. Terminal mode keeps Zed's normal shell key handling instead of forwarding
`Ctrl-h/j/k/l` to a multiplexer.

## Language support without Mason

Zed ships native language support for Bash, C, C++, CSS, Go, JavaScript, JSON,
Markdown, Python, Rust, Tailwind, TypeScript, TSX, and YAML. The `html`, `java`,
`dbml`, and `angular` extensions are requested through `auto_install_extensions`;
everything else uses Zed's built-in language servers.

The primary stack is configured as follows:

- **Go:** gopls with unimported completions, placeholders, unused-parameter
  analysis, and inlay hints. If Zed cannot see mise's Go bin directory, keep a
  `~/.local/bin/gopls` symlink to
  `~/.local/share/mise/installs/go/latest/bin/gopls`; Zed's PATH includes
  `~/.local/bin`.
- **Java:** the Java extension's jdtls with Lombok support, automatic Maven/Gradle
  import, signature help, parameter-name hints, and JUnit static-member completion.
- **TypeScript/React/Angular:** vtsls for TypeScript, TSX, and JavaScript, with
  Prettier enabled for manual formatting. React uses native TSX support; Angular
  uses the Angular extension for its template/language-service support.

Python uses Pyright plus Ruff, and Rust uses rust-analyzer with Clippy. Zed
prefers a matching server already on `PATH` when its adapter supports that, then
falls back to its own managed download. No setting refers to
`~/.local/share/nvim/mason`.

Formatting uses each language server's formatter or Zed's built-in Prettier
integration (Ruff for Python, gofmt/gopls for Go, rustfmt for Rust, jdtls for Java,
and Prettier for TypeScript/TSX/JavaScript/HTML). This is deliberately more
portable than NvChad's external Black/gofumpt/spring-javaformat commands.

On a restricted company laptop, Zed may be unable to download a managed language
server or extension. Syntax highlighting still works, and any supported server
already installed on `PATH` can still be used. Java, Angular, and DBML require
their Zed extensions, so those are the first features to check if extension
downloads are blocked. Open `zed: open log` from the command palette to see the
exact failure.
