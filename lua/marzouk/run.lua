-- Floating terminal + :Run, both built on snacks.nvim's terminal (already installed for the dashboard).

local float = { position = 'float', width = 0.85, height = 0.85, border = 'rounded' }

-- One floating terminal, reused everywhere (same buffer in every tab, never duplicated).
-- Closing the float only hides it: the shell keeps running and comes back with all its history.
-- Typing `exit` in the shell really closes it; the next open starts a fresh one.
local function term(cmd, toggle)
  cmd = (cmd and cmd ~= '') and cmd or nil
  local t = Snacks.terminal.get(cmd, { win = float })
  local in_this_tab = t:win_valid() and vim.api.nvim_win_get_tabpage(t.win) == vim.api.nvim_get_current_tabpage()
  if toggle and in_this_tab then return t:hide() end
  if t:win_valid() and not in_this_tab then t:hide() end -- it is open in another tab: move it here
  t:show():focus()
end

vim.api.nvim_create_user_command('Term', function(o) term(o.args) end, { nargs = '*', complete = 'shellcmd', desc = 'Floating terminal' })
-- make `:term` and `:terminal` (typed at the start of the command line) open the floating terminal
for _, name in ipairs { 'term', 'terminal' } do
  vim.cmd(([[cnoreabbrev <expr> %s (getcmdtype() ==# ':' && getcmdline() ==# '%s') ? 'Term' : '%s']]):format(name, name, name))
end

vim.keymap.set('n', '<leader>tt', function() term(nil, true) end, { desc = '[T]oggle [T]erminal' })

-- How to run each filetype. `f` = shell-escaped file path, `out` = temp binary path for compiled languages.
local runners = {
  python = function(f) return 'python3 ' .. f end,
  javascript = function(f) return 'node ' .. f end,
  lua = function(f) return 'nvim -l ' .. f end,
  sh = function(f) return 'bash ' .. f end,
  php = function(f) return 'php ' .. f end,
  java = function(f) return 'java ' .. f end, -- single-file source launch
  c = function(f, out) return ('gcc %s -o %s && %s'):format(f, out, out) end,
  cpp = function(f, out) return ('g++ %s -o %s && %s'):format(f, out, out) end,
}

local function run()
  local ft = vim.bo.filetype
  -- inside a Maven project, Java files run through Maven (handles packages and dependencies)
  if ft == 'java' and require('marzouk.maven').root() then return require('marzouk.maven').run_current() end
  local runner = runners[ft]
  if not runner then return vim.notify('Run: no runner for filetype "' .. ft .. '"', vim.log.levels.WARN) end
  if vim.api.nvim_buf_get_name(0) == '' then return vim.notify('Run: save the file first', vim.log.levels.WARN) end

  vim.cmd 'silent! update' -- save if modified

  local file = vim.fn.expand '%:p'
  local out = vim.fn.tempname()
  local cmd = runner(vim.fn.shellescape(file), vim.fn.shellescape(out))

  -- Keep the window open after the program ends so the output stays readable. Press q (normal mode) to close.
  Snacks.terminal.open(cmd, {
    cwd = vim.fn.expand '%:p:h',
    auto_close = false,
    interactive = false,
    win = float,
  })
end

vim.api.nvim_create_user_command('Run', run, { desc = 'Run the current file based on its filetype' })
vim.keymap.set('n', '<leader>R', run, { desc = '[R]un current file' })
