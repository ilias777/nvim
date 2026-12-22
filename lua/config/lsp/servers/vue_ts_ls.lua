local keymap = require('utils.set_keymap')

local function apply_source_action(kind)
    vim.lsp.buf.code_action({
        apply = true,
        context = {
            diagnostics = {},
            ---@diagnostic disable-next-line: assign-type-mismatch
            only = { kind },
        },
    })
end

local function show_locations(client, bufnr, locations)
    local items = vim.lsp.util.locations_to_items(locations, client.offset_encoding)
    local seen = {}
    items = vim.tbl_filter(function(item)
        local key = item.filename .. ':' .. item.lnum
        if seen[key] then
            return false
        end
        seen[key] = true
        return true
    end, items)
    table.sort(items, function(a, b)
        if a.filename ~= b.filename then
            return a.filename < b.filename
        end
        return a.lnum < b.lnum
    end)

    vim.fn.setqflist({}, ' ', {
        title = 'Usages: ' .. vim.fn.fnamemodify(vim.api.nvim_buf_get_name(bufnr), ':t'),
        items = items,
    })
    require('trouble').open({ mode = 'qflist' })
end

-- A default import binding (`import ZDataTable from "…"`) of the file, if one of the
-- file references is one; dynamic imports like `() => import("…")` have no binding.
local function find_default_import_binding(client, file_references)
    for _, location in ipairs(file_references) do
        local importer = vim.uri.to_buf(location.uri)
        vim.fn.bufload(importer)
        vim.lsp.buf_attach_client(importer, client.id)
        local line = location.range.start.line
        local text = vim.api.nvim_buf_get_lines(importer, line, line + 1, false)[1] or ''
        local before_binding = text:match('^(%s*import%s+)[%a_$][%w_$]*%s+from')
        if before_binding then
            return importer, { line = line, character = #before_binding }
        end
    end
end

-- The file references find only the imports. References on an import binding follow it
-- back to the component and from there to every usage, including template tags.
local function find_file_references(client, bufnr)
    client:request('workspace/executeCommand', {
        command = 'typescript.findAllFileReferences',
        arguments = { vim.uri.from_buf(bufnr) },
    }, function(err, file_references)
        if err then
            vim.notify('File references failed: ' .. err.message, vim.log.levels.ERROR)
            return
        end
        if not file_references or vim.tbl_isempty(file_references) then
            vim.notify('No file references found', vim.log.levels.INFO)
            return
        end

        local importer, position = find_default_import_binding(client, file_references)
        if not importer then
            show_locations(client, bufnr, file_references)
            return
        end

        client:request('textDocument/references', {
            textDocument = { uri = vim.uri.from_buf(importer) },
            position = position,
            context = { includeDeclaration = false },
        }, function(references_err, usages)
            if references_err then
                vim.notify('References failed: ' .. references_err.message, vim.log.levels.WARN)
            end
            show_locations(client, bufnr, vim.list_extend(vim.list_extend({}, file_references), usages or {}))
        end, importer)
    end, bufnr)
end

local function set_typescript_keymaps(client, bufnr)
    keymap.set({
        key = '<leader>io',
        cmd = function()
            apply_source_action('source.organizeImports')
        end,
        desc = 'Organize Imports',
        bufnr = bufnr,
    })

    keymap.set({
        key = '<leader>ir',
        cmd = function()
            apply_source_action('source.removeUnusedImports')
        end,
        desc = 'Remove Unused Imports',
        bufnr = bufnr,
    })

    keymap.set({
        key = '<leader>ai',
        cmd = function()
            apply_source_action('source.addMissingImports')
        end,
        desc = 'Add Missing Imports',
        bufnr = bufnr,
    })

    keymap.set({
        key = 'grF',
        cmd = function()
            find_file_references(client, bufnr)
        end,
        desc = 'LSP File References (where is this file used)',
        bufnr = bufnr,
    })
end

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('vtsls.lsp', { clear = true }),
    callback = function(args)
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))
        local bufnr = args.buf

        if client.name == 'vtsls' then
            set_typescript_keymaps(client, bufnr)
        end
    end,
})

local language_settings = {
    inlayHints = {
        parameterNames = { enabled = 'all', suppressWhenArgumentMatchesName = true },
        parameterTypes = { enabled = true },
        variableTypes = { enabled = true },
        propertyDeclarationTypes = { enabled = true },
        functionLikeReturnTypes = { enabled = true },
        enumMemberValues = { enabled = true },
    },
    preferences = {
        importModuleSpecifier = 'non-relative',
    },
}

local vue_language_server_path = vim.fn.expand('$MASON/packages')
    .. '/vue-language-server'
    .. '/node_modules/@vue/language-server'

local tsserver_filetypes = { 'typescript', 'javascript', 'javascriptreact', 'typescriptreact', 'vue' }

local vue_plugin = {
    name = '@vue/typescript-plugin',
    location = vue_language_server_path,
    languages = { 'vue' },
    configNamespace = 'typescript',
}

local vue_ls_config = {}

local vtsls_config = {
    settings = {
        vtsls = {
            tsserver = {
                globalPlugins = {
                    vue_plugin,
                },
            },
        },
        typescript = language_settings,
        javascript = language_settings,
    },
    filetypes = tsserver_filetypes,
}

vim.lsp.config('vtsls', vtsls_config)
vim.lsp.config('vue_ls', vue_ls_config)

vim.lsp.enable({ 'vtsls', 'vue_ls' })
