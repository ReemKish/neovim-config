local add = vim.pack.add
local now, now_if_args, later = Config.now, Config.now_if_args, Config.later


-- Step one ===================================================================
-- Use custom Kanagawa colorscheme.
now(function()
    add({"https://github.com/rebelot/kanagawa.nvim"})

    require('kanagawa').setup({
      colors = {
        theme = {
          wave = {
            ui = {
              bg_m3      = "#0d0c0c",
              bg_m2      = "#12120f",
              bg_m1      = "#1D1C19",
              bg         = "#181616",
              bg_p1      = "#282727",
              bg_p2      = "#393836",
            }
          },
          all = {
            ui = {
              bg_gutter = "none"
            }
          }
        }
      },
      overrides = function(colors)
        return {
          SnacksIndent = { fg = colors.palette.sumiInk5, italic = true },
        }
      end,
    })
    vim.cmd[[colorscheme kanagawa-wave]]
end)

-- Make the Neovim statusline appear on the same line as the Tmux statusline.
now(function()
  add({"https://github.com/vimpostor/vim-tpipeline"})
  local update_statusline = vim.schedule_wrap(function(data)
    vim.fn["tpipeline#update"]()
  end)
  local gr = vim.api.nvim_create_augroup("MiniStatusline", { clear = false })

  vim.api.nvim_create_autocmd("RecordingEnter", { callback = update_statusline, group = gr })
  vim.api.nvim_create_autocmd("RecordingLeave", { callback = update_statusline, group = gr })
  vim.api.nvim_create_autocmd("DiagnosticChanged", { callback = update_statusline, group = gr })
  vim.g.tpipeline_autoembed = 0
end)

-- Step one or two ============================================================
now_if_args(function()
  local ts_update = function() vim.cmd('TSUpdate') end
  Config.on_packchanged('nvim-treesitter', { 'update' }, ts_update, ':TSUpdate')
  add({
    'https://github.com/nvim-treesitter/nvim-treesitter',
    'https://github.com/nvim-treesitter/nvim-treesitter-textobjects',
  })

  -- Ensure installed
  --stylua: ignore
  local ensure_languages = {
    'bash', 'c',          'cpp',  'css',   'diff', 'go',  'markdown',
    'html', 'javascript', 'json', 'julia', 'nu',   'php', 'python',     'markdown_inline',
    'r',    'regex',      'rst',  'rust',  'toml', 'tsx', 'typescript', 'vhs', 'yaml',
  }
  local isnt_installed = function(lang) return #vim.api.nvim_get_runtime_file('parser/' .. lang .. '.*', false) == 0 end
  local to_install = vim.tbl_filter(isnt_installed, ensure_languages)
  if #to_install > 0 then require('nvim-treesitter').install(to_install) end

  -- Ensure enabled
  local filetypes = vim.iter(ensure_languages):map(vim.treesitter.language.get_filetypes):flatten():totable()
  vim.list_extend(filetypes, { 'checkhealth', 'markdown', 'quarto' })
  local ts_start = function(ev) vim.treesitter.start(ev.buf) end
  Config.new_autocmd('FileType', filetypes, ts_start, 'Ensure enabled tree-sitter')
end)


-- ░█░░░█▀▀░█▀█
-- ░█░░░▀▀█░█▀▀
-- ░▀▀▀░▀▀▀░▀░░
now_if_args(function()
    add({ "https://github.com/neovim/nvim-lspconfig" })
    vim.lsp.enable({
      'c',
      'clangd',
      'lua_ls',
      'ty',
      'ruff',
    })

    vim.diagnostic.config({
      severity_sort = true,
      signs = { -- Show gutter signs.
        priority = 100,
        -- Signs only for warnings and errors.
        severity = { min = vim.diagnostic.severity.WARN, max = vim.diagnostic.severity.ERROR },
        text = {
          [vim.diagnostic.severity.ERROR] = '',
          [vim.diagnostic.severity.WARN]  = '',
          [vim.diagnostic.severity.HINT]  = '',
          [vim.diagnostic.severity.INFO]  = '',
        },
      },
      virtual_text = { -- Show virtual text only for errors.
        severity = { min = vim.diagnostic.severity.ERROR, max = vim.diagnostic.severity.ERROR },
        prefix = '●',
      },
      underline = true, -- Underline erronous element.
      update_in_insert = false, -- Don't update diagnostics when typing.
      float = {
        focusable = true,
        style = "minimal",
        border = "rounded",
        source = 'if_many',
        header = "", -- Remove 'Diagnotics:' default header
        prefix = "", -- Remove '1. 2. 3. ..' default prefix
      },
    })
end)

