return {
  {
    "folke/which-key.nvim",
    opts = function(_, opts)
      opts.spec = opts.spec or {}
      table.insert(opts.spec, { "<leader>?", desc = "Cheatsheet (Help)" })
    end,
  },
  {
      "nvim-lua/plenary.nvim", -- Ensure plenary is present
      lazy = true,
  },
  {
    "taylorberry/help-page", -- Virtual plugin name for our custom logic
    virtual = true,
    event = "VeryLazy",
    config = function()
        local function show_cheatsheet()
            local config_path = vim.fn.stdpath("config")
            local help_file = config_path .. "/cheatsheet.md"
            
            -- Check if file exists
            if vim.fn.filereadable(help_file) == 0 then
                vim.notify("Cheatsheet not found at: " .. help_file, vim.log.levels.WARN)
                return
            end

            -- Read lines
            local lines = vim.fn.readfile(help_file)

            -- Create buffer
            local buf = vim.api.nvim_create_buf(false, true)
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
            vim.bo[buf].filetype = "markdown"
            vim.bo[buf].modifiable = false

            -- Calculate float size
            local width = math.floor(vim.o.columns * 0.7)
            local height = math.floor(vim.o.lines * 0.7)
            local row = math.floor((vim.o.lines - height) / 2)
            local col = math.floor((vim.o.columns - width) / 2)

            -- Open Window
            local win = vim.api.nvim_open_win(buf, true, {
                relative = "editor",
                width = width,
                height = height,
                row = row,
                col = col,
                style = "minimal",
                border = "rounded",
                title = " Neovim Cheatsheet ",
                title_pos = "center",
            })
            
            -- Keymap to close
            vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
            vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
        end

        local function show_zettelkasten_guide()
            local config_path = vim.fn.stdpath("config")
            local guide_file = config_path .. "/ZETTELKASTEN_GUIDE.md"
            
            if vim.fn.filereadable(guide_file) == 0 then
                vim.notify("Guide not found at: " .. guide_file, vim.log.levels.WARN)
                return
            end

            local lines = vim.fn.readfile(guide_file)
            local buf = vim.api.nvim_create_buf(false, true)
            vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
            vim.bo[buf].filetype = "markdown"
            vim.bo[buf].modifiable = false

            local width = math.floor(vim.o.columns * 0.8)
            local height = math.floor(vim.o.lines * 0.8)
            local row = math.floor((vim.o.lines - height) / 2)
            local col = math.floor((vim.o.columns - width) / 2)

            vim.api.nvim_open_win(buf, true, {
                relative = "editor",
                width = width,
                height = height,
                row = row,
                col = col,
                style = "minimal",
                border = "rounded",
                title = " Zettelkasten Guide ",
                title_pos = "center",
            })
            
            vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = buf, silent = true })
            vim.keymap.set("n", "<Esc>", "<cmd>close<cr>", { buffer = buf, silent = true })
        end

        vim.api.nvim_create_user_command("CheatSheet", show_cheatsheet, {})
        vim.api.nvim_create_user_command("ZettelkastenGuide", show_zettelkasten_guide, {})
        vim.keymap.set("n", "<leader>?", show_cheatsheet, { desc = "Show Cheatsheet" })
        vim.keymap.set("n", "<leader>zh", show_zettelkasten_guide, { desc = "Zettelkasten Help Guide" })
    end,
  },
}
