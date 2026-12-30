 local M = {}

function M.setup()
  require('base16-colorscheme').setup({
    base00 = '#181216',
    base01 = '#241e22',
    base02 = '#2f282c',
    base03 = '#9b8d94',
    base04 = '#d2c2ca',
    base05 = '#ecdfe5',
    base06 = '#ecdfe5',
    base07 = '#ecdfe5',
    base08 = '#ffb4ab',
    base09 = '#f5b9a3',
    base0A = '#dcbed0',
    base0B = '#f5b2e1',
    base0C = '#f5b9a3',
    base0D = '#f5b2e1',
    base0E = '#dcbed0',
    base0F = '#f9daed',
  })

  local hi = function(group, opts)
    vim.api.nvim_set_hl(0, group, opts)
  end

  -- telescope.nvim
  hi('TelescopeNormal',         { fg = '#ecdfe5',          bg = '#181216' })
  hi('TelescopeBorder',         { fg = '#9b8d94',             bg = '#181216' })
  hi('TelescopePromptNormal',   { fg = '#ecdfe5',          bg = '#181216' })
  hi('TelescopePromptBorder',   { fg = '#9b8d94',             bg = '#181216' })
  hi('TelescopePromptPrefix',   { fg = '#f5b2e1',             bg = '#181216' })
  hi('TelescopePromptCounter',  { fg = '#d2c2ca',  bg = '#181216' })
  hi('TelescopePromptTitle',    { fg = '#181216',             bg = '#f5b2e1' })
  hi('TelescopePreviewTitle',   { fg = '#181216',             bg = '#dcbed0' })
  hi('TelescopeResultsTitle',   { fg = '#181216',             bg = '#f5b9a3' })
  hi('TelescopeSelection',      { fg = '#ecdfe5',          bg = '#2f282c' })
  hi('TelescopeSelectionCaret', { fg = '#f5b2e1',             bg = '#2f282c' })
  hi('TelescopeMatching',       { fg = '#f5b2e1',             bold = true })

  -- mini.pick
  hi('MiniPickNormal',         { fg = '#ecdfe5',          bg = '#181216' })
  hi('MiniPickBorder',         { fg = '#9b8d94',             bg = '#181216' })
  hi('MiniPickPrompt',   { fg = '#ecdfe5',          bg = '#181216' })
  hi('MiniPickPromptPrefix',   { fg = '#f5b2e1',             bg = '#181216' })
  hi('MiniPickBorderText',    { fg = '#181216',             bg = '#f5b2e1' })
  hi('MiniPickMatchCurrent',      { fg = '#ecdfe5',          bg = '#2f282c' })
  hi('MiniPickPromptCaret', { fg = '#f5b2e1',             bg = '#2f282c' })
  hi('MiniPickMatchRanges',       { fg = '#f5b2e1',             bold = true })
end

-- Register a signal handler for SIGUSR1 (matugen updates).
-- The handler re-requires this module, which re-runs the code below, so the
-- previous handle is stopped first; otherwise handlers double on every signal.
if _G.__matugen_signal then
  _G.__matugen_signal:stop()
  _G.__matugen_signal:close()
end

local signal = vim.uv.new_signal()
_G.__matugen_signal = signal
signal:start(
  'sigusr1',
  vim.schedule_wrap(function()
    package.loaded['matugen'] = nil
    require('matugen').setup()
  end)
)

return M
