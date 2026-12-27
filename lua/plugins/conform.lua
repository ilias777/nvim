return {
    'stevearc/conform.nvim',
    event = { 'BufReadPre', 'BufNewFile' },
    keys = {
        {
            'grf',
            function()
                require('conform').format({ async = true, lsp_format = 'fallback' })
            end,
            desc = 'Format Buffer',
        },
    },
    opts = {
        formatters_by_ft = {
            css = { 'prettier' },
            html = { 'prettier' },
            javascript = { 'prettier' },
            typescript = { 'prettier' },
            typescriptreact = { 'prettier' },
            json = { 'prettier' },
            tex = { 'latexindent' },
            lua = { 'stylua' },
            markdown = { 'prettier' },
            php = { 'prettier' },
            python = { 'black' },
            rust = { 'rustfmt' },
            typst = { 'typstyle' },
            scss = { 'prettier' },
            vue = { 'prettier' },
            yaml = { 'yamlfmt' },
        },
        format_on_save = {
            lsp_format = 'fallback',
            async = false,
            timeout_ms = 500,
        },
        -- formatters = {
        --     latexindent = {
        --         prepend_args = { '-l', '/Users/ilias/.indentconfig.yaml' },
        --     },
        -- },
    },
}
