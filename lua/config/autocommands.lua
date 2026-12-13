-- ╭─────────────────────────────────────────────────────────╮
-- │                 HIGHLIGHT SELECTET TEXT                 │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd('TextYankPost', {
    group = vim.api.nvim_create_augroup('HighlightYank', { clear = true }),
    callback = function()
        vim.hl.hl_op({
            higroup = 'IncSearch',
            timeout = 100,
        })
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │                    CHANGE CURSORLINE                    │
-- ╰─────────────────────────────────────────────────────────╯
-- vim.api.nvim_create_autocmd({ 'InsertLeave', 'WinEnter' }, {
--     callback = function()
--         vim.opt.cursorline = true
--     end,
-- })
--
-- vim.api.nvim_create_autocmd({ 'InsertEnter', 'WinLeave' }, {
--     callback = function()
--         vim.opt.cursorline = false
--     end,
-- })

-- ╭─────────────────────────────────────────────────────────╮
-- │       DISABLE INLAY HINTS FOR SPECIFIC FILETYPES        │
-- ╰─────────────────────────────────────────────────────────╯
-- vim.api.nvim_create_autocmd('FileType', {
--     pattern = { 'zsh', 'conf' },
--     callback = function()
--         vim.lsp.inlay_hint.enable(0, false)
--     end,
-- })

-- ╭─────────────────────────────────────────────────────────╮
-- │    FORCE TREESITTER TO WORK WITH SPECIFIC FILESTYPES    │
-- ╰─────────────────────────────────────────────────────────╯
-- vim.api.nvim_create_autocmd('FileType', {
--     pattern = { 'zsh', 'conf' },
--     callback = function()
--         vim.bo.filetype = 'sh'
--     end,
-- })

-- ╭─────────────────────────────────────────────────────────╮
-- │    FORCE TREESITTER TO WORK WITH SPECIFIC FILESTYPES    │
-- ╰─────────────────────────────────────────────────────────╯
-- vim.filetype.add({
--     extension = {
--         sh = 'sh',
--         zsh = 'sh',
--         conf = 'sh',
--     },
--     filename = {
--         ['.zshrc'] = 'sh',
--         ['.zshenv'] = 'sh',
--         ['.conf'] = 'sh',
--     },
-- })

-- ╭─────────────────────────────────────────────────────────╮
-- │                QUIT SOME WINDOWS WITH Q                 │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('QuitWithQ', { clear = true }),
    pattern = { 'help', 'qf', 'man', 'oil', 'aerial-nav', 'query', 'checkhealth' },
    callback = function()
        vim.keymap.set('n', 'q', '<cmd>bd<cr>', { silent = true, buffer = true })
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │                  QUIT DIFFVIEW WITH Q                   │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('DiffviewQuit', { clear = true }),
    pattern = { 'DiffViewFiles' },
    callback = function()
        vim.keymap.set('n', 'q', '<cmd>tabc<cr>', { silent = true, buffer = true })
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │                 OPEN HELP IN A NEW TAB                  │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('HelpInTab', { clear = true }),
    pattern = 'help',
    command = ':wincmd T',
})

-- ╭─────────────────────────────────────────────────────────╮
-- │                      FORMATOPTIONS                      │
-- ╰─────────────────────────────────────────────────────────╯
-- BufEnter instead of FileType: ftplugins set formatoptions on FileType after
-- this autocmd would run, so they would override it
vim.api.nvim_create_autocmd({ 'BufEnter' }, {
    group = vim.api.nvim_create_augroup('FormatOptions', { clear = true }),
    callback = function()
        vim.opt_local.formatoptions:remove({ 'o', 'r', 'c' })
        vim.opt_local.formatoptions:append({ 't' })
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │       JUMP TO LAST EDIT POSITION ON OPENING FILE        │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd('BufReadPost', {
    group = vim.api.nvim_create_augroup('LastEditPosition', { clear = true }),
    desc = 'Open file at the last position it was edited earlier',
    pattern = '*',
    command = 'silent! normal! g`"zv',
})

-- ╭─────────────────────────────────────────────────────────╮
-- │            DOCUMENT HIGHLIGHT ON CURSORHOLD             │
-- ╰─────────────────────────────────────────────────────────╯
-- vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
--     callback = function()
--         vim.lsp.buf.document_highlight()
--     end,
-- })
-- vim.api.nvim_create_autocmd('CursorMoved', {
--     callback = function()
--         vim.lsp.buf.clear_references()
--     end,
-- })

-- ╭─────────────────────────────────────────────────────────╮
-- │               MESSAGE IF MACRO IS STOPPED               │
-- ╰─────────────────────────────────────────────────────────╯
local macro_group = vim.api.nvim_create_augroup('MacroRecording', { clear = true })
vim.api.nvim_create_autocmd('RecordingLeave', {
    group = macro_group,
    callback = function()
        -- Display a message when macro recording stops
        print('Macro recording stopped')
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │                    VIM-VISUAL-MULTI                     │
-- ╰─────────────────────────────────────────────────────────╯
-- local visual_multi_group = vim.api.nvim_create_augroup('VisualMulti', { clear = true })
-- vim.api.nvim_create_autocmd('User', {
--     pattern = 'visual_multi_start',
--     callback = function()
--         -- vim.cmd('NoiceDisable')
--         vim.lsp.inlay_hint.enable(false)
--     end,
--     group = visual_multi_group,
-- })
-- vim.api.nvim_create_autocmd('User', {
--     pattern = 'visual_multi_exit',
--     callback = function()
--         -- vim.cmd('NoiceEnable')
--         vim.lsp.inlay_hint.enable(true)
--     end,
--     group = visual_multi_group,
-- })

-- ╭─────────────────────────────────────────────────────────╮
-- │                    GITCOMMIT MESSAGE                    │
-- ╰─────────────────────────────────────────────────────────╯
local commit = vim.api.nvim_create_augroup('CommitMessage', { clear = true })
vim.api.nvim_create_autocmd('FileType', {
    pattern = 'gitcommit',
    group = commit,
    callback = function()
        vim.opt_local.spell = true
        vim.opt_local.textwidth = 72
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │           CLOSE QUICKFIX WINDOW AFTER SELECT            │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd('FileType', {
    group = vim.api.nvim_create_augroup('QuickfixClose', { clear = true }),
    pattern = 'qf',
    callback = function()
        vim.keymap.set('n', '<CR>', '<CR>:cclose<CR>', { buffer = true, silent = true })
    end,
})

-- ╭─────────────────────────────────────────────────────────╮
-- │    KEEP OFFSET IN THE END OF THE FILE IN INSERT MODE    │
-- ╰─────────────────────────────────────────────────────────╯
vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI', 'BufEnter' }, {
    group = vim.api.nvim_create_augroup('ScrollOffEOF', { clear = true }),
    callback = function()
        local win_h = vim.api.nvim_win_get_height(0)
        local off = math.min(vim.o.scrolloff, math.floor(win_h / 2))
        local dist = vim.fn.line('$') - vim.fn.line('.')
        local rem = vim.fn.line('w$') - vim.fn.line('w0') + 1
        if dist < off and win_h - rem + dist < off then
            local view = vim.fn.winsaveview()
            view.topline = view.topline + off - (win_h - rem + dist)
            vim.fn.winrestview(view)
        end
    end,
})
