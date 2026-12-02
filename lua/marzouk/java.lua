-- Java via nvim-jdtls. Called from ftplugin/java.lua for every Java buffer.
-- Needs a JDK 21+ on PATH/JAVA_HOME to *run* jdtls (your projects can target older JDKs).
vim.pack.add { gh 'mfussenegger/nvim-jdtls' }

local M = {}
local mason = vim.fn.stdpath 'data' .. '/mason'
local root_markers = { 'gradlew', 'mvnw', 'settings.gradle', 'settings.gradle.kts', 'pom.xml', 'build.gradle', 'build.gradle.kts', '.git' }

--- jars for debugging / running tests, only if installed through mason
local function bundles()
  local jars = {}
  vim.list_extend(jars, vim.fn.glob(mason .. '/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar', false, true))
  local skip = { 'com.microsoft.java.test.runner-jar-with-dependencies.jar', 'jacocoagent.jar' }
  for _, jar in ipairs(vim.fn.glob(mason .. '/packages/java-test/extension/server/*.jar', false, true)) do
    if not vim.tbl_contains(skip, vim.fs.basename(jar)) then table.insert(jars, jar) end
  end
  return jars
end

local function on_attach(_, buf)
  local jdtls = require 'jdtls'
  local function map(mode, lhs, rhs, desc) vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = 'Java: ' .. desc }) end
  require('which-key').add { { '<leader>j', group = '[J]ava', buffer = buf, mode = { 'n', 'v' } } }

  map('n', '<leader>jo', jdtls.organize_imports, '[O]rganize imports')
  map('n', '<leader>jv', jdtls.extract_variable, 'Extract [V]ariable')
  map('v', '<leader>jv', function() jdtls.extract_variable(true) end, 'Extract [V]ariable')
  map('n', '<leader>jc', jdtls.extract_constant, 'Extract [C]onstant')
  map('v', '<leader>jm', function() jdtls.extract_method(true) end, 'Extract [M]ethod')
  map('n', '<leader>jt', jdtls.test_nearest_method, '[T]est nearest method')
  map('n', '<leader>jT', jdtls.test_class, '[T]est class')

  if #bundles() > 0 then
    jdtls.setup_dap { hotcodereplace = 'auto' }
    require('jdtls.dap').setup_dap_main_class_configs()
  end
end

function M.start()
  local launcher = mason .. '/bin/jdtls'
  if vim.fn.executable(launcher) == 0 then
    return vim.notify('jdtls is not installed yet. Run :Mason (it should install on first start) and reopen the file.', vim.log.levels.WARN)
  end

  -- vim.fs.root never returns nil here: single files outside any project fall back to their folder
  local root = vim.fs.root(0, root_markers) or vim.fs.dirname(vim.api.nvim_buf_get_name(0))
  -- one workspace per project, otherwise jdtls mixes projects up
  local workspace = vim.fn.stdpath 'cache' .. '/jdtls/' .. vim.fs.basename(root) .. '-' .. vim.fn.sha256(root):sub(1, 8)

  local cmd = { launcher, '-data', workspace }
  local lombok = mason .. '/packages/jdtls/lombok.jar'
  if vim.uv.fs_stat(lombok) then table.insert(cmd, '--jvm-arg=-javaagent:' .. lombok) end

  local jdtls = require 'jdtls'
  local capabilities = vim.tbl_deep_extend('force', vim.lsp.protocol.make_client_capabilities(), require('blink.cmp').get_lsp_capabilities())
  local init_options = { bundles = bundles(), extendedClientCapabilities = jdtls.extendedClientCapabilities }
  init_options.extendedClientCapabilities.resolveAdditionalTextEditsSupport = true

  jdtls.start_or_attach {
    cmd = cmd,
    root_dir = root,
    capabilities = capabilities,
    init_options = init_options,
    on_attach = on_attach,
    settings = {
      java = {
        configuration = { updateBuildConfiguration = 'automatic' },
        signatureHelp = { enabled = true },
        contentProvider = { preferred = 'fernflower' },
        completion = {
          favoriteStaticMembers = { 'org.junit.jupiter.api.Assertions.*', 'java.util.Objects.requireNonNull', 'org.mockito.Mockito.*' },
        },
        sources = { organizeImports = { starThreshold = 9999, staticStarThreshold = 9999 } },
      },
    },
  }
end

return M
