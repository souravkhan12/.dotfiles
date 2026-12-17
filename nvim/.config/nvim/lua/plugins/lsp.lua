return {
  {
    "williamboman/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonLog" },
    keys = { { "<leader>cm", "<cmd>Mason<cr>", desc = "Mason installer" } },
    opts = {
      ui = { border = "rounded" },
      PATH = "prepend",
    },
    config = function(_, opts)
      require("mason").setup(opts)
    end,
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "williamboman/mason.nvim" },
    config = function()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "stylua",
          "prettier",
          "prettierd", -- daemonized prettier: ~10x faster format-on-save
          "shfmt",
          "ruff",
        },
        auto_update = false,
        run_on_start = true,
        start_delay = 3000,
      })
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "williamboman/mason.nvim",
      {
        "williamboman/mason-lspconfig.nvim",
        dependencies = { "williamboman/mason.nvim" },
      },
      "hrsh7th/cmp-nvim-lsp",
      "b0o/SchemaStore.nvim", -- package.json / tsconfig / app.json / eas.json schemas
    },
    config = function()
      -- ── Default config applied to every server (mason-lspconfig v2 enables
      --    servers via vim.lsp.enable(); `handlers=` no longer exists) ──────
      local caps = require("cmp_nvim_lsp").default_capabilities()
      vim.lsp.config("*", { capabilities = caps })

      -- Per-server overrides
      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
                "${3rd}/luv/library",
              },
            },
          },
        },
      })

      -- ── TypeScript: vtsls (VS Code's TS extension as an LSP server) ─────
      -- Faster than ts_ls on large repos, and supports VS Code features:
      -- update imports on file move, move-to-file refactor, source definition.
      -- Its root is the lockfile dir, so a monorepo shares one tsserver.
      local ts_settings = {
        updateImportsOnFileMove = { enabled = "always" },
        suggest = { completeFunctionCalls = true },
        preferences = {
          importModuleSpecifier = "non-relative", -- use tsconfig paths (@/components/…)
          preferTypeOnlyAutoImports = true,
        },
        tsserver = { maxTsServerMemory = 8192 },
        inlayHints = {
          enumMemberValues = { enabled = true },
          functionLikeReturnTypes = { enabled = true },
          parameterNames = { enabled = "literals" },
          parameterTypes = { enabled = true },
          propertyDeclarationTypes = { enabled = true },
          variableTypes = { enabled = false },
        },
      }
      vim.lsp.config("vtsls", {
        settings = {
          complete_function_calls = true,
          vtsls = {
            enableMoveToFileCodeAction = true,
            autoUseWorkspaceTsdk = true, -- use the project's node_modules/typescript
            experimental = {
              maxInlayHintLength = 30,
              completion = { enableServerSideFuzzyMatch = true, entriesLimit = 200 },
            },
          },
          typescript = ts_settings,
          javascript = ts_settings,
        },
      })

      -- Tailwind (Next.js) + NativeWind (React Native): class completion inside
      -- cn()/clsx()/cva()/tw`` as well as className=.
      vim.lsp.config("tailwindcss", {
        settings = {
          tailwindCSS = {
            classAttributes = { "class", "className", "classList", "contentContainerClassName" },
            experimental = {
              classRegex = {
                { "cva\\(([^)]*)\\)", "[\"'`]([^\"'`]*).*?[\"'`]" },
                { "cx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
                { "cn\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
                { "clsx\\(([^)]*)\\)", "(?:'|\"|`)([^']*)(?:'|\"|`)" },
                "tw`([^`]*)",
              },
            },
          },
        },
      })

      vim.lsp.config("jsonls", {
        settings = {
          json = { schemas = require("schemastore").json.schemas(), validate = { enable = true } },
        },
      })
      vim.lsp.config("yamlls", {
        settings = {
          yaml = { schemaStore = { enable = false, url = "" }, schemas = require("schemastore").yaml.schemas() },
        },
      })

      require("mason-lspconfig").setup({
        ensure_installed = {
          "lua_ls",
          "vtsls",
          "eslint",
          "tailwindcss",
          "html",
          "cssls",
          "jsonls",
          "emmet_language_server",
          "pyright",
          "rust_analyzer",
          "bashls",
          "yamlls",
        },
        -- auto vim.lsp.enable() installed servers; ts_ls is excluded so it
        -- never runs alongside vtsls (uninstall it via :Mason if you like)
        automatic_enable = { exclude = { "ts_ls" } },
      })

      -- ── Keymaps / diagnostics on attach ────────────────────────────────
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
        callback = function(args)
          local buf = args.buf
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then
            return
          end

          local map = function(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
          end

          map("n", "gd", vim.lsp.buf.definition, "Goto definition")
          map("n", "gD", vim.lsp.buf.declaration, "Goto declaration")
          map("n", "gi", function()
            require("telescope.builtin").lsp_implementations()
          end, "Goto implementation")
          map("n", "gy", function()
            require("telescope.builtin").lsp_type_definitions()
          end, "Goto type definition")
          map("n", "K", function()
            vim.lsp.buf.hover({ border = "rounded", max_width = 90 })
          end, "Hover docs")
          map("i", "<C-k>", function()
            vim.lsp.buf.signature_help({ border = "rounded" })
          end, "Signature help")
          map("n", "<leader>lr", vim.lsp.buf.rename, "Rename symbol")
          map({ "n", "v" }, "<leader>la", vim.lsp.buf.code_action, "Code action")

          map("n", "gr", function()
            require("telescope.builtin").lsp_references()
          end, "References (picker)")

          map("n", "<leader>ls", function()
            require("telescope.builtin").lsp_document_symbols()
          end, "Symbols (buffer)")

          map("n", "<leader>lS", function()
            require("telescope.builtin").lsp_dynamic_workspace_symbols()
          end, "Symbols (workspace)")

          -- ── TypeScript-only actions (vtsls) ───────────────────────────
          if client.name == "vtsls" then
            local function action(kind)
              return function()
                vim.lsp.buf.code_action({ apply = true, context = { only = { kind }, diagnostics = {} } })
              end
            end
            local function exec(command, args)
              return function()
                client:exec_cmd({ title = command, command = command, arguments = args or { vim.uri_from_bufnr(buf) } }, { bufnr = buf })
              end
            end
            map("n", "<leader>co", action("source.organizeImports"), "Organize imports")
            map("n", "<leader>cM", action("source.addMissingImports.ts"), "Add missing imports")
            map("n", "<leader>cu", action("source.removeUnused.ts"), "Remove unused imports")
            map("n", "<leader>cF", action("source.fixAll.ts"), "Fix all (TS)")
            map("n", "<leader>cV", exec("typescript.selectTypeScriptVersion", {}), "Select TS workspace version")
            map("n", "<leader>cT", exec("typescript.restartTsServer", {}), "Restart TS server")
            map("n", "gR", function()
              client:exec_cmd({
                title = "File references",
                command = "typescript.findAllFileReferences",
                arguments = { vim.uri_from_bufnr(buf) },
              }, { bufnr = buf }, function(err, result)
                if err or not result or vim.tbl_isempty(result) then
                  return vim.notify("No files import this one", vim.log.levels.INFO)
                end
                vim.fn.setqflist({}, " ", {
                  title = "File references",
                  items = vim.lsp.util.locations_to_items(result, client.offset_encoding),
                })
                vim.cmd("botright copen")
              end)
            end, "File references (who imports this)")
            -- Jump to the real .js/.ts source instead of the .d.ts in node_modules
            map("n", "gS", function()
              local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
              client:exec_cmd({
                title = "Go to source definition",
                command = "typescript.goToSourceDefinition",
                arguments = { params.textDocument.uri, params.position },
              }, { bufnr = buf }, function(err, result)
                if err or not result or vim.tbl_isempty(result) then
                  return vim.notify("No source definition found", vim.log.levels.WARN)
                end
                vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
              end)
            end, "Goto source definition")
          end

          if client.name == "eslint" then
            map("n", "<leader>ce", "<cmd>LspEslintFixAll<cr>", "ESLint fix all")
          end

          if client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
            map("n", "<leader>lh", function()
              vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
            end, "Toggle inlay hints")
          end
        end,
      })

      vim.diagnostic.config({
        virtual_text = {
          spacing = 4,
          source = "if_many",
          prefix = "●",
        },
        severity_sort = true,
        underline = true,
        update_in_insert = false,
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "\u{f057} ",
            [vim.diagnostic.severity.WARN] = "\u{f071} ",
            [vim.diagnostic.severity.INFO] = "\u{f05a} ",
            [vim.diagnostic.severity.HINT] = "󰌵 ",
          },
          numhl = {
            [vim.diagnostic.severity.ERROR] = "DiagnosticSignError",
            [vim.diagnostic.severity.WARN] = "DiagnosticSignWarn",
          },
        },
        float = { border = "rounded", source = true, header = "", prefix = "" },
        -- `jump.float = true` was deprecated in 0.12; on_jump is the replacement.
        -- This mirrors the old float behavior and becomes the default for jump().
        jump = {
          on_jump = function(_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
          end,
        },
      })

      vim.keymap.set("n", "[d", function()
        vim.diagnostic.jump({ count = -1 })
      end, { desc = "Previous diagnostic" })
      vim.keymap.set("n", "]d", function()
        vim.diagnostic.jump({ count = 1 })
      end, { desc = "Next diagnostic" })
      vim.keymap.set("n", "<leader>ld", vim.diagnostic.open_float, { desc = "Diagnostic float" })
    end,
  },
}
