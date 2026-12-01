-- Paste yank
vim.keymap.set({'n', "v"} , '<leader>p', '"0p', {})
vim.keymap.set({'n', "v"} , '<leader>P', '"0P', {})
vim.keymap.set({'n', "v"} , '<leader>cp', '"+p', {})
vim.keymap.set({'n', "v"} , '<leader>cP', '"+P', {})
vim.keymap.set({'n'} , '<leader>dirp', '"%p', {})
vim.keymap.set({'n'} , '<leader>dirP', '"%P', {})
vim.keymap.set({'n'} , 'yyp', ':co.<CR>', {}) -- Dup line wihout affecting reg

vim.keymap.set('v', '<leader>y', '"+y', {})

vim.keymap.set('n', '<C-d>', '<C-d>zz', {}) -- move half page and center cursor
vim.keymap.set('n', '<C-u>', '<C-u>zz', {}) -- move half page and center cursor
vim.keymap.set('n', 'n', 'nzzzv', {}) -- Next result of search and center
vim.keymap.set('n', 'N', 'Nzzzv', {}) -- Next result of search and center
vim.keymap.set('n', '<leader>/', '/\\<\\><Left><Left>', { noremap = true, silent = true })

-- New join binding
vim.keymap.set('n', '<leader>j', 'ddp', {})
vim.keymap.set('n', '<leader>k', 'ddkP', {}) -- Does not work on the bottom of the file...

-- Tabs naviguation
vim.keymap.set({'n', 'v'}, '<leader>tt', ':tab split<CR>', {}) -- will open new tab on the exact same location
-- vim.keymap.set({'n', 'v'}, '<leader>tn', ':tabn<CR>', {}) -- use gt
-- vim.keymap.set({'n', 'v'}, '<leader>tp', ':tabp<CR>', {}) -- use GT

-- Viridem worktrees : quick jump (picker over C:/viridem-worktrees)
vim.keymap.set('n', '<leader>vw', function() require('viridem-worktree').pick() end, { desc = 'Viridem worktrees' })

-- Quick fix
vim.keymap.set('n', '<leader>q', ':copen<CR>', {})
vim.keymap.set('n', '<leader>Q', ':cclose<CR>', {})
vim.keymap.set('n', '<leader>n', ':cnext<CR>', {})
vim.keymap.set('n', '<leader>N', ':cprev<CR>', {})
vim.keymap.set('n', '<leader>qf', ':cfirt<CR>', {})
vim.keymap.set('n', '<leader>ql', ':clast<CR>', {})

-- Split
-- vim.keymap.set({"n", "v"}, "<leader>s", ":vsplit<CR>", {}) -- Vertical split : Use <C-w>v
-- vim.keymap.set({"n", "v"}, "<leader>S", ":split<CR>", {}) -- Horizontal split : Use <C-w>s

-- Terminal: move between splits with <C-w>h/j/k/l without doing <C-\><C-n> first
-- Works with Ctrl released (<C-w>h) or still held (<C-w><C-h>)
for _, dir in ipairs({ 'h', 'j', 'k', 'l' }) do
    vim.keymap.set('t', '<C-w>' .. dir, '<C-\\><C-n><C-w>' .. dir, {})
    vim.keymap.set('t', '<C-w><C-' .. dir .. '>', '<C-\\><C-n><C-w>' .. dir, {})
end
vim.keymap.set('t', '<C-w><C-w>', '<C-\\><C-n><C-w>w', {})
-- Back in insert mode automatically when entering a terminal window
vim.api.nvim_create_autocmd({ 'BufEnter', 'WinEnter' }, {
    pattern = 'term://*',
    command = 'startinsert',
})

-- other
vim.keymap.set("n", "Q", "<nop>") -- seem like Q goes to dark place

vim.keymap.set({'n', 'v'}, '<leader>B', '<C-V>', {}) -- Enter visual block

-- double quote shurtcut, removed so i can learn to use my keyboard layer instead
-- vim.keymap.set('n', 'ciq', 'ci"', {})
-- vim.keymap.set('n', 'diq', 'di"', {})
-- vim.keymap.set('n', 'yiq', 'yi"', {})
-- vim.keymap.set('n', 'viq', 'vi"', {})
-- vim.keymap.set('n', 'caq', 'ca"', {})
-- vim.keymap.set('n', 'daq', 'da"', {})
-- vim.keymap.set('n', 'yaq', 'ya"', {})
-- vim.keymap.set('n', 'vaq', 'va"', {})
vim.keymap.set('n', '<c-w>u', '20<c-w><', {})
vim.keymap.set('n', '<c-w>p', '20<c-w>>', {})

vim.keymap.set('n', '<c-f>', '/\\u<CR>', {}) -- fix the next uppercase car ; Override the default <c-f> that was scrollingthe entire page. I do not use this scrool.

vim.api.nvim_set_keymap(
    'n',
    '<leader>gbp',
    [[:lua vim.cmd('read !git branch --show-current')<CR>]],
    { noremap = true, silent = true }
)

vim.keymap.set({'n', 'i', 'v' }, '<F1>', '<Nop>') -- Disable F1 opening help
