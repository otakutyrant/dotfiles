local telescope = {
    "nvim-telescope/telescope.nvim",
    dependencies = {
        { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    config = function()
        require("telescope").load_extension("fzf")
    end,
    keys = {
        {
            "<leader>ff",
            function()
                require("telescope.builtin").find_files()
            end,
            { desc = "🛠️ Telescope find files" },
        },
        {
            "<leader>fg",
            function()
                require("telescope.builtin").live_grep()
            end,
            { desc = "🛠️ Telescope live grep" },
        },
        {
            "<leader>fb",
            function()
                require("telescope.builtin").buffers()
            end,
            { desc = "🛠️ Telescope buffers" },
        },
        {
            "<leader>fh",
            function()
                require("telescope.builtin").help_tags()
            end,
            { desc = "🛠️ Telescope find help tags" },
        },
        {
            "<leader>fr",
            function()
                require("telescope.builtin").registers()
            end,
            { desc = "🛠️ Telescope registers" },
        },
    },
}
local fFHighlight = {
    "kevinhwang91/nvim-fFHighlight",
    opts = {},
    event = "VeryLazy",
}

return {
    telescope,
    fFHighlight,
}
