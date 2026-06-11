vim.bo.textwidth = 119

vim.api.nvim_buf_set_var(0, "lightbulb_ignore_codeactions", {
  "Add using%-declaration for .* and remove qualifier",
})
