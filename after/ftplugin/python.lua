-- Show line after desired maximum text width
vim.opt_local.textwidth = 119
vim.opt_local.colorcolumn = "+1"
vim.opt_local.expandtab = true
vim.opt_local.shiftwidth = 4
vim.opt_local.tabstop = 4
vim.opt_local.softtabstop = 4

-- Indentation
vim.g.pyindent_open_paren = "shiftwidth()"
vim.g.pyindent_continue = "shiftwidth()"

vim.api.nvim_buf_set_var(0, "disabled_codeactions", {
  "Ruff: Fix all auto--fixable problems",
  "Ruff: Organize imports",
})

vim.api.nvim_buf_set_var(0, "lightbulb_ignore_codeactions", {
  "Ruff: Fix all auto--fixable problems",
  "Ruff: Organize imports",
  "Disable for this line",
})

-- Keybindings
vim.keymap.set('i', '<M-i>', ' = ', { buffer = 0 })

-- ftplugin/python.lua
vim.api.nvim_create_autocmd("LspAttach", {
  buffer = 0,
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= "ruff" then return end
    vim.keymap.set("n", "<leader>co", Util.lsp.action["source.organizeImports"],
      { buffer = args.buf, desc = "Organize imports"
    })
    vim.keymap.set("n", "<leader>cF", Util.lsp.action["source.fixAll"],
      { buffer = args.buf, desc = "Fix all"
    })
  end,
})

-- mini.indentscope
vim.b.miniindentscope_config = { options = { border = 'top' } }
