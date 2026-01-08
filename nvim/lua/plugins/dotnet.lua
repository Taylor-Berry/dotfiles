return {
  "mfussenegger/nvim-dap",
  dependencies = {
    "rcarriga/nvim-dap-ui",
    "nvim-neotest/nvim-nio",
    "williamboman/mason.nvim",
  },
  config = function()
    local dap = require("dap")
    local dapui = require("dapui")

    require("dapui").setup()
    
    -- 1. NetCoreDbg Setup (Robust)
    local function get_debugger_path()
        -- 0. Standard "Manual Install" Path (Custom workaround for ARM64)
        local manual_path = vim.fn.expand("~/.local/share/nvim/netcoredbg/netcoredbg")
        if vim.fn.executable(manual_path) == 1 then
            vim.notify("Found manual netcoredbg at: " .. manual_path, vim.log.levels.INFO)
            return manual_path
        end

        -- 1. Try system path (Homebrew) first - strongly recommended on macOS
        if vim.fn.executable("netcoredbg") == 1 then
            vim.notify("Using system netcoredbg", vim.log.levels.INFO)
            -- If it's in the path, we can just return the command name
            return "netcoredbg"
        end

        -- 2. Fallback to Mason (often broken on macOS)
        local mason_path = vim.fn.stdpath("data") .. "/mason/packages/netcoredbg/netcoredbg"
        if vim.fn.executable(mason_path) == 1 then
            vim.notify("Found netcoredbg at: " .. mason_path, vim.log.levels.INFO)
            return mason_path
        end
        
        vim.notify("netcoredbg not found!", vim.log.levels.WARN)
        return "netcoredbg"
    end

    dap.adapters.coreclr = {
      type = "executable",
      command = get_debugger_path(),
      args = { "--interpreter=vscode" },
    }

    -- Helper: Find ALL .csproj files
    local function find_all_projects()
        local root = vim.fs.dirname(vim.fs.find({ ".sln", ".git" }, { upward = true })[1] or vim.fn.getcwd())
        local handle = io.popen("find " .. root .. " -type f -name '*.csproj' ! -path '*/.*'")
        local result = handle:read("*a")
        handle:close()
        
        local projects = {}
        for s in result:gmatch("[^\r\n]+") do
            table.insert(projects, s)
        end
        return projects
    end

    -- Custom Debug Launch Logic
    local function start_debug_session(project_path)
        vim.notify("Preparing: " .. vim.fs.basename(project_path), vim.log.levels.INFO)
        
        -- 1. Build SPECIFIC project
        local cmd = "dotnet build " .. string.format("%q", project_path)
        local build_out = vim.fn.system(cmd)
        
        if vim.v.shell_error ~= 0 then
            vim.notify("Build Failed for " .. vim.fs.basename(project_path) .. "\n" .. build_out, vim.log.levels.ERROR)
            return
        end
        vim.notify("Build Success: " .. vim.fs.basename(project_path), vim.log.levels.INFO)

        -- 2. Find DLL (Predictable path check first)
        -- path/to/Project.csproj -> path/to/bin/Debug/net*/Project.dll
        local project_dir = vim.fs.dirname(project_path)
        local project_name = vim.fs.basename(project_path):gsub("%.csproj$", "")
        
        -- Try to find the DLL via glob to handle net6.0/net7.0/net8.0 variance
        local dll_pattern = project_dir .. "/bin/Debug/*/" .. project_name .. ".dll"
        local found_dlls = vim.fn.glob(dll_pattern, true, true)
        
        local target_dll = nil
        if #found_dlls > 0 then
            target_dll = found_dlls[1] -- Take first match (usually only one target framework)
        else
            -- Fallback to search if standard output path is changed
            local handle = io.popen("find " .. project_dir .. " -type f -name '" .. project_name .. ".dll' ! -path '*/ref/*'")
            local res = handle:read("*a")
            handle:close()
            for s in res:gmatch("[^\r\n]+") do target_dll = s break end
        end

        if not target_dll then
            vim.notify("Could not find DLL for " .. project_name, vim.log.levels.ERROR)
            return
        end

        -- 3. Launch DAP Session
        dap.run({
            type = "coreclr",
            name = "Debug: " .. project_name,
            request = "launch",
            program = target_dll,
            cwd = project_dir,
            console = "integratedTerminal",
        })
    end

    -- UI: Select Project
    local function select_and_debug()
        local projects = find_all_projects()
        if #projects == 0 then
            vim.notify("No .csproj files found!", vim.log.levels.WARN)
            return
        elseif #projects == 1 then
            start_debug_session(projects[1])
        else
            vim.ui.select(projects, {
                prompt = "Select Project to Debug:",
                format_item = function(item)
                    return vim.fs.basename(item)
                end,
            }, function(choice)
                if choice then
                    start_debug_session(choice)
                end
            end)
        end
    end

    -- DAP Listeners (UI)
    dap.listeners.before.attach.dapui_config = function() dapui.open() end
    dap.listeners.before.launch.dapui_config = function() dapui.open() end
    dap.listeners.before.event_terminated.dapui_config = function() 
        dapui.close() 
    end
    dap.listeners.before.event_exited.dapui_config = function() 
        dapui.close() 
    end

    -- Keymaps (Inside config to access local functions)
    
    -- "Smart F5": If debugging, continue. If not, pick project.
    vim.keymap.set("n", "<F5>", function()
        if dap.session() then
            dap.continue()
        else
            select_and_debug()
        end
    end, { desc = "Debug: Start/Continue" })

    -- Explicit "Select Project" (Force new session)
    vim.keymap.set("n", "<leader>dp", select_and_debug, { desc = "Debug: Select Project" })
    
    -- Terminate
    vim.keymap.set("n", "<leader>dt", function()
        dap.terminate()
        dapui.close()
    end, { desc = "Debug: Terminate" })

    -- Standard aliases
    vim.keymap.set("n", "<leader>ds", function()
        if dap.session() then
            dap.continue()
        else
            select_and_debug()
        end
    end, { desc = "Debug: Start/Continue" })
    
    vim.keymap.set("n", "<leader>db", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })

  end,
  -- Lazy-load keys matches (just triggers loading)
  keys = {
    "<F5>", "<leader>ds", "<leader>dp", "<leader>dt", "<leader>db"
  }
}
