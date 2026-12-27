-- Buffer không phải file thật (preview, chưa có tên, fugitive://...) thì không khởi động jdtls: vim.fs.root
-- sẽ lấy cwd làm gốc, và ở ~/Developer nó sinh jdtls thứ hai báo lỗi cũ đè lên project.
local bufname = vim.api.nvim_buf_get_name(0)
if vim.bo.buftype ~= "" or bufname == "" or bufname:find("^%a[%w+.-]*://") then
    return
end

local home = os.getenv("HOME")
local jdtls_path = home .. "/.local/share/jdtls-1.61.0"
local workspace_path = home .. "/.local/share/nvim/jdtls-workspace/"

-- Gốc là cả build (thư mục có mvnw/gradlew), không phải pom.xml gần nhất. Lấy pom.xml gần
-- nhất thì mỗi module (app, service-identity...) sinh một jdtls riêng, dùng chung một workspace.
local root_dir = vim.fs.root(0, { { "mvnw", "gradlew", "settings.gradle", "settings.gradle.kts" } })
if not root_dir then
    root_dir = vim.fs.root(0, { { "pom.xml", "build.gradle", "build.gradle.kts" } })
    -- không có wrapper: leo lên pom.xml ngoài cùng (pom cha của các module)
    while root_dir and vim.uv.fs_stat(vim.fs.joinpath(vim.fs.dirname(root_dir), "pom.xml")) do
        root_dir = vim.fs.dirname(root_dir)
    end
end
-- không lùi về .git: ~/Developer là một repo chứa nhiều project, jdtls sẽ import tất cả
root_dir = root_dir or vim.fn.expand("%:p:h")
-- workspace theo gốc project, không theo cwd của nvim
local workspace_dir = workspace_path .. vim.fs.basename(root_dir)

local status, jdtls = pcall(require, "jdtls")
if not status then
    return
end
local extendedClientCapabilities = jdtls.extendedClientCapabilities
--
-- detect OS
local os_config = ""
if vim.fn.has("mac") == 1 then
    os_config = "config_mac"
elseif vim.fn.has("unix") == 1 then
    os_config = "config_linux"
elseif vim.fn.has("win32") == 1 then
    os_config = "config_win"
end

-- jdtls không kèm lombok: lấy bản Zed đã tải, không có thì lấy trong ~/.m2
local function find_lombok()
    for _, pattern in ipairs({
        home .. "/.local/share/zed/extensions/work/java/lombok/lombok-*[0-9].jar",
        home .. "/.m2/repository/org/projectlombok/lombok/*/lombok-*[0-9].jar",
    }) do
        local jars = vim.fn.glob(pattern, true, true)
        if #jars > 0 then
            return jars[#jars]
        end
    end
end

local config = {
    cmd = {
        "java",
        "-Declipse.application=org.eclipse.jdt.ls.core.id1",
        "-Dosgi.bundles.defaultStartLevel=4",
        "-Declipse.product=org.eclipse.jdt.ls.core.product",
        "-Dlog.protocol=true",
        "-Dlog.level=ALL",
        "-Xmx1g",
        "--add-modules=ALL-SYSTEM",
        "--add-opens",
        "java.base/java.util=ALL-UNNAMED",
        "--add-opens",
        "java.base/java.lang=ALL-UNNAMED",
        -- config gốc chỉ đọc (Zed cũng dùng), nvim ghi cache vào thư mục riêng
        "-Dosgi.checkConfiguration=true",
        "-Dosgi.sharedConfiguration.area=" .. jdtls_path .. "/" .. os_config,
        "-Dosgi.sharedConfiguration.area.readOnly=true",
        "-Dosgi.configuration.cascaded=true",
        "-jar",
        vim.fn.glob(jdtls_path .. "/plugins/org.eclipse.equinox.launcher_*.jar"),
        "-configuration",
        vim.fn.stdpath("cache") .. "/jdtls-config",
        "-data",
        workspace_dir,
    },
    -- jdtls không đi qua vim.lsp.config("*") nên phải truyền capabilities của blink.cmp ở đây
    capabilities = require("blink.cmp").get_lsp_capabilities(),
    root_dir = root_dir,

    settings = {
        java = {
            signatureHelp = { enabled = true },
            extendedClientCapabilities = extendedClientCapabilities,
            maven = {
                downloadSources = true,
            },
            referencesCodeLens = {
                enabled = true,
            },
            references = {
                includeDecompiledSources = true,
            },
            inlayHints = {
                parameterNames = {
                    enabled = "all", -- literals, all, none
                },
            },
            format = {
                enabled = true,
                settings = {
                    profile = "GoogleStyle",
                },
            },
            imports = {
                gradle = {
                    wrapper = {
                        checksums = {
                            -- gradle 9.7.1 wrapper (verified against services.gradle.org)
                            {
                                sha256 = "7a9ce74cff467ca1bf60a4fcd9f05185acceda4d0f382434d393e17864262c5d",
                                allowed = true,
                            },
                        },
                    },
                },
            },
        },
    },

    init_options = {
        bundles = {},
    },
}
local lombok = find_lombok()
if lombok then
    table.insert(config.cmd, 2, "-javaagent:" .. lombok)
end
-- jdtls imports the project during initialize, before `settings` are pushed;
-- pass them here too so e.g. the gradle wrapper checksums apply on first import
config.init_options.settings = config.settings
require("jdtls").start_or_attach(config)

vim.keymap.set("n", "<leader>co", "<Cmd>lua require'jdtls'.organize_imports()<CR>", { desc = "Organize Imports" })
vim.keymap.set("n", "<leader>crv", "<Cmd>lua require('jdtls').extract_variable()<CR>", { desc = "Extract Variable" })
vim.keymap.set(
    "v",
    "<leader>crv",
    "<Esc><Cmd>lua require('jdtls').extract_variable(true)<CR>",
    { desc = "Extract Variable" }
)
vim.keymap.set("n", "<leader>crc", "<Cmd>lua require('jdtls').extract_constant()<CR>", { desc = "Extract Constant" })
vim.keymap.set(
    "v",
    "<leader>crc",
    "<Esc><Cmd>lua require('jdtls').extract_constant(true)<CR>",
    { desc = "Extract Constant" }
)
vim.keymap.set(
    "v",
    "<leader>crm",
    "<Esc><Cmd>lua require('jdtls').extract_method(true)<CR>",
    { desc = "Extract Method" }
)
