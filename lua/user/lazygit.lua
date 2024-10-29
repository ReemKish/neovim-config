local M = {
  "kdheepak/lazygit.nvim",
  cmd = {
  "LazyGit",
  "LazyGitConfig",
  "LazyGitCurrentFile",
  "LazyGitFilter",
  "LazyGitFilterCurrentFile",
  },
  -- optional for floating window border decoration
  dependencies = {
      "nvim-lua/plenary.nvim",
  },
  -- setting the keybinding for LazyGit with 'keys' is recommended in
  -- order to load the plugin when the command is run for the first time
  keys = {
     { "<LEADER>lg", "<cmd>LazyGit<cr>", desc = "LazyGit" }
  },
  event = "VeryLazy"
}

function M.config()
  local wk = require "which-key"
  wk.register {
    ["<LEADER>gg"] = { "<cmd>LazyGit<CR>", "Lazygit" },
  }
end

return M
