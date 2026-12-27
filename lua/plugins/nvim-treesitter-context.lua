return {
    'nvim-treesitter/nvim-treesitter-context',
    enabled = true,
    -- Newer versions need the new scss and vim parsers, which tree-sitter-manager doesn't
    -- install yet. Remove the pin once it does.
    commit = '020b45f4e7ae427bbd1f2379079c13b34319fd3b',
    event = { 'BufReadPre', 'BufNewFile' },
    opts = {
        max_lines = '10%',
    },
}
