return {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    enabled = true,
    opts = {
        preset = 'helix',
        expand = 0,
        spec = {
            {
                mode = { 'n', 'v' },
                { 'gr', group = '+LSP Functions' },
                { 'grw', group = '+LSP Workspace Folders' },
                -- Descriptions for Neovim's built-in LSP mappings
                { 'gra', desc = 'LSP Code Action', mode = { 'n', 'x' } },
                { 'grn', desc = 'LSP Rename', mode = 'n' },
                { 'grr', desc = 'LSP References', mode = 'n' },
                { 'gri', desc = 'LSP Go to Implementation', mode = 'n' },
                { 'grt', desc = 'LSP Type Definition', mode = 'n' },
                { '<leader>c', group = '+Comment-Box / Context Treesitter' }, -- Comment Box
                { '<leader>d', group = '+Diffview / Debug' }, -- Diffview & nvim-dap
                { '<leader>ds', group = '+Dap Step' }, -- nvim-dap step
                { '<leader>f', group = '+File' }, -- Telescope
                { '<leader>g', group = '+Git' }, -- Git
                { '<leader>h', group = '+Hop Motion' }, -- Hop
                { '<leader>l', group = '+Lazy', icon = '💤' }, -- Lazy & LTeX
                { '<leader>m', group = '+Show Minimap' }, -- Codewindow.nvim
                { '<leader>t', group = '+ToggleTerm / Todo Comments' }, -- ToggleTerm & Todo Comments
                { '<space>b', group = '+Buffer' }, -- Bufferline.nvim
                { '<space>g', group = '+Glance LSP' }, -- Glance LSP locations
                { '<space>i', group = '+IncRename / Inlay Hints' }, -- IncRename
                { '<space>n', group = '+Noice' }, -- Noice.nvim
                { '<space>x', group = '+Trouble' }, -- Trouble.nvim
                { '<leader><tab>', group = '+Notes' }, -- nvim-notes.nvim
            },
        },
        win = {
            border = 'single',
            no_overlap = false,
            title_pos = 'center',
        },
    },
}
