return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        install_dir = vim.fn.stdpath("data") .. "/ts-install",
        -- Disable nvim-treesitter's own installer; ts-install takes over
        init = function()
            vim.g.loaded_nvim_treesitter = 1
            -- Prevent 0.12 built-in ftplugins from auto-starting treesitter
            vim.g.ts_highlight_enable_new_loader = false
        end,
        config = function()
            require("nvim-treesitter").setup({
                install_dir = vim.fn.stdpath("data") .. "/ts-install",
            })
        end,
    },
    {
        "lewis6991/ts-install.nvim",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        build = ":TSUpdate",
        config = function()
            require("ts-install").setup({
                install_dir = vim.fn.stdpath("data") .. "/ts-install",
                ensure_install = {
                    "javascript", "typescript", "lua", "bash",
                },
                auto_install = true, -- installs parser when you open a new filetype

                -- Custom parser for templ (replaces your old parser_config block)
                parsers = {
                    templ = {
                        install_info = {
                            url = "https://github.com/vrischmann/tree-sitter-templ.git",
                            files = { "src/parser.c", "src/scanner.c" },
                            branch = "master",
                        },
                    },
                },
            })

            vim.treesitter.language.register("templ", "templ")

            -- Disable Neovim 0.12's built-in auto treesitter start
            -- (it tries to start parsers before they're installed)
            vim.g.ts_highlight_enable_new_loader = false
            -- Feature activation via FileType autocmd (same as before)
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("MyTreesitter", { clear = true }),
                callback = function(args)
                    local buf = args.buf
                    local ft = vim.bo[buf].filetype

                    if ft == "html" then return end

                    local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
                    if ok and stats and stats.size > 100 * 1024 then
                        vim.notify(
                            "File larger than 100KB, treesitter disabled for performance",
                            vim.log.levels.WARN,
                            { title = "Treesitter" }
                        )
                        return
                    end

                    pcall(vim.treesitter.start, buf)
                    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"

                    if ft == "markdown" then
                        vim.bo[buf].syntax = "ON"
                    end
                end,
            })
        end,
    },
    {
        "nvim-treesitter/nvim-treesitter-context",
        dependencies = { "nvim-treesitter/nvim-treesitter" },
        config = function()
            require("treesitter-context").setup({
                enable = true,
                on_attach = function(buf)
                    if vim.bo[buf].filetype == "markdown" then
                        return false
                    end
                end,
                multiwindow = false,
                max_lines = 6,
                min_window_height = 0,
                line_numbers = true,
                multiline_threshold = 20,
                trim_scope = "outer",
                mode = "cursor",
                separator = nil,
                zindex = 20,
            })
        end,
    },
}
