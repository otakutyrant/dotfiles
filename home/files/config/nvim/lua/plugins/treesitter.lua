local nvim_treesitter = {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
        local treesitter = require("nvim-treesitter")
        -- KNOWLEDGE: Several buffers can request the same parser before
        -- installation finishes.
        local installing = {}

        treesitter.setup({
            install_dir = vim.fn.stdpath("data") .. "/site",
        })

        -- DECLARATION: Install parsers on first use and leave updates to
        -- :TSUpdate.
        vim.api.nvim_create_autocmd("FileType", {
            pattern = "*",
            callback = function(event)
                local filetype = vim.bo[event.buf].filetype
                -- KNOWLEDGE: A filetype can map to a different parser, such
                -- as typescriptreact to tsx.
                local language = vim.treesitter.language.get_lang(filetype)
                if not language or installing[language] then
                    return
                end

                local parser_files = vim.api.nvim_get_runtime_file(
                    "parser/" .. language .. ".*",
                    true
                )
                if #parser_files > 0 then
                    return
                end

                installing[language] = true
                treesitter.install({ language })
            end,
            desc = "Install missing Tree-sitter parsers on demand",
        })
    end,
}

local nvim_treesitter_context = {
    "nvim-treesitter/nvim-treesitter-context",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    opts = {},
}

return {
    nvim_treesitter,
    nvim_treesitter_context,
}
