-- Start screen (same idea as LazyVim): header, quick actions, recent projects, recent files.
vim.pack.add { gh 'folke/snacks.nvim' }

local function tb() return require 'telescope.builtin' end

require('snacks').setup {
  dashboard = {
    preset = {
      keys = {
        { icon = ' ', key = 'f', desc = 'Find File', action = function() tb().find_files() end },
        { icon = ' ', key = 'n', desc = 'New File', action = ':ene | startinsert' },
        { icon = ' ', key = 'g', desc = 'Find Text', action = function() tb().live_grep() end },
        { icon = ' ', key = 'r', desc = 'Recent Files', action = function() tb().oldfiles() end },
        { icon = ' ', key = 'p', desc = 'Projects', action = function() Snacks.picker.projects() end },
        { icon = ' ', key = 'c', desc = 'Config', action = function() tb().find_files { cwd = vim.fn.stdpath 'config' } end },
        { icon = ' ', key = 'u', desc = 'Update Plugins', action = ':lua vim.pack.update()' },
        { icon = ' ', key = 'q', desc = 'Quit', action = ':qa' },
      },
    },
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
      {
        icon = ' ',
        title = 'Recent Projects',
        section = 'projects',
        indent = 2,
        padding = 1,
        limit = 8,
        -- cd into the project and open the file finder there
        action = function(dir)
          vim.fn.chdir(dir)
          tb().find_files { cwd = dir }
        end,
      },
      { icon = ' ', title = 'Recent Files', section = 'recent_files', indent = 2, padding = 1, limit = 5 },
    },
  },
  -- Only the project picker is used from snacks; everything else stays telescope.
  picker = { enabled = true, ui_select = false },
  notifier = { enabled = true },
}

vim.keymap.set('n', '<leader>sp', function() Snacks.picker.projects() end, { desc = '[S]earch [P]rojects' })
vim.keymap.set('n', '<leader>ud', function() Snacks.dashboard() end, { desc = 'Open [D]ashboard' })
