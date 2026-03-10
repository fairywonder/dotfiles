-- Bootstrap lazy.nvim
vim.opt.rtp:prepend(vim.fn.stdpath("data") .. "/lazy/lazy.nvim")
-- Load pywal colors
local function get_wal_colors()
    local colors = {}
    local f = io.open(os.getenv("HOME") .. "/.cache/wal/colors.sh", "r")
    if f then
        for line in f:lines() do
            local key, val = line:match("^(%w+)='(#%x+)'")
            if key and val then colors[key] = val end
        end
        f:close()
    end
    return colors
end
local wal = get_wal_colors()
-- Plugins
require("lazy").setup({
    -- Colorscheme
    {
        "AlphaTechnolog/pywal.nvim",
    },
    -- Tabs at the top
    {
        "akinsho/bufferline.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            require("bufferline").setup({
                options = {
                    separator_style = "thin",
                    show_buffer_close_icons = true,
                    show_close_icon = false,
                },
                highlights = {
                    fill = { bg = "none" },
                    background = { bg = "none", fg = wal.color8 or "#888888" },
                    buffer_selected = { bg = "none", fg = wal.foreground or "#cccccc", bold = true },
                    buffer_visible = { bg = "none", fg = wal.color8 or "#888888" },
                    separator = { bg = "none", fg = wal.color8 or "#888888" },
                    separator_selected = { bg = "none", fg = wal.color6 or "#444444" },
                    tab = { bg = "none", fg = wal.color8 or "#888888" },
                    tab_selected = { bg = "none", fg = wal.foreground or "#cccccc" },
                    tab_close = { bg = "none" },
                    close_button = { bg = "none", fg = wal.color8 or "#888888" },
                    close_button_selected = { bg = "none", fg = wal.foreground or "#cccccc" },
                    modified = { bg = "none", fg = wal.color6 or "#444444" },
                    modified_selected = { bg = "none", fg = wal.color6 or "#444444" },
                },
            })
        end,
    },
    -- Status line at the bottom
    {
        "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        config = function()
            local wal_theme = {
                normal = {
                    a = { bg = wal.color6 or "#444444", fg = wal.background or "#111111", gui = "bold" },
                    b = { bg = wal.background or "#111111", fg = wal.foreground or "#cccccc" },
                    c = { bg = wal.background or "#111111", fg = wal.color8 or "#888888" },
                },
                insert = {
                    a = { bg = wal.color2 or "#336633", fg = wal.background or "#111111", gui = "bold" },
                },
                visual = {
                    a = { bg = wal.color3 or "#666633", fg = wal.background or "#111111", gui = "bold" },
                },
                replace = {
                    a = { bg = wal.color1 or "#663333", fg = wal.background or "#111111", gui = "bold" },
                },
                inactive = {
                    a = { bg = wal.background or "#111111", fg = wal.color8 or "#888888" },
                    b = { bg = wal.background or "#111111", fg = wal.color8 or "#888888" },
                    c = { bg = wal.background or "#111111", fg = wal.color8 or "#888888" },
                },
            }
            require("lualine").setup({
                options = {
                    theme = wal_theme,
                    section_separators = { left = "", right = "" },
                    component_separators = { left = "|", right = "|" },
                },
                sections = {
                    lualine_a = { "mode" },
                    lualine_b = { "branch" },
                    lualine_c = { "filename" },
                    lualine_x = { "encoding", "fileformat", "filetype" },
                    lualine_y = { "progress" },
                    lualine_z = { "location" },
                },
            })
        end,
    },
    -- Better syntax highlighting
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            require("nvim-treesitter").setup({
                ensure_installed = { "lua", "python", "c", "cpp", "bash", "markdown" },
                highlight = { enable = true },
                indent = { enable = true },
            })
        end,
    },
    -- LSP
    {
        "neovim/nvim-lspconfig",
        config = function()
            vim.lsp.config("pyright", {})
            vim.lsp.config("lua_ls", {
                settings = {
                    Lua = {
                        diagnostics = { globals = { "vim" } },
                    },
                },
            })
            vim.lsp.enable({ "pyright", "lua_ls" })
        end,
    },
    -- Mason - LSP installer
    {
        "williamboman/mason.nvim",
        config = function()
            require("mason").setup()
        end,
    },
    {
        "williamboman/mason-lspconfig.nvim",
        config = function()
            require("mason-lspconfig").setup({
                ensure_installed = { "lua_ls" },
                automatic_installation = false,
            })
        end,
    },
    -- Autocompletion
    {
        "hrsh7th/nvim-cmp",
        dependencies = {
            "hrsh7th/cmp-nvim-lsp",
            "hrsh7th/cmp-buffer",
            "hrsh7th/cmp-path",
            "L3MON4D3/LuaSnip",
            "saadparwaiz1/cmp_luasnip",
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")
            cmp.setup({
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },
                mapping = cmp.mapping.preset.insert({
                    ["<Tab>"] = cmp.mapping.select_next_item(),
                    ["<S-Tab>"] = cmp.mapping.select_prev_item(),
                    ["<CR>"] = cmp.mapping.confirm({ select = true }),
                    ["<C-Space>"] = cmp.mapping.complete(),
                }),
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },
                    { name = "buffer" },
                    { name = "path" },
                }),
            })
        end,
    },
    -- Autopairs
    {
        "windwp/nvim-autopairs",
        event = "InsertEnter",
        config = function()
            require("nvim-autopairs").setup()
        end,
    },
})
-- General settings
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true
vim.opt.smartindent = true
vim.opt.termguicolors = true
vim.opt.background = "dark"
-- Colorscheme
vim.cmd("colorscheme pywal")
-- Transparency
vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
vim.api.nvim_set_hl(0, "LineNr", { bg = "none" })
vim.api.nvim_set_hl(0, "CursorLineNr", { bg = "none" })
vim.api.nvim_set_hl(0, "SignColumn", { bg = "none" })
