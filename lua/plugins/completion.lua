return {
  --
  --
  -- LSP
  -- 
  --
  {
    "williamboman/mason.nvim",
    config = function ()
      require("mason").setup({PATH = "prepend"})
    end
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          -- "tsserver",
          "cssls",
          "jdtls",
          "vtsls",
          "eslint",
        }
      })
    end
  },
  {
    "supermaven-inc/supermaven-nvim",
    config = function()
      require("supermaven-nvim").setup({
        -- disable_inline_completion = true,
        -- disable_keymaps = true,
      })
    end,
    
  },
  {
    "neovim/nvim-lspconfig",
    config = function()
      local lspconfig = require('lspconfig')
      local util = require 'lspconfig.util'

      -- note :
      -- vim.diagnostic.severity.ERROR
      -- vim.diagnostic.severity.WARN
      -- vim.diagnostic.severity.INFO
      -- vim.diagnostic.severity.HINT

      -- Global mappings.
      -- See `:help vim.diagnostic.*` for documentation on any of the below functions
      vim.keymap.set('n', '<leader>dh', vim.diagnostic.open_float)
      vim.keymap.set('n', '<leader>dn', vim.diagnostic.goto_next) -- Navigate throw lsp notic
      vim.keymap.set('n', '<leader>de', function() vim.diagnostic.goto_next({severity = vim.diagnostic.severity.ERROR }) end) -- Navigate throw lsp error
      vim.keymap.set('n', '<leader>dE', function() vim.diagnostic.goto_prev({severity = vim.diagnostic.severity.ERROR }) end) -- Navigate throw lsp error
      vim.keymap.set('n', '<leader>dN', vim.diagnostic.goto_prev)

      vim.keymap.set('n', '<leader>dq', vim.diagnostic.setqflist)
      -- vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist)

      -- Use LspAttach autocommand to only map the following keys
      -- after the language server attaches to the current buffer
      vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('UserLspConfig', {}),
        callback = function(ev)
          -- Enable completion triggered by <c-x><c-o>
          vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

          -- Buffer local mappings.
          -- See `:help vim.lsp.*` for documentation on any of the below functions
          local opts = { buffer = ev.buf }
          vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, opts)
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
          vim.keymap.set('n', '<leader>h', vim.lsp.buf.hover, opts)
          vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
          vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
          vim.keymap.set('n', '<leader>wa', vim.lsp.buf.add_workspace_folder, opts)
          vim.keymap.set('n', '<leader>wr', vim.lsp.buf.remove_workspace_folder, opts)
          -- Put in quickfix list outgoing_calls
          vim.keymap.set('n', '<leader>oc', vim.lsp.buf.outgoing_calls, opts)
          vim.keymap.set('n', '<leader>wl', function()
            print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
          end, opts)
          vim.keymap.set('n', '<leader>D', vim.lsp.buf.type_definition, opts)
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
          vim.keymap.set({ 'n', 'v' }, '<leader>ca', vim.lsp.buf.code_action, opts)
          vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
          vim.keymap.set('n', '<leader>f', function()
            vim.lsp.buf.format { async = true }
          end, opts)
        end,
      })
    end
  },
  --
  --
  -- Completion
  --
  --
  { "hrsh7th/cmp-nvim-lsp" },
  { "hrsh7th/cmp-cmdline" },
  { "hrsh7th/cmp-buffer" },
  { "hrsh7th/cmp-path" },
  {
    "L3MON4D3/LuaSnip",
    dependencies = {
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets"
    },
    config = function ()
      local ls = require("luasnip")
      vim.keymap.set({"i"}, "<C-K>", function() ls.expand() end, {silent = true})
      vim.keymap.set({"i", "s"}, "<C-L>", function() ls.jump( 1) end, {silent = true})
      vim.keymap.set({"i", "s"}, "<C-J>", function() ls.jump(-1) end, {silent = true})

      vim.keymap.set({"i", "s"}, "<C-E>", function()
        if ls.choice_active() then
          ls.change_choice(1)
        end
      end, {silent = true}
      )
    end
  },
  {
    "hrsh7th/nvim-cmp",
    config = function()
      local cmp = require'cmp'

      local util = require 'lspconfig.util'

      require("luasnip.loaders.from_vscode").load({paths = "./my_snippets"})

      local compare = require('cmp.config.compare')

      cmp.setup({
        snippet = {
          expand = function(args)
            require('luasnip').lsp_expand(args.body) -- For `luasnip` users.
          end,
        },
        window = {
          completion = {cmp.config.window.bordered(), winblend = 15},
          documentation = {cmp.config.window.bordered(), winblend = 15}
        },
        mapping = cmp.mapping.preset.insert({
          ['<C-n>'] = cmp.mapping.select_next_item(),
          ['<C-p>'] = cmp.mapping.select_prev_item(),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-e>'] = cmp.mapping.abort(),
          ['<CR>'] = cmp.mapping.confirm({ select = true }), -- Accept currently selected item. Set `select` to `false` to only confirm explicitly selected items.
        }),
        sources = cmp.config.sources({
          { name = 'nvim_lsp' },
          -- { name = 'supermaven' },
          { name = 'path' },
          { name = 'buffer' },
          { name = 'luasnip' }, -- For luasnip users.
        }),
        -- doc sorting : https://github.com/hrsh7th/nvim-cmp/blob/da88697d7f45d16852c6b2769dc52387d1ddc45f/lua/cmp/config/compare.lua#L7
        sorting = {
          priority_weight = 2,
          comparators = {
            compare.offset,
            compare.exact,
            -- compare.scopes,
            compare.score,
            compare.recently_used,
            compare.locality,
            compare.kind,
            compare.sort_text,
            compare.length,
            compare.order,
          },
        },
      })

      -- Set up lspconfig.
      -- DOCS : https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md
      local capabilities = require('cmp_nvim_lsp').default_capabilities()
      local lspconfig = require("lspconfig")

      -- Project root = current dir. Sanitized (forward slashes) so lspconfig can match
      -- it against buffer paths on Windows.
      local cwd_root = function()
        return util.path.sanitize(vim.loop.cwd())
      end

      -- lspconfig.tsserver.setup({
      --   capabilities = capabilities,
      --   root_dir = function(fname)
      --     local cwd = vim.loop.cwd()
      --     return cwd
      --   end,
      -- })

      lspconfig.vtsls.setup({
        capabilities = capabilities,
        root_dir = cwd_root,
      })

      -- Set up directly, not in VimEnter: setup() only registers a FileType autocmd,
      -- so buffers opened before VimEnter (nvim file.php, sessions) were never attached.
      -- The root is read from cwd when each buffer attaches, so no delay is needed.
      -- https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#intelephense
      -- https://github.com/neovim/nvim-lspconfig/blob/master/lua/lspconfig/configs/intelephense.lua#L4
      lspconfig.intelephense.setup({
        -- Re-enable file watching (disabled globally in vim-config.lua) so branch
        -- switches are picked up. Intelephense only registers watchers for
        -- files.associations (php), so locked js/wasm build files are skipped.
        capabilities = vim.tbl_deep_extend('force', capabilities, {
          workspace = { didChangeWatchedFiles = { dynamicRegistration = true } },
        }),
        cmd = { 'intelephense', '--stdio' },
        -- Node's default heap (~4GB) ran out on long sessions ("JavaScript heap out of memory")
        cmd_env = { NODE_OPTIONS = '--max-old-space-size=8192' },
        filetypes = { 'php' },
        root_dir = cwd_root,
        settings = {
          intelephense = {
            files = {
              maxSize = 5000000, -- 5MB max size
              associations = { "*.php", "*.phtml" },
              exclude = {
                "**/.git/**",
                "**/node_modules/**",
                "**/dist/**",
                "**/vendor/composer/autoload_classmap.php",
                "**/vendor/composer/autoload_static.php",
                "**/vendor/fakerphp/**",
                "**/.history/**", -- VSCode local history: duplicates every symbol
                -- google/apiclient-services ships every Google API (~36k files, most of the
                -- index); Viridem only uses Gmail
                "**/google/apiclient-services/src/!(Gmail)/**",
                "**/google/apiclient-services/src/!(Gmail.php)",
              }
            },
            --stubs = {
              --"imagick",
              --"FFI",
            --}
          }
        }
      })

      lspconfig.lua_ls.setup({
        capabilities = capabilities,
        root_dir = cwd_root,
      })

      lspconfig.cssls.setup({
        capabilities = capabilities
      })

      lspconfig.jdtls.setup({
        capabilities = capabilities
      })

      -- lspconfig.gopls.setup({
      --   capabilities = capabilities
      -- })

      lspconfig.csharp_ls.setup({
        capabilities = capabilities
      })


      -- DOC : https://github.com/neovim/nvim-lspconfig/blob/master/doc/configs.md#omnisharp
      lspconfig.omnisharp.setup({
        capabilities = capabilities,
        root_dir = cwd_root,
        cmd = { "dotnet", vim.fn.expand("~/AppData/Local/nvim-data/mason/packages/omnisharp/libexec/OmniSharp.dll") },

        settings = {
          FormattingOptions = {
            -- Enables support for reading code style, naming convention and analyzer
            -- settings from .editorconfig.
            EnableEditorConfigSupport = true,
            -- Specifies whether 'using' directives should be grouped and sorted during
            -- document formatting.
            OrganizeImports = nil,
          },
          MsBuild = {
            -- If true, MSBuild project system will only load projects for files that
            -- were opened in the editor. This setting is useful for big C# codebases
            -- and allows for faster initialization of code navigation features only
            -- for projects that are relevant to code that is being edited. With this
            -- setting enabled OmniSharp may load fewer projects and may thus display
            -- incomplete reference lists for symbols.
            LoadProjectsOnDemand = nil,
          },
          RoslynExtensionsOptions = {
            -- Enables support for roslyn analyzers, code fixes and rulesets.
            EnableAnalyzersSupport = nil,
            -- Enables support for showing unimported types and unimported extension
            -- methods in completion lists. When committed, the appropriate using
            -- directive will be added at the top of the current file. This option can
            -- have a negative impact on initial completion responsiveness,
            -- particularly for the first few completion sessions after opening a
            -- solution.
            EnableImportCompletion = nil,
            -- Only run analyzers against open files when 'enableRoslynAnalyzers' is
            -- true
            AnalyzeOpenDocumentsOnly = nil,
          },
          Sdk = {
            -- Specifies whether to include preview versions of the .NET SDK when
            -- determining which version to use for project loading.
            IncludePrereleases = true,
          },
        },
      })


      -- `/` cmdline setup.
      cmp.setup.cmdline('/', {
        mapping = cmp.mapping.preset.cmdline(),
        sources = {
          { name = 'buffer' }
        }
      })


      -- `:` cmdline setup.
      cmp.setup.cmdline(':', {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources(
          {
            { name = 'path' }
          },
          {
            {
              name = 'cmdline',
              option = {
                ignore_cmds = { 'Man', '!' }
              }
            }
          })
      })


    end
  },
}
