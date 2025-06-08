return {
  'vimpostor/vim-tpipeline',
  init = function()
    local update_statusline = function(data) vim.fn['tpipeline#update']() end

    vim.api.nvim_create_autocmd("RecordingEnter", { callback = update_statusline})
    vim.api.nvim_create_autocmd("RecordingLeave", { callback = update_statusline})
  end,
  config = function()
    vim.g.tpipeline_autoembed = 0
  end
}
