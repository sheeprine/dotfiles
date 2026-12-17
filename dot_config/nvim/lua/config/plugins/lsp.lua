return {
  {
    "saghen/blink.cmp",
    version = "1.*",
    dependencies = { "L3MON4D3/LuaSnip" },
    event = { "InsertEnter", "CmdlineEnter" },
    opts = {
      keymap = {
        preset = "default", -- <C-y> accept, <C-n>/<C-p> select, <C-Space> open, <C-e> close
        ["<C-d>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
      },
      snippets = { preset = "luasnip" },
      sources = {
        default = { "lsp", "snippets", "path", "buffer" },
      },
      completion = {
        documentation = { auto_show = true },
      },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "mason-org/mason-lspconfig.nvim",
      "saghen/blink.cmp",
      {
        "j-hui/fidget.nvim",
        opts = {},
      },
      {
        "rachartier/tiny-inline-diagnostic.nvim",
        config = function()
          require("tiny-inline-diagnostic").setup({
            preset = "powerline",
          })
          vim.diagnostic.config({ virtual_text = false }) -- Disable default virtual text
        end,
      },
    },
    config = function()
      vim.lsp.config("lua_ls", {
        on_init = function(client)
          if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if path ~= vim.fn.stdpath("config") and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc")) then
              return
            end
          end

          client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
            runtime = {
              -- Tell the language server which version of Lua you're using
              -- (most likely LuaJIT in the case of Neovim)
              version = "LuaJIT",
            },
            -- Make the server aware of Neovim runtime files
            workspace = {
              checkThirdParty = false,
              library = {
                vim.env.VIMRUNTIME,
                -- Depending on the usage, you might want to add additional paths here.
                -- "${3rd}/luv/library"
                -- "${3rd}/busted/library",
              },
              -- or pull in all of 'runtimepath'. NOTE: this is a lot slower and will cause issues when working on your own configuration (see https://github.com/neovim/nvim-lspconfig/issues/3189)
              -- library = vim.api.nvim_get_runtime_file("", true)
            },
          })
        end,
        settings = {
          Lua = {
            diagnostics = {
              globals = { "bit", "vim", "it", "describe", "before_each", "after_each" },
            },
          },
        },
      })
      vim.lsp.config("bashls", {
        settings = {
          bashIde = {
            globPattern = vim.env.GLOB_PATTERN or "*@(.sh|.inc|.bash|.command|.zsh)",
          },
        },
        filetypes = { "bash", "sh", "zsh" },
      })

      -- mason-lspconfig v2 calls vim.lsp.enable() for every installed server
      require("mason-lspconfig").setup({
        ensure_installed = {
          "bashls",
          "basedpyright",
          "lua_ls",
          "rust_analyzer",
          "gopls",
          "yamlls",
        },
      })

      vim.diagnostic.config({
        float = {
          focusable = true,
          style = "minimal",
          border = "rounded",
          source = true,
          header = "",
          prefix = "",
        },
      })
      local Lsp_Plugin = vim.api.nvim_create_augroup("Lsp_Plugin", {})

      local autocmd = vim.api.nvim_create_autocmd
      autocmd("LspAttach", {
        group = Lsp_Plugin,
        callback = function(args)
          local opts = { buffer = args.buf, remap = false, silent = true }
          vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
          vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
          vim.keymap.set("n", "<leader>vws", vim.lsp.buf.workspace_symbol, opts)
          vim.keymap.set("n", "<leader>vd", vim.diagnostic.open_float, opts)
          vim.keymap.set("i", "<C-h>", vim.lsp.buf.signature_help, opts)
        end,
      })
    end,
  },
}
