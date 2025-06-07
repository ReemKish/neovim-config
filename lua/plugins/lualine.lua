return {
  "nvim-lualine/lualine.nvim",
  init = function()
    vim.g.lualine_laststatus = vim.o.laststatus
    if vim.fn.argc(-1) > 0 then
      -- set an empty statusline till lualine loads
      vim.o.statusline = " "
    else
      -- hide the statusline on the starter page
      vim.o.laststatus = 0
    end
  end,
  opts = function()
    local icons = Util.icons
    local theme = require('lualine.themes.auto')
    theme.normal.c = {fg = "lightgray", bg = "#181616"}
    vim.o.laststatus = vim.g.lualine_laststatus

    local opts = {
      options = {
        theme = theme,
        globalstatus = vim.o.laststatus == 3,
        disabled_filetypes = { statusline = { "dashboard", "alpha", "ministarter", "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { Util.lualine.mode({format = "short"}) },
        lualine_b = { "branch" },

        lualine_c = {
          {
            "diagnostics",
            symbols = {
              error = icons.diagnostics.Error,
              warn = icons.diagnostics.Warn,
              info = icons.diagnostics.Info,
              hint = icons.diagnostics.Hint,
            },
          },
          { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
          { Util.lualine.pretty_path() },
        },
        lualine_x = {},
        lualine_y = {
          { "progress", separator = " ", padding = { left = 1, right = 0 } },
          { "location", padding = { left = 0, right = 1 } },
        },
        lualine_z = { "datetime" },
      },
    }

    -- -- do not add trouble symbols if aerial is enabled
    -- -- And allow it to be overriden for some buffer types (see autocmds)
    -- local trouble = require("trouble")
    -- local symbols = trouble.statusline({
    --   mode = "symbols",
    --   groups = {},
    --   title = false,
    --   filter = { range = true },
    --   format = "{kind_icon}{symbol.name:Normal}",
    --   hl_group = "lualine_c_normal",
    -- })
    -- table.insert(opts.sections.lualine_c, {
    --   symbols and symbols.get,
    --   cond = function()
    --     return vim.b.trouble_lualine ~= false and symbols.has()
    --   end,
    -- })

    return opts
  end
}
