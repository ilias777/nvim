return {
    'nguyenvukhang/nvim-toggler',
    keys = {
        {
            '<leader>w',
            function()
                require('nvim-toggler').toggle()
            end,
            mode = { 'n', 'v' },
            desc = 'Toggle Word',
        },
    },
    opts = {
        remove_default_keybinds = true,
    },
}
