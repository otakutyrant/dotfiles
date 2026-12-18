local neo_tree = {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    -- KNOWLEDGE: neo-tree handles its own lazy loading.
    lazy = false,
    ---@module "neo-tree"
    opts = {
        sort_function = require("neotree_sort").sort,
        event_handlers = {
            {
                event = "neo_tree_buffer_enter",
                handler = function(_)
                    vim.cmd([[ setlocal number ]])
                    vim.cmd([[ setlocal relativenumber ]])
                end,
            },
        },
        filesystem = {
            use_libuv_file_watcher = true,
        },
        -- DECLARATION: Surface Git staging errors even for untracked nodes.
        commands = {
            git_add_node = function(state)
                local node = state.tree:get_node()
                if not node or node.type == "message" then
                    return
                end
                local path = node:get_id()
                local output = vim.fn.system({ "git", "add", "--", path })
                if vim.v.shell_error ~= 0 then
                    vim.notify(
                        "git add failed:\n" .. output,
                        vim.log.levels.ERROR
                    )
                    return
                end
                local events = require("neo-tree.events")
                events.fire_event(events.GIT_EVENT)
            end,
            next_modified_file = function(state)
                require("neotree_git_nav").next_modified(state)
            end,
            prev_modified_file = function(state)
                require("neotree_git_nav").prev_modified(state)
            end,
        },
        window = {
            -- DECLARATION: Match Telescope's split shortcuts.
            mappings = {
                ["<C-v>"] = "open_vsplit",
                ["<C-s>"] = "open_split",
                ["s"] = "noop",
                ["S"] = "noop",
                -- KNOWLEDGE: neo-tree accepts functions or registered command
                -- names here.
                ["zz"] = function()
                    vim.cmd("normal! zz")
                end,
                ["zt"] = function()
                    vim.cmd("normal! zt")
                end,
                ["zb"] = function()
                    vim.cmd("normal! zb")
                end,
                ["<leader>gb"] = "git_add_node",
                -- KNOWLEDGE: These mappings share keys with gitsigns, which
                -- only maps file buffers.
                ["]c"] = "next_modified_file",
                ["[c"] = "prev_modified_file",
            },
        },
    },
    config = function(_, opts)
        require("neo-tree").setup(opts)

        -- KNOWLEDGE: External Git operations can change the index without
        -- touching tree entries.
        vim.api.nvim_create_autocmd(
            { "FocusGained", "TermClose", "TermLeave" },
            {
                group = vim.api.nvim_create_augroup(
                    "NeoTreeAutoRefresh",
                    { clear = true }
                ),
                callback = function()
                    local ok, manager =
                        pcall(require, "neo-tree.sources.manager")
                    if ok then
                        pcall(manager.refresh, "filesystem")
                    end
                end,
            }
        )
    end,
    keys = {
        {
            -- DECLARATION: Reserve F1 for the file tree.
            "<F1>",
            ":Neotree toggle<CR>",
            { desc = "🛠️ Toggle neo-tree." },
        },
    },
}

vim.api.nvim_set_hl(0, "LualineInlayOn", { fg = "#00ff00", bold = true })
vim.api.nvim_set_hl(0, "LualineInlayOff", { fg = "#ff0000", bold = true })
local function inlay_hint_status()
    local status = vim.lsp.inlay_hint.is_enabled() and " Inlay"
        or " Inlay"
    local highlight = vim.lsp.inlay_hint.is_enabled() and "%#LualineInlayOn#"
        or "%#LualineInlayOff#"
    return highlight .. status
end

local lualine = {
    "nvim-lualine/lualine.nvim",
    lazy = false,
    opts = {
        sections = {
            lualine_a = {
                "lsp_status",
            },
            lualine_c = {
                {
                    "filename",
                    -- EXPLANATION: Display the path relative to the working
                    -- directory.
                    path = 1,
                    color = { fg = "black", bg = "#95cb82", gui = "bold" },
                },
            },
            lualine_y = {
                "%{get(g:, 'real_colors_name')}",
                inlay_hint_status,
            },
        },
    },
}

local indentline = {
    "lukas-reineke/indent-blankline.nvim",
    opts = {},
    main = "ibl",
}

local rainbow_delimiters = {
    "HiPhish/rainbow-delimiters.nvim",
}

local nvim_web_devicons = {
    "nvim-tree/nvim-web-devicons",
    opts = {},
    lazy = true,
}

local whichkey = {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {},
    keys = {
        {
            "<leader>?",
            function()
                require("which-key").show({ global = false })
            end,
            desc = "🛠️ Buffer Local Keymaps (which-key)",
        },
    },
}

local gitsigns = {
    "lewis6991/gitsigns.nvim",
    opts = {
        -- KNOWLEDGE: Attach to new files so stage_buffer can add them to the
        -- index.
        attach_to_untracked = true,
        on_attach = function(bufnr)
            local gs = require("gitsigns")

            vim.keymap.set(
                "n",
                "]c",
                gs.next_hunk,
                { buffer = bufnr, desc = "Next git hunk" }
            )

            vim.keymap.set(
                "n",
                "[c",
                gs.prev_hunk,
                { buffer = bufnr, desc = "Previous git hunk" }
            )

            vim.keymap.set("n", "<leader>gb", function()
                gs.stage_buffer()
            end, { buffer = bufnr, desc = "Git: Stage Buffer" })

            vim.keymap.set("n", "<leader>gh", function()
                gs.stage_hunk()
            end, { buffer = bufnr, desc = "Git: Stage Hunk" })
        end,
    },
}

return {
    neo_tree,
    lualine,
    indentline,
    rainbow_delimiters,
    nvim_web_devicons,
    whichkey,
    gitsigns,
}
