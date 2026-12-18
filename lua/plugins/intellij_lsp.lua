-- JetBrains/intellij-lsp.nvim — Java/Kotlin language server (default on).
--
-- Plain nvim -> intellij-server handles Java/Kotlin, jdtls and
-- kotlin_language_server stay off (see the nvim-jdtls spec in java.lua).
-- INTELLIJ_LSP=0 nvim -> plugin is disabled and the previous jdtls setup is
-- used instead.
--
-- Do not lazy-load on ft = { 'java', 'kotlin' }: the plugin has to run at
-- startup so it can import a project from its build file before a source file
-- is open. Custom plugins already default to lazy = false in config/lazy.lua.
local intellij = vim.env.INTELLIJ_LSP ~= "0"

local specs = {
  {
    "JetBrains/intellij-lsp.nvim",
    enabled = intellij,
    dependencies = { "mfussenegger/nvim-dap" }, -- already installed by the dap.core extra
    opts = {
      -- blink.cmp owns completion and <CR>; <C-\> is the manual signature trigger.
      autotrigger = false,
      word_triggers = false,
      enter_accepts_completion = false,
      completeopt = false,
      signature_help = false,

      -- Keep this config's editor/UI choices.
      colorscheme = false, -- rose-pine + auto-dark-mode
      folding = false, -- options.lua: foldmethod = "manual"
      document_highlight = false, -- editor.illuminate does this already

      -- Move maps off <leader> so code_runner <leader>rr, dap <leader>dt and
      -- neotest <leader>ts keep working. Maps live under <localleader> only in
      -- buffers the IntelliJ server serves.
      keymaps = { prefix = "<localleader>" },
    },
  },
}

if intellij then
  specs[#specs + 1] = {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        jdtls = { enabled = false },
        kotlin_language_server = { enabled = false },
      },
    },
  }
end

return specs
