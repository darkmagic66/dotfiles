require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>", { noremap = true })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-------------------- User Config --------------------

map("n", "<Esc>", "<cmd>noh<CR>", { desc = "General Clear highlights" })

-- Multiplexer-aware pane navigation: vim-tmux-navigator semantics extended to
-- herdr. The nvim window wins when one exists in that direction; the chord only
-- reaches the multiplexer when nvim cannot move. tmux keeps going through the
-- vim-tmux-navigator commands; herdr goes through its CLI ($HERDR_PANE_ID is
-- exported inside herdr panes). The herdr side mirrors this — its config
-- forwards Ctrl-h/j/k/l to nvim whenever nvim is the focused pane.
local function mux_focus(herdr_dir, tmux_dir)
  if vim.env.HERDR_PANE_ID then
    vim.fn.jobstart { "herdr", "pane", "focus", "--direction", herdr_dir, "--pane", vim.env.HERDR_PANE_ID }
  else
    vim.cmd("TmuxNavigate" .. tmux_dir)
  end
end

local function mux_navigate(wincmd, herdr_dir, tmux_dir)
  local win = vim.api.nvim_get_current_win()
  vim.cmd("wincmd " .. wincmd)
  if vim.api.nvim_get_current_win() == win then
    mux_focus(herdr_dir, tmux_dir)
  end
end

map("n", "<C-h>", function()
  mux_navigate("h", "left", "Left")
end, { desc = "Navigate left (nvim window, then tmux/herdr pane)" })
map("n", "<C-j>", function()
  mux_navigate("j", "down", "Down")
end, { desc = "Navigate down (nvim window, then tmux/herdr pane)" })
map("n", "<C-k>", function()
  mux_navigate("k", "up", "Up")
end, { desc = "Navigate up (nvim window, then tmux/herdr pane)" })
map("n", "<C-l>", function()
  mux_navigate("l", "right", "Right")
end, { desc = "Navigate right (nvim window, then tmux/herdr pane)" })

-- Terminal mode has no nvim windows to move between — straight to the
-- multiplexer (replaces the vim-tmux-navigator terminal defaults).
map("t", "<C-h>", function()
  mux_focus("left", "Left")
end, { desc = "Focus tmux/herdr pane left" })
map("t", "<C-j>", function()
  mux_focus("down", "Down")
end, { desc = "Focus tmux/herdr pane down" })
map("t", "<C-k>", function()
  mux_focus("up", "Up")
end, { desc = "Focus tmux/herdr pane up" })
map("t", "<C-l>", function()
  mux_focus("right", "Right")
end, { desc = "Focus tmux/herdr pane right" })

map("n", "H", function()
  require("nvchad.tabufline").prev()
end, { desc = "buffer prev" })

map("n", "L", function()
  require("nvchad.tabufline").next()
end, { desc = "buffer next" })

map("n", "<leader>db", "<cmd> DapToggleBreakpoint <CR>")

map("n", "<leader>dus", function()
  local widgets = require "dap.ui.widgets"
  local sidebar = widgets.sidebar(widgets.scopes)
  sidebar.open()
end, { desc = "dap-ui" })

map("n", "<leader>dpr", function()
  require("dap-python").test_method()
end, { desc = "debug-python" })

map("n", "<leader>dgt", function()
  require("dap-go").debug_test()
end, { desc = "debug-go" })

map("n", "<leader>dgl", function()
  require("dap-go").debug_last_test()
end, { desc = "debug-go-last" })

map("n", "<leader>z", "<cmd>ZenMode<CR>", { desc = "Toggle Zen Mode (Centered)" })

map("n", "<leader>ob", function()
  vim.ui.open(vim.fn.expand "%:p")
end, { desc = "Open file in browser" })

-------------------- Markdown --------------------
map("n", "<leader>mt", "<cmd>Markview toggle<CR>", { desc = "Markview toggle buffer" })
map("n", "<leader>mT", "<cmd>Markview Toggle<CR>", { desc = "Markview toggle global" })
map("n", "<leader>ms", "<cmd>Markview splitToggle<CR>", { desc = "Markview splitview" })
map("n", "<leader>mh", "<cmd>Markview HybridToggle<CR>", { desc = "Markview hybrid mode" })
map("n", "<leader>mp", "<cmd>MarkdownPreviewToggle<CR>", { desc = "Browser preview toggle" })

-------------------- Paths --------------------
local function copy_path(path)
  if path == "" then
    vim.notify("No file name to copy", vim.log.levels.WARN)
    return
  end
  vim.fn.setreg("+", path, "v")
  vim.notify("Copied: " .. path)
end

map("n", "<leader>n", function()
  copy_path(vim.fn.expand "%:.")
end, { desc = "Copy relative path" })

map("n", "<leader>m", function()
  copy_path(vim.fn.expand "%:p")
end, { desc = "Copy absolute path" })

-- NvChad's default <leader>n (toggle line number) moved here so the relative
-- path copy above can take that key.
map("n", "<leader>tn", "<cmd>set nu!<CR>", { desc = "Toggle line number" })

-------------------- Git --------------------
-- <leader>gd opens, focuses, or closes the diff view; <leader>gD shows file
-- history for the current buffer. `require` sits inside the callbacks so
-- diffview stays command-lazy and only loads on first use.
local function toggle_diffview()
  local lib = require "diffview.lib"

  if lib.get_current_view() then
    vim.cmd "DiffviewClose"
    return
  end

  local other = lib.views[1]
  if other then
    vim.api.nvim_set_current_tabpage(other.tabpage)
    return
  end

  vim.cmd "DiffviewOpen"
end

map("n", "<leader>gd", toggle_diffview, { desc = "Git diffview toggle" })

map("n", "<leader>gD", function()
  vim.cmd("DiffviewFileHistory " .. vim.fn.fnameescape(vim.fn.expand "%"))
end, { desc = "Git file history for buffer" })

