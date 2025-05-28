local M = {}
local cmp = require('util.cmp')
local edit = require('util.edit')
local icons = require('util.icons')
local lsp = require('util.lsp')

M = {
  cmp = cmp,
  edit = edit,
  icons = icons,
  lsp = lsp,
}

return M
