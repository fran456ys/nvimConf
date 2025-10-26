return {
    {
        "stevearc/conform.nvim",
        -- event = 'BufWritePre', -- uncomment for format on save
        opts = require "configs.conform",
    },

    -- These are some examples, uncomment them if you want to see them work!
    {
        "neovim/nvim-lspconfig",
        config = function()
            require "configs.lspconfig"
        end,
    },

    {
        "tpope/vim-dadbod",
        lazy = true, -- Cambiado a lazy = true
        cmd = { "DB", "DBUI" }, -- Solo cargar cuando se usen estos comandos
    },

    {
        "kristijanhusak/vim-dadbod-completion",
        dependencies = { "tpope/vim-dadbod" },
        lazy = true, -- Cambiado a lazy = true
        ft = { "sql", "mysql", "plsql", "mongo" }, -- Solo cargar para archivos SQL
    },

    {
        "kristijanhusak/vim-dadbod-ui",
        dependencies = {
            "tpope/vim-dadbod",
            "kristijanhusak/vim-dadbod-completion",
        },
        lazy = true, -- Cambiado a lazy = true
        cmd = { "DBUI", "DBUIToggle", "DBUIAddConnection" }, -- Solo cargar con estos comandos

        config = function()
            vim.g.db_ui_auto_execute_table_helpers = 1
            vim.g.db_ui_use_nerd_fonts = 1
            vim.g.db_ui_save_location = "/mnt/datos/dbui_queries"

            -- Configuraciones para mejor formato de salida
            vim.g.db_ui_show_database_icon = 1
            vim.g.db_ui_force_echo_notifications = 1
            vim.g.db_ui_disable_mappings = 0
            vim.g.db_ui_buffer_name_generator = function(opts)
                return opts.schema .. "." .. opts.table .. "-" .. opts.dbname
            end
            vim.g.db_ui_win_position = "left"
            vim.g.db_ui_winwidth = 30

            -- Autocomandos para mejorar la visualización
            vim.api.nvim_create_autocmd("FileType", {
                pattern = "dbout",
                callback = function()
                    vim.wo.wrap = false
                    vim.wo.number = false
                    vim.wo.relativenumber = false
                    vim.wo.signcolumn = "no"
                    vim.bo.textwidth = 0
                    vim.wo.colorcolumn = ""
                end,
            })

            -- CONFIGURACIÓN MEJORADA PARA SQL
            vim.api.nvim_create_autocmd("FileType", {
                pattern = { "sql", "mysql", "plsql" },
                callback = function()
                    local cmp = require "cmp"
                    -- Configuración específica para archivos SQL que no interfiera con JS
                    cmp.setup.buffer {
                        sources = cmp.config.sources {
                            { name = "vim-dadbod-completion", priority = 1000 },
                            { name = "nvim_lsp", priority = 800 },
                            { name = "buffer", priority = 500 },
                            { name = "path", priority = 250 },
                        },
                    }
                end,
            })
        end,
    },

    {
        "kopecmaciej/vi-mongo.nvim",
        config = function()
            require("vi-mongo").setup()
        end,
        cmd = { "ViMongo" },
        keys = {
            { "<leader>vm", "<cmd>ViMongo<cr>", desc = "ViMongo" },
        },
    },

    {
        "nvim-lua/plenary.nvim",
    },

    -- dap-ui cargado antes de nvim-dap config
    {
        "rcarriga/nvim-dap-ui",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "mfussenegger/nvim-dap",
            "nvim-neotest/nvim-nio",
        },
        config = function()
            local ok, dapui = pcall(require, "dapui")
            if ok then
                dapui.setup {
                    icons = { expanded = "▾", collapsed = "▸", current_frame = "▸" },
                    mappings = {
                        expand = { "<CR>", "<2-LeftMouse>" },
                        open = "o",
                        remove = "d",
                        edit = "e",
                        repl = "r",
                        toggle = "t",
                    },
                    layouts = {
                        {
                            elements = {
                                { id = "scopes", size = 0.25 },
                                { id = "breakpoints", size = 0.25 },
                                { id = "stacks", size = 0.25 },
                                { id = "watches", size = 0.25 },
                            },
                            size = 40,
                            position = "left",
                        },
                        {
                            elements = {
                                "repl",
                                "console",
                            },
                            size = 10,
                            position = "bottom",
                        },
                    },
                    floating = {
                        max_height = nil,
                        max_width = nil,
                        border = "single",
                        mappings = {
                            close = { "q", "<Esc>" },
                        },
                    },
                    windows = { indent = 1 },
                    render = {
                        max_type_length = nil,
                        max_value_lines = 100,
                    },
                }
            end
        end,
    },

    -- nvim-dap y dap-go
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            "leoluz/nvim-dap-go",
            "mxsdev/nvim-dap-vscode-js",
        },

        config = function()
            local dap = require "dap"
            local dapgo = require "dap-go"
            dapgo.setup()

            -- Configuración simplificada usando js-debug-adapter de Mason
            require("dap-vscode-js").setup {
                debugger_path = vim.fn.stdpath "data" .. "/mason/packages/js-debug-adapter",
                debugger_cmd = { "js-debug-adapter" },
                adapters = { "pwa-node", "pwa-chrome", "pwa-msedge", "node-terminal", "pwa-extensionHost" },
            }

            dap.adapters["pwa-node"] = {
                type = "server",
                host = "localhost",
                port = "${port}",
                executable = {
                    command = "node",
                    args = {
                        vim.fn.stdpath "data" .. "/mason/packages/js-debug-adapter/js-debug/src/dapDebugServer.js",
                        "${port}",
                    },
                },
            }
            -- Configuraciones para JavaScript/TypeScript
            for _, language in ipairs { "typescript", "javascript" } do
                dap.configurations[language] = {
                    {
                        type = "pwa-node",
                        request = "launch",
                        name = "Launch file",
                        program = "${file}",
                        cwd = "${workspaceFolder}",
                    },
                    {
                        type = "pwa-node",
                        request = "launch",
                        name = "npm run dev",
                        runtimeExecutable = "npm",
                        runtimeArgs = { "run", "dev" },
                        cwd = "${workspaceFolder}",
                        console = "integratedTerminal",
                        sourceMaps = true,
                    },
                    {
                        type = "pwa-node",
                        request = "attach",
                        name = "Attach",
                        processId = require("dap.utils").pick_process,
                        cwd = "${workspaceFolder}",
                    },
                }
            end

            -- Integración con dap-ui
            local ok, dapui = pcall(require, "dapui")
            if ok then
                dap.listeners.after.event_initialized["dapui_config"] = function()
                    dapui.open()
                end
                dap.listeners.before.event_terminated["dapui_config"] = function()
                    dapui.close()
                end
                dap.listeners.before.event_exited["dapui_config"] = function()
                    dapui.close()
                end
            end
        end,
    },

    {
        "nvim-tree/nvim-tree.lua",
        opts = {
            filters = {
                dotfiles = false,
                git_ignored = false,
            },
        },
    },
    -- test new blink
    -- { import = "nvchad.blink.lazyspec" },

    -- {
    -- 	"nvim-treesitter/nvim-treesitter",
    -- 	opts = {
    -- 		ensure_installed = {
    -- 			"vim", "lua", "vimdoc",
    --      "html", "css"
    -- 		},
    -- 	},
    -- },
}
