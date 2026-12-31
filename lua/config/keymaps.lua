-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
-- keymaps.lua

local map = vim.keymap.set
local keymap = vim.keymap
local opts = { noremap = true, silent = true }

-- Scroll the noice-rendered hover float without entering it. Returns the
-- native key when no noice float is open, so normal/insert behavior is
-- untouched (noice.nvim's documented recipe).
vim.keymap.set({ "n", "i", "s" }, "<c-f>", function()
  if not require("noice.lsp").scroll(4) then
    return "<c-f>"
  end
end, { silent = true, expr = true })

vim.keymap.set({ "n", "i", "s" }, "<c-b>", function()
  if not require("noice.lsp").scroll(-4) then
    return "<c-b>"
  end
end, { silent = true, expr = true })

-- Show LSP signature help on demand (auto-popup disabled in options.lua)
keymap.set({ "n", "i" }, "<C-\\>", function()
  vim.lsp.buf.signature_help()
end, { silent = true, desc = "Show signature help" })

keymap.set("v", "J", ":m '>+1<CR>gv=gv")
keymap.set("v", "K", ":m '<-2<CR>gv=gv")

keymap.set("i", "<c-y>", "<cmd>call augment#Accept()<cr>")

Snacks.toggle.option("showtabline", {
    off = 0, -- Tabline is off by default
    on = 2,  -- Enable tabline explicitly when toggled
    name = "mine Tabline"
}):map("<leader>uA")

-- Function to toggle the tabline
-- local function toggle_tabline()
--   if vim.o.showtabline == 0 then
--     vim.o.showtabline = 2  -- Always show tabline
--   else
--     vim.o.showtabline = 0  -- Never show tabline
--   end
-- end

-- Map the toggle function to a keybinding (e.g., <leader>bt)
-- map("n", "<leader>uA", toggle_tabline, { desc = "Toggle Tabline" })
-- keymap.set("n", "J", ":m '>+1<CR>gv=gv")
-- keymap.set("n", "K", ":m '<-2<CR>gv=gv")
--
-- Molten
-- keymap.set("n", "<leader>ri", ":MoltenInit<CR>", { silent = true, desc = "Initialize the plugin" })
-- keymap.set("n", "<leader>re", ":MoltenEvaluateOperator<CR>",{ silent = true, desc = "run operator selection" })
-- keymap.set("n", "<leader>rl", ":MoltenEvaluateLine<CR>", { silent = true, desc = "evaluate line" })
-- keymap.set("n", "<leader>rR", ":MoltenReevaluateCell<CR>", { silent = true, desc = "re-evaluate cell" })
-- keymap.set("v", "<leader>r", ":<C-u>MoltenEvaluateVisual<CR>gv", { silent = true, desc = "evaluate visual selection" })
-- keymap.set("n", "<leader>rd", ":MoltenDelete<CR>", { silent = true, desc = "molten delete cell" })
-- keymap.set("n", "<leader>rh", ":MoltenHideOutput<CR>", { silent = true, desc = "hide output" })
-- keymap.set("n", "<leader>ros", ":noautocmd MoltenEnterOutput<CR>", { silent = true, desc = "show/enter output" })
--
--
-- local runner = require("quarto.runner")
-- keymap.set("n", "<localleader>ra", runner.run_above, { desc = "run cell and above", silent = true })
-- keymap.set("n", "<localleader>rA", runner.run_all,   { desc = "run all cells", silent = true })
-- keymap.set("n", "<localleader>rl", runner.run_line,  { desc = "run line", silent = true })
-- keymap.set("n", "<localleader>rc", runner.run_cell,  { desc = "run cell", silent = true })
-- keymap.set("v", "<localleader>r",  runner.run_range, { desc = "run visual range", silent = true })
-- keymap.set("n", "<localleader>RA", function()
--   runner.run_all(true)
-- end, { desc = "run all cells of all languages", silent = true })
-- Toggle between light and dark modes
vim.keymap.set("n", "<leader>tb", function()
  if vim.o.background == "dark" then
    vim.o.background = "light"
  else
    vim.o.background = "dark"
  end
  print("Background set to: " .. vim.o.background)
end, { desc = "Toggle background (light/dark)" })

-- Rex pane navigation, vim-tmux-navigator style.
-- Inside a Rex terminal (REX_BLOCK set; older builds export REX_SESSION) and
-- outside tmux: ctrl+h/j/k/l moves between nvim splits and, at nvim's outer
-- edge, hands the key to Rex so focus leaves nvim for the neighbouring pane.
-- Rex's own ctrl+hjkl binding lets the key through untouched whenever nvim is
-- the pane's foreground program.
-- Guarded so the same config keeps working under tmux / a plain terminal.
-- Keep this here, not in a plugin spec: LazyVim maps <C-h/j/k/l> on VeryLazy
-- and would overwrite it.
-- The Herdr desktop app works the same way: its terminals have
-- HC_TERMINAL_SOCKET, its ctrl+hjkl (mods/nav-history in chezmoi's
-- dot_config/herdr-app) hands the key to nvim, and at the edge nvim asks the
-- app to move with `herdr-app do pane.go`. herdr-app is Mac-only, so in a space
-- on the Spark the keys just move between nvim splits.
local in_rex = (vim.env.REX_BLOCK or vim.env.REX_SESSION) ~= nil
local in_herdr_app = vim.env.HC_TERMINAL_SOCKET ~= nil and vim.fn.executable("herdr-app") == 1
if (in_rex or in_herdr_app) and vim.env.TMUX == nil then
  local function rex_navigate(wincmd, direction)
    return function()
      local win = vim.api.nvim_get_current_win()
      vim.cmd.wincmd(wincmd)
      if vim.api.nvim_get_current_win() == win then
        if in_rex then
          vim.system({ "rex", "focus", direction })
        else
          vim.system({ "herdr-app", "do", "pane.go", "--direction", direction })
        end
      end
    end
  end
  vim.keymap.set("n", "<C-h>", rex_navigate("h", "left"), { desc = "Go to left window/pane" })
  vim.keymap.set("n", "<C-j>", rex_navigate("j", "down"), { desc = "Go to down window/pane" })
  vim.keymap.set("n", "<C-k>", rex_navigate("k", "up"), { desc = "Go to up window/pane" })
  vim.keymap.set("n", "<C-l>", rex_navigate("l", "right"), { desc = "Go to right window/pane" })
end

-- keymap.set("n", "<leader>ip", function()
--   local venv = os.getenv("VIRTUAL_ENV") or os.getenv("CONDA_PREFIX")
--   if venv ~= nil then
--     venv = string.match(venv, "/.+/(.+)")
--     vim.cmd(("MoltenInit %s"):format(venv))
--   else
--     vim.cmd("MoltenInit python3")
--   end
-- end, { desc = "Initialize Molten for python3", silent = true })
