local function handle_lsp_detach(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if not client then
        return
    end

    vim.lsp.buf.clear_references()
    vim.api.nvim_clear_autocmds({ group = "kickstart-lsp-highlight", buffer = event.buf })

    --
    -- Stop the lsp after all the buffers with it are closed
    -- (Primarily neededfor lua-lsp that eats up more than 1gb of ram
    --  + there are multiple of them - 1 per lua project
    --  + sometimes they duplicate too)
    --
    local other_buffers = vim.tbl_filter(function(buf)
        return (buf ~= event.buf) and vim.api.nvim_buf_is_valid(buf)
    end, vim.tbl_keys(client.attached_buffers))

    if #other_buffers == 0 then
        --
        -- Defer slightly to avoid race conditions during buffer wipes or reloads
        -- + a second double check to make sure that there's really no buffers that need the lsp
        --
        vim.defer_fn(function()
            if #client.attached_buffers == 0 then
                client:stop()
            end
        end, 500)
    end
end

--
-- The following two autocommands are used to highlight references of the
-- word under your cursor when your cursor rests there for a little while.
--    See `:help CursorHold` for information about when this is executed
--
-- When you move your cursor, the highlights will be cleared (the second autocommand).
--
local function highlight_on_hover(event)
    local client = vim.lsp.get_client_by_id(event.data.client_id)
    local is_highlight_supported = client and client:supports_method("textDocument/documentHighlight", event.buf)

    if not is_highlight_supported then
        return
    end

    local highlight_augroup = vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })

    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.document_highlight,
    })

    vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
        buffer = event.buf,
        group = highlight_augroup,
        callback = vim.lsp.buf.clear_references,
    })
end

local function handle_lsp_attach(event)
    local map = function(keys, func, desc, mode)
        mode = mode or "n"
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
    end

    map("<leader>cr", vim.lsp.buf.rename, "Rename")
    map("gt", vim.lsp.buf.type_definition, "Type Definition")

    --- @class vim.lsp.util.open_floating_preview.Opts
    local WINDOW_CONFIG = {
        border = vim.g.border_type,
        max_height = 15,
        anchor_bias = "below",
    }

    map("gi", function()
        vim.lsp.buf.hover(vim.tbl_extend("keep", {
            max_width = 60,
        }, WINDOW_CONFIG))
    end, "Code Docs")

    map("ge", function()
        vim.diagnostic.open_float(vim.tbl_extend("keep", {
            max_width = 50,
        }, WINDOW_CONFIG))
    end, "Line Error")

    vim.api.nvim_create_autocmd("LspDetach", {
        group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
        callback = handle_lsp_detach,
    })

    highlight_on_hover(event)
end

vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
    callback = handle_lsp_attach,
})
