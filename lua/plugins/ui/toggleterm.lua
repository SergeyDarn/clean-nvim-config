local toggleterm = require("toggleterm")

toggleterm.setup({
    size = nil,
    direction = "float",
    open_mapping = [[G]],
    insert_mappings = false,
    float_opts = {
        border = vim.g.border_type,
    },
    highlights = {
        FloatBorder = {
            guifg = "#454759",
        },
    },
})

vim.keymap.set("n", "<leader>gt", function()
    toggleterm.exec("gotest")
end, { desc = "Run gotest" })
