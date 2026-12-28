-- 基础编辑选项
--
-- 这里用 vim.o 而不是 vim.opt: vim.opt 的字段在 lua_ls 中统一是
-- vim.Option 类型, 直接赋值 (opt.number = true) 会报
-- assign-type-mismatch 警告; vim.o 的每个选项都有精确类型,
-- 且在 init 阶段直接赋值的语义与 vim.opt 一致。只有需要
-- :append() 这类列表操作时才用 vim.opt (见下方 shortmess)。

local opt = vim.o

-- 行号
opt.number = true
opt.relativenumber = true

-- 缩进: 默认 2 空格 (Python 例外用 4 空格, 见 core/autocmds.lua)
opt.tabstop = 2
opt.shiftwidth = 2
opt.softtabstop = 2
opt.expandtab = true
opt.smartindent = true

-- 搜索
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

-- 显示
opt.termguicolors = true
opt.signcolumn = 'yes'
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false
opt.list = false
opt.showmode = false

-- 窗口分割
opt.splitright = true
opt.splitbelow = true

-- 文件
opt.swapfile = false
opt.undofile = true
opt.autoread = true

-- 响应速度
opt.updatetime = 250
opt.timeoutlen = 300

-- 鼠标与剪贴板
opt.mouse = 'a'
opt.clipboard = 'unnamedplus'

-- 补全菜单 (blink.cmp 会接管补全 UI, 这里保持常规设置)
opt.completeopt = 'menu,menuone,noselect'
-- :append() 是 vim.opt 返回的 Option 对象独有的方法, 此处保留 vim.opt
vim.opt.shortmess:append('c')
