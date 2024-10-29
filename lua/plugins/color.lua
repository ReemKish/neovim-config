return {
  {
    "navarasu/onedark.nvim",
    lazy = false, -- make sure we load this during startup
    priority = 1000, -- make sure to load this before all the other start plugins
    opts = { transparent = false },
  },

  {
    "sainnhe/sonokai",
    lazy = false, -- make sure we load this during startup
    priority = 1000, -- make sure to load this before all the other start plugins
    opts = {},
    config = function() vim.cmd [[color sonokai]] end,
  },
  {
    "folke/tokyonight.nvim",
    lazy = false, -- make sure we load this during startup
    priority = 1000, -- make sure to load this before all the other start plugins
    opts = {},
    -- config = function() vim.cmd [[color tokyonight]] end,
  },
  {
    "echasnovski/mini.colors",
    opts = {}
  },
}
