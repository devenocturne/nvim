-- blink.cmp 代码补全
-- 文档: https://cmp.saghen.dev
--
-- 注意: blink.cmp v2 正在开发中且有破坏性变化, 这里固定在 v1 最新版,
-- 这样可以使用预编译的 Rust 模糊匹配二进制 (免 Rust 工具链编译),
-- setup() 首次运行时会自动从 GitHub Releases 下载对应二进制。

vim.pack.add({
  {
    src = 'https://github.com/saghen/blink.cmp',
    -- 跟踪 1.x 系列最新正式版 (即最新 tag), 以便获取预编译二进制
    version = vim.version.range('1.*'),
  },
  -- 海量 VS Code 风格代码片段集合, blink 默认会自动加载它
  'https://github.com/rafamadriz/friendly-snippets',
})

require('blink.cmp').setup({
  -- 默认键位预设 (类内置补全):
  --   <C-space> 手动唤出补全菜单    <C-y>     确认选中项
  --   <C-e>     取消补全            <C-n>/<C-p> 上下选择
  --   <Tab>/<S-Tab> 片段占位符跳转  <C-k>     显示签名帮助
  keymap = { preset = 'default' },

  appearance = {
    -- 'mono' 对应 Nerd Font Mono, 'normal' 对应 Nerd Font
    nerd_font_variant = 'mono',
  },

  -- 补全来源: LSP 优先, 其次路径补全、代码片段、当前 Buffer 单词
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
  },

  -- 使用 Neovim 内置 vim.snippet 引擎展开片段 (配合 friendly-snippets)
  snippets = { preset = 'default' },

  -- 签名帮助弹窗 (实验性, 默认关闭); 与 <C-k> 配合触发
  signature = { enabled = true },

  -- 模糊匹配实现: 优先使用 Rust 预编译二进制 (含拼写纠错容忍),
  -- 下载失败时自动回退纯 Lua 实现并发出警告
  fuzzy = { implementation = 'prefer_rust_with_warning' },

  completion = {
    documentation = {
      -- 自动弹出选中项的文档窗, 延迟 200ms
      auto_show = true,
      auto_show_delay_ms = 200,
    },
  },
})
