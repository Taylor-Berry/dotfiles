return {
  -- 1. Conform: Lightweight formatting
  {
    "stevearc/conform.nvim",
    event = { "BufWritePre" },
    cmd = { "ConformInfo" },
    keys = {
      {
        "<leader>cf",
        function()
          require("conform").format({ async = true, lsp_fallback = true })
        end,
        mode = "",
        desc = "Format buffer",
      },
    },
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
        -- python = { "isort", "black" },
        -- javascript = { { "prettierd", "prettier" } },
        cs = { "csharpier" }, -- Assuming user installs csharpier
      },
      format_on_save = { timeout_ms = 500, lsp_fallback = true },
    },
  },

  -- 2. None-ls (formerly null-ls): Diagnostics/Actions
  {
      "nvimtools/none-ls.nvim",
      dependencies = { "nvim-lua/plenary.nvim" },
      opts = function()
          local null_ls = require("null-ls")
          return {
              sources = {
                  -- null_ls.builtins.formatting.stylua, 
                  -- null_ls.builtins.diagnostics.eslint,
                  null_ls.builtins.completion.spell,
              },
          }
      end,
  },
}
