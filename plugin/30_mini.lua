local now, now_if_args, later = Config.now, Config.now_if_args, Config.later

-- Step one ===================================================================
now(function()
  require('mini.basics').setup({
    -- Manage options manually in a spirit of transparency
    options = { basic = false },
    mappings = { windows = true, move_with_alt = true },
    autocommands = { relnum_in_visual_mode = true },
  })
end)

now(function()
  require('mini.icons').setup({
    use_file_extension = function(ext, _)
      local suf3, suf4 = ext:sub(-3), ext:sub(-4)
      return suf3 ~= 'scm' and suf3 ~= 'txt' and suf3 ~= 'yml' and suf4 ~= 'json' and suf4 ~= 'yaml'
    end,
  })
  later(MiniIcons.mock_nvim_web_devicons)
  later(MiniIcons.tweak_lsp_kind)
end)

now(function()
  local predicate = function(notif)
    if not (notif.data.source == 'lsp_progress' and notif.data.client_name == 'lua_ls') then return true end
    -- Filter out some LSP progress notifications from 'lua_ls'
    return notif.msg:find('Diagnosing') == nil and notif.msg:find('semantic tokens') == nil
  end
  local custom_sort = function(notif_arr) return MiniNotify.default_sort(vim.tbl_filter(predicate, notif_arr)) end

  require('mini.notify').setup({ content = { sort = custom_sort } })
end)

