local U = require('catppuccin.utils.colors')

-- Resolve the palette on every call, so it follows background changes
-- (macOS appearance switch or :ToggleTheme)
local function get_color()
    local flavour = vim.o.background == 'dark' and 'mocha' or 'latte'
    return require('catppuccin.palettes').get_palette(flavour)
end

vim.api.nvim_create_autocmd('ModeChanged', {
    pattern = { '*:v', '*:V', '*:', 'v:*', 'V:*', ':*', '*:R', 'R:*' },
    callback = function()
        local color = get_color()
        local mode = vim.fn.mode()

        if mode == 'v' or mode == 'V' or mode == '\22' then
            vim.cmd('highlight Cursor guibg=' .. color.mauve)
        elseif mode == 'R' or mode == 'r' then
            vim.cmd('highlight CursorLine guibg=' .. U.darken(color.pink, 0.15, color.base))
        else
            vim.cmd('highlight Cursor guibg=' .. color.text)
            vim.cmd('highlight CursorLine guibg=' .. color.mantle)
        end
    end,
})

vim.on_key(function(key)
    if key == 'r' and vim.fn.mode() == 'n' then
        local color = get_color()
        vim.cmd('highlight CursorLine guibg=' .. U.darken(color.pink, 0.15, color.base))
        vim.defer_fn(function()
            if vim.fn.mode() == 'n' then
                vim.cmd('highlight CursorLine guibg=' .. get_color().mantle)
            end
        end, 100)
    end
end, vim.api.nvim_create_namespace('cursor_replace_one'))

vim.api.nvim_create_autocmd({ 'InsertEnter', 'WinLeave' }, {
    callback = function()
        local color = get_color()
        vim.cmd('highlight CursorLine guibg=' .. U.darken(color.green, 0.15, color.base))
    end,
})

vim.api.nvim_create_autocmd({ 'InsertLeave', 'WinEnter' }, {
    callback = function()
        vim.cmd('highlight CursorLine guibg=' .. get_color().mantle)
    end,
})

-- Re-apply after a theme change, since the colorscheme resets Cursor/CursorLine
vim.api.nvim_create_autocmd('ColorScheme', {
    group = vim.api.nvim_create_augroup('CursorThemeReload', { clear = true }),
    callback = function()
        local color = get_color()
        vim.cmd('highlight Cursor guibg=' .. color.text)
        vim.cmd('highlight CursorLine guibg=' .. color.mantle)
    end,
})
