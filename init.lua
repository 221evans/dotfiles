-----------------------------------------------------
-- 🌟 Ultimate Neovim Setup by Jason Evans
-- Languages: C++, C#, Python, JS/TS, React, Vue,
--            Java, Kotlin, HTML, CSS, Tailwind, SQL
-----------------------------------------------------

vim.g.mapleader = ' '
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.smartindent = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.termguicolors = true
vim.opt.cursorline = true
vim.opt.clipboard = 'unnamedplus'
vim.opt.spell = false

-----------------------------------------------------
-- 🪄 PATH Fixes (clangd & .NET)
-----------------------------------------------------
vim.env.PATH = '/opt/homebrew/opt/llvm/bin:' .. vim.env.PATH .. ':/usr/local/share/dotnet:/opt/homebrew/bin'

-----------------------------------------------------
-- 🧭 Cursor + Theme visuals
-----------------------------------------------------
vim.opt.guicursor = {
  'n-v-c:block-Cursor/lCursor',
  'i-ci:ver25-CursorInsert/lCursor',
  'r:hor20-CursorReplace/lCursor',
}
vim.api.nvim_set_hl(0, 'Cursor',     { bg = '#f8f8f2', fg = '#282a36' })
vim.api.nvim_set_hl(0, 'CursorLine', { bg = '#44475a' })

