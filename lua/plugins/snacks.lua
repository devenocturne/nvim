-- snacks.nvim: Folke 的 QoL 插件集合 (picker/explorer/terminal 等)
-- 文档: https://github.com/folke/snacks.nvim
--
-- 在 init.lua 中最先加载: bigfile/quickfile 需要尽早生效,
-- notifier/input 也要赶在其他插件之前接管。
-- 启用集与官方示例 (docs/examples/init.lua) 的常用配置一致;
-- zen/scratch/lazygit/gitbrowse/bufdelete/toggle 为按需调用型
-- 模块, 不在 setup 中启用, 通过下方快捷键调用。

vim.pack.add({
  'https://github.com/folke/snacks.nvim',
})

require('snacks').setup({
  bigfile = { enabled = true }, -- 大文件保护
  dashboard = {
    enabled = true, -- 启动仪表盘
    -- 覆盖默认 sections (opts.sections 会整体替换默认区):
    -- 默认末尾的 startup 区直接 require('lazy.stats'), 本配置用
    -- vim.pack 没有 lazy.nvim, 会在 UIEnter 时报错
    -- "module 'lazy.stats' not found"。故只保留 header/keys,
    -- 再加上无外部依赖的 recent_files 与 projects 区。
    sections = {
      { section = 'header' },
      { section = 'keys', gap = 1, padding = 1 },
      {
        section = 'recent_files',
        title = 'Recent Files',
        indent = 2,
        padding = 1,
      },
      {
        section = 'projects',
        title = 'Projects',
        indent = 2,
        padding = 1,
      },
    },
  },
  explorer = { enabled = true }, -- 文件树 (替代 netrw)
  indent = { enabled = true }, -- 缩进线
  input = { enabled = true }, -- 美化 vim.ui.input
  notifier = {
    enabled = true, -- 美化 vim.notify
    timeout = 3000,
  },
  picker = {
    enabled = true, -- 文件/内容/buffer 选择器
    icons = {
      -- 文件列表显示类型图标 (经 Snacks.util.icon 取自
      -- plugins.icons 提前 setup 的 mini.icons)
      files = { enabled = true },
    },
  },
  quickfile = { enabled = true }, -- 打开文件时快速渲染
  scope = { enabled = true }, -- 高亮当前代码作用域
  scroll = { enabled = true }, -- 平滑滚动动画
  statuscolumn = { enabled = true }, -- 状态列 (折叠/git 标记)
  terminal = { enabled = true }, -- (浮动)终端
  words = { enabled = true }, -- 自动高亮 LSP 引用并快速跳转
})

local map = vim.keymap.set

-- 文件资源管理器 (基于 picker, 打开目录时自动接管 netrw)
map('n', '<leader>e', function()
  Snacks.explorer()
end, { desc = '资源管理器' })

-- 搜索: 前缀 <leader>s
-- (不用 <leader>f, 那已被 plugins.lsp 的格式化占用)
map('n', '<leader>sf', function()
  Snacks.picker.files()
end, { desc = '搜索: 文件' })
map('n', '<leader>sg', function()
  Snacks.picker.grep()
end, { desc = '搜索: 内容' })
map({ 'n', 'x' }, '<leader>sw', function()
  Snacks.picker.grep_word()
end, { desc = '搜索: 光标词/选区' })
map('n', '<leader>sb', function()
  Snacks.picker.buffers()
end, { desc = '搜索: Buffer 列表' })
map('n', '<leader>sr', function()
  Snacks.picker.recent()
end, { desc = '搜索: 最近打开' })
map('n', '<leader>sh', function()
  Snacks.picker.help()
end, { desc = '搜索: 帮助' })
map('n', '<leader>sd', function()
  Snacks.picker.diagnostics()
end, { desc = '搜索: 诊断列表' })

-- 终端 (snacks.terminal 为开关式)
map('n', '<leader>t', function()
  Snacks.terminal()
end, { desc = '终端 (浮动)' })
map('n', '<C-/>', function()
  Snacks.terminal()
end, { desc = '终端 (浮动)' })
map('n', '<C-_>', function()
  Snacks.terminal()
end, { desc = 'which_key_ignore' })

-- Git (<leader>gg 需另行安装 lazygit 二进制)
map('n', '<leader>gg', function()
  Snacks.lazygit()
end, { desc = 'Git: Lazygit 界面' })
map({ 'n', 'x' }, '<leader>gB', function()
  Snacks.gitbrowse()
end, { desc = 'Git: 在浏览器打开' })

-- 关闭 Buffer 并保留窗口布局 (原 core.keymaps 的 <leader>bd 改由此接管)
map('n', '<leader>bd', function()
  Snacks.bufdelete()
end, { desc = '关闭 Buffer' })

-- 禅模式 / 临时笔记 / 通知
map('n', '<leader>z', function()
  Snacks.zen()
end, { desc = '禅模式' })
map('n', '<leader>.', function()
  Snacks.scratch()
end, { desc = '临时笔记 Scratch' })
map('n', '<leader>n', function()
  Snacks.notifier.show_history()
end, { desc = '通知历史' })
map('n', '<leader>un', function()
  Snacks.notifier.hide()
end, { desc = '关闭所有通知' })

-- LSP 引用跳转 (words 模块, 终端模式亦可触发以便在终端中跳转)
map({ 'n', 't' }, ']]', function()
  Snacks.words.jump(vim.v.count1)
end, { desc = '下一处引用' })
map({ 'n', 't' }, '[[', function()
  Snacks.words.jump(-vim.v.count1)
end, { desc = '上一处引用' })

-- LSP 感知的文件重命名 (归入 plugins.lsp 的 <leader>c 代码分组)
map('n', '<leader>cR', function()
  Snacks.rename.rename_file()
end, { desc = '重命名文件 (LSP)' })

-- 开关类快捷键 (toggle, 状态会同步到 which-key 图标)
Snacks.toggle.option('wrap', { name = '自动换行' }):map('<leader>uw')
Snacks.toggle.option('spell', { name = '拼写检查' }):map('<leader>us')
Snacks.toggle
  .option('relativenumber', { name = '相对行号' })
  :map('<leader>uL')
Snacks.toggle.line_number({ name = '行号' }):map('<leader>ul')
Snacks.toggle.diagnostics({ name = '诊断' }):map('<leader>ud')
Snacks.toggle.indent({ name = '缩进线' }):map('<leader>ug')
