" Obsidian vimrc — mirrors NvChad keymaps.
" Sources: dotfiles/nvim/.config/nvim/lua/mappings.lua + NvChad defaults.
" Requires the Vimrc Support community plugin.
"
" Obsidian has no nvim windows, terminals, LSP, DAP or git UI, so those
" NvChad mappings are intentionally omitted (see notes at the bottom).

" --- Options (mirror options.lua) ---
set clipboard=unnamed
set tabstop=4

" --- Obsidian command aliases (declare before use) ---
exmap save obcommand editor:save-file
exmap sidebar obcommand app:toggle-left-sidebar
exmap sidebarright obcommand app:toggle-right-sidebar
exmap focusleft obcommand vim-sidebar:focus-left
exmap focusright obcommand vim-sidebar:focus-right
exmap focusexplorer obcommand vim-sidebar:focus-explorer
exmap focuseditor obcommand vim-sidebar:focus-editor
exmap switcher obcommand switcher:open
exmap search obcommand global-search:open
exmap tabs obcommand app:show-tab-switcher
exmap buffersearch obcommand editor:open-search
exmap commands obcommand command-palette:open
exmap preview obcommand markdown:toggle-preview
exmap linenumbers obcommand editor:toggle-line-numbers
exmap comment obcommand editor:toggle-comments
exmap copypath obcommand workspace:copy-path
exmap copyfullpath obcommand workspace:copy-full-path
exmap openexternal obcommand open-with-default-app:open
exmap back obcommand app:go-back
exmap close obcommand workspace:close
exmap newtab obcommand workspace:new-tab
exmap tabnext obcommand workspace:next-tab
exmap tabprev obcommand workspace:previous-tab
exmap surround_dquote surround " "
exmap surround_squote surround ' '
exmap surround_backtick surround ` `
exmap surround_paren surround ( )
exmap surround_bracket surround [ ]
exmap surround_brace surround { }
exmap surround_angle surround < >

" --- NvChad user mappings ---
" Thai layout: vim-sidebar keeps Thai ่/า (physical J/K) away from Vim in
" insert mode, so jk only fires on English characters.
imap jk <Esc>
nmap ; :
nmap <Esc> :nohl<CR>
nmap H :tabprev<CR>
nmap L :tabnext<CR>

" --- NvChad insert-mode navigation ---
imap <C-b> <Esc>^i
imap <C-e> <End>
imap <C-h> <Left>
imap <C-j> <Down>
imap <C-k> <Up>
imap <C-l> <Right>

" --- NvChad normal-mode core ---
nmap <C-s> :save<CR>
nmap <C-n> :sidebar<CR>
" Sidebar panes: Ctrl-h/l mirror NvChad pane navigation. Inside a sidebar,
" j/k move, h/l collapse/expand, o opens. Ctrl-j returns to the editor.
nmap <C-h> :focusleft<CR>
nmap <C-l> :focusright<CR>
nmap <C-j> :focuseditor<CR>

" --- NvChad tabufline ---
nmap <Tab> :tabnext<CR>
nmap <S-Tab> :tabprev<CR>
nmap gt :tabnext<CR>
nmap gT :tabprev<CR>

" --- NvChad <leader> mappings, Space leader ---
" 0.10.2 has no <leader>/<mapleader> support, so bind <Space> literally.
unmap <Space>
nmap <Space>b :newtab<CR>
nmap <Space>x :close<CR>
nmap <Space>/ :comment<CR>
nmap <Space>e :sidebar<CR>
nmap <Space>E :focusexplorer<CR>
nmap <Space>r :sidebarright<CR>
nmap <Space>ff :switcher<CR>
nmap <Space>fw :search<CR>
nmap <Space>fb :tabs<CR>
nmap <Space>fo :switcher<CR>
nmap <Space>fz :buffersearch<CR>
nmap <Space>ch :commands<CR>
nmap <Space>mt :preview<CR>
nmap <Space>tn :linenumbers<CR>
nmap <Space>n :copypath<CR>
nmap <Space>m :copyfullpath<CR>
nmap <Space>ob :openexternal<CR>

" --- Vim jumps (NvChad/Neovim defaults) ---
nmap <C-o> :back<CR>

" --- nvim-surround (add-only, visual selection) ---
" Select the word/text in visual mode, then S<char>. The plugin has no
" motion support and no ds/cs, so this is visual-only.
" S (normal mode) stays as Vim's change-line.
vunmap S
vmap S" :surround_dquote<CR>
vmap S' :surround_squote<CR>
vmap S` :surround_backtick<CR>
vmap S( :surround_paren<CR>
vmap S) :surround_paren<CR>
vmap S[ :surround_bracket<CR>
vmap S] :surround_bracket<CR>
vmap S{ :surround_brace<CR>
vmap S} :surround_brace<CR>
vmap S< :surround_angle<CR>
vmap S> :surround_angle<CR>

" --- Not portable from NvChad ---
" <C-h/j/k/l> pane navigation: Obsidian 1.15 has no focus-pane command.
" <leader>z zen mode, <leader>d* debug, <leader>g* git, <leader>f* telescope
" variants without an Obsidian command have no equivalent.
" <C-i> is intentionally unbound: it is the same key as <Tab>, which
" NvChad maps to next buffer.
