local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"

    local out = vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "--branch=stable",
        lazyrepo,
        lazypath,
    })

    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out, "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end

vim.opt.rtp:prepend(lazypath)

-- KNOWLEDGE: lazy.nvim reads both leaders during setup. Load editor.lua
-- first.
if vim.g.mapleader == "" or vim.g.maplocalleader == "" then
    vim.api.nvim_echo({
        { "Error: mapleader or maplocalleader is not set.\n", "ErrorMsg" },
        { "Please set them before using lazy.nvim.\n", "ErrorMsg" },
        { "\nExiting Neovim..." },
    }, true, {})
    os.exit(1)
end

require("lazy").setup("plugins")
