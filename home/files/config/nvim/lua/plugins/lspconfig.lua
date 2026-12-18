local nvim_lspconfig = {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
}

vim.diagnostic.config({ float = { source = true } })

vim.lsp.enable("lua_ls")
vim.lsp.config("lua_ls", {
    -- DECLARATION: Respect project LuaLS settings outside Neovim's own
    -- configuration.
    on_init = function(client)
        if client.workspace_folders then
            local path = client.workspace_folders[1].name
            if
                path ~= vim.fn.stdpath("config")
                and (
                    vim.uv.fs_stat(path .. "/.luarc.json")
                    or vim.uv.fs_stat(path .. "/.luarc.jsonc")
                )
            then
                return
            end
        end

        client.config.settings.Lua =
            vim.tbl_deep_extend("force", client.config.settings.Lua, {
                runtime = {
                    version = "LuaJIT",
                    path = { "lua/?.lua", "lua/?/init.lua" },
                },
                workspace = {
                    checkThirdParty = false,
                    library = {
                        vim.env.VIMRUNTIME,
                        -- KNOWLEDGE: LuaLS needs luv definitions to recognize
                        -- vim.uv.fs_stat.
                        "${3rd}/luv/library",
                    },
                },
            })
    end,
    settings = {
        Lua = {
            -- DECLARATION: Leave Lua formatting to StyLua.
            format = { enable = false },
        },
    },
})

vim.lsp.enable("ruff")
vim.lsp.config("ruff", {})
vim.lsp.enable("basedpyright")
vim.lsp.config("basedpyright", {
    root_marker = {
        "pyproject.toml",
        "setup.cfg",
        "requirements.txt",
        "Pipfile",
        "pyrightconfig.json",
        ".git",
    },
    settings = {
        basedpyright = {
            -- DECLARATION: Leave import organization to Ruff.
            disableOrganizeImports = true,
        },
    },
    -- KNOWLEDGE: The client must interpret diagnostic offsets as UTF-8 bytes.
    capabilities = vim.lsp.protocol.make_client_capabilities(),
    on_init = function(client)
        client.offset_encoding = "utf-8"
    end,
})

vim.lsp.enable("nushell")
vim.lsp.config("nushell", {})

vim.lsp.enable("taplo")
vim.lsp.config("taplo", {})

local capabilities = vim.lsp.protocol.make_client_capabilities()
capabilities.textDocument.completion.completionItem.snippetSupport = true

vim.lsp.config("html", {
    capabilities = capabilities,
})
vim.lsp.enable("html")

vim.lsp.config("cssls", {
    capabilities = capabilities,
    settings = {
        css = { validate = true },
        scss = { validate = true },
        less = { validate = true },
    },
    on_init = function(client)
        -- KNOWLEDGE: CSS LS accepts its custom-data URI array as one
        -- notification argument.
        local custom_data = vim.fn.stdpath("config")
            .. "/tailwind-css-data.json"
        client:notify(
            "css/customDataChanged",
            { { vim.uri_from_fname(custom_data) } }
        )
    end,
})
vim.lsp.enable("cssls")

vim.lsp.config("tailwindcss", {})
vim.lsp.enable("tailwindcss")

vim.lsp.config("oxlint", {})
vim.lsp.enable("oxlint")

local ts_ls = {
    "pmizio/typescript-tools.nvim",
    opts = {},
}

vim.lsp.config("prismals", {})
vim.lsp.enable("prismals")

vim.lsp.config("nixd", {})
vim.lsp.enable("nixd")

return {
    nvim_lspconfig,
    ts_ls,
}
