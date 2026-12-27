local lombok_path = vim.fn.expand('$MASON/packages/jdtls/lombok.jar')
local workspace_root = vim.fn.stdpath('data') .. '/site/java/workspace-root/'
local debug_path = vim.fn.stdpath('config') .. '/debug'

local function find_bundles()
    local bundles = vim.fn.glob(
        debug_path .. '/java-debug/com.microsoft.java.debug.plugin/target/com.microsoft.java.debug.plugin-*.jar',
        true,
        true
    )
    for _, jar in ipairs(vim.fn.glob(debug_path .. '/vscode-java-test/server/*.jar', true, true)) do
        -- The test runner is no OSGi bundle, jdtls can't load it
        if not vim.endswith(jar, 'com.microsoft.java.test.runner-jar-with-dependencies.jar') then
            table.insert(bundles, jar)
        end
    end
    return bundles
end

vim.lsp.config('jdtls', {
    -- The Mason wrapper `jdtls` finds the current launcher jar on its own
    cmd = function(dispatchers, config)
        local project_name = vim.fs.basename(config.root_dir or vim.fn.getcwd())
        local cmd = {
            'jdtls',
            '--jvm-arg=-javaagent:' .. lombok_path,
            '--jvm-arg=-Xmx1g',
            '-data',
            workspace_root .. project_name,
        }
        -- :JdtShowLogs and :JdtWipeDataAndRestart read the data directory from here
        config.cmd = cmd
        return vim.lsp.rpc.start(cmd, dispatchers, {
            cwd = config.cmd_cwd,
            env = config.cmd_env,
            detached = config.detached,
        })
    end,
    root_markers = {
        { 'mvnw', 'gradlew', '.git' },
        { 'pom.xml', 'build.gradle', 'build.gradle.kts' },
    },
    -- Set here instead of in init_options, so nvim-jdtls and nvim-dap are only loaded for Java
    before_init = function(params)
        params.initializationOptions = vim.tbl_deep_extend('force', params.initializationOptions or {}, {
            bundles = find_bundles(),
            extendedClientCapabilities = vim.tbl_extend('force', require('jdtls.capabilities'), {
                onCompletionItemSelectedCommand = 'editor.action.triggerParameterHints',
                resolveAdditionalTextEditsSupport = true,
            }),
        })
    end,
    settings = {
        java = {
            eclipse = {
                downloadSources = true,
            },
            maven = {
                downloadSources = true,
            },
            inlayHints = {
                parameterNames = {
                    enabled = 'all',
                },
            },
            format = {
                enabled = true,
            },
            signatureHelp = {
                enabled = true,
            },
            referencesCodeLens = {
                enabled = true,
            },
            references = {
                includeDecompiledSources = true,
            },
            completion = {
                favoriteStaticMembers = {
                    'org.hamcrest.MatcherAssert.assertThat',
                    'org.hamcrest.Matchers.*',
                    'org.hamcrest.CoreMatchers.*',
                    'org.junit.jupiter.api.Assertions.*',
                    'java.util.Objects.requireNonNull',
                    'java.util.Objects.requireNonNullElse',
                    'org.mockito.Mockito.*',
                },
                filteredTypes = {
                    'com.sun.*',
                    'io.micrometer.shaded.*',
                    'java.awt.*',
                    'jdk.*',
                    'sun.*',
                },
                guessMethodArguments = true,
            },
            contentProvider = {
                preferred = 'fernflower',
            },
            codeGeneration = {
                toString = {
                    template = '${object.className}{${member.name()}=${member.value}, ${otherMembers}}',
                },
                hashCodeEquals = {
                    useJava7Objects = true,
                },
                useBlocks = true,
            },
        },
    },
})

vim.lsp.enable('jdtls')
