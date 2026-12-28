-- 主题: solarized-osaka (craftzdog 现行同款)
-- 文档: https://github.com/craftzdog/solarized-osaka.nvim
--
-- solarized-osaka 是 craftzdog (Takuya) 维护的 tokyonight 系分支,
-- 采用 solarized 配色并在高对比 vivid 变体下优化了可读性;
-- 其现行 dotfiles 即使用 style = 'vivid' + transparent = true。
-- 前端 (TS 类型、JSX 标签/属性、HTML/CSS 标记) 与 Lua (变量、
-- 参数、函数) 的语义高亮分组沿用了 tokyonight 的细致划分。
--
-- 本配置同时保留 folke/tokyonight 的安装: 随时可用
-- :colorscheme tokyonight-night|storm|moon|day 切回对比;
-- 改回默认只需把下面 colorscheme 一行改回并重启。

vim.pack.add({
  'https://github.com/craftzdog/solarized-osaka.nvim',
  'https://github.com/folke/tokyonight.nvim',
})

require('solarized-osaka').setup({
  style = 'vivid', -- 高对比变体 (亮环境下文字仍清晰)
  transparent = true, -- 透明背景, 跟随终端底色 (同 craftzdog)
})

vim.cmd.colorscheme('solarized-osaka')
