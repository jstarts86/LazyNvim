local M = {}

local palettes = {
  light = {
    base00 = "#ffffff",
    base01 = "#ffffff",
    base02 = "#f6f6f6",
    base03 = "#000000",
    base04 = "#000000",
    base05 = "#000000",
    base06 = "#000000",
    base07 = "#000000",
    base08 = "#e9152d",
    base09 = "#c54017",
    base0A = "#a16a00",
    base0B = "#008932",
    base0C = "#007eae",
    base0D = "#1e6ef4",
    base0E = "#b02fc2",
    base0F = "#d1041b",
    bg = "#ffffff",
    surface = "#ffffff",
    text = "#000000",
    accent = "#0040dd",
    secondary = "#6178b1",
    tertiary = "#9d00dd",
    error = "#e9152d",
    red = "#e9152d",
    green = "#008932",
    yellow = "#a16a00",
    blue = "#1e6ef4",
    magenta = "#b02fc2",
    cyan = "#007eae",
  },
  dark = {
    base00 = "#202020",
    base01 = "#202020",
    base02 = "#282828",
    base03 = "#ffffff",
    base04 = "#ffffff",
    base05 = "#ffffff",
    base06 = "#ffffff",
    base07 = "#ffffff",
    base08 = "#ff6165",
    base09 = "#ffa054",
    base0A = "#fedf43",
    base0B = "#4ad968",
    base0C = "#6dd9ff",
    base0D = "#5cb8ff",
    base0E = "#ea8dff",
    base0F = "#ff8a8d",
    bg = "#202020",
    surface = "#202020",
    text = "#ffffff",
    accent = "#1774da",
    secondary = "#82acda",
    tertiary = "#b174e9",
    error = "#ff6165",
    red = "#ff6165",
    green = "#4ad968",
    yellow = "#fedf43",
    blue = "#5cb8ff",
    magenta = "#ea8dff",
    cyan = "#6dd9ff",
  },
}

local state = _G.omniwm_state or {}
_G.omniwm_state = state

local see_through = {
  "Normal", "NormalNC", "SignColumn", "EndOfBuffer", "LineNr", "FoldColumn",
  "CursorLineNr", "CursorLineSign", "CursorLineFold",
}

local function picker_highlights(c)
  return {
    TelescopeNormal = { link = "NormalFloat" },
    TelescopeBorder = { link = "FloatBorder" },
    TelescopeTitle = { fg = c.bg, bg = c.base0D, bold = true },
    TelescopePromptPrefix = { fg = c.base0D },
    TelescopeSelection = { link = "CursorLine" },
    TelescopeMatching = { fg = c.base0A, bold = true },
    MiniPickNormal = { link = "NormalFloat" },
    MiniPickBorder = { link = "FloatBorder" },
    MiniPickBorderText = { fg = c.base0D, bold = true },
    MiniPickPrompt = { fg = c.base05 },
    MiniPickMatchCurrent = { link = "CursorLine" },
    MiniPickMatchRanges = { fg = c.base0A, bold = true },
  }
end

local function apply(opts)
  local background = vim.o.background
  local colors = palettes[background] or palettes.dark
  state.active = true
  state.background = background

  local scheme = {}
  for name, value in pairs(colors) do
    if name:match("^base0%x$") then
      scheme[name] = value
    end
  end
  local announced = false
  local watch = vim.api.nvim_create_autocmd("ColorScheme", {
    once = true,
    callback = function()
      announced = true
    end,
  })
  require("base16-colorscheme").setup(scheme)
  pcall(vim.api.nvim_del_autocmd, watch)
  if vim.o.background ~= background then
    vim.o.background = background
  end

  for group, spec in pairs(picker_highlights(colors)) do
    vim.api.nvim_set_hl(0, group, spec)
  end
  if opts.transparent then
    for _, group in ipairs(see_through) do
      local spec = vim.api.nvim_get_hl(0, { name = group, link = false })
      spec.bg, spec.ctermbg = nil, nil
      vim.api.nvim_set_hl(0, group, spec)
    end
  end

  vim.g.colors_name = "omniwm"
  if not announced then
    vim.api.nvim_exec_autocmds("ColorScheme", { pattern = "omniwm", modeline = false })
  end
  vim.api.nvim_exec_autocmds("User", { pattern = "OmniWMColors", modeline = false, data = vim.deepcopy(colors) })
end

function M.setup(opts)
  if state.busy then
    return
  end
  if opts ~= nil then
    state.opts = opts
  end
  state.busy = true
  local ok, problem = pcall(apply, state.opts or {})
  state.busy = false
  if not ok then
    error(problem, 0)
  end
end

local function reapply()
  if not state.active then
    return
  end
  local current = vim.g.colors_name
  if current ~= nil and current ~= "omniwm" then
    return
  end
  package.loaded["omniwm"] = nil
  local ok, omniwm = pcall(require, "omniwm")
  if ok then
    pcall(omniwm.setup)
  end
end

local events = vim.api.nvim_create_augroup("OmniWM", { clear = true })
vim.api.nvim_create_autocmd("Signal", { group = events, pattern = "SIGUSR1", callback = reapply })
vim.api.nvim_create_autocmd("OptionSet", {
  group = events,
  pattern = "background",
  callback = function()
    if state.background ~= vim.o.background then
      reapply()
    end
  end,
})

return M
