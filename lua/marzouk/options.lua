-- Only what differs from kickstart's defaults.
vim.o.relativenumber = true
vim.o.scrolloff = 15
vim.opt.listchars = { tab = '⮞ ', trail = '·', nbsp = '␣' }

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'php',
  callback = function() vim.bo.commentstring = '// %s' end,
})
