vim.wo.number = true
vim.wo.relativenumber = true
vim.wo.cursorline = true
vim.wo.cursorcolumn = true
-- DECLARATION: Mark trailing spaces without adding a marker to every line.
vim.wo.list = true
vim.wo.listchars = "tab:␉·,trail:␠,nbsp:¬"
vim.wo.showbreak = "↪"
vim.opt.termguicolors = true
vim.api.nvim_create_autocmd("TextYankPost", {
    pattern = "*",
    callback = function()
        vim.highlight.on_yank()
    end,
    desc = "Highlight briefly on yank",
})
-- DECLARATION: Identify each tab by its active window's project directory.
function MyTabLine()
    local tabline = ""
    for index = 1, vim.fn.tabpagenr("$") do
        if index == vim.fn.tabpagenr() then
            tabline = tabline .. "%#TabLineSel#"
        else
            tabline = tabline .. "%#TabLine#"
        end

        local win_num = vim.fn.tabpagewinnr(index)
        local working_directory = vim.fn.getcwd(win_num, index)
        local project_name = vim.fn.fnamemodify(working_directory, ":t")
        tabline = tabline .. " " .. project_name .. " "
    end

    tabline = tabline .. "%#TabLineFill#%T"

    return tabline
end

vim.go.tabline = "%!v:lua.MyTabLine()"
-- DECLARATION: Complete the common prefix before listing command-line
-- candidates.
vim.opt.wildmode = { "longest", "list" }
vim.opt.completeopt = { "menu", "menuone", "longest", "preview" }
vim.opt.laststatus = 3
vim.api.nvim_create_autocmd("FileType", {
    pattern = {
        "markdown",
        "text",
        "gitcommit",
        "gitrebase",
        "mail",
        "tex",
        "asciidoc",
        "rst",
        "norg",
    },
    command = "setlocal spell",
})
-- KNOWLEDGE: The cjk flag keeps English spell checking from flagging CJK
-- text.
vim.opt.spelllang = { "en_us", "cjk" }
vim.opt.spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"

vim.wo.scrolloff = 3
vim.opt.modeline = false
vim.opt.confirm = true
vim.opt.ignorecase = true
vim.opt.showmatch = true
vim.opt.matchtime = 1
vim.opt.smartcase = true
-- KNOWLEDGE: With gdefault, an explicit g restricts substitution to one match
-- per line.
vim.opt.gdefault = true
vim.api.nvim_create_autocmd("FileType", {
    pattern = "*",
    callback = function()
        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo[0][0].foldmethod = "expr"
    end,
    desc = "Enable Tree-sitter folding for all filetypes",
})
vim.treesitter.language.register("jsx", "javascriptreact")
vim.treesitter.language.register("tsx", "typescriptreact")
vim.opt.undofile = true
vim.opt.splitright = true
vim.opt.splitbelow = true
-- KNOWLEDGE: The virtual environment may lack pynvim. The Nushell lookup
-- assumes the next Python on PATH is the host interpreter.
local which_command
if vim.fn.exists("$VIRTUAL_ENV") == 1 then
    which_command = "which -a python | get 1.path"
else
    which_command = "which python | get 0.path"
end
local python_path =
    vim.fn.substitute(vim.fn.system(which_command), "\n", "", "g")
vim.g.python3_host_prog = python_path

vim.loader.enable()

-- DECLARATION: Keep comma available to repeat character searches in reverse.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.keymap.set(
    "c",
    "w!!",
    "w !run0 --pipe tee %",
    { desc = "🛠️ Save with elevated privileges." }
)

vim.keymap.set(
    "n",
    "<leader>w",
    ":wall<cr>",
    { desc = "🛠️ Quick save all." }
)
vim.keymap.set("n", "<leader>q", ":q<cr>", { desc = "🛠️ Quick quit." })
vim.keymap.set(
    "n",
    "<leader> ",
    ":nohlsearch<cr>",
    { desc = "🛠️ Quick no highlight." }
)
vim.keymap.set(
    "v",
    "<leader>y",
    '"+y',
    { desc = "🛠️ Copy to system clipboard" }
)
vim.keymap.set(
    "n",
    "<leader>p",
    '"+p',
    { desc = "🛠️ Paste from system clipboard" }
)

