local M = {
  "linrongbin16/gitlinker.nvim",
  dependencies = { { "nvim-lua/plenary.nvim" } },
  event = "VeryLazy",
}

function M.config()
  local wk = require "which-key"
  wk.register {
    ["<LEADER>gy"] = { "<cmd>GitLink!<cr>", "Git link" },
    ["<LEADER>gY"] = { "<cmd>GitLink blam<cr>", "Git link blame" },
  }

  require("gitlinker").setup {
    message = false,
    console_log = false,
  }
end

return M
