vim.g.mapleader = " "
vim.g.maplocalleader = " "

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.wrap = true
opt.linebreak = true
opt.breakindent = true
opt.ignorecase = true
opt.smartcase = true
opt.termguicolors = true
opt.signcolumn = "yes"
opt.updatetime = 200
opt.undofile = true
opt.clipboard = "unnamedplus"
opt.splitbelow = true
opt.splitright = true
opt.scrolloff = 4

-- needed for render-markdown.nvim / obsidian.nvim to conceal `[[wikilinks]]` and `**bold**`
opt.conceallevel = 2
opt.concealcursor = ""

-- colorscheme is set by lua/plugins/colorscheme.lua (the theme plugin isn't
-- loaded yet at this point in startup)

-- like vim.highlightedyank in VS Code
vim.api.nvim_create_autocmd("TextYankPost", {
  callback = function()
    vim.hl.on_yank()
  end,
})