vim.keymap.set(
    "n",
    "<leader>n",
    "<Cmd>tabnew<CR>",
    { desc = "Open a new tabpage" }
)
vim.keymap.set(
    "n",
    "<leader>1",
    "1gt<cr>",
    { desc = "🛠️ Jump to the first tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>2",
    "2gt<cr>",
    { desc = "🛠️ Jump to the second tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>3",
    "3gt<cr>",
    { desc = "🛠️ Jump to the third tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>4",
    "4gt<cr>",
    { desc = "🛠️ Jump to the fourth tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>5",
    "5gt<cr>",
    { desc = "🛠️ Jump to the fifth tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>6",
    "6gt<cr>",
    { desc = "🛠️ Jump to the sixth tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>7",
    "7gt<cr>",
    { desc = "🛠️ Jump to the seventh tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>8",
    "8gt<cr>",
    { desc = "🛠️ Jump to the eighth tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>9",
    "9gt<cr>",
    { desc = "🛠️ Jump to the ninth tabpage." }
)
vim.keymap.set(
    "n",
    "<leader>0",
    "10gt<cr>",
    { desc = "🛠️ Jump to the tenth tabpage." }
)

-- DECLARATION: Highlight the word in place and show only other files in
-- quickfix.
local function map_star_with_rg()
    local word = vim.fn.expand("<cword>")
    local _ = vim.fn.escape(word, [[\/.*$^~[]])

    local pattern = [[\V\<]] .. vim.fn.escape(word, [[/\]]) .. [[\>]]
    vim.fn.setreg("/", pattern)
    vim.fn.histadd("/", vim.fn.getreg("/"))
    vim.opt.hlsearch = true

    local cursor_pos = vim.fn.getcurpos()

    local current_file = vim.fn.expand("%:p")
    local rg_cmd = { "rg", "--vimgrep", "--smart-case", word }
    local output = vim.fn.systemlist(rg_cmd)

    if vim.v.shell_error ~= 0 or #output == 0 then
        return
    end

    local other_files = {}
    for _, line in ipairs(output) do
        local file_path = line:match("^(.-):%d+:%d+:")
        if file_path then
            local abs_path = vim.fn.fnamemodify(file_path, ":p")
            if abs_path ~= current_file then
                table.insert(other_files, line)
            end
        end
    end

    if #other_files > 0 then
        local winid = vim.fn.win_getid()
        local view = vim.fn.winsaveview()

        vim.fn.setqflist({}, " ", {
            title = "rg results for: " .. word,
            lines = other_files,
        })
        vim.cmd("copen")

        vim.fn.win_gotoid(winid)
        vim.fn.winrestview(view)

        vim.fn.cursor(cursor_pos[2], cursor_pos[3])
    end
end
vim.keymap.set(
    "n",
    "*",
    map_star_with_rg,
    { desc = "🛠️ Search word with rg and show QuickFix if used elsewhere" }
)

vim.keymap.set("n", "<F3>", function()
    vim.cmd("cclose")
    vim.cmd("lclose")
end, { desc = "Close Quickfix/Location List" })

vim.keymap.set("n", "<F4>", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "🛠️ Toggle inlay hints" })

vim.keymap.set("n", "<F5>", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
end, { desc = "🛠️ Toggle diagnostics" })

-- EXPLANATION: Open the quickfix entry in a vertical split.
vim.keymap.set(
    "n",
    "<F6>",
    "<C-w><CR><C-w>L",
    { noremap = true, silent = true }
)

vim.keymap.set("n", "[e", function()
    vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "G🛠️ o to previous error" })

vim.keymap.set("n", "]e", function()
    vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
end, { desc = "🛠️ Go to next error" })

vim.keymap.set("n", "<leader>rtw", ":%s/\\s\\+$//e<CR>", {
    desc = "🛠️ Remove trailing whitespace (current file)",
})

vim.keymap.set(
    "n",
    "<leader>h",
    "<C-W>h",
    { desc = "🛠️ Quick move from right to left between windows." }
)
vim.keymap.set(
    "n",
    "<leader>j",
    "<C-W>j",
    { desc = "🛠️ Quick move from up to down between windows." }
)
vim.keymap.set(
    "n",
    "<leader>k",
    "<C-W>k",
    { desc = "🛠️ Quick move from down to up between windows." }
)
vim.keymap.set(
    "n",
    "<leader>l",
    "<C-W>l",
    { desc = "🛠️ Quick move from left to right between windows." }
)

vim.keymap.set(
    "n",
    "<leader>v",
    ":vsplit<cr>",
    { desc = "🛠️ Quick split vertically." }
)
vim.keymap.set(
    "n",
    "<leader>s",
    ":split<cr>",
    { desc = "🛠️ Quick split horizontally." }
)

vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0
