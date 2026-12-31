return {
    'selimacerbas/mdkite.nvim',
    enabled = true,
    cmd = 'MdKite',
    dependencies = {
        { 'selimacerbas/kitehost.nvim', lazy = true },
    },
    config = function()
        require('mdkite').setup({
            mermaid_renderer = 'js',
        })
    end,
}
