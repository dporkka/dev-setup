-- Options tuned for remote VPS development with LazyVim
-- Place at: ~/.config/nvim/lua/config/options.lua

local opt = vim.opt
local g = vim.g

-- Performance: disable some remote-unfriendly defaults
g.snacks_animate = false -- disable animations on remote connections
opt.timeoutlen = 300 -- faster which-key trigger
opt.ttimeoutlen = 10 -- faster keycode resolution
opt.updatetime = 200 -- faster LSP hover/diagnostics

-- Editor basics
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.linebreak = true

-- Indentation defaults (per-language handled by LSP/formatters)
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

-- Clipboard: use system clipboard when available
opt.clipboard = "unnamedplus"

-- Splits: open to the right and below, more natural
opt.splitright = true
opt.splitbelow = true

-- Enable persistent undo across sessions
opt.undofile = true
opt.undolevels = 1000

-- Better completion experience
opt.completeopt = "menu,menuone,noselect"

-- Conceal: keep markdown links readable but allow conceal
opt.conceallevel = 2

-- Folding: use treesitter-based folding, start unfolded
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99

-- Disable netrw in favor of neo-tree/LazyVim defaults
g.loaded_netrw = 1
g.loaded_netrwPlugin = 1

-- Disable some built-in plugins we do not need on a VPS
local disabled_builtins = {
  "gzip",
  "zip",
  "zipPlugin",
  "tar",
  "tarPlugin",
  "getscript",
  "getscriptPlugin",
  "vimball",
  "vimballPlugin",
  "2html_plugin",
  "logipat",
  "rrhelper",
  "spellfile_plugin",
  "matchit",
}
for _, plugin in ipairs(disabled_builtins) do
  g["loaded_" .. plugin] = 1
end
