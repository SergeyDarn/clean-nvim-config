local arena = require("arena")
local utils = require("utils")

arena.setup({
    ignore_current = true,
    buf_options = {},
    always_context = {
        "go.mod",
        "main.go",
        "package.json",
        "init.lua",
        "config.toml",
        "README.md",
    },
    keybinds = {
        ["w"] = function(win)
            local buffer_name = vim.fn.bufname(win:current().bufnr)

            utils.split_vertical(buffer_name)
        end,
        ["<CR>"] = function(win)
            if win == nil then
                return
            end

            local current = win:current()
            win:close()

            if current == nil or current.bufnr == nil then
                return
            end

            local info = vim.fn.getbufinfo(current.bufnr)[1]
            vim.api.nvim_set_current_buf(current.bufnr)
            vim.fn.cursor(info.lnum, 0)
        end,
    },
    algorithm = {
        recency_factor = 1,
        frequency_factor = 0.15,
    },
})

vim.keymap.set("n", "<leader>a", function()
    arena.toggle()
end, { desc = "Arena", noremap = true })
