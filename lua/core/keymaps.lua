-- 通用快捷键 (与 LSP 相关的快捷键在 lua/plugins/lsp.lua 中按
-- buffer 局部设置, 因为只有打开了 LSP 的文件才生效)

local map = vim.keymap.set

-- 保存 / 退出
map('n', '<leader>w', '<cmd>write<cr>', { desc = '保存文件' })
map({ 'i', 'v' }, '<C-s>', '<cmd>write<cr>', { desc = '保存文件' })
map('n', '<leader>qq', '<cmd>qa<cr>', { desc = '退出 Neovim' })

-- 清除搜索高亮
map('n', '<Esc>', '<cmd>nohlsearch<cr>', { desc = '清除搜索高亮' })

-- 移动更自然 (支持换行后的虚拟行)
map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", {
  expr = true,
  silent = true,
})
map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", {
  expr = true,
  silent = true,
})

-- 窗口导航 (<C-w> 系列)
map('n', '<C-h>', '<C-w>h', { desc = '聚焦左侧窗口' })
map('n', '<C-j>', '<C-w>j', { desc = '聚焦下方窗口' })
map('n', '<C-k>', '<C-w>k', { desc = '聚焦上方窗口' })
map('n', '<C-l>', '<C-w>l', { desc = '聚焦右侧窗口' })

-- 窗口分割
map('n', '<leader>|', '<cmd>vsplit<cr>', { desc = '垂直分割窗口' })
map('n', '<leader>-', '<cmd>split<cr>', { desc = '水平分割窗口' })

-- 调整窗口大小
map('n', '<C-Up>', '<cmd>resize +2<cr>', { desc = '增大窗口高度' })
map('n', '<C-Down>', '<cmd>resize -2<cr>', { desc = '减小窗口高度' })
map('n', '<C-Left>', '<cmd>vertical resize -2<cr>', {
  desc = '减小窗口宽度',
})
map('n', '<C-Right>', '<cmd>vertical resize +2<cr>', {
  desc = '增大窗口宽度',
})

-- Buffer 切换 / 关闭
map('n', '<S-h>', '<cmd>bprevious<cr>', { desc = '上一个 Buffer' })
map('n', '<S-l>', '<cmd>bnext<cr>', { desc = '下一个 Buffer' })
map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = '关闭 Buffer' })

-- 移动选中行 (可视模式)
map('v', 'J', ":m '>+1<cr>gv=gv", { desc = '选中行下移' })
map('v', 'K', ":m '<-2<cr>gv=gv", { desc = '选中行上移' })

-- 缩进时保持选中
map('v', '<', '<gv', { desc = '减少缩进' })
map('v', '>', '>gv', { desc = '增加缩进' })

-- 粘贴时不覆盖默认寄存器
map('x', '<leader>p', '"_dP', { desc = '粘贴且不覆盖寄存器' })
