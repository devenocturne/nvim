-- 基础编辑选项

local opt = vim.opt

-- 行号
opt.number = true
opt.relativenumber = true

-- 缩进: 4 空格
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4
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
opt.shortmess:append('c')
