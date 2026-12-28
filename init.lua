-- Neovim 0.14 配置入口
-- 插件管理器: vim.pack (Neovim 0.12+ 内置)

-- 提升启动速度, 必须放在最前面
vim.loader.enable()

-- Leader 键, 必须在加载 keymaps 之前设置
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

-- 基础配置
require('core.options')
require('core.keymaps')
require('core.autocmds')

-- 插件配置
-- 注意顺序: theme 最先 (其余插件高亮以主题色为基准);
-- icons 次之 (mini.icons 必须赶在 snacks 之前 setup,
-- picker/explorer 渲染时经 Snacks.util.icon() 读全局
-- MiniIcons 取文件图标; devicons mock 也在此统一注册);
-- snacks 再次 (bigfile/quickfile/notifier/input 要尽早接管);
-- blink 再次 (lsp 需要它的 LSP capabilities);
-- which-key 最后加载, 给已注册的快捷键补上分组说明
require('plugins.theme')
require('plugins.icons')
require('plugins.snacks')
require('plugins.blink')
require('plugins.lsp')
require('plugins.gitsigns')
require('plugins.oil')
require('plugins.lualine')
require('plugins.which_key')
