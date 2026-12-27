return {
    'selimacerbas/mdkite.nvim',
    enabled = true,
    cmd = 'MdKite',
    dependencies = { 'selimacerbas/kitehost.nvim' },
    config = function()
        require('mdkite').setup({
            mermaid_renderer = 'js',
        })
    end,
}
