return {
  "echasnovski/mini.diff",
  opts = function()
    local icons = require("util.icons")
    return {
      view = {
        style = "sign",
        signs = {
          add = icons.ui.BoldLineMiddle,
          change = icons.ui.BoldLineDashedMiddle,
          delete = icons.ui.TriangleShortArrowRight,
        },
        priority = 50,
      },
    }
  end,
  dependencies = { "folke/snacks.nvim" },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        Snacks.toggle({
          name = "Diff Overlay",
          get = function() return (MiniDiff.get_buf_data() or {}).overlay end,
          set = function(state)
            MiniDiff.toggle_overlay()
          end,
        }):map("<leader>uo")
      end
    })

    local format_summary = function(data)
      local summary = vim.b[data.buf].minidiff_summary
      if summary ~= nil then
        local t = {}
        if summary.add > 0 then table.insert(t, '+' .. summary.add) end
        if summary.change > 0 then table.insert(t, '~' .. summary.change) end
        if summary.delete > 0 then table.insert(t, '-' .. summary.delete) end
        vim.b[data.buf].minidiff_summary_string = table.concat(t, ' ')
      end
    end
    local au_opts = { pattern = 'MiniDiffUpdated', callback = format_summary }
    vim.api.nvim_create_autocmd('User', au_opts)
  end,
}
