-- nvdash j/k crash workaround (upstream nvchad/ui v3.0@6ced113).
-- The plugin maps j/k to nvim_win_set_cursor(win, key_movements(...)), but
-- key_movements returns NOTHING when the cursor sits on a non-button line
-- (header, blank gap, or anywhere reached via mouse click, scroll, gg/G,
-- search). The missing 2nd arg makes the API call fail with:
--   E5108: ... nvdash/init.lua:214: Expected 2 arguments
-- No fix exists upstream (v3.0 HEAD == pinned commit), so wrap the plugin's
-- buffer-local j/k/<up>/<down> after they are defined (they are set before
-- the buffer gets filetype=nvdash): on failure, fall back to plain motion.
-- Revisit/remove once upstream guards the nil return.
local group = vim.api.nvim_create_augroup("NvdashJKWorkaround", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "nvdash",
  desc = "guard nvdash j/k against off-button cursor (E5108)",
  callback = function(ev)
    local buf = ev.buf
    -- index the buffer's Lua-callback mappings by (lowercased) lhs
    local by_lhs = {}
    for _, m in ipairs(vim.api.nvim_buf_get_keymap(buf, "n")) do
      if type(m.callback) == "function" and type(m.lhs) == "string" then
        by_lhs[m.lhs:lower()] = m.callback
      end
    end
    local fallbacks = { j = "j", k = "k", ["<down>"] = "j", ["<up>"] = "k" }
    for _, key in ipairs({ "j", "k", "<down>", "<up>" }) do
      local orig = by_lhs[key:lower()]
      if orig then
        local motion = fallbacks[key]
        vim.keymap.set("n", key, function()
          local ok = pcall(orig)
          if not ok then
            vim.cmd("normal! " .. motion)
          end
        end, { buffer = ev.buf, silent = true, desc = "nvdash move (E5108-guarded)" })
      end
    end
  end,
})

-- Hybrid line numbers: relative while navigating, absolute while typing.
-- relativenumber is window-local, so it is set through vim.wo. The value in
-- effect at InsertEnter is remembered per window and restored on InsertLeave,
-- which keeps a manual <leader>rn toggle from being silently overridden.
-- Special buffers (dashboard, cheatsheet, terminals) are skipped: NvChad turns
-- numbers off for them itself.
local numbers = vim.api.nvim_create_augroup("HybridLineNumbers", { clear = true })

vim.api.nvim_create_autocmd("InsertEnter", {
  group = numbers,
  desc = "absolute line numbers while inserting",
  callback = function()
    if vim.bo.buftype ~= "" then
      return
    end
    vim.w.hybrid_relativenumber = vim.wo.relativenumber
    vim.wo.relativenumber = false
  end,
})

vim.api.nvim_create_autocmd("InsertLeave", {
  group = numbers,
  desc = "restore relative line numbers after insert",
  callback = function()
    if vim.bo.buftype ~= "" then
      return
    end
    vim.wo.relativenumber = vim.w.hybrid_relativenumber == true
  end,
})

-- Prose hard-wraps at 80 columns (`formatoptions` + `t` inserts the newline
-- while typing), instead of only wrapping on screen. Code filetypes are not
-- wrapped at all, so they keep textwidth=0 and are never split mid-line.
-- gitcommit is left alone: Neovim already sets textwidth=72 and formatoptions+=t
-- for it, which is the committing convention.
--
-- One handler on FileType * rather than a pattern list, because `wrap` is a
-- window option: setting it only for prose would leave it on when the same
-- window switches to a code buffer.
local prose = {
  markdown = true,
  quarto = true,
  rmd = true,
  text = true,
  tex = true,
  plaintex = true,
  typst = true,
  rst = true,
  asciidoc = true,
}
local prose_group = vim.api.nvim_create_augroup("ProseWrap", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  group = prose_group,
  pattern = "*",
  desc = "hard-wrap prose at 80 columns, never wrap code",
  callback = function()
    if prose[vim.bo.filetype] then
      vim.opt_local.textwidth = 80
      vim.opt_local.formatoptions:append "t"
      vim.opt_local.wrap = true
    else
      vim.opt_local.wrap = false
    end
  end,
})
