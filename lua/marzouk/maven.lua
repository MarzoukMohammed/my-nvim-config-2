-- Maven helpers: :NewMavenProject, :Mvn, and running the current class (used by :Run / <leader>R).
-- Everything runs in the same floating style terminal as :Run so you can read the output.

local M = {}
local float = { position = 'float', width = 0.85, height = 0.85, border = 'rounded' }

--- nearest folder (upwards) that contains a pom.xml
function M.root() return vim.fs.root(0, 'pom.xml') end

--- `./mvnw` if the project ships the wrapper, otherwise the system `mvn`
local function mvn_cmd(root)
  if root and vim.uv.fs_stat(root .. '/mvnw') then return './mvnw' end
  return 'mvn'
end

-- :Mvn <goals> ---------------------------------------------------------------------------------------------------
vim.api.nvim_create_user_command('Mvn', function(o)
  local root = M.root()
  if not root then return vim.notify('Mvn: no pom.xml found above this file', vim.log.levels.WARN) end
  vim.cmd 'silent! wall' -- save everything first, Maven builds from disk
  Snacks.terminal.open(mvn_cmd(root) .. ' ' .. o.args, { cwd = root, auto_close = false, interactive = false, win = float })
end, {
  nargs = '+',
  desc = 'Run Maven in the project root',
  complete = function() return { 'clean', 'compile', 'test', 'package', 'verify', 'install', 'clean package', 'clean install', 'dependency:tree' } end,
})

-- run the class of the current file ----------------------------------------------------------------------------
function M.run_current()
  local root = M.root()
  local pkg
  for _, line in ipairs(vim.api.nvim_buf_get_lines(0, 0, 40, false)) do
    pkg = line:match '^%s*package%s+([%w_.]+)%s*;'
    if pkg then break end
  end
  local class = vim.fn.expand '%:t:r'
  local fqcn = pkg and (pkg .. '.' .. class) or class
  vim.cmd 'silent! wall'
  -- exec:java is resolved by Maven itself, nothing needs to be added to the pom
  Snacks.terminal.open(
    ('%s -q compile exec:java -Dexec.mainClass=%s'):format(mvn_cmd(root), vim.fn.shellescape(fqcn)),
    { cwd = root, auto_close = false, interactive = false, win = float }
  )
end

-- :NewMavenProject ---------------------------------------------------------------------------------------------
--- put the chosen Java version in the generated pom
local function set_java_version(pom, version)
  local f = io.open(pom, 'r')
  if not f then return end
  local text = f:read '*a'
  f:close()
  local n_total = 0
  for _, key in ipairs { 'maven.compiler.source', 'maven.compiler.target', 'maven.compiler.release' } do
    local n
    text, n = text:gsub('(<' .. key:gsub('%.', '%%.') .. '>)[^<]*(</' .. key:gsub('%.', '%%.') .. '>)', '%1' .. version .. '%2')
    n_total = n_total + n
  end
  if n_total == 0 then -- template has no compiler properties: add one
    text = text:gsub('(<properties>)', '%1\n    <maven.compiler.release>' .. version .. '</maven.compiler.release>', 1)
  end
  f = io.open(pom, 'w')
  if f then
    f:write(text)
    f:close()
  end
end

local function ask(prompt, default, cb)
  vim.ui.input({ prompt = prompt, default = default }, function(v)
    if v and vim.trim(v) ~= '' then cb(vim.trim(v)) end
  end)
end

vim.api.nvim_create_user_command('NewMavenProject', function()
  if vim.fn.executable 'mvn' == 0 then return vim.notify('NewMavenProject: `mvn` is not installed or not in PATH', vim.log.levels.ERROR) end
  ask('Group ID (e.g. com.example): ', nil, function(group)
    ask('Artifact ID (e.g. my-app): ', nil, function(artifact)
      ask('Java version: ', '21', function(java)
        ask('Create in folder: ', vim.fn.getcwd(), function(parent)
          parent = vim.fn.fnamemodify(vim.fn.expand(parent), ':p'):gsub('/$', '')
          vim.fn.mkdir(parent, 'p')
          local project = parent .. '/' .. artifact
          if vim.uv.fs_stat(project) then return vim.notify('NewMavenProject: ' .. project .. ' already exists', vim.log.levels.ERROR) end

          local cmd = ('mvn -B archetype:generate -DgroupId=%s -DartifactId=%s -DarchetypeArtifactId=maven-archetype-quickstart -DarchetypeVersion=1.5 -DinteractiveMode=false'):format(
            vim.fn.shellescape(group),
            vim.fn.shellescape(artifact)
          )
          local term = Snacks.terminal.open(cmd, { cwd = parent, auto_close = false, interactive = false, win = float })
          -- on success: set the Java version, close the output, cd into the project and open it. On failure the output stays.
          term:on('TermClose', function()
            if vim.v.event.status ~= 0 then return vim.notify('Maven failed, see the terminal output', vim.log.levels.ERROR) end
            vim.schedule(function()
              set_java_version(project .. '/pom.xml', java)
              term:close()
              vim.cmd('cd ' .. vim.fn.fnameescape(project))
              local main = project .. '/src/main/java/' .. group:gsub('%.', '/') .. '/App.java'
              vim.cmd('edit ' .. vim.fn.fnameescape(vim.uv.fs_stat(main) and main or project .. '/pom.xml'))
              pcall(vim.cmd, 'Neotree show dir=' .. vim.fn.fnameescape(project))
              vim.notify('Created Maven project: ' .. artifact .. ' (Java ' .. java .. ')')
            end)
          end, { buf = true })
        end)
      end)
    end)
  end)
end, { desc = 'Create a new Maven project' })

return M
