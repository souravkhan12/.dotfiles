return {
  {
    "hrsh7th/nvim-cmp",
    event = "InsertEnter",
    dependencies = {
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-cmdline",
      -- jsregexp enables LSP snippet variable/placeholder transformations
      { "L3MON4D3/LuaSnip", build = "make install_jsregexp" },
      "saadparwaiz1/cmp_luasnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      local cmp = require("cmp")
      local luasnip = require("luasnip")
      require("luasnip.loaders.from_vscode").lazy_load()

      local kind_icons = {
        Text = "󰉿", Method = "󰆧", Function = "󰊕", Constructor = "\u{f423}", Field = "󰜢",
        Variable = "󰀫", Class = "󰠱", Interface = "\u{eb61}", Module = "\u{ea8b}", Property = "󰜢",
        Unit = "󰑭", Value = "󰎠", Enum = "\u{ea95}", Keyword = "󰌋", Snippet = "\u{eb66}",
        Color = "󰏘", File = "󰈙", Reference = "󰈇", Folder = "󰉋", EnumMember = "\u{eb5e}",
        Constant = "󰏿", Struct = "󰙅", Event = "\u{ea86}", Operator = "󰆕", TypeParameter = "\u{ea92}",
        Copilot = "\u{f4b8}",
      }
      local source_names = {
        nvim_lsp = "[LSP]", luasnip = "[Snip]",
        buffer = "[Buf]", path = "[Path]", cmdline = "[Cmd]",
      }

      cmp.setup({
        -- Menu pops up automatically while typing (LSP/snippets/buffer/path only;
        -- no AI entries). <C-Space> still opens it manually.
        completion = { autocomplete = { cmp.TriggerEvent.TextChanged } },
        formatting = {
          fields = { "kind", "abbr", "menu" },
          format = function(entry, item)
            item.kind = " " .. (kind_icons[item.kind] or "") .. " "
            item.menu = source_names[entry.source.name] or ""
            item.abbr = item.abbr:sub(1, 40)
            return item
          end,
        },
        snippet = {
          expand = function(args)
            luasnip.lsp_expand(args.body)
          end,
        },
        mapping = cmp.mapping.preset.insert({
          ["<C-n>"] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Insert }),
          ["<C-p>"] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Insert }),
          ["<C-b>"] = cmp.mapping.scroll_docs(-4),
          ["<C-f>"] = cmp.mapping.scroll_docs(4),
          ["<C-Space>"] = cmp.mapping.complete(),
          ["<C-e>"] = cmp.mapping.abort(),
          -- Only accept an item you've actually picked (<Tab>/<C-n>); otherwise
          -- <CR> is a plain newline. With select=true, Enter at the end of a
          -- word swallowed the newline and inserted the first suggestion.
          ["<CR>"] = cmp.mapping.confirm({ select = false }),
          ["<Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_next_item({ behavior = cmp.SelectBehavior.Insert })
            elseif luasnip.expand_or_locally_jumpable() then
              luasnip.expand_or_jump()
            else
              fallback()
            end
          end, { "i", "s" }),
          ["<S-Tab>"] = cmp.mapping(function(fallback)
            if cmp.visible() then
              cmp.select_prev_item({ behavior = cmp.SelectBehavior.Insert })
            elseif luasnip.jumpable(-1) then
              luasnip.jump(-1)
            else
              fallback()
            end
          end, { "i", "s" }),
        }),
        sources = cmp.config.sources({
          { name = "nvim_lsp", group_index = 1 },
          { name = "luasnip", group_index = 1 },
        }, {
          { name = "buffer" },
          { name = "path" },
        }),
        window = {
          completion = cmp.config.window.bordered({
            winhighlight = "Normal:Normal,FloatBorder:FloatBorder,CursorLine:PmenuSel,Search:None",
            col_offset = -3,
            side_padding = 0,
          }),
          documentation = cmp.config.window.bordered({
            winhighlight = "Normal:Normal,FloatBorder:FloatBorder",
          }),
        },
      })

      -- Hide Copilot ghost text while the cmp menu is open so they don't overlap.
      cmp.event:on("menu_opened", function() vim.b.copilot_suggestion_hidden = true end)
      cmp.event:on("menu_closed", function() vim.b.copilot_suggestion_hidden = false end)

      cmp.setup.cmdline({ "/", "?" }, {
        mapping = cmp.mapping.preset.cmdline(),
        sources = { { name = "buffer" } },
      })

      cmp.setup.cmdline(":", {
        mapping = cmp.mapping.preset.cmdline(),
        sources = cmp.config.sources({ { name = "path" } }, { { name = "cmdline", group_index = 2 } }),
      })
    end,
  },
}
