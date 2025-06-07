return {
  "echasnovski/mini.statusline",
  version = "*",
  enabled = true,
  opts = function()
    local TRUNCATE = math.huge
    -- stylua: ignore start
    vim.api.nvim_set_hl(0, 'MiniStatuslineModeNormalAlt',  {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeNormal"}).bg})
    vim.api.nvim_set_hl(0, 'MiniStatuslineModeInsertAlt',  {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeInsert"}).bg})
    vim.api.nvim_set_hl(0, 'MiniStatuslineModeVisualAlt',  {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeVisual"}).bg})
    vim.api.nvim_set_hl(0, 'MiniStatuslineModeReplaceAlt', {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeReplace"}).bg})
    vim.api.nvim_set_hl(0, 'MiniStatuslineModeCommandAlt', {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeCommand"}).bg})
    vim.api.nvim_set_hl(0, 'MiniStatuslineModeOtherAlt',   {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeOther"}).bg})
    -- stylua: ignore end

    local section_filename = function()
      local ft = vim.bo.filetype
      local default = { "%f%{&modified?'':''}%{&readonly?' 󰌾':''}", "MiniStatuslineFilename" }
      local cases = {
        trouble = { "󰙅", "DiagnosticError" },
        snacks_picker_list = { "" },
        snacks_picker_input = { "" },
        minifiles = {
          " " .. (string.match(vim.fn.expand("%f"), "//[^/]+/(.+)") or ""):gsub("^" .. vim.env.HOME, "~"),
        },
      }
      local pair = cases[ft] or default
      return pair[1], pair[2] or "MiniStatuslineFilename"
    end

    return {
      content = {
        active = function()
          -- stylua: ignore start
          local mode, mode_hl   = MiniStatusline.section_mode({ trunc_width = TRUNCATE })
          local git             = MiniStatusline.section_git({ trunc_width = 40, icon = '' })
          local diff            = MiniStatusline.section_diff({ trunc_width = 75 })
          local diagnostics     = MiniStatusline.section_diagnostics({ trunc_width = 75 })
          local lsp             = MiniStatusline.section_lsp({ trunc_width = 75 })
          local fname, fname_hl = section_filename()
          local fileinfo        = MiniStatusline.section_fileinfo({ trunc_width = 120 })
          local location        = MiniStatusline.section_location({ trunc_width = 75 })
          local search          = MiniStatusline.section_searchcount({ trunc_width = 75 })
          -- stylua: ignore end

          local mode_alt_hl = mode_hl .. "Alt"

          return MiniStatusline.combine_groups({
            { hl = mode_hl, strings = { mode } },
            -- { hl = 'MiniStatuslineDevinfo',  strings = { git } },
            { hl = mode_alt_hl, strings = { git } },
            -- { hl = 'MiniStatuslineDevinfo',  strings = { git, diff, diagnostics, lsp } },
            -- '%<', -- Mark general truncate point
            { hl = fname_hl, strings = { fname } },
            -- '%=', -- End left alignment
            -- { hl = 'MiniStatuslineFileinfo', strings = { fileinfo } },
            -- { hl = mode_hl,                  strings = { search, location } },
          })
        end,
      },
    }
  end,
}
