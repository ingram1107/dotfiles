return {
  {
    'neovim/nvim-lspconfig',
    config = function()
      -- lspconfig
      -- local configs = require('lspconfig/configs')
      local capabilities = require('cmp_nvim_lsp').default_capabilities(vim.lsp.protocol.make_client_capabilities())
      local lsp_flags = {
        debounce_text_changes = 150,
      }

      --- on_attach func
      local on_attach = function(client, bufnr)
        local function buf_set_option(...)
          vim.api.nvim_buf_set_option(bufnr, ...)
        end

        buf_set_option('omnifunc', 'v:lua.vim.lsp.omnifunc')

        --- mappings
        local function set_opts(desc)
          return {
            buffer = true,
            silent = true,
            desc = desc,
          }
        end

        local opts = { buffer = true, silent = true }
        vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, set_opts('LSP jump to declaraction'))
        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, set_opts('LSP jump to definition'))
        vim.keymap.set('n', 'gr', vim.lsp.buf.references, set_opts('LSP list all references'))
        vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, set_opts('LSP list all implementation'))
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, set_opts('LSP hover'))
        vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, set_opts('LSP go to previous diagnostic'))
        vim.keymap.set('n', ']d', vim.diagnostic.goto_next, set_opts('LSP go to next diagnostic'))
        vim.keymap.set('n', '<c-k>', vim.lsp.buf.signature_help, set_opts('LSP get signature help'))
        vim.keymap.set('i', '<c-e>', vim.lsp.buf.signature_help, set_opts('LSP get signature help'))
        vim.keymap.set('n', 'gwa', vim.lsp.buf.add_workspace_folder, set_opts('LSP add workspace folder'))
        vim.keymap.set('n', 'gwr', vim.lsp.buf.remove_workspace_folder, set_opts('LSP remove workspace folder'))
        vim.keymap.set('n', 'gwl', function()
          vim.print(vim.lsp.buf.list_workspace_folders())
        end, set_opts('LSP list workspace folders'))
        vim.keymap.set('n', 'gld', vim.lsp.buf.type_definition, set_opts('LSP jump to type definition'))
        vim.keymap.set('n', 'gR', vim.lsp.buf.rename, set_opts('LSP rename'))
        vim.keymap.set('n', 'gle', vim.diagnostic.open_float, set_opts('LSP open diagnostic in a float window'))
        vim.keymap.set('n', 'glq', vim.diagnostic.setloclist, set_opts('LSP add diagnostics to locallist'))
        vim.keymap.set('n', 'gla', vim.lsp.buf.code_action, set_opts('LSP code action'))

        --- set keybind for lsp formatting based on server capability
        if client.server_capabilities.document_formatting then
          vim.keymap.set('n', 'glf', vim.lsp.buf.formatting, set_opts('LSP formatting'))
        elseif client.server_capabilities.document_range_formatting then
          vim.keymap.set('n', 'glf', vim.lsp.buf.range_formatting, set_opts('LSP formatting'))
        end

        -- inlay type hint
        vim.lsp.inlay_hint.enable(true, { bufnr = bufnr })
      end

      -- vim.diagnostic config
      vim.diagnostic.config({
        virtual_text = true,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = '',
            [vim.diagnostic.severity.WARN] = '',
            [vim.diagnostic.severity.HINT] = '',
            [vim.diagnostic.severity.INFO] = '',
          },
        },
      })

      local clients = {
        'clangd',
        'lua_ls',
        'jedi_language_server',
        'jdtls',
        'ltex_plus',
        'fennel_ls',
        'arduino_language_server',
        'ocamllsp',
        'rust_analyzer',
        'texlab',
        'biome',
      }

      --- clangd: C/C++/Obj-C
      vim.lsp.config.clangd = {
        cmd = {
          'clangd',
          '--background-index',
          '--suggest-missing-includes',
          '--clang-tidy',
          '--header-insertion=iwyu',
        },
        -- init_options = {
        --   compilationDatabaseDirectory = 'cmake-build',
        -- },
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      --- lua_ls: Lua
      vim.lsp.config.lua_ls = {
        settings = {
          Lua = {
            runtime = {
              version = 'LuaJIT',
              path = vim.split(package.path, ';'),
            },
            diagnostics = {
              enable = true,
              globals = { 'vim' },
              workspace = {
                library = {
                  [vim.fn.expand('$VIMRUNTIME/lua')] = true,
                  [vim.fn.expand('$VIMRUNTIME/lua/vim/lsp')] = true,
                },
              },
            },
          },
        },
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      --- jedi_language_server: Python
      vim.lsp.config.jedi_language_server = {
        startupMessage = false,

        -- jediSettings = {
        --   autoImportModules: to load heavy modules
        -- },

        completion = {
          disableSnippets = true,
        },

        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      --- jdtls: Java
      vim.lsp.config.jdtls = {
        capabilities = capabilities,
        flags = lsp_flags,
      }

      local en_dict = io.open(os.getenv('XDG_CONFIG_HOME') .. '/nvim/spell/en.utf-8.add')
      local en_words = {}

      if en_dict ~= nil then
        for word in en_dict:lines() do
          table.insert(en_words, word)
        end
      end

      vim.lsp.config.ltex_plus = {
        cmd = { 'ltex-ls-plus' },
        filetypes = {
          'NeogitCommitMessage',
          'bib',
          'gitcommit',
          'markdown',
          'norg',
          'org',
          'plaintex',
          'rnoweb',
          'rst',
          'tex',
        },
        settings = {
          ltex = {
            language = 'en-GB',
            dictionary = {
              ['en-GB'] = en_words,
            },
            additionalRules = {
              enablePickyRules = true,
            },
            disabledRules = {
              ['en-GB'] = {
                'OXFORD_SPELLING_NOUNS',
                'OXFORD_SPELLING_VERBS',
                'OXFORD_SPELLING_ADJECTIVES',
                'OXFORD_SPELLING_ADVERBS',
                'OXFORD_SPELLING_Z_NOT_S',
              },
            },
            checkFrequency = 'save',
          },
        },
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- Fennel: fennel-ls
      vim.lsp.config.fennel_ls = {
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- arduino_language_server: Arduino
      vim.lsp.config.arduino_language_server = {
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- Ocaml: ocaml-lsp-server
      vim.lsp.config.ocamllsp = {
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- Rust: rust-analyzer
      vim.lsp.config.rust_analyzer = {
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- LaTeX: texlab
      vim.lsp.config.texlab = {
        build = {
          args = { '-lualatex', '%f' },
        },
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      -- Javascript/Typescript: biome (linting only)
      vim.lsp.config.biome = {
        on_attach = on_attach,
        capabilities = capabilities,
        flags = lsp_flags,
      }

      vim.lsp.enable(clients)
    end,
  },
}
