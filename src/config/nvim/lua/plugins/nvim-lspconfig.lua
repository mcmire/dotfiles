local utils = require '../utils'

return {
  'neovim/nvim-lspconfig',
  dependencies = {
    -- Mason must be loaded before its dependents so we need to set it up here.
    { 'mason-org/mason.nvim', opts = {} },
    'mason-org/mason-lspconfig.nvim',
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    -- Useful status updates for LSP.
    { 'j-hui/fidget.nvim', opts = {} },
    -- Allows extra capabilities provided by blink.cmp
    'saghen/blink.cmp',
  },
  config = function()
    -- The following language servers and tools will automatically be installed.
    --
    -- Some available configuration options are:
    -- * cmd (table): Override the default command used to start the server.
    -- * filetypes (table): Override the default list of associated filetypes
    --   for the server.
    -- * capabilities (table): Override fields in capabilities. Can be used to
    --   disable certain LSP features.
    -- * settings (table): Override the default settings passed when
    --   initializing the server. To find all options, open Mason, find the LSP
    --   client, press Enter, go down to "LSP server configuration schema" and
    --   press Enter again. Some LSPs have settings publicly documented; for
    --   example, for `lua_ls`, you could go to:
    --   https://luals.github.io/wiki/settings/
    --
    -- See `:help vim.lsp.ClientConfig` and `:help vim.lsp.Config` for the full
    -- list of configuration options.
    --
    -- Or, see `:help lspconfig-all` for a list of all the pre-configured LSPs.
    --
    -- Some languages (like typescript) have entire language plugins that can be
    -- useful (e.g. https://github.com/pmizio/typescript-tools.nvim).
    -- But for many setups, the LSP (e.g.`ts_ls`) will work just fine.
    --
    -- To check the current status of installed tools and/or manually install
    -- other tools, you can run:
    --
    --    :Mason
    --
    -- Make sure to update this list if you do choose to manually install
    -- anything.
    --
    local packages = {
      -- Copilot
      -- copilot = {},

      -- Lua
      lua_ls = {
        -- cmd = { ... },
        -- filetypes = { ... },
        -- capabilities = {},
        settings = {
          Lua = {
            completion = {
              callSnippet = 'Replace',
            },
            -- You can toggle below to ignore Lua_LS's noisy `missing-fields` warnings
            -- diagnostics = { disable = { 'missing-fields' } },
          },
        },
      },
      stylua = {},

      -- JavaScript/TypeScript
      ts_ls = {
        init_options = {
          hostInfo = 'neovim',
          preferences = {
            importModuleSpecifierPreference = 'project-relative',
          },
          javascript = {
            preferences = {
              importModuleSpecifier = 'project-relative',
            },
          },
          typescript = {
            preferences = {
              importModuleSpecifier = 'project-relative',
            },
          },
          ['js/ts'] = {
            preferences = {
              importModuleSpecifier = 'project-relative',
            },
          },
        },
      },
      --[[
      ts_ls = {
        root_dir = function(bufnr, on_dir)
          local root_dir = utils.get_typescript_project_dir(bufnr)

          if root_dir ~= nil and utils.get_typescript_7_binary(root_dir) == nil then
            on_dir(root_dir)
          end
        end,
        init_options = {
          hostInfo = 'neovim',
          preferences = {
            importModuleSpecifierPreference = 'project-relative',
          },
          javascript = {
            preferences = {
              importModuleSpecifier = 'project-relative',
            },
          },
          typescript = {
            preferences = {
              importModuleSpecifier = 'project-relative',
            },
          },
          ['js/ts'] = {
            preferences = {
              importModuleSpecifier = 'project-relative',
            },
          },
        },
      },
      tsc = {
        cmd = function(dispatchers, config)
          local root_dir = config and config.root_dir
          local binary = 'tsc'

          if root_dir then
            binary = utils.get_typescript_7_binary(root_dir) or binary
          end

          return vim.lsp.rpc.start({ binary, '--lsp', '--stdio' }, dispatchers)
        end,
        root_dir = function(bufnr, on_dir)
          local root_dir = utils.get_typescript_project_dir(bufnr)

          if root_dir ~= nil and utils.get_typescript_7_binary(root_dir) ~= nil then
            on_dir(root_dir)
          end
        end,
      },
      ]]
      eslint = {
        before_init = function(_, config)
          local root_dir = config.root_dir

          if not root_dir then
            return
          end

          local config_file = root_dir .. '/.eslintrc.js'

          if vim.uv.fs_stat(config_file) then
            config.settings.options = config.settings.options or {}
            config.settings.options.overrideConfigFile = config_file
          end

          config.settings.workspaceFolder = {
            uri = root_dir,
            name = vim.fn.fnamemodify(root_dir, ':t'),
          }
        end,
      },
      prettierd = {},

      -- Elm
      elmls = {},
      ['elm-format'] = {},

      -- Oxc
      oxfmt = {},
      oxlint = {
        cmd = { 'oxlint', '--lsp' },
      },

      -- Python
      pyright = {},

      -- Deno
      denols = {
        root_dir = function(bufnr, on_dir)
          local root_dir = utils.get_deno_project_dir(bufnr)

          -- Sometimes on_dir is a number, not sure why
          if root_dir ~= nil and type(on_dir) == 'function' then
            on_dir(root_dir)
          end
        end,
      },

      -- Astro
      astro = {},
    }

    -- This function gets run when an LSP attaches to a particular buffer.
    -- That is to say, every time a new file is opened that is associated with
    -- an LSP (for example, opening `main.rs` is associated with
    -- `rust_analyzer`) this function will be executed to configure the
    -- current buffer.
    vim.api.nvim_create_autocmd('LspAttach', {
      group = vim.api.nvim_create_augroup('custom-lsp-attach', { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or 'n'
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
        end

        -- Note that some of these keymaps are built in to Neovim already,
        -- we are just augmenting them or giving them descriptions.

        -- (Built in)
        -- Rename the variable under your cursor.
        -- Most Language Servers support renaming across files, etc.
        map('grn', vim.lsp.buf.rename, '[R]e[n]ame')

        -- (Built in)
        -- Execute a code action, usually your cursor needs to be on top of an error
        -- or a suggestion from your LSP for this to activate.
        map('gra', vim.lsp.buf.code_action, '[G]oto Code [A]ction', { 'n', 'x' })
        map('<Leader>ca', function()
          print 'TIP: Use `gra` instead of `<Leader>ca` to open code actions.'
          vim.lsp.buf.code_action()
        end, 'Open [C]ode [A]ctions', { 'n', 'x' })

        local has_telescope, telescope = pcall(require, 'telescope.builtin')

        if has_telescope then
          -- (Built in)
          -- Find references for the word under your cursor.
          map('grr', telescope.lsp_references, '[G]oto [R]eferences')

          -- (Built in)
          -- Jump to the implementation of the word under your cursor.
          --  Useful when your language has ways of declaring types without an actual implementation.
          map('gri', telescope.lsp_implementations, '[G]oto [I]mplementation')

          -- Jump to the definition of the word under your cursor.
          --  This is where a variable was first declared, or where a function is defined, etc.
          --  To jump back, press <C-t>.
          map('grd', telescope.lsp_definitions, '[G]oto [D]efinition')

          -- (Built in)
          -- Fuzzy find all the symbols in your current document.
          --  Symbols are things like variables, functions, types, etc.
          map('gO', telescope.lsp_document_symbols, 'Open Document Symbols')

          -- Fuzzy find all the symbols in your current workspace.
          --  Similar to document symbols, except searches over your entire project.
          map('gW', telescope.lsp_dynamic_workspace_symbols, 'Open Workspace Symbols')

          -- (Built in)
          -- Jump to the type of the word under your cursor.
          --  Useful when you're not sure what type a variable is and you want to see
          --  the definition of its *type*, not where it was *defined*.
          map('grt', telescope.lsp_type_definitions, '[G]oto [T]ype Definition')
        else
          -- Jump to the definition of the word under your cursor.
          -- Opens in a new tab.
          -- (Source: <https://www.reddit.com/r/neovim/comments/1abayyi/lazy_how_to_have_goto_definition_open_in_a_new_tab/>)
          map('grd', '<cmd>tab split | lua vim.lsp.buf.definition()<CR>', '[G]oto [D]efinition')
          -- Old habits die hard
          vim.keymap.set('n', 'gd', 'grd', { buffer = event.buf, desc = 'LSP: [G]oto [D]efinition', remap = true })
        end

        -- WARN: This is not Goto Definition, this is Goto Declaration.
        --  For example, in C this would take you to the header.
        map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

        -- Show documentation
        -- NOTE: Neovim already defines this but we want to customize the
        -- floating window
        -- You can press this again to go into the floating window and scroll
        -- vim.keymap.set('n', 'K', function()
        --   vim.lsp.buf.hover { offset_x = 2, offset_y = 2 }
        -- end, { buffer = event.buf, desc = 'LSP: Show documentation', remap = true })

        -- Show diagnostics in a floating window
        -- (alias for '<C-w>d')
        -- You can press this again to go into the floating window and scroll
        vim.keymap.set('n', '<Leader>d', '<C-w>d', { buffer = event.buf, desc = 'LSP: Show [D]iagnostics', remap = true })
        -- Jump to the next diagnostic
        -- (alias for ']d')
        vim.keymap.set('n', ']g', ']d', { buffer = event.buf, desc = 'LSP: Jump to next diagnostic', remap = true })
        -- Jump to the previous diagnostic
        -- (alias for '[d')
        vim.keymap.set('n', '[g', '[d', { buffer = event.buf, desc = 'LSP: Jump to previous diagnostic', remap = true })

        -- This function resolves a difference between neovim nightly (version 0.11) and stable (version 0.10)
        ---@param client vim.lsp.Client
        ---@param method vim.lsp.protocol.Method
        ---@param bufnr? integer some lsp support methods only in specific files
        ---@return boolean
        local function client_supports_method(client, method, bufnr)
          if vim.fn.has 'nvim-0.11' == 1 then
            return client:supports_method(method, bufnr)
          else
            return client.supports_method(method, { bufnr = bufnr })
          end
        end

        -- Toggle inlay hints in your code, if the language server you are using
        -- supports them. Use with caution.
        if client and client_supports_method(client, vim.lsp.protocol.Methods.textDocument_inlayHint, event.buf) then
          map('<leader>ih', function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
          end, 'Toggle [I]nlay [H]ints')
        end
      end,
    })

    -- Configure how diagnostics are shown
    -- See :help vim.diagnostic.Opts
    vim.diagnostic.config {
      severity_sort = true,
      float = { border = 'rounded', source = 'if_many' },
      underline = { severity = vim.diagnostic.severity.ERROR },
      signs = vim.g.have_nerd_font and {
        text = {
          [vim.diagnostic.severity.ERROR] = '󰅚 ',
          [vim.diagnostic.severity.WARN] = '󰀪 ',
          [vim.diagnostic.severity.INFO] = '󰋽 ',
          [vim.diagnostic.severity.HINT] = '󰌶 ',
        },
      } or {},
      -- Don't show diagnostics as virtual text, as it tends to run off the
      -- screen. We will use `<Leader>d` to view them on demand.
      virtual_text = false,
    }

    -- LSP servers and clients are able to communicate to each other what
    -- features they support. By default, Neovim doesn't support everything that
    -- is in the LSP specification. When you add blink.cmp, luasnip, etc. Neovim
    -- now has *more* capabilities. So, we create new capabilities with
    -- blink.cmp, and then broadcast that to the servers.
    local blink_capabilities = require('blink.cmp').get_lsp_capabilities()

    -- Ensure the servers and tools above are installed.
    -- (Surprisingly, Mason itself doesn't allow you to pre-specify a list
    -- like this.)
    -- Note that `mason` had to be set up earlier: to configure its options see
    -- the `dependencies` table for `nvim-lspconfig` above.
    require('mason-tool-installer').setup {
      ensure_installed = vim.tbl_keys(packages or {}),
    }

    -- Configure the LSP servers given above.
    for name, config in pairs(packages) do
      local modified_capabilities = vim.tbl_deep_extend('force', {}, blink_capabilities, config.capabilities or {})
      local modified_config = vim.tbl_extend('force', {}, config, { capabilities = modified_capabilities })
      -- print('lsp: Configuring ' .. name .. ' with ' .. vim.inspect(modified_config))
      vim.lsp.config(name, modified_config)
    end

    -- Automatically enable all of the Mason-installed packages.
    require('mason-lspconfig').setup {
      automatic_enable = {
        -- exclude = { 'ts_ls', 'tsc' },
        exclude = { 'ts_ls' },
      },
    }

    vim.lsp.enable 'ts_ls'
    -- vim.lsp.enable 'tsc'
  end,
}
