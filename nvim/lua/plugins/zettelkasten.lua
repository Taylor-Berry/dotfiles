return {
  "epwalsh/obsidian.nvim",
  version = "*",  -- recommended, use latest release instead of latest commit
  lazy = true,
  ft = "markdown",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    { "<leader>zn", "<cmd>ObsidianNew<cr>", desc = "New Obsidian Note" },
    { "<leader>zd", "<cmd>ObsidianToday<cr>", desc = "Obsidian Today" },
    { "<leader>zt", "<cmd>ObsidianTemplate<cr>", desc = "Obsidian Template" },
    { "<leader>zf", "<cmd>ObsidianQuickSwitch<cr>", desc = "Obsidian Quick Switcher" },
    { "<leader>zg", "<cmd>ObsidianSearch<cr>", desc = "Obsidian Search" },
  },
  opts = {
    workspaces = {
      {
        name = "zettelkasten",
        path = "~/zettelkasten",
      },
    },
    
    -- Optional, set to true to force 'obsidian.nvim' to take over the 'markdown' filetype
    -- functionality.
    -- Set to false to allow 'obsidian.nvim' to coexist with other plugins like 'render-markdown'.
    disable_frontmatter = false,

    -- Optional, for templates (see below).
    templates = {
      folder = "templates",
      date_format = "%Y-%m-%d",
      time_format = "%H:%M",
      -- A map for custom variables, the key should be the variable and the value a function
      substitutions = {},
    },

    -- Optional, customize how note IDs are generated given an optional title.
    -- ---@param title string|nil
    -- ---@return string
    note_id_func = function(title)
      -- Create note IDs in a Zettelkasten format with a timestamp and a suffix.
      -- In this case a note with the title 'My new note' will be given an ID that looks
      -- like '1657296016-my-new-note', and therefore the file name '1657296016-my-new-note.md'
      local suffix = ""
      if title ~= nil then
        -- If title is given, transform it into valid file name.
        suffix = title:gsub(" ", "-"):gsub("[^A-Za-z0-9-]", ""):lower()
      else
        -- If title is nil, just add 4 random uppercase letters to the suffix.
        for _ = 1, 4 do
          suffix = suffix .. string.char(math.random(65, 90))
        end
      end
      return tostring(os.time()) .. "-" .. suffix
    end,

    -- Optional, customize how note file names are generated given the ID, target directory, and title.
    -- ---@param spec { id: string, dir: obsidian.Path, title: string|nil }
    -- ---@return string|obsidian.Path
    note_path_func = function(spec)
      -- This is equivalent to the default behavior.
      local path = spec.dir / tostring(spec.id)
      return path:with_suffix(".md")
    end,

    -- Optional, completion of wiki links, local markdown links, and tags using nvim-cmp.
    completion = {
      -- Set to false to disable completion.
      nvim_cmp = true,
      -- Trigger completion at 2 chars.
      min_chars = 2,
    },

    -- Optional, configure key mappings. These are the defaults. If you don't want to rely on the
    -- default key mappings, you can disable them here or provide your own.
    mappings = {
      -- Overrides the 'gf' mapping to work on markdown/wiki links within your vault.
      ["gf"] = {
        action = function()
          return require("obsidian").util.gf_passthrough()
        end,
        opts = { noremap = false, expr = true, buffer = true },
      },
      -- Toggle check-boxes.
      ["<leader>ch"] = {
        action = function()
          return require("obsidian").util.toggle_checkbox()
        end,
        opts = { buffer = true },
      },
      -- Smart action depending on context, either follow link or toggle checkbox.
      ["<cr>"] = {
        action = function()
          return require("obsidian").util.smart_action()
        end,
        opts = { buffer = true, expr = true },
      }
    },

    -- Optional, customize how daily notes are named.
    daily_notes = {
       folder = "dailies",
       date_format = "%Y-%m-%d",
       alias_format = "%B %-d, %Y",
    },
  },
  config = function(_, opts)
      -- Auto-create Zettelkasten directories
      local vault_path = vim.fn.expand("~/zettelkasten")
      local subdirs = { "notes", "dailies", "templates" }
      
      if vim.fn.isdirectory(vault_path) == 0 then
          vim.fn.mkdir(vault_path, "p")
      end
      
      for _, subdir in ipairs(subdirs) do
          local subdir_path = vault_path .. "/" .. subdir
          if vim.fn.isdirectory(subdir_path) == 0 then
              vim.fn.mkdir(subdir_path, "p")
          end
      end

      require("obsidian").setup(opts)
  end,
}
