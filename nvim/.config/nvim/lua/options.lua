require "nvchad.options"

-- add yours here!

local o = vim.o
-- o.cursorlineopt ='both' -- to enable cursorline!
o.rnu = true
o.mouse = 'a'


-- indent
o.expandtab = true
o.smartindent = true
o.shiftwidth = 4
o.tabstop = 4
o.softtabstop = 4


o.ruler = true
o.cursorline = true
o.cursorlineopt = "number"

-- Long lines: no display wrapping by default. Prose filetypes hard-wrap at 80
-- instead (see the FileType autocmd in autocmds.lua). Code keeps textwidth=0,
-- so strings, imports and URLs are never split.
o.wrap = false

-- .dbml has no built-in filetype; register it so the LSP and ftplugin hooks
-- apply. Must run at startup, before the first buffer is read.
vim.filetype.add { extension = { dbml = "dbml" } }