-----------------------------------------------------
-- 📦 Lazy.nvim Bootstrap
-----------------------------------------------------
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system {
    'git', 'clone', '--filter=blob:none',
    'https://github.com/folke/lazy.nvim.git',
    '--branch=stable', lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

-----------------------------------------------------
-- 🔌 Plugins
-----------------------------------------------------
require('lazy').setup {
  -- 🎨 Theme & UI
  
  { 'folke/tokyonight.nvim' },
  { 'nvim-lualine/lualine.nvim' },
  { 'nvim-tree/nvim-tree.lua' },
  { 'kdheepak/lazygit.nvim' },

  -- 🌳 Syntax
  { 'nvim-treesitter/nvim-treesitter', build = ':TSUpdate' },

  -- 🧠 LSP + Completion
  -- nvim-lspconfig kept for mason-lspconfig compatibility
  -- but we configure servers via vim.lsp.config (0.11 native API)
  { 'neovim/nvim-lspconfig' },
  { 'hrsh7th/nvim-cmp' },
  { 'hrsh7th/cmp-nvim-lsp' },
  { 'hrsh7th/cmp-buffer' },
  { 'hrsh7th/cmp-path' },
  { 'L3MON4D3/LuaSnip' },

  -- ☕ Java
  { 'mfussenegger/nvim-jdtls' },

  -- 🕒 Productivity
  { 'wakatime/vim-wakatime' },

  -- 🔧 Required Dependencies
  { 'nvim-lua/plenary.nvim' },
  { 'Tastyep/structlog.nvim' },

  -- ⚙️ C# / .NET Plugins
  { 'iabdelkareem/csharp.nvim', dependencies = { 'williamboman/mason.nvim', 'mfussenegger/nvim-dap' } },
  { 'GustavEikaas/easy-dotnet.nvim' },
  { 'williamboman/mason-lspconfig.nvim' },

  -- ✨ Auto-pairs
  {
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    config = function()
      require('nvim-autopairs').setup {
        check_ts = true,
        ts_config = {
          cpp        = { 'string', 'comment' },
          c          = { 'string', 'comment' },
          c_sharp    = { 'string', 'comment' },
          java       = { 'string', 'comment' },
          kotlin     = { 'string', 'comment' },
          javascript = { 'string', 'template_string' },
          typescript = { 'string', 'template_string' },
        },
        disable_filetype = { 'TelescopePrompt', 'vim' },
      }
      local cmp_autopairs = require('nvim-autopairs.completion.cmp')
      local cmp = require('cmp')
      cmp.event:on('confirm_done', cmp_autopairs.on_confirm_done())
    end,
  },

  { 'nvim-tree/nvim-web-devicons' },
  {
    'akinsho/bufferline.nvim',
    dependencies = 'nvim-tree/nvim-web-devicons',
    config = function()
      require('bufferline').setup {
        options = {
          mode                  = 'buffers',
          diagnostics           = 'nvim_lsp',
          show_buffer_close_icons = true,
          show_close_icon       = false,
          separator_style       = 'slant',
        }
      }
    end,
  },
}

-----------------------------------------------------
-- 🌳 Treesitter Setup
-----------------------------------------------------
require('nvim-treesitter.configs').setup {
  ensure_installed = {
    -- Systems
    'cpp', 'c', 'cmake', 'rust',
    -- .NET
    'c_sharp',
    -- JVM
    'java', 'kotlin',
    -- Web (JS/TS/React/Vue) — 'jsx' removed, covered by 'javascript'
    'javascript', 'typescript', 'tsx', 'vue',
    -- Web (markup/style)
    'html', 'css',
    -- Scripting / data
    'python', 'sql', 'json', 'yaml', 'toml',
    -- Editor / shell
    'lua', 'bash', 'vim',
  },
  highlight = { enable = true },
  indent    = { enable = true },
}

-----------------------------------------------------
-- 🤖 Completion (nvim-cmp)
-----------------------------------------------------
local cmp = require 'cmp'
cmp.setup {
  snippet = {
    expand = function(args)
      require('luasnip').lsp_expand(args.body)
    end,
  },
  mapping = cmp.mapping.preset.insert {
    ['<C-Space>'] = cmp.mapping.complete(),
    ['<CR>']      = cmp.mapping.confirm { select = true },
    ['<Tab>']     = cmp.mapping.select_next_item(),
    ['<S-Tab>']   = cmp.mapping.select_prev_item(),
  },
  sources = cmp.config.sources {
    { name = 'nvim_lsp' },
    { name = 'buffer' },
    { name = 'path' },
  },
}

-----------------------------------------------------
-- 🧠 LSP Setup (vim.lsp.config — Neovim 0.11 native API)
-----------------------------------------------------

-- Set capabilities globally for all servers in one place.
-- IMPORTANT: this must run before any vim.lsp.enable() calls.
vim.lsp.config('*', {
  capabilities = require('cmp_nvim_lsp').default_capabilities(),
})

-- ─── C++ ──────────────────────────────────────────
vim.lsp.config('clangd', {
  cmd          = { '/opt/homebrew/opt/llvm/bin/clangd', '--background-index', '--clang-tidy' },
  filetypes    = { 'c', 'cpp', 'objc', 'objcpp' },
  root_markers = { 'compile_commands.json', 'CMakeLists.txt', '.git' },
})
vim.lsp.enable('clangd')

-- ─── CMake ────────────────────────────────────────
-- FIX: server name is 'neocmake', not 'cmake'
vim.lsp.config('neocmake', {
  filetypes    = { 'cmake' },
  root_markers = { 'CMakeLists.txt', '.git' },
})
vim.lsp.enable('neocmake')

-- ─── Python ───────────────────────────────────────
vim.lsp.config('pyright', {
  filetypes    = { 'python' },
  root_markers = { 'pyproject.toml', 'setup.py', 'setup.cfg', 'requirements.txt', '.git' },
})
vim.lsp.enable('pyright')

-- ─── JS / TS / React ──────────────────────────────
vim.lsp.config('ts_ls', {
  filetypes    = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue' },
  root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
})
vim.lsp.enable('ts_ls')

-- ─── Vue ──────────────────────────────────────────
vim.lsp.config('vue_ls', {
  filetypes    = { 'vue' },
  root_markers = { 'vite.config.ts', 'nuxt.config.ts', 'package.json', '.git' },
})
vim.lsp.enable('vue_ls')

-- ─── HTML ─────────────────────────────────────────
vim.lsp.config('html', {
  filetypes    = { 'html', 'htmldjango' },
  root_markers = { 'package.json', '.git' },
})
vim.lsp.enable('html')

-- ─── CSS ──────────────────────────────────────────
vim.lsp.config('cssls', {
  filetypes    = { 'css', 'scss', 'less' },
  root_markers = { 'package.json', '.git' },
})
vim.lsp.enable('cssls')

-- ─── Tailwind ─────────────────────────────────────
vim.lsp.config('tailwindcss', {
  filetypes    = {
    'html', 'css', 'javascript', 'javascriptreact',
    'typescript', 'typescriptreact', 'vue',
  },
  root_markers = { 'tailwind.config.js', 'tailwind.config.ts', 'postcss.config.js', 'package.json' },
})
vim.lsp.enable('tailwindcss')

-- ─── Kotlin ───────────────────────────────────────
vim.lsp.config('kotlin_language_server', {
  filetypes    = { 'kotlin' },
  root_markers = { 'settings.gradle', 'settings.gradle.kts', 'build.gradle', 'build.gradle.kts', '.git' },
})
vim.lsp.enable('kotlin_language_server')

-- ─── SQL ──────────────────────────────────────────
vim.lsp.config('sqlls', {
  filetypes    = { 'sql', 'mysql' },
  root_markers = { '.git' },
})
vim.lsp.enable('sqlls')

-- ─── Rust ─────────────────────────────────────────
vim.lsp.config('rust_analyzer', {
  filetypes    = { 'rust' },
  root_markers = { 'Cargo.toml', '.git' },
  settings     = {
    ['rust-analyzer'] = {
      checkOnSave = true,
      check       = { command = 'clippy' },
      cargo       = { allFeatures = true },
      procMacro   = { enable = true },
    },
  },
})
vim.lsp.enable('rust_analyzer')

-- ─── C# (handled by csharp.nvim, not vim.lsp.config) ─
require('mason').setup()
require('csharp').setup({
  lsp = {
    omnisharp = {
      enable   = true,
      settings = { FormattingOptions = { EnableEditorConfigSupport = true } },
    },
  },
  dap = { enable = true, adapter_name = 'netcoredbg' },
})

-- ─── Mason: auto-install LSP servers ─────────────
-- FIX: handlers = { function() end } is REQUIRED when using the native
-- vim.lsp.config API. Without it, mason-lspconfig tries to call lspconfig's
-- setup() for each server, which fights against vim.lsp.enable() and causes
-- servers to either double-attach or fail silently.
-- The empty default handler tells mason-lspconfig: "I'll handle setup myself."
-- FIX: 'cmake' renamed to 'neocmake' to match the actual mason package name.
require('mason-lspconfig').setup {
  ensure_installed = {
    'clangd',
    'neocmake',   -- FIX: was 'cmake'
    'pyright',
    'ts_ls',
    'vue_ls',
    'html',
    'cssls',
    'tailwindcss',
    'kotlin_language_server',
    'sqlls',
    'rust_analyzer',
  },
  automatic_installation = true,
  -- FIX: empty default handler prevents mason-lspconfig from calling
  -- lspconfig.setup() and conflicting with vim.lsp.config above.
  handlers = {
    function() end,
  },
}

-- ─── Java (nvim-jdtls — has its own attach mechanism) ─
vim.api.nvim_create_autocmd('FileType', {
  pattern  = 'java',
  callback = function()
    local jdtls      = require('jdtls')
    local home       = vim.fn.expand('$HOME')
    local workspace  = home .. '/.local/share/jdtls/workspaces/' .. vim.fn.fnamemodify(vim.fn.getcwd(), ':p:h:t')
    local jdtls_path = vim.fn.stdpath('data') .. '/mason/packages/jdtls'

    jdtls.start_or_attach({
      cmd = {
        'java',
        '-Declipse.application=org.eclipse.jdt.ls.core.id1',
        '-Dosgi.bundles.defaultStartLevel=4',
        '-Declipse.product=org.eclipse.jdt.ls.core.product',
        '-Dlog.level=ALL',
        '-Xmx1G',
        '--add-modules=ALL-SYSTEM',
        '--add-opens', 'java.base/java.util=ALL-UNNAMED',
        '--add-opens', 'java.base/java.lang=ALL-UNNAMED',
        '-jar', vim.fn.glob(jdtls_path .. '/plugins/org.eclipse.equinox.launcher_*.jar'),
        '-configuration', jdtls_path .. '/config_mac',
        '-data', workspace,
      },
      root_dir     = jdtls.setup.find_root({ 'pom.xml', 'build.gradle', '.git' }),
      capabilities = require('cmp_nvim_lsp').default_capabilities(),
    })
  end,
})

-----------------------------------------------------
-- 💡 Diagnostic Navigation
-----------------------------------------------------
vim.keymap.set('n', '<leader>d', vim.diagnostic.open_float,      { desc = 'Show line diagnostics' })
vim.keymap.set('n', '[d',        vim.diagnostic.goto_prev,        { desc = 'Previous diagnostic' })
vim.keymap.set('n', ']d',        vim.diagnostic.goto_next,        { desc = 'Next diagnostic' })
-- FIX: ClangdSwitchSourceHeader is registered by lspconfig's setup(), which we
-- don't use. Call clangd's LSP method directly instead.
vim.keymap.set('n', '<leader>h', function()
  local params = { uri = vim.uri_from_bufnr(0) }
  vim.lsp.buf_request(0, 'textDocument/switchSourceHeader', params, function(err, result)
    if err then
      vim.notify('Switch header/source error: ' .. err.message, vim.log.levels.ERROR)
      return
    end
    if not result then
      vim.notify('No corresponding file found', vim.log.levels.WARN)
      return
    end
    vim.cmd('edit ' .. vim.uri_to_fname(result))
  end)
end, { desc = 'Switch header/source' })
vim.keymap.set('t', '<Esc>',     '<C-\\><C-n>',                   { desc = 'Exit terminal mode' })

-----------------------------------------------------
-- 🪟 Window Navigation
-----------------------------------------------------
vim.keymap.set('n', '<C-h>', '<C-w>h', { desc = 'Move to left split' })
vim.keymap.set('n', '<C-j>', '<C-w>j', { desc = 'Move to bottom split' })
vim.keymap.set('n', '<C-k>', '<C-w>k', { desc = 'Move to top split' })
vim.keymap.set('n', '<C-l>', '<C-w>l', { desc = 'Move to right split' })

vim.keymap.set('n', '<Tab>',     ':BufferLineCycleNext<CR>', { desc = 'Next buffer' })
vim.keymap.set('n', '<S-Tab>',   ':BufferLineCyclePrev<CR>', { desc = 'Prev buffer' })
vim.keymap.set('n', '<leader>x', ':bdelete<CR>',             { desc = 'Close buffer' })

-- 🦀 Cargo shortcuts
vim.keymap.set('n', '<leader>cr', ':vsplit | term cargo run<CR>',   { desc = 'Cargo Run' })
vim.keymap.set('n', '<leader>cb', ':vsplit | term cargo build<CR>', { desc = 'Cargo Build' })
vim.keymap.set('n', '<leader>ct', ':vsplit | term cargo test<CR>',  { desc = 'Cargo Test' })

-----------------------------------------------------
-- 🧛 Theme Setup
-----------------------------------------------------

require('tokyonight').setup({ style = 'moon' })
vim.cmd('colorscheme tokyonight-moon')

-----------------------------------------------------
-- 🧭 Lualine Setup
-----------------------------------------------------
require('lualine').setup {
  options = {
    theme                = 'tokyonight',
    icons_enabled        = true,
    section_separators   = { left = '', right = '' },
    component_separators = { left = '', right = '' },
  },
}

-----------------------------------------------------
-- 🌲 NvimTree Setup
-----------------------------------------------------
require('nvim-tree').setup {
  view     = { width = 35, side = 'left' },
  renderer = { highlight_opened_files = 'name' },
  filters  = { dotfiles = false },
}
vim.keymap.set('n', '<leader>e', ':NvimTreeToggle<CR>', { desc = 'Toggle file explorer' })

-----------------------------------------------------
-- 🧱 LazyGit
-----------------------------------------------------
vim.keymap.set('n', '<leader>gg', ':LazyGit<CR>', { desc = 'Open LazyGit' })

-----------------------------------------------------
-- 🧩 Easy .NET Integration
-----------------------------------------------------
require('easy-dotnet').setup()
vim.keymap.set('n', '<leader>db', ':DotnetBuild<CR>', { desc = 'Dotnet Build' })
vim.keymap.set('n', '<leader>dr', ':DotnetRun<CR>',   { desc = 'Dotnet Run' })

-----------------------------------------------------
-- 🚀 Run Script Shortcut (<space>r)
-----------------------------------------------------
vim.keymap.set('n', '<leader>r', function()
  vim.cmd 'wall'
  vim.cmd 'vsplit | term ./run.sh'
end, { desc = 'Save and run project' })

-----------------------------------------------------
-- 💾 Save + Quit Shortcuts
-----------------------------------------------------
vim.keymap.set('n', '<leader>w', ':w<CR>', { desc = 'Save' })
vim.keymap.set('n', '<leader>q', ':q<CR>', { desc = 'Quit' })

-----------------------------------------------------
-- 🔧 Auto Format on Save (C++ only — one autocmd, not two)
-----------------------------------------------------
-- FIX: removed the duplicate BufWritePre for C++ that called
-- vim.lsp.buf.format(). This single autocmd via clang-format is enough.
-- Running both caused a race condition on every save.
vim.api.nvim_create_autocmd('BufWritePre', {
  pattern  = { '*.cpp', '*.h', '*.hpp' },
  callback = function() vim.cmd 'silent! !clang-format -i %' end,
})

vim.api.nvim_create_autocmd('BufWritePost', {
  pattern  = '*.cs',
  callback = function() vim.cmd 'silent! !dotnet format' end,
})

-----------------------------------------------------
-- 🚀 Startup Message
-----------------------------------------------------
vim.cmd [[autocmd VimEnter * echo "🚀 Neovim Ready — C++ · C# · Python · JS/TS · React · Vue · Java · Kotlin · HTML · CSS · Tailwind · SQL"]]
