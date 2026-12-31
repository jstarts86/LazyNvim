-- Toggle the markdown-preview.nvim browser preview for this buffer.
-- auto_close: close the preview when you switch to another buffer (<leader>mP),
-- or keep it open in the browser (<leader>mp). The plugin reads g:mkdp_auto_close
-- when a preview opens, so set it right before toggling. Pressing the other key
-- while a preview is open switches its mode by reopening it.
local function preview(auto_close)
  return function()
    local open = vim.b.MarkdownPreviewToggleBool == 1
    local same_mode = vim.b.mdp_auto_close == auto_close
    if open and same_mode then
      vim.cmd("MarkdownPreviewToggle")
      return
    end
    if open then
      vim.cmd("MarkdownPreviewToggle")
    end
    vim.g.mkdp_auto_close = auto_close and 1 or 0
    vim.b.mdp_auto_close = auto_close
    vim.cmd("MarkdownPreviewToggle")
  end
end

return {
  -- Markdown preview: sammaji's maintained fork of iamcco/markdown-preview.nvim
  -- (same commands and g:mkdp_* options). LazyVim's lang.markdown extra adds the
  -- original, so turn that off. Both repos have the same name, hence `name`.
  { "iamcco/markdown-preview.nvim", enabled = false },
  {
    "sammaji/markdown-preview.nvim",
    name = "markdown-preview-sammaji.nvim",
    main = "markdown-preview",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    -- Wide, centered layout and table styles
    opts = { theme_css = vim.fn.stdpath("config") .. "/mkdp-theme.css" },
    keys = {
      { "<leader>mP", preview(true), ft = "markdown", desc = "Markdown preview (closes on buffer switch)" },
      { "<leader>mp", preview(false), ft = "markdown", desc = "Markdown preview (stays open)" },
    },
  },
  -- Disabled: vellum.nvim (was <leader>mP). Set enabled = true and restore the keys line to bring it back.
  {
    "blackhat-7/vellum.nvim",
    enabled = false,
    ft = "markdown",
    config = function(_, opts)
      local vellum = require("vellum")
      vellum.setup(opts)

      -- vellum only turns on images when it sees kitty/Ghostty markers in the
      -- environment. Rex is built on libghostty and supports the same kitty
      -- graphics protocol (unicode placeholders included), so enable it there.
      if vim.env.TERM_PROGRAM == "rex" then
        require("vellum.image").supported = true
      end
      local real_open = vellum.open
      vellum.open = function()
        real_open()
        for _, au in ipairs(vim.api.nvim_get_autocmds({ group = "vellum", event = "BufHidden" })) do
          vim.api.nvim_del_autocmd(au.id)
        end
      end
    end,
  },
  -- {
  --   "brianhuster/live-preview.nvim",
  --   dependencies = {
  --     -- You can choose one of the following pickers
  --     "folke/snacks.nvim",
  --   },
  --   ft = "markdown",
  --   keys = { { "<leader>mp", "<cmd>LivePreview start<cr>", desc = "Markdown preview", ft = "markdown" } },
  -- },
}
