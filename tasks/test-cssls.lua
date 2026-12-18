-- Check the actual CSS language server and Tailwind custom-data notification.

local fixture = assert(vim.env.DOTFILES_CSS_FIXTURE, "Missing CSS fixture")
vim.cmd.edit(fixture)
vim.bo.filetype = "css"
dofile("home/files/config/nvim/lua/plugins/lspconfig.lua")
local config = vim.deepcopy(vim.lsp.config.cssls)
config.name = "cssls"
config.cmd =
    { assert(vim.env.DOTFILES_CSSLS, "Missing CSS language server"), "--stdio" }
config.root_dir = vim.fn.fnamemodify(fixture, ":h")
assert(vim.lsp.start(config), "Could not start CSS language server")

local function messages()
    local found = {}
    for _, diagnostic in ipairs(vim.diagnostic.get(0)) do
        found[diagnostic.message] = true
    end
    return found
end

assert(
    vim.wait(10000, function()
        local found = messages()
        return found["Unknown at rule @madeup"]
            and found["Unknown property: 'invalid-property'"]
            and not found["Unknown at rule @theme"]
    end, 50),
    vim.inspect(messages())
)
