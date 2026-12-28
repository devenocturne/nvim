-- oil.nvim: 把目录当作可编辑 buffer 的文件管理器
-- (以文本方式重命名/移动/删除, 保存 buffer 即生效)
-- 文档: https://github.com/stevearc/oil.nvim
--
-- 与 snacks.explorer 分工: snacks 负责日常浏览/搜索与打开目录;
-- oil 通过 <leader>o 以浮动窗打开当前文件所在目录, 专门做文件
-- 编辑式批处理。因此关闭 oil 的目录接管 (default_file_explorer),
-- 避免与 snacks.explorer 的 replace_netrw 冲突。

vim.pack.add({
  'https://github.com/stevearc/oil.nvim',
  -- 为 oil 与 snacks picker 提供文件图标 (未 setup 时两者
  -- 都会自动降级为无图标, 不影响功能)
  'https://github.com/nvim-mini/mini.icons',
})

require('mini.icons').setup()

require('oil').setup({
  -- 不接管目录打开: 'nvim .' 与 <leader>e 仍由 snacks.explorer 处理
  default_file_explorer = false,
  -- 保持默认直删 (变更执行前有确认弹窗); 装有 trash-cli 时可改 true
  delete_to_trash = false,
  -- 单个文件重命名/移动免确认弹窗, 删除等操作仍会确认
  skip_confirm_for_simple_edits = true,
  float = {
    padding = 2,
    border = 'rounded',
    max_width = 0.8,
    max_height = 0.8,
  },
  keymaps = {
    -- oil 默认仅有 <C-c> 关闭, 补一个更顺手的 q (仅 oil buffer 内)
    ['q'] = { 'actions.close', mode = 'n' },
  },
})

-- 浮动窗打开当前文件所在目录 (无文件 buffer 时为 cwd)
vim.keymap.set('n', '<leader>o', function()
  require('oil').open_float()
end, { desc = 'Oil 文件管理 (浮动)' })
