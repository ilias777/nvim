local diagnostic_config = require('config.lsp.diagnostic_config')
local lsp_keymaps = require('config.lsp.lsp_keymaps')
local diagnostic_keymaps = require('config.lsp.diagnostic_keymaps')

-- Not in LspAttach, since linters report diagnostics without an LSP client too
diagnostic_config.set()
diagnostic_keymaps.set()

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('global.lsp', {}),
    callback = function(ev)
        vim.bo[ev.buf].omnifunc = 'v:lua.vim.lsp.omnifunc'

        -- Get client
        local client = vim.lsp.get_client_by_id(ev.data.client_id)

        -- LSP Keymaps
        lsp_keymaps.set()

        -- ── INLAY HINTS ───────────────────────────────────────────
        if client and client:supports_method('textDocument/inlayHint') then
            vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
        end

        -- ── TOGGLE INLAY HINTS ────────────────────────────────────
        if vim.lsp.inlay_hint then
            vim.keymap.set('n', '<Space>ih', function()
                local filter = { bufnr = 0 }
                vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled(filter), filter)
            end, { desc = 'Toggle Inlay Hints' })
        end

        -- ── NVIM-NAVIC ────────────────────────────────────────────
        local navic = require('nvim-navic')
        if client and client.server_capabilities.documentSymbolProvider then
            vim.wo.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
            navic.attach(client, ev.buf)
        end
    end,
})

vim.lsp.config('*', {
    capabilities = require('blink.cmp').get_lsp_capabilities(),
})
