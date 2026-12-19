local util = require('eagle.util')
local config = require('eagle.config')

local M = {}

local function notify_empty(bufnr)
    if not config.options.notify_on_empty or not vim.api.nvim_buf_is_valid(bufnr) then
        return
    end

    if not config.options.show_lsp_info then
        vim.notify("No diagnostics at cursor", vim.log.levels.INFO)
        return
    end

    local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/hover" })
    if #clients == 0 then
        vim.notify("No LSP with hover support attached", vim.log.levels.INFO)
    else
        local names = vim.tbl_map(function(c) return c.name end, clients)
        vim.notify("No information available from " .. table.concat(names, ", "), vim.log.levels.INFO)
    end
end

-- Function for keyboard-driven rendering (no delays, no mouse checks)
function M.render_keyboard_mode()
    if util.is_eagle_win_valid() then
        if vim.api.nvim_get_current_win() == util.eagle_win then
            util.close_eagle_win()
            return
        else
            vim.api.nvim_set_current_win(util.eagle_win)
            return
        end
    end
    local bufnr = vim.api.nvim_get_current_buf()
    util.load_diagnostics(true)

    if config.options.show_lsp_info then
        util.load_lsp_info(true, function()
            if #util.diagnostic_messages == 0 and #util.lsp_info == 0 then
                notify_empty(bufnr)
                return
            end
            util.create_eagle_win(true)
        end)
    else
        if #util.diagnostic_messages == 0 then
            notify_empty(bufnr)
            return
        end
        util.create_eagle_win(true)
    end
end

return M
