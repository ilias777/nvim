local M = {}

function M.set()
    vim.keymap.set('n', '<Space>d', vim.diagnostic.open_float, { silent = true, desc = 'Open Diagnostic Window' })
    vim.keymap.set('n', '<space>q', vim.diagnostic.setloclist, { silent = true, desc = 'Send Diagnostic to Locallist' })
    vim.keymap.set('n', 'gK', function()
        local new_config = not vim.diagnostic.config().virtual_lines
        vim.diagnostic.config({ virtual_lines = new_config })
    end, { silent = true, desc = 'Toggle diagnostic virtual_lines' })
end

return M
