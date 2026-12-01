local opt = vim.opt -- for conciseness

opt.number = false

opt.number = true
opt.relativenumber = true
opt.expandtab = true
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2

opt.inccommand = "split" -- Open preview window on substitue cdm. :s/
opt.splitbelow = true -- Open split below default is the reverse
opt.splitright = true -- Open split on the right, default is the reverse
opt.formatoptions:remove "o"
opt.signcolumn = "yes" -- Prevent sign column to shift fiwht

-- search settings
opt.ignorecase = true -- ignore case when searching
opt.smartcase = true -- if you include mixed case in your search, assumes you want case-sensitive

opt.wrap = false -- Prevent wrapping when line too long

opt.updatetime = 50

opt.colorcolumn = "80" -- Add line at 80 char

opt.scrolloff = 10 -- When scrolling there will always be 10 line on top or bottom
opt.sidescrolloff = 10 -- ... same but side way

opt.incsearch = true -- display the search while typing it

opt.swapfile = false

-- LineNumberColore
vim.api.nvim_set_hl(0, 'LineNrAbove', { bold=true })
vim.api.nvim_set_hl(0, 'LineNrBelow', { bold=true })
vim.api.nvim_set_hl(0, 'LineNr', { fg='White', bold=true })
vim.api.nvim_set_hl(0, 'CursorLineNr', { bg='#3e3f40' })
vim.api.nvim_set_hl(0, 'CursorLine', { bg='#3e3f40' })


-- Enable true colors
opt.termguicolors = true

-- Enable cursorline to highlight the current line
opt.cursorline = true
-- vim.api.nvim_command('autocmd CursorHold * :lua vim.lsp.buf.hover()') -- When stoping it will triger hover help

-- Highlight yank selection
local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

local yank_group = augroup('HighlightYank', {});

autocmd('TextYankPost', {
    group = yank_group,
    pattern = '*',
    callback = function()
        vim.highlight.on_yank({
            higroup = 'IncSearch',
            timeout = 100,
        })
    end,
})

-- Make cursor block always... to be more the same as vim
vim.opt.guicursor = "n-v-i-c:block"

-- # vim.o.laststatus = 3
local is_windows = vim.loop.os_uname().sysname == "Windows_NT"

if vim.loop.os_uname().sysname:match("Windows") then
  -- Quote the path so Neovim sees it as a single file
  vim.o.shell = '"C:/Program Files/Git/bin/bash.exe"'
  -- Prepend Git bin to PATH
  vim.env.PATH = "C:/Program Files/Git/bin;" .. vim.env.PATH
  vim.o.shellcmdflag = "-c"
end

-- Change the terminal tab for the current file in nvim
opt.title = true
opt.titlestring = '%t%( %M%)%( (%{expand("%:~:h")})%)%a (nvim)'

vim.api.nvim_create_user_command('Wrap', function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
end, {})

vim.api.nvim_create_user_command('NoWrap', function()
    vim.opt_local.wrap = false
    vim.opt_local.linebreak = false
    vim.opt_local.breakindent = false
end, {})


vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "text", "gitcommit" },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
    vim.opt_local.breakindent = true
    -- vim.opt_local.showbreak = "↪ "
    vim.wo.conceallevel = 2
  end,
})



-- Try fix warning for npm build
-- Stop LSP/file watchers from spamming on dist/
vim.opt.wildignore:append { "*/dist/*", "*/viridem/app/data/*", "*/viridem/.git/*" }

-- Disable LSP dynamic file watching for every server. On Windows, vim/_watch.lua
-- throws EPERM on files locked during builds (dist/*.wasm, vendor/...).
-- Servers fall back to their own watching / didChange notifications.
local make_client_capabilities = vim.lsp.protocol.make_client_capabilities
vim.lsp.protocol.make_client_capabilities = function()
  local caps = make_client_capabilities()
  caps.workspace.didChangeWatchedFiles.dynamicRegistration = false
  return caps
end

-- For servers that opt back in (intelephense), never watch build/dependency
-- folders: files there get locked during npm/composer runs and trigger EPERM.
local glob = require("vim.glob")
local watchfiles = require("vim.lsp._watchfiles")
watchfiles._poll_exclude_pattern = watchfiles._poll_exclude_pattern
  + glob.to_lpeg("**/dist/**")
  + glob.to_lpeg("**/node_modules/**")
  + glob.to_lpeg("**/vendor/**")

vim.opt.wildignore:append(".git/*")

-- Error executing luv callback:
-- ...ogram Files/Neovim/share/nvim/runtime/lua/vim/_watch.lua:90: EPERM: operation not permitted: C:/viridem_v2/viridem/resources/lib/vendor/box/spout/src/Spout/Writer/Exception/WriterException.php
-- stack traceback:
--         [C]: in function 'assert'
--         ...ogram Files/Neovim/share/nvim/runtime/lua/vim/_watch.lua:90: in function <...ogram Files/Neovim/share/nvim/runtime/lua/vim/_watch.lua:72>
-- Press ENTER or type command to continue
