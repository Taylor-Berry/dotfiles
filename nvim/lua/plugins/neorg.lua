return {
    "nvim-neorg/neorg",
    version = "*",
    lazy = false, -- Neorg needs to load to handle filetypes
    dependencies = { 
        { "vhyrro/luarocks.nvim", priority = 1000, config = true },
        { "nvim-neorg/neorg-telescope" },
    },
    keys = {
        { "<leader>ni", "<cmd>Neorg index<cr>", desc = "Open Neorg Index" },
        { "<leader>nr", "<cmd>Neorg return<cr>", desc = "Return to Last Note" },
        { "<leader>nf", "<cmd>Telescope neorg find_norg_files<cr>", desc = "Find Neorg Note" },
        { "<leader>nl", "<cmd>Telescope neorg insert_link<cr>", desc = "Insert Link to Note" },
        { 
            "<leader>nn", 
            function()
                vim.ui.input({ prompt = "Enter Note Name: " }, function(input)
                    if input then
                        local path = vim.fn.expand("~/notes/") .. input .. ".norg"
                        vim.cmd("edit " .. path)
                    end
                end)
            end, 
            desc = "Create New Note" 
        },
    },
    config = function()
        -- Auto-create notes directory
        local notes_path = vim.fn.expand("~/notes")
        if vim.fn.isdirectory(notes_path) == 0 then
            vim.fn.mkdir(notes_path, "p")
        end

        require("neorg").setup({
            load = {
                ["core.defaults"] = {},
                ["core.concealer"] = {}, -- We want pretty icons
                ["core.integrations.telescope"] = {}, -- Search integration
                ["core.dirman"] = {      -- Manage your directories
                    config = {
                        workspaces = {
                            notes = "~/notes",
                        },
                        default_workspace = "notes",
                    },
                },
                ["core.keybinds"] = {
                    config = {
                        default_keybinds = true,
                    },
                },
            },
        })
    end,
}
