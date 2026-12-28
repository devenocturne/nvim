-- 主题: tokyonight-night
-- 文档: https://github.com/folke/tokyonight.nvim
--
-- 选择理由: 深色高对比, 且对 Treesitter 分组与 LSP 语义高亮的
-- 覆盖最细致之一 —— 前端 (TS 类型、JSX 标签/属性、HTML/CSS
-- 的 tags/selectors) 与 Lua (变量、参数、函数调用) 都能清晰
-- 区分; 同时内置 snacks/blink.cmp/which-key 的适配高亮组,
-- 与本配置其余插件配合开箱即一致。
-- 切换变体: :colorscheme tokyonight-storm|moon|day (day 为浅色),
-- 或改下方 style 后重启。

vim.pack.add({
  'https://github.com/folke/tokyonight.nvim',
})

require('tokyonight').setup({
  style = 'night',
  transparent = false,
  terminal_colors = true,
  styles = {
    comments = { italic = true },
    keywords = { italic = true },
    functions = {},
    variables = {},
    sidebars = 'dark',
    floats = 'dark',
  },
  -- cache 默认开启 (上游编译缓存), 启动时自动按 style 生成/复用
})

vim.cmd.colorscheme('tokyonight-night')
