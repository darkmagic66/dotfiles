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

-- Long lines: soft-wrap on screen (same buffer line, no newline inserted).
-- linebreak prefers breaking at word boundaries instead of mid-word.
-- Prose filetypes still hard-wrap at 80 (see the FileType autocmd in
-- autocmds.lua); code keeps textwidth=0, so the file itself is never split.
o.wrap = true
o.linebreak = true

-- .dbml has no built-in filetype; register it so the LSP and ftplugin hooks
-- apply. Must run at startup, before the first buffer is read.
vim.filetype.add { extension = { dbml = "dbml" } }
