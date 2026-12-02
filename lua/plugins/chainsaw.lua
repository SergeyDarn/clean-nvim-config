local chainsaw = require("chainsaw")
local logs = require("chainsaw.config.log-statements-data")

chainsaw.setup({
    logStatements = vim.tbl_deep_extend("keep", logs.logStatements, {
        variableLog = {
            zig = 'std.debug.print("{{marker}} {{var}}: {}\\n", .{{{var}}});',
        },
        emojiLog = {
            zig = 'std.debug.print("{{marker}} {{emoji}}\\n", .{});',
        },
    }),
})

vim.keymap.set("n", "<leader>ll", function()
    chainsaw.variableLog()
end, { desc = "Log Variable" })

vim.keymap.set("n", "<leader>lo", function()
    chainsaw.objectLog()
end, { desc = "Log Object" })

vim.keymap.set("n", "<leader>ls", function()
    chainsaw.emojiLog()
end, { desc = "Log Simple" })

vim.keymap.set("n", "<leader>lt", function()
    chainsaw.timeLog()
end, { desc = "Log Measure Time" })
