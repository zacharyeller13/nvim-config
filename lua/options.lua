-- See `:help vim.opt` and `:help option-list`
local set = vim.opt

-- use new experimental load
vim.loader.enable()

-- Make line numbers default
set.number = true
-- Relative line numbers
set.relativenumber = true
-- Window border
set.winborder = "rounded"

-- Enable mouse mode, can be useful for resizing splits for example!
set.mouse = "a"

-- Don't show the mode, since it's already in status line
set.showmode = false

-- Sync clipboard between OS and Neovim.
--  Remove this option if you want your OS clipboard to remain independent.
--  See `:help 'clipboard'`
--  Must have a clipboard installed
vim.schedule(function()
    set.clipboard = "unnamedplus"
end)

-- Enable break indent
set.breakindent = true

-- Save undo history
set.undofile = true

-- Case-insensitive searching UNLESS \C or capital in search
set.ignorecase = true
set.smartcase = true

-- Keep signcolumn on by default
set.signcolumn = "yes"

-- Decrease update time
set.updatetime = 250
set.timeoutlen = 300

-- Configure how new splits should be opened
set.splitright = true
set.splitbelow = true

-- Sets how neovim will display certain whitespace in the editor.
--  See `:help 'list'`
--  and `:help 'listchars'`
set.list = true
set.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Preview substitutions live, as you type!
set.inccommand = "split"

-- Show which line your cursor is on
set.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor.
set.scrolloff = 10

-- Tabstops
set.expandtab = true
set.tabstop = 4
set.softtabstop = 4
set.shiftwidth = 4

-- Color Column for line lengths
set.colorcolumn = "80"

-- exrc for workspace-specific configs
set.exrc = true
