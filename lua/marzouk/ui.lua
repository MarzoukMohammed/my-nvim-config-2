-- File explorer, autopairs and nicer cmdline/messages (carried over from the old config).
require 'kickstart.plugins.autopairs'
require 'kickstart.plugins.neo-tree'
vim.keymap.set('n', '<leader>e', '<Cmd>Neotree toggle<CR>', { desc = 'File [E]xplorer', silent = true })

vim.pack.add { gh 'MunifTanjim/nui.nvim', gh 'folke/noice.nvim' }
require('noice').setup {
  lsp = {
    override = {
      ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
      ['vim.lsp.util.stylize_markdown'] = true,
    },
  },
  presets = { bottom_search = true, command_palette = true, long_message_to_split = true, lsp_doc_border = true },
}