now_if_args(function ()
  add({ "https://github.com/kosayoda/nvim-lightbulb" })
  require('nvim-lightbulb').setup({
      priority = 1000, -- Should be greater priorty then diagnostic signs.
      code_lenses = true,
      autocmd = {
        enabled = true,
      },
      filter = function(_, codeaction)
        local ok, ignore_codeactions = pcall(vim.api.nvim_buf_get_var, 0, "lightbulb_ignore_codeactions")
        ignore_codeactions = ok and ignore_codeactions or {}
        for _, ignore_codeaction in ipairs(ignore_codeactions) do
          if string.find(codeaction.title, ignore_codeaction) then
            return false
          end
        end
        return true
      end,
  })
end)

now_if_args(function()
  add({ "https://github.com/nvim-lua/plenary.nvim" })
  add({ "https://github.com/mikavilpas/yazi.nvim" })
  -- require('yazi').setup({})
  require('yazi').setup({ open_for_directories = true })
  vim.g.loaded_netrwPlugin = 1
  vim.api.nvim_create_autocmd("UIEnter", {
    callback = function()
      require("yazi").setup({
        open_for_directories = true,
      })
    end,
  })
end)

-- Step two ===================================================================
-- Use Snacks for lazygit popup.
later(function()
  add({'https://github.com/folke/snacks.nvim'})
  require('snacks').setup({
    lazygit = {},
  })
end)

-- Use Blink for completion.
later(function()
  add({
    { src = 'https://github.com/Saghen/blink.cmp', version = vim.version.range('1.*') }
  })
  local cmp = require('blink.cmp')
  cmp.setup({
    enabled = function()
      return not vim.tbl_contains({ "markdown" }, vim.bo.filetype)
        and vim.bo.buftype ~= 'prompt'
        and vim.b.completion ~= false
    end,

    keymap = {
      preset = "super-tab",
      ["<C-p>"] = {},
      ["<C-n>"] = {},
      ["<C-j>"] = { "select_next", "fallback" },
      ["<C-k>"] = { "select_prev", "fallback" },
    },

    completion = {
      accept = { auto_brackets = { enabled = false } },
      menu = {
        draw = {
          treesitter = { "lsp" },
          components = {
            kind_icon = {
              ellipsis = false,
              text = function(ctx)
                local kind_icon, _, _ = require("mini.icons").get("lsp", ctx.kind)
                return kind_icon
              end,
              highlight = function(ctx)
                local _, hl, _ = require("mini.icons").get("lsp", ctx.kind)
                return hl
              end,
            },
          },
        },
      },
    },

    sources = {
      min_keyword_length = function()
        return vim.bo.filetype == "markdown" and 3 or 0
      end,
    },

    signature = {
      enabled = true,
      window = {
        border = "single",
      },
    },

    fuzzy = {
      frecency = { enabled = true}, -- frencency tracks the most recently/frequently used items and boosts the score of the item
    },
    appearance = {
      use_nvim_cmp_as_default = true,
    },
    cmdline = {
      keymap = { preset = 'inherit' },
      completion = { menu = { auto_show = true } },
    },
  })
end)

later(function()
  add({ "https://github.com/eandrju/cellular-automaton.nvim" })
  vim.keymap.set('n', "<Leader>~", "<Cmd>CellularAutomaton make_it_rain<CR>")
end)

later(function()
  add({ "https://github.com/navarasu/onedark.nvim" })
end)

later(function()
  add({ "https://github.com/sainnhe/sonokai" })
end)

later(function()
  add({ "https://github.com/folke/tokyonight.nvim" })
end)

later(function()
  add({ "https://github.com/catppuccin/nvim" })
  require('catppuccin').setup({
    integrations = {
      aerial = true,
      dashboard = true,
      grug_far = true,
      gitsigns = true,
      headlines = true,
      illuminate = true,
      indent_blankline = { enabled = true },
      leap = true,
      lsp_trouble = true,
      mason = true,
      markdown = true,
      mini = true,
      navic = { enabled = true, custom_bg = "lualine" },
      neotest = true,
      neotree = true,
      noice = true,
      notify = true,
      semantic_tokens = true,
      telescope = true,
      treesitter = true,
      treesitter_context = true,
      native_lsp = {
        enabled = true,
        underlines = {
          errors = { "undercurl" },
          hints = { "undercurl" },
          warnings = { "undercurl" },
          information = { "undercurl" },
        },
      },
    },
  })
end)

later(function()
  add({ "https://github.com/echasnovski/mini.colors" })
  require('mini.colors').setup()
end)

later(function()
  add({ "https://github.com/folke/trouble.nvim" })
  require('trouble').setup()
end)
