return {
  {
    "folke/tokyonight.nvim",
    lazy = false, -- Load immediately on startup
    priority = 1000, -- Load before all other start plugins
    config = function()
      vim.cmd([[colorscheme tokyonight-night]])
    end,
  },
}