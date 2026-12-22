local function navigate(args)
    local wid = vim.fn.bufwinid(args.buf)
    if wid == -1 then return end
    vim.schedule(function()
        if vim.api.nvim_win_is_valid(wid) then
            vim.api.nvim_set_current_win(wid)
        end
    end)
end

local function create_nav_options(name)
    return {
        group = "DapGroup",
        pattern = string.format("*%s*", name),
        callback = navigate,
    }
end

return {
    {
        "mfussenegger/nvim-dap",
        lazy = false,
        config = function()
            local dap = require("dap")

            vim.keymap.set("n", "<F8>",  dap.continue,          { desc = "Debug: Continue" })
            vim.keymap.set("n", "<F10>", dap.step_over,         { desc = "Debug: Step Over" })
            vim.keymap.set("n", "<F11>", dap.step_into,         { desc = "Debug: Step Into" })
            vim.keymap.set("n", "<F12>", dap.step_out,          { desc = "Debug: Step Out" })
            vim.keymap.set("n", "<leader>b", dap.toggle_breakpoint, { desc = "Debug: Toggle Breakpoint" })
        end,
    },

    {
        "rcarriga/nvim-dap-ui",
        dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
        config = function()
            local dap   = require("dap")
            local dapui = require("dapui")

            -- Create augroup here so it's tied to plugin load, not module eval
            vim.api.nvim_create_augroup("DapGroup", { clear = true })

            local function make_layout(name)
                return {
                    elements = { { id = name } },
                    enter    = true,
                    size     = 40,
                    position = "right",
                }
            end

            local panel_names = { "repl", "stacks", "scopes", "console", "watches", "breakpoints" }
            local name_to_index = {}
            local layouts = {}

            for _, name in ipairs(panel_names) do
                table.insert(layouts, make_layout(name))
                name_to_index[name] = #layouts
            end

            local function toggle_panel(name)
                dapui.close()
                local idx = name_to_index[name]
                if not idx then
                    vim.notify("Unknown DAP panel: " .. name, vim.log.levels.ERROR)
                    return
                end
                -- Read width fresh each call, don't mutate the layout table
                local uis = vim.api.nvim_list_uis()[1]
                local size = uis and uis.width or 40
                pcall(dapui.toggle, { layout = idx, size = size })
            end

            local keymaps = {
                { "<leader>dr", "repl",        "toggle repl" },
                { "<leader>ds", "stacks",      "toggle stacks" },
                { "<leader>dw", "watches",     "toggle watches" },
                { "<leader>db", "breakpoints", "toggle breakpoints" },
                { "<leader>dS", "scopes",      "toggle scopes" },
                { "<leader>dc", "console",     "toggle console" },
            }
            for _, km in ipairs(keymaps) do
                local lhs, panel, desc = km[1], km[2], km[3]
                vim.keymap.set("n", lhs, function() toggle_panel(panel) end,
                    { desc = "Debug: " .. desc })
            end

            vim.keymap.set("n", "<leader>dC", function() dapui.close() end,
                { desc = "Debug: close all UI" })

            vim.api.nvim_create_autocmd("BufEnter", {
                group   = "DapGroup",
                pattern = "*dap-repl*",
                callback = function() vim.wo.wrap = true end,
            })
            vim.api.nvim_create_autocmd("BufWinEnter", create_nav_options("dap-repl"))
            vim.api.nvim_create_autocmd("BufWinEnter", create_nav_options("DAP Watches"))

            dapui.setup({
                layouts = layouts,
                enter   = true,
            })

            dap.listeners.before.event_terminated.dapui_config = function() dapui.close() end
            dap.listeners.before.event_exited.dapui_config     = function() dapui.close() end
        end,
    },

    {
        "jay-babu/mason-nvim-dap.nvim",
        dependencies = {
            "williamboman/mason.nvim",
            "mfussenegger/nvim-dap",
            "neovim/nvim-lspconfig",
        },
        config = function()
            require("mason-nvim-dap").setup({
                ensure_installed    = {},
                automatic_installation = true,
                handlers = {
                    function(config)
                        require("mason-nvim-dap").default_setup(config)
                    end,
                    delve = function(config)
                        -- Launch current file, no args
                        table.insert(config.configurations, 1, {
                            type    = "delve",
                            name    = "Launch file",
                            request = "launch",
                            program = "${file}",
                            outputMode = "remote",
                        })
                        -- Launch current file, prompt for args
                        table.insert(config.configurations, 1, {
                            type    = "delve",
                            name    = "Launch file (with args)",
                            request = "launch",
                            program = "${file}",
                            outputMode = "remote",
                            args = function()
                                return vim.split(vim.fn.input("args> "), " ")
                            end,
                        })
                        require("mason-nvim-dap").default_setup(config)
                    end,
                },
            })
        end,
    },
}
