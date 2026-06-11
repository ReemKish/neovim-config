vim.cmd [[setlocal nofoldenable]]
vim.cmd [[wincmd L]]
vim.keymap.set('n', 'q', "<Cmd>close<CR>", { buffer = true, silent = true })
