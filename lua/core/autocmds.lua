-- 自动命令

local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- 复制时高亮闪烁
autocmd('TextYankPost', {
  group = augroup('core-highlight-yank', { clear = true }),
  desc = '复制时高亮选区',
  callback = function() vim.hl.on_yank({ timeout = 200 }) end,
})

-- 打开文件时恢复上一次的光标位置
autocmd('BufReadPost', {
  group = augroup('core-restore-cursor', { clear = true }),
  desc = '恢复上次光标位置',
  pattern = '*',
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- 终端大小变化时等分所有窗口
autocmd('VimResized', {
  group = augroup('core-equalize-splits', { clear = true }),
  desc = '窗口大小变化时等分窗口',
  pattern = '*',
  command = 'wincmd =',
})

-- 帮助/查询类窗口用 q 直接关闭
autocmd('FileType', {
  group = augroup('core-close-with-q', { clear = true }),
  desc = 'q 关闭帮助等特殊窗口',
  pattern = { 'help', 'qf', 'checkhealth', 'startuptime' },
  callback = function(ev)
    vim.keymap.set('n', 'q', '<cmd>close<cr>', {
      buffer = ev.buf,
      silent = true,
      desc = '关闭窗口',
    })
  end,
})

-- Python 用 4 空格缩进 (PEP 8), 其余语言用全局默认的 2 空格
-- (见 core/options.lua 的 tabstop/shiftwidth/softtabstop)
autocmd('FileType', {
  group = augroup('core-python-indent', { clear = true }),
  desc = 'Python 缩进 4 空格',
  pattern = 'python',
  callback = function(ev)
    vim.bo[ev.buf].tabstop = 4
    vim.bo[ev.buf].shiftwidth = 4
    vim.bo[ev.buf].softtabstop = 4
    vim.bo[ev.buf].expandtab = true
  end,
})
