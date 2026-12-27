local dap = require('dap')

-- Signs
local sign = vim.fn.sign_define
-- 
sign('DapBreakpoint', { text = ' ', texthl = 'DapBreakpoint', linehl = '', numhl = '' })
sign('DapBreakpointCondition', { text = '●', texthl = 'DapBreakpointCondition', linehl = '', numhl = '' })
sign('DapLogPoint', { text = '◆', texthl = 'DapLogPoint', linehl = '', numhl = '' })

--  ╭──────────────────────────────────────────────────────────╮
--  │                          PYTHON                          │
--  ╰──────────────────────────────────────────────────────────╯
dap.adapters.python = function(cb, config)
    if config.request == 'attach' then
        ---@diagnostic disable-next-line: undefined-field
        local port = (config.connect or config).port
        ---@diagnostic disable-next-line: undefined-field
        local host = (config.connect or config).host or '127.0.0.1'
        cb({
            type = 'server',
            port = assert(port, '`connect.port` is required for a python `attach` configuration'),
            host = host,
            options = {
                source_filetype = 'python',
            },
        })
    else
        cb({
            type = 'executable',
            command = vim.fn.stdpath('data') .. '/mason/bin/debugpy-adapter',
            options = {
                source_filetype = 'python',
            },
        })
    end
end
dap.configurations.python = {
    {
        -- The first three options are required by nvim-dap
        type = 'python', -- the type here established the link to the adapter definition: `dap.adapters.python`
        request = 'launch',
        name = 'Launch file',

        -- Options below are for debugpy, see https://github.com/microsoft/debugpy/wiki/Debug-configuration-settings for supported options

        program = '${file}', -- This configuration will launch the current file if used.
        pythonPath = function()
            -- Run the program with the interpreter of the project, not with the one of debugpy:
            -- the active virtual environment, then `.venv` or `venv` in the current directory
            local cwd = vim.fn.getcwd()
            for _, venv in ipairs({ vim.env.VIRTUAL_ENV or '', cwd .. '/.venv', cwd .. '/venv' }) do
                local python = venv .. '/bin/python'
                if venv ~= '' and vim.fn.executable(python) == 1 then
                    return python
                end
            end
            return vim.fn.exepath('python3')
        end,
    },
}
--  ╭──────────────────────────────────────────────────────────╮
--  │                           RUST                           │
--  ╰──────────────────────────────────────────────────────────╯
dap.adapters.lldb = {
    type = 'executable',
    -- lldb-dap comes with the Xcode Command Line Tools, xcrun finds its path
    command = 'xcrun',
    args = { 'lldb-dap' },
    name = 'lldb',
}
dap.configurations.rust = {
    {
        name = 'Launch',
        type = 'lldb',
        request = 'launch',
        program = function()
            return vim.fn.input('Path to executable: ', vim.fn.getcwd() .. '/target/debug/' .. 'file')
        end,
        cwd = '${workspaceFolder}',
        stopOnEntry = false,
        args = {},

        -- 💀
        -- if you change `runInTerminal` to true, you might need to change the yama/ptrace_scope setting:
        --
        --    echo 0 | sudo tee /proc/sys/kernel/yama/ptrace_scope
        --
        -- Otherwise you might get the following error:
        --
        --    Error on launch: Failed to attach to the target process
        --
        -- But you should be aware of the implications:
        -- https://www.kernel.org/doc/html/latest/admin-guide/LSM/Yama.html
        -- runInTerminal = false,
        showDisassembly = 'never',
        -- vim.fn.jobstart('cargo build'),
    },
}
--  ╭──────────────────────────────────────────────────────────╮
--  │                        JAVASCRIPT                        │
--  ╰──────────────────────────────────────────────────────────╯
dap.adapters['pwa-node'] = {
    type = 'server',
    host = 'localhost',
    port = '${port}',
    executable = {
        command = 'node',
        args = { '/Users/ilias/.config/js-debug/src/dapDebugServer.js', '${port}' },
    },
}
dap.configurations.javascript = {
    {
        type = 'pwa-node',
        request = 'launch',
        name = 'Launch file',
        program = '${file}',
        cwd = '${workspaceFolder}',
    },
}
