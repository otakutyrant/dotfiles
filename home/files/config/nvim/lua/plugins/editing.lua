local comment = {
    "numToStr/Comment.nvim",
    opts = {},
    event = "VeryLazy",
}

local surround = {
    "kylechui/nvim-surround",
    opts = {},
    version = "*",
    event = "VeryLazy",
}

-- DECLARATION: Let project configuration determine formatting for each
-- buffer.
local conform = {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    opts = {
        formatters_by_ft = {
            html = { "prettier" },
            css = { "prettier" },
            javascript = { "prettier" },
            javascriptreact = { "prettier" },
            typescript = { "prettier" },
            typescriptreact = { "prettier" },
            json = { "prettier" },
            jsonc = { "prettier" },
            yaml = { "prettier" },
            markdown = { "prettier" },
            python = { "ruff_format" },
            toml = { "taplo" },
            lua = { "stylua" },
            nix = { "nixfmt" },
        },
        format_on_save = {
            timeout_ms = 1000,
        },
    },
}

return {
    comment,
    surround,
    conform,
}
