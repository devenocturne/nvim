-- LSP 配置 (Neovim 0.11+ 原生 vim.lsp.config / vim.lsp.enable API)
--
-- 组成:
--   nvim-lspconfig     仅借用其 lsp/*.lua 官方服务器配置 (cmd/filetypes/根目录探测),
--                      不再调用已弃用的 require('lspconfig').setup()
--   mason.nvim         服务器二进制的下载/管理工具 (:Mason 界面安装)
--   mason-lspconfig    负责按 ensure_installed 自动安装服务器二进制
--
-- 服务器启用策略: 在这里显式 vim.lsp.enable(servers) 统一管理,
-- 因此关闭 mason-lspconfig 的 automatic_enable, 避免双重启用。

vim.pack.add({
  'https://github.com/neovim/nvim-lspconfig',
  'https://github.com/mason-org/mason.nvim',
  'https://github.com/mason-org/mason-lspconfig.nvim',
})

require('mason').setup()

-- 需要自动安装 (mason) 并启用的服务器列表
-- 新增服务器时: 把名字加进本列表即可 (前提: nvim-lspconfig 有同名配置,
-- 且 mason 仓库里有对应包; lspconfig 名与 mason 包名不一致时
-- mason-lspconfig 会自动做映射, 如 lua_ls <-> lua-language-server)。
local servers = {
  'lua_ls', -- Lua (含本配置仓库的定制见 lsp/lua_ls.lua)
  'pyright', -- Python
  'ts_ls', -- TypeScript/JavaScript
  'rust_analyzer', -- Rust
  'clangd', -- C/C++
  'jsonls', -- JSON
  'yamlls', -- YAML
  'html', -- HTML
  'cssls', -- CSS
  'bashls', -- Bash
  'dockerls', -- Dockerfile
}

-- gopls 是例外: 它没有预编译下载包, Mason 安装它实际执行的是
-- `go install golang.org/x/tools/gopls@<版本>` (见 Mason 注册表
-- 中 gopls 的 pkg:golang/... 来源), 需要本机 PATH 中有 go 工具链,
-- 且能访问 Go module proxy。本机没有 Go 时, mason-lspconfig
-- 每次启动自动安装都会失败并弹出
-- "[mason-lspconfig.nvim] failed to install gopls"。
-- 因此仅当检测到 go 时才自动安装并启用它; 没有 Go 时跳过,
-- 打开 .go 文件也不会报错。装好 Go 后重启即可自动安装,
-- 或随时用 `:MasonInstall gopls` 手动安装 (装好后重启生效)。
if vim.fn.executable('go') == 1 then
  table.insert(servers, 'gopls')
end

require('mason-lspconfig').setup({
  -- 首次启动时自动下载缺失的服务器二进制 (交互式会话才执行)
  ensure_installed = servers,
  -- 禁用自动启用: 改由下方显式 vim.lsp.enable() 管理, 行为更可预期
  automatic_enable = false,
})

-- 全局默认: 把 blink.cmp 的补全能力 (snippetSupport、resolveSupport 等)
-- 注入每个 LSP 客户端。第二个参数 true 表示在 Neovim 默认能力
-- 之上叠加 blink 的增强能力。
vim.lsp.config('*', {
  capabilities = require('blink.cmp').get_lsp_capabilities(nil, true),
})

-- 按列表启用服务器 (文件类型与根目录匹配时才真正启动, 可叠加 lsp/*.lua 配置)
vim.lsp.enable(servers)

-- LSP 附加到 Buffer 时设置局部快捷键。
-- 注意: Neovim 0.11+ 内置了 grn 重命名 / gra 代码动作 / gri 实现 /
-- grr 引用查找 / K 悬停文档 / [d ]d 诊断跳转, 这里只补充经典映射与格式化。
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('core-lsp-attach', { clear = true }),
  desc = 'LSP 附加时设置快捷键',
  callback = function(ev)
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, {
        buffer = ev.buf,
        silent = true,
        desc = 'LSP: ' .. desc,
      })
    end

    map('n', 'gd', vim.lsp.buf.definition, '跳转定义')
    map('n', 'gD', vim.lsp.buf.declaration, '跳转声明')
    map('n', 'gi', vim.lsp.buf.implementation, '跳转实现')
    map('n', 'gr', vim.lsp.buf.references, '查看引用 (内置 grr 亦可)')
    map('n', '<leader>ca', vim.lsp.buf.code_action, '代码动作 (gra 亦可)')
    map('n', '<leader>rn', vim.lsp.buf.rename, '重命名 (内置 grn 亦可)')
    map('n', '<leader>f', function()
      vim.lsp.buf.format({ async = true })
    end, '格式化代码')
    map('n', '<leader>d', function()
      vim.diagnostic.open_float()
    end, '显示诊断浮窗')
    -- vim.diagnostic.jump 替代已弃用的 goto_prev / goto_next (0.12+)
    map('n', '[d', function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, '上一条诊断')
    map('n', ']d', function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, '下一条诊断')
  end,
})
