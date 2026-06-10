local add = vim.pack.add
local now, now_if_args, later = Config.now, Config.now_if_args, Config.later


-- Step one ===================================================================
-- Use custom Kanagawa colorscheme.
now(function()
    add({"https://github.com/rebelot/kanagawa.nvim"})

    require('kanagawa').setup({
      colors = {
        theme = {
          wave = {
            ui = {
              bg_m3      = "#0d0c0c",
              bg_m2      = "#12120f",
              bg_m1      = "#1D1C19",
              bg         = "#181616",
              bg_p1      = "#282727",
              bg_p2      = "#393836",
            }
          },
          all = {
            ui = {
              bg_gutter = "none"
            }
          }
        }
      },
      overrides = function(colors)
        return {
          SnacksIndent = { fg = colors.palette.sumiInk5, italic = true },
        }
      end,
    })
    vim.cmd[[colorscheme kanagawa-wave]]
end)

-- Make the Neovim statusline appear on the same line as the Tmux statusline.
now(function()
  add({"https://github.com/vimpostor/vim-tpipeline"})
  local update_statusline = vim.schedule_wrap(function(data)
    vim.fn["tpipeline#update"]()
  end)
  local gr = vim.api.nvim_create_augroup("MiniStatusline", { clear = false })

  vim.api.nvim_create_autocmd("RecordingEnter", { callback = update_statusline, group = gr })
  vim.api.nvim_create_autocmd("RecordingLeave", { callback = update_statusline, group = gr })
  vim.api.nvim_create_autocmd("DiagnosticChanged", { callback = update_statusline, group = gr })
  vim.g.tpipeline_autoembed = 0
end)

-- Step one or two ============================================================

-- Step two ===================================================================
-- Use Snacks for lazygit popup.
later(function()
  add({'https://github.com/folke/snacks.nvim'})
  require('snacks').setup({
    lazygit = { enabled = true }
  })
end)



