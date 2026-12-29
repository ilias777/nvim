return {
    'NvimTeX/vimtex',
    ft = 'tex',
    init = function()
        vim.g.vimtex_view_method = 'skim'
    end,
}
