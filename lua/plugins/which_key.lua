-- which-key: 按下 <leader> 后停顿片刻 (默认 200ms) 自动弹出该前缀
-- 下可用快捷键的说明窗, 内容取自各快捷键的 desc。
-- 文档: https://github.com/folke/which-key.nvim (v3)

vim.pack.add({
  'https://github.com/folke/which-key.nvim',
})

local wk = require('which-key')

wk.setup({
  -- 'modern': 浮动窗样式; 另有 'classic' (底部) 与 'helix'
  preset = 'modern',
})

-- 给多键前缀注册分组名。单键映射 (如 <leader>w 保存) 直接显示
-- 其 desc, 无需分组:
--   <leader>b*  Buffer 相关 (如 bd 关闭 Buffer, 见 core.keymaps)
--   <leader>c*  代码动作 (LSP, 见 plugins.lsp 的 LspAttach)
wk.add({
  { '<leader>b', group = 'Buffer' },
  { '<leader>c', group = 'Code' },
})