now(function()
  local TRUNCATE = math.huge
  -- stylua: ignore start
  vim.api.nvim_set_hl(0, 'MiniStatuslineModeNormalAlt',  {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeNormal"}).bg})
  vim.api.nvim_set_hl(0, 'MiniStatuslineModeInsertAlt',  {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeInsert"}).bg})
  vim.api.nvim_set_hl(0, 'MiniStatuslineModeVisualAlt',  {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeVisual"}).bg})
  vim.api.nvim_set_hl(0, 'MiniStatuslineModeReplaceAlt', {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeReplace"}).bg})
  vim.api.nvim_set_hl(0, 'MiniStatuslineModeCommandAlt', {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeCommand"}).bg})
  vim.api.nvim_set_hl(0, 'MiniStatuslineModeOtherAlt',   {fg = vim.api.nvim_get_hl(0, {name = "MiniStatuslineModeOther"}).bg})
  -- stylua: ignore end
  require('mini.statusline').setup({
    content = {
      active = function()

        -- stylua: ignore start
        local mode, mode_hl   = MiniStatusline.section_mode({ trunc_width = TRUNCATE })
        local git             = MiniStatusline.section_git({ trunc_width = 40, icon = '' })
        local diagnostics     = Util.statusline.section_diagnostics(MiniStatusline.section_diagnostics({ icon = "" }))
        local icon, icon_hl   = Util.statusline.section_icon()
        local fname, fname_hl = Util.statusline.section_filename()
        local diff            = Util.statusline.section_diff(MiniStatusline.section_diff({ icon = "" }))
        local recording       = Util.statusline.section_recording()
        local fileinfo        = MiniStatusline.section_fileinfo({ trunc_width = TRUNCATE })
        local location        = MiniStatusline.section_location({ trunc_width = TRUNCATE })
        local search          = MiniStatusline.section_searchcount({ trunc_width = 0 })
        -- stylua: ignore end

        local mode_alt_hl = mode_hl .. "Alt"

        return MiniStatusline.combine_groups({
          { hl = mode_hl, strings = { mode } },
          { hl = mode_alt_hl, strings = { git } },
          { hl = icon_hl, strings = { icon } },
          { hl = fname_hl, strings = { fname } },
          diagnostics,
          "%=", -- End left alignment
          { hl = "MatchParen", strings = { recording } },
          diff,
          { hl = mode_alt_hl, strings = { fileinfo } },
          { strings = { search, location } },
        })
      end,
    },
  })
end)

now(function() require('mini.sessions').setup() end)

now(function() require('mini.starter').setup() end)


now(function() require('mini.tabline').setup() end)


-- Step one or two ============================================================
now_if_args(function()
  require('mini.misc').setup({ make_global = { 'put', 'put_text', 'stat_summary', 'bench_time' } })
  MiniMisc.setup_auto_root()
  MiniMisc.setup_restore_cursor()
  MiniMisc.setup_termbg_sync()
end)

-- Step two ===================================================================
later(function() require('mini.extra').setup() end)

later(function()
  local ai = require('mini.ai')
  ai.setup({
    custom_textobjects = {
      B = MiniExtra.gen_ai_spec.buffer(),
      D = MiniExtra.gen_ai_spec.diagnostic(),
      I = MiniExtra.gen_ai_spec.indent(),
      L = MiniExtra.gen_ai_spec.line(),
      N = MiniExtra.gen_ai_spec.number(),
      f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }),
      c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }),
      o = ai.gen_spec.treesitter({ a = '@block.outer', i = '@block.inner' }),
      u = ai.gen_spec.function_call(),
      U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }),
    },
    search_method = 'cover',
  })
end)

later(function() require('mini.align').setup() end)

later(function()
  local animate = require("mini.animate")
  animate.setup({
    cursor = { enable = false },
    scroll = {
      enable = true,
      timing = animate.gen_timing.linear { duration = 10, unit = "step" },
      subscroll = animate.gen_subscroll.equal {
        predicate = function(total_scroll)
          return 2 < total_scroll and total_scroll < 250
        end,
        max_output_steps = 60,
      },
    },
    resize = { enable = true },
    open = { enable = true },
    close = { enable = true },
  })
  local redraw_at_center_after = function(lhs)
    local rhs = function()
      local ok, err = pcall(vim.cmd, "normal!" .. lhs)
      if not ok then
        local E486 = string.find(err, "E486")
        vim.api.nvim_err_writeln(string.sub(err, E486))
      else
        MiniAnimate.execute_after("scroll", "normal! zvzz")
      end
    end
    vim.keymap.set("n", lhs, rhs, { noremap = true, silent = true })
  end

  -- Show pattern matches in the middle of the screen.
  redraw_at_center_after("n")
  redraw_at_center_after("N")
  redraw_at_center_after("*")
  redraw_at_center_after("#")
  redraw_at_center_after("g*")
  redraw_at_center_after("g#")
end)

later(function() require('mini.bracketed').setup() end)

later(function() require('mini.bufremove').setup() end)

later(function()
  local miniclue = require('mini.clue')
  --stylua: ignore
  miniclue.setup({
    clues = {
      Config.leader_group_clues,
      miniclue.gen_clues.builtin_completion(),
      miniclue.gen_clues.g(),
      miniclue.gen_clues.marks(),
      miniclue.gen_clues.registers(),
      miniclue.gen_clues.square_brackets(),
      miniclue.gen_clues.windows({ submode_resize = true }),
      miniclue.gen_clues.z(),
    },
    triggers = {
      { mode = { 'n', 'x' }, keys = '<Leader>' }, -- Leader triggers
      { mode =   'n',        keys = '\\' },       -- mini.basics
      { mode = { 'n', 'x' }, keys = '[' },        -- mini.bracketed
      { mode = { 'n', 'x' }, keys = ']' },
      { mode =   'i',        keys = '<C-x>' },    -- Built-in completion
      { mode = { 'n', 'x' }, keys = 'g' },        -- `g` key
      { mode = { 'n', 'x' }, keys = "'" },        -- Marks
      { mode = { 'n', 'x' }, keys = '`' },
      { mode = { 'n', 'x' }, keys = '"' },        -- Registers
      { mode = { 'i', 'c' }, keys = '<C-r>' },
      { mode =   'n',        keys = '<C-w>' },    -- Window commands
      { mode = { 'n', 'x' }, keys = 's' },        -- `s` key
      { mode = { 'n', 'x' }, keys = 'z' },        -- `z` key
    },
  })
end)

later(function() require('mini.comment').setup() end)

later(function() require('mini.cursorword').setup() end)

later(function() require('mini.diff').setup() end)

later(function() require('mini.doc').setup() end)

now_if_args(function()
  require('mini.files').setup({
    options = {
      use_as_default_explorer = false,  -- We use Yazi for editing directories.
    },
    windows = {
      preview = true,
      width_preview = 60,
    }
  })

  Config.new_autocmd('User', 'MiniFilesExplorerOpen', function()
    MiniFiles.set_bookmark('c', vim.fn.stdpath('config'), { desc = 'Config' })
    MiniFiles.set_bookmark('m', vim.fn.stdpath('data') .. '/site/pack/core/opt/mini.nvim', { desc = 'mini.nvim' })
    MiniFiles.set_bookmark('p', vim.fn.stdpath('data') .. '/site/pack/core/opt', { desc = 'Plugins' })
    MiniFiles.set_bookmark('w', vim.fn.getcwd, { desc = 'Working directory' })
  end, "Create 'mini.files' bookmarks")
end)

later(function() require('mini.git').setup() end)

later(function()
  local hipatterns = require('mini.hipatterns')
  local hi_words = MiniExtra.gen_highlighter.words
  hipatterns.setup({
    highlighters = {
      fixme = hi_words({ 'FIXME', 'Fixme', 'fixme' }, 'MiniHipatternsFixme'),
      hack = hi_words({ 'HACK', 'Hack', 'hack' }, 'MiniHipatternsHack'),
      todo = hi_words({ 'TODO', 'Todo', 'todo' }, 'MiniHipatternsTodo'),
      note = hi_words({ 'NOTE', 'Note', 'note' }, 'MiniHipatternsNote'),

      hex_color = hipatterns.gen_highlighter.hex_color(),
    },
  })
end)

later(function() require('mini.indentscope').setup() end)

later(function() require('mini.input').setup() end)

later(function() require('mini.jump').setup() end)

later(function()
  local jump2d = require('mini.jump2d')
  jump2d.setup({
    spotter = jump2d.gen_spotter.pattern('[^%s%p]+'),
    labels = 'asdfghjkl;',
    view = { dim = true, n_steps_ahead = 2 },
  })
  vim.keymap.set({ 'n', 'x', 'o' }, 'sj', function() MiniJump2d.start(MiniJump2d.builtin_opts.single_character) end)
end)

later(function()
  require('mini.keymap').setup()
  MiniKeymap.map_multistep('i', '<Tab>', { 'pmenu_next' })
  MiniKeymap.map_multistep('i', '<S-Tab>', { 'pmenu_prev' })
  MiniKeymap.map_multistep('i', '<CR>', { 'pmenu_accept', 'minipairs_cr' })
  MiniKeymap.map_multistep('i', '<BS>', { 'minipairs_bs' })
end)

later(function()
  local map = require('mini.map')
  local gen_integr = map.gen_integration
  map.setup({
    symbols = { encode = map.gen_encode_symbols.dot('4x2') },
    integrations = { gen_integr.builtin_search(), gen_integr.diff(), gen_integr.diagnostic() },
  })
  for _, key in ipairs({ 'n', 'N', '*', '#' }) do
    vim.keymap.set('n', key, key .. 'zv<Cmd>lua MiniMap.refresh({}, { lines = false, scrollbar = false })<CR>')
  end
end)

later(function() require('mini.move').setup({ options = { reindent_linewise = false } }) end)

later(function()
  require('mini.operators').setup({ replace = { prefix = 'cr'}})

  vim.keymap.set('n', '(', '<Cmd>normal gxiagxila<CR>', { desc = 'Move arg left' })
  vim.keymap.set('n', ')', '<Cmd>normal gxiagxina<CR>', { desc = 'Move arg right' })
end)

later(function() require('mini.pairs').setup({ modes = { insert = true, command = true, terminal = false } }) end)

later(function()
  require('mini.pick').setup({
    mappings = {  -- Match Blink completion bindings
      move_down = '<C-j>',
      move_up = '<C-k>',
    }
  })
  vim.keymap.set('n', ',', '<Cmd>Pick buf_lines scope="current" preserve_order=true<CR>', { nowait = true })

  MiniPick.registry.projects = function()
    local cwd = vim.fn.expand('~/repos')
    local choose = function(item)
      vim.schedule(function() MiniPick.builtin.files(nil, { source = { cwd = item.path } }) end)
    end
    return MiniExtra.pickers.explorer({ cwd = cwd }, { source = { choose = choose } })
  end
end)

later(function()
  local snippets, config_path = require('mini.snippets'), vim.fn.stdpath('config')

  local latex_patterns = { 'latex/**/*.json', '**/latex.json' }
  local lang_patterns = {
    tex = latex_patterns,
    plaintex = latex_patterns,
    -- Recognize special injected language of markdown tree-sitter parser
    markdown_inline = { 'markdown.json' },
  }
  local load_if_minitest_buf = function(context)
    local buf_name = vim.api.nvim_buf_get_name(context.buf_id)
    local is_test_buf = vim.fn.fnamemodify(buf_name, ':t'):find('^test_.+%.lua$') ~= nil
    if not is_test_buf then return {} end
    return MiniSnippets.read_file(config_path .. '/snippets/mini-test.json')
  end

  snippets.setup({
    snippets = {
      snippets.gen_loader.from_file(config_path .. '/snippets/global.json'),
      snippets.gen_loader.from_lang({ lang_patterns = lang_patterns }),
      load_if_minitest_buf,
    },
  })
end)

later(function() require('mini.splitjoin').setup() end)

later(function() require('mini.surround').setup() end)

later(function() require('mini.test').setup() end)

later(function() require('mini.trailspace').setup() end)

later(function() require('mini.visits').setup() end)
