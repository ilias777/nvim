return {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy',
    config = function()
        local function get_colors()
            local background = vim.o.background
            if background == 'dark' then
                return require('catppuccin.palettes').get_palette('mocha')
            else
                return require('catppuccin.palettes').get_palette('latte')
            end
        end

        -- ─[ MASON ]────────────────────────────────────────────────
        -- Cached count of outdated packages, so the statusline doesn't
        -- iterate over all Mason packages on every redraw
        local mason_outdated = 0

        local function count_mason_outdated()
            local registry = require('mason-registry')
            local count = 0
            for _, pkg in ipairs(registry.get_installed_packages()) do
                local ok_installed, installed_version = pcall(pkg.get_installed_version, pkg)
                local ok_latest, latest_version = pcall(pkg.get_latest_version, pkg)
                if ok_installed and ok_latest and installed_version ~= latest_version then
                    count = count + 1
                end
            end
            mason_outdated = count
            require('lualine').refresh()
        end

        -- Count once after the registry is refreshed, and again after installs/uninstalls
        vim.schedule(function()
            local registry = require('mason-registry')
            registry.refresh(vim.schedule_wrap(count_mason_outdated))
            registry:on('package:install:success', vim.schedule_wrap(count_mason_outdated))
            registry:on('package:uninstall:success', vim.schedule_wrap(count_mason_outdated))
        end)

        -- Build the statusline with the current palette. Re-run on every
        -- ColorScheme event so colors follow background/theme changes.
        local function setup()
            local colors = get_colors()
            local icon = require('lib.icons')

            local modecolor = {
                n = colors.mauve,
                i = colors.sapphire,
                v = colors.maroon,
                [''] = colors.maroon,
                V = colors.lavender,
                c = colors.yellow,
                no = colors.red,
                s = colors.yellow,
                S = colors.yellow,
                [''] = colors.yellow,
                ic = colors.yellow,
                R = colors.green,
                Rv = colors.maroon,
                cv = colors.red,
                ce = colors.red,
                r = colors.sapphire,
                rm = colors.sapphire,
                ['r?'] = colors.sapphire,
                ['!'] = colors.red,
                t = colors.red,
            }

            -- ─[ THEME ]────────────────────────────────────────────────
            local theme = {
                normal = {
                    a = { fg = colors.base, bg = colors.blue },
                    b = { fg = colors.blue, bg = colors.text },
                    c = { fg = colors.text, bg = colors.base },
                    z = { fg = colors.text, bg = colors.base },
                },
                insert = { a = { fg = colors.base, bg = colors.peach } },
                visual = { a = { fg = colors.base, bg = colors.green } },
                replace = { a = { fg = colors.base, bg = colors.green } },
            }

            -- ─[ SPACE ]────────────────────────────────────────────────
            local space = {
                function()
                    return ' '
                end,
                color = { bg = colors.base, fg = colors.blue },
            }

            -- ╓      ╖
            -- ║ LEFT ║
            -- ╙      ╜

            -- ─[ MODES ]────────────────────────────────────────────────
            local modes = {
                'mode',
                color = function()
                    local mode_color = modecolor
                    return { bg = mode_color[vim.fn.mode()], fg = colors.mantle, gui = 'bold' }
                end,
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ FILENAME ]─────────────────────────────────────────────
            local filename = {
                'filename',
                fmt = function(s) return #s > 20 and s:sub(1, 17) .. '...' or s end,
                on_click = function()
                    vim.notify(vim.fn.expand('%:p'), vim.log.levels.INFO)
                end,
                color = { bg = colors.blue, fg = colors.base, gui = 'bold' },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ FILETYPE ]─────────────────────────────────────────────
            local filetype = {
                'filetype',
                icons_enabled = false,
                color = { bg = colors.crust, fg = colors.blue, gui = 'italic,bold' },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ BRANCH ]───────────────────────────────────────────────
            local branch = {
                'branch',
                icon = '',
                fmt = function(s) return #s > 20 and s:sub(1, 17) .. "..." or s end,
                on_click = function()
                    local branch = vim.fn.system('git branch --show-current 2>/dev/null'):gsub('\n', '')
                    if branch ~= '' then vim.notify(branch, vim.log.levels.INFO) end
                end,
                color = { bg = colors.teal, fg = colors.base, gui = 'bold' },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ DIFF ]─────────────────────────────────────────────────
            local diff = {
                'diff',
                color = { bg = colors.crust, fg = colors.green, gui = 'bold' },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
                symbols = { added = icon.git.Add, modified = icon.git.Mod, removed = icon.git.Remove },

                diff_color = {
                    added = { fg = colors.sky },
                    modified = { fg = colors.yellow },
                    removed = { fg = colors.red },
                },
            }

            -- ─[ LOCATION ]─────────────────────────────────────────────
            local location = {
                'location',
                color = { bg = colors.crust, fg = colors.yellow, gui = 'bold' },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ╓       ╖
            -- ║ RIGHT ║
            -- ╙       ╜

            -- ─[ MULTICURSOR ]──────────────────────────────────────────
            local multicursor = {
                function()
                    local ok, mc = pcall(require, 'multicursor-nvim')
                    if not ok or not mc.hasCursors() then
                        return ''
                    end
                    return ' ' .. mc.numCursors() .. ' cursors'
                end,
                cond = function()
                    local ok, mc = pcall(require, 'multicursor-nvim')
                    return ok and mc.hasCursors()
                end,
                color = { fg = colors.green, bg = colors.base, gui = 'italic,bold' },
            }

            -- ─[ MACRO ]────────────────────────────────────────────────
            local function check_macro()
                local recording_register = vim.fn.reg_recording()
                if recording_register == '' then
                    return ''
                else
                    return 'recording @' .. recording_register
                end
            end

            local macro = {
                function()
                    return check_macro()
                end,
                color = { fg = colors.red, bg = colors.base, gui = 'italic,bold' },
            }

            -- ─[ MODES NOICE ]──────────────────────────────────────────
            -- local modes_noice = {
            --     require('noice').api.status.mode.get,
            --     cond = require('noice').api.status.mode.has,
            --     color = { fg = colors.red, bg = colors.base, gui = 'italic,bold' },
            -- }

            -- ─[ DIAGNOSTICS ]──────────────────────────────────────────
            local dia = {
                'diagnostics',
                sources = { 'nvim_diagnostic' },
                symbols = { error = ' ', warn = ' ', info = ' ', hint = ' ' },
                diagnostics_color = {
                    error = { fg = colors.red },
                    warn = { fg = colors.yellow },
                    info = { fg = colors.maroon },
                    hint = { fg = colors.sapphire },
                },
                color = { bg = colors.crust, fg = colors.blue, gui = 'bold' },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ LAZY UPDATES ]─────────────────────────────────────────
            local lazy_updates = {
                require('lazy.status').updates,
                cond = require('lazy.status').has_updates,
                on_click = function()
                    vim.cmd('Lazy')
                end,
                color = { fg = colors.pink, bg = colors.crust },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ MASON ]────────────────────────────────────────────────
            local mason_updates = {
                function()
                    return tostring(mason_outdated)
                end,
                cond = function()
                    return mason_outdated > 0
                end,
                icon = ' ',
                on_click = function()
                    vim.cmd('Mason')
                end,
                color = { fg = colors.green, bg = colors.crust },
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
            }

            -- ─[ LSP ]──────────────────────────────────────────────────
            local lsp_status = {
                'lsp_status',
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
                color = { bg = colors.peach, fg = colors.base, gui = 'italic,bold' },
            }

            local no_servers = {
                function()
                    return '  No servers'
                end,
                cond = function()
                    local bufnr = vim.api.nvim_get_current_buf()
                    local buf_clients = vim.lsp.get_clients({ bufnr = bufnr })
                    return next(buf_clients) == nil
                end,
                separator = { left = icon.ui.PowerlineSlantLeft, right = icon.ui.PowerlineSlantRight },
                color = { bg = colors.peach, fg = colors.base, gui = 'italic,bold' },
            }

            -- ─[ FORMATTERS & LINTERS ]─────────────────────────────────
            local function getFormatterAndLinter()
                local buf_ft = vim.bo.filetype
                local buf_client_names = {}

                local lint_s, lint = pcall(require, 'lint')
                if lint_s then
                    for ft_k, ft_v in pairs(lint.linters_by_ft) do
                        if type(ft_v) == 'table' then
                            for _, linter in ipairs(ft_v) do
                                if buf_ft == ft_k then
                                    table.insert(buf_client_names, linter)
                                end
                            end
                        elseif type(ft_v) == 'string' then
                            if buf_ft == ft_k then
                                table.insert(buf_client_names, ft_v)
                            end
                        end
                    end
                end

                local ok, conform = pcall(require, 'conform')
                local formatters = table.concat(conform.list_formatters_for_buffer(), ' ')
                if ok then
                    for formatter in formatters:gmatch('%w+') do
                        if formatter then
                            table.insert(buf_client_names, formatter)
                        end
                    end
                end

                local hash = {}
                local unique_client_names = {}

                for _, v in ipairs(buf_client_names) do
                    if not hash[v] then
                        unique_client_names[#unique_client_names + 1] = v
                        hash[v] = true
                    end
                end
                local formatters_linters = table.concat(unique_client_names, ', ')

                if formatters_linters == '' then
                    return ''
                else
                    return '  ' .. formatters_linters
                end
            end

            local formatters_linters = {
                function()
                    return getFormatterAndLinter()
                end,
                color = { bg = colors.crust, fg = colors.yellow, gui = 'italic,bold' },
                separator = { left = icon.ui.Separatord, right = icon.ui.Separator },
            }

            -- ─[ SETUP ]────────────────────────────────────────────────
            require('lualine').setup({
                options = {
                    disabled_filetypes = {
                        statusline = {
                            'lazy',
                            'mason',
                            'checkhealth',
                            'dashboard',
                            'TelescopePrompt',
                            'snipe-menu',
                        },
                    },
                    icons_enabled = true,
                    theme = theme,
                    component_separators = { left = '', right = '' },
                    section_separators = { left = '', right = '' },
                    ignore_focus = {
                        'git',
                        'neo-tree',
                        'Outline',
                        'qf',
                        'SymbolsSidebar',
                        'trouble',
                    },
                    always_divide_middle = true,
                    globalstatus = true,
                },
                sections = {
                    lualine_a = {
                        modes,
                    },
                    lualine_b = {
                        space,
                    },
                    lualine_c = {
                        filename,
                        filetype,
                        space,
                        branch,
                        diff,
                        space,
                        location,
                    },
                    lualine_x = {
                        space,
                    },
                    lualine_y = {
                        multicursor,
                        space,
                        macro,
                        space,
                    },
                    lualine_z = {
                        dia,
                        space,
                        lazy_updates,
                        space,
                        mason_updates,
                        space,
                        lsp_status,
                        no_servers,
                        formatters_linters,
                    },
                },
                inactive_sections = {
                    lualine_a = {},
                    lualine_b = {},
                    lualine_c = { 'filename' },
                    lualine_x = { 'location' },
                    lualine_y = {},
                    lualine_z = {},
                },
            })
        end

        setup()

        vim.api.nvim_create_autocmd('ColorScheme', {
            group = vim.api.nvim_create_augroup('LualineThemeReload', { clear = true }),
            callback = setup,
        })
    end,
}
