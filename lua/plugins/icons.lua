-- mini.icons: 文件图标提供者 (snacks picker/explorer、oil、
-- lualine 共用同一套图标)
-- 文档: https://github.com/nvim-mini/mini.icons
--
-- 必须在 snacks 之前加载并 setup: snacks 渲染文件列表时经
-- Snacks.util.icon() 读取全局 MiniIcons 取图标, 并以
-- nvim-web-devicons 接口为备选; 这里同时注册 devicons 兼容
-- mock, 供 lualine 等只认 devicons 接口的插件使用。

vim.pack.add({
  'https://github.com/nvim-mini/mini.icons',
})

require('mini.icons').setup()
require('mini.icons').mock_nvim_web_devicons()
