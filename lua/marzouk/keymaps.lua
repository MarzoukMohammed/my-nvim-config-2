local map = vim.keymap.set

-- centered scrolling / searching
map('n', '<C-d>', '<C-d>zz')
map('n', '<C-u>', '<C-u>zz')
map('n', 'n', 'nzz')
map('n', 'N', 'Nzz')
map('n', 'J', 'mzJ`z', { desc = 'Join lines (cursor stays)' })

-- move selected lines
map('v', 'J', ":m '>+1<CR>gv=gv", { desc = 'Move selection down' })
map('v', 'K', ":m '<-2<CR>gv=gv", { desc = 'Move selection up' })

-- paste without overwriting the unnamed register
map('x', '<leader>p', '"_dP', { desc = '[P]aste without yanking' })

map('i', 'jj', '<Esc>')

-- replace the word under the cursor in the whole buffer
map('n', '<leader>r', [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = '[R]eplace word in buffer' })

-- tabs
map('n', '<C-t>', '<cmd>tabnew<CR>', { desc = 'New tab' })
map('n', '<leader>w', '<cmd>tabclose<CR>', { desc = 'Close tab' })
