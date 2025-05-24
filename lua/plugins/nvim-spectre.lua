return {
  'nvim-pack/nvim-spectre',
  keys = {
    {'<LEADER>r',  '',                                                                desc = '+Search & Replace' },
    {'<LEADER>rr', '<Cmd>lua require("spectre").toggle()<CR>',                        desc = 'Toggle Spectre' },
    {'<LEADER>rw', '<Cmd>lua require("spectre").open_visual({select_word=true})<CR>', desc = 'Search current word' },
    {'<LEADER>rw', '<esc><cmd>lua require("spectre").open_visual()<CR>', mode = 'v',  desc = 'Search current word' },
    {'<LEADER>rf', '<Cmd>lua require("spectre").open_file_search()<CR>',              desc = 'Search in current file' },
  },
  dependencies = {'nvim-lua/plenary.nvim'}
}
