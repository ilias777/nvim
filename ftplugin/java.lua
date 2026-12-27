-- Keymaps
vim.keymap.set('n', '<M-o>', "<Cmd>lua require'jdtls'.organize_imports()<CR>", { desc = 'Organize Imports' })
vim.keymap.set({ 'n', 'v' }, 'crv', "<Cmd>lua require('jdtls').extract_variable()<CR>", { desc = 'Extract Variable' })
vim.keymap.set({ 'n', 'v' }, 'crc', "<Cmd>lua require('jdtls').extract_constant()<CR>", { desc = 'Extract Constant' })
vim.keymap.set('v', 'crm', "<Esc><Cmd>lua require('jdtls').extract_method(true)<CR>", { desc = 'Extract Method' })

-- Keymaps for nvim-dap
vim.keymap.set('n', '<leader>df', "<Cmd>lua require'jdtls'.test_class()<CR>", { desc = 'Test Class' })
vim.keymap.set('n', '<leader>dn', "<Cmd>lua require'jdtls'.test_nearest_method()<CR>", { desc = 'Test Nearest Method' })

--  ╭──────────────────────────────────────────────────────────╮
--  │                 Introductions for Debug                  │
--  ╰──────────────────────────────────────────────────────────╯
-- Open a .java file
-- Set a breakpoint with <Leader>db '<cmd>DapToggleBreakpoint<cr>'
-- Call the command:
-- require('jdtls.dap').setup_dap_main_class_configs()
-- or:
-- JdtUpdateDebugConfigs
-- Then continue the debug with <Leader>dc '<cmd>DapContinue<CR>'
