local map = function(mode, lhs, rhs, opts)
  opts = opts or { noremap = true, silent = true }
  vim.keymap.set(mode, lhs, rhs, opts)
end

local unmap = function(mode, lhs)
  vim.keymap.del(mode, lhs)
end


-- Clear search and stop snippet on escape
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd("noh")
  Util.cmp.actions.snippet_stop()
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })


-- Insert comments above/below/at end of line.
map("n", "gcO", function() Util.edit.insert_comment("O") end, { desc = "Add Comment Above"})
map("n", "gco", function() Util.edit.insert_comment("o") end, { desc = "Add Comment Below"})
map("n", "gcA", function() Util.edit.insert_comment("A  ") end, { desc = "Add Comment To Line"})

-- Unmap default LSP keymappings (:h grr)
unmap("n", "grr")
unmap("n", "gra")
unmap("n", "gri")
unmap("n", "grn")

-- Traditional editor keymaps.
map({ "i", "x", "n", "s" }, "<C-s>", "<CMD>confirm write<CR>", { desc = "Save File" })

-- X shows diagnostics
map("n", "X", vim.diagnostic.open_float)

-- Stay in visual mode when readjusting indentation.
map("v", "<", "<gv")
map("v", ">", ">gv")

-- Don't override the yank register when pasting over selected text.
map("x", "p", [["_dP]])

-- Use H and L to go to start of/end of line.
map({ "n", "o", "x" }, "<s-h>", "^")
map({ "n", "o", "x" }, "<s-l>", "g_")
