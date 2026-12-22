local root_files = {
    '.luarc.json',
    '.luarc.jsonc',
    '.luacheckrc',
    '.stylua.toml',
    'stylua.toml',
    'selene.toml',
    'selene.yml',
    '.git',
}

return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "stevearc/conform.nvim",
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "j-hui/fidget.nvim",
        {
            "saghen/blink.cmp",
            version = "*",
            opts = {
                keymap = {
                    preset = "none",
                    ["<C-p>"]     = { "select_prev", "fallback" },
                    ["<C-n>"]     = { "select_next", "fallback" },
                    ["<C-y>"]     = { "accept" },
                    ["<C-Space>"] = { "show", "fallback" },
                },
                appearance = {
                    kind_icons = {
                        Text          = "󰉿",
                        Method        = "󰆧",
                        Function      = "󰊕",
                        Constructor   = "",
                        Field         = "󰜢",
                        Variable      = "󰀫",
                        Class         = "󰠱",
                        Interface     = "",
                        Module        = "",
                        Property      = "󰜢",
                        Unit          = "󰑭",
                        Value         = "󰎠",
                        Enum          = "",
                        Keyword       = "󰌋",
                        Snippet       = "",
                        Color         = "󰏘",
                        File          = "󰈙",
                        Reference     = "󰈇",
                        Folder        = "󰉋",
                        EnumMember    = "",
                        Constant      = "󰏿",
                        Struct        = "󰙅",
                        Event         = "",
                        Operator      = "󰆕",
                        TypeParameter = "",
                    },
                },
                sources = {
                    default = { "lsp", "path", "snippets", "buffer" },
                },
                completion = {
                    documentation = { auto_show = true },
                },
            },
        },
    },
    config = function()
        require("conform").setup({
            formatters_by_ft = {
                lua        = { "stylua" },
                python     = { "black" },
                javascript = { "prettier" },
                typescript = { "prettier" },
            },
        })

        require("fidget").setup({})
        require("mason").setup()

        -- Applied to every server
        vim.lsp.config("*", {
            capabilities = require("blink.cmp").get_lsp_capabilities(),
        })

        vim.lsp.config("lua_ls", {
            root_markers = root_files,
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
                    diagnostics = { globals = { "vim" } },
                    format = {
                        enable = true,
                        defaultConfig = {
                            indent_style = "space",
                            indent_size = "2",
                        },
                    },
                },
            },
        })

        -- Installs the servers below and enables every Mason-installed server
        require("mason-lspconfig").setup({
            ensure_installed = {
                "lua_ls",
                "rust_analyzer",
                "eslint",
                "bashls",
                "ansiblels",
                "html",
                "pyright",
            },
        })

        vim.diagnostic.config({
            float = {
                focusable = false,
                style     = "minimal",
                border    = "rounded",
                source    = true,   -- was "always", deprecated in 0.10
                header    = "",
                prefix    = "",
            },
        })
    end,
}
