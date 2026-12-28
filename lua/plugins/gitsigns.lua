-- gitsigns.nvim: 在 signcolumn 显示 Git 改动标记, 并提供 hunk
-- 暂存/还原、预览、blame、diff 等操作
-- 文档: https://github.com/lewis6991/gitsigns.nvim
--
-- 快捷键均为 buffer 局部 (on_attach 设置), 仅在附加成功的
-- git 文件中生效, 与 snacks.statuscolumn 配合显示标记。

vim.pack.add({
  'https://github.com/lewis6991/gitsigns.nvim',
})

require('gitsigns').setup({
  -- 当前行 blame 注解容易打断阅读, 默认关闭, 用 <leader>hb 按需查看
  current_line_blame = false,
  -- 预览浮窗 (<leader>hp) 使用圆角边框
  preview_config = { border = 'rounded' },
  on_attach = function(bufnr)
    local gs = require('gitsigns')

    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, {
        buffer = bufnr,
        silent = true,
        desc = 'Git: ' .. desc,
      })
    end

    -- 改动块跳转 (diff 模式下回退到 Neovim 内置的 ]c/[c)
    map('n', ']c', function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. ']c', bang = true })
      else
        gs.nav_hunk('next')
      end
    end, '下一处改动块')
    map('n', '[c', function()
      if vim.wo.diff then
        vim.cmd.normal({ vim.v.count1 .. '[c', bang = true })
      else
        gs.nav_hunk('prev')
      end
    end, '上一处改动块')

    -- 改动块暂存/还原 (可视模式作用于选区)
    map('n', '<leader>hs', gs.stage_hunk, '暂存改动块')
    map('n', '<leader>hr', gs.reset_hunk, '还原改动块')
    map('v', '<leader>hs', function()
      gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
    end, '暂存选区改动块')
    map('v', '<leader>hr', function()
      gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
    end, '还原选区改动块')

    -- 整文件操作
    map('n', '<leader>hS', gs.stage_buffer, '暂存整个文件')
    map('n', '<leader>hu', gs.undo_stage_hunk, '撤销上次暂存')
    map('n', '<leader>hR', gs.reset_buffer, '还原整个文件')

    -- 预览 / blame / diff
    map('n', '<leader>hp', gs.preview_hunk, '预览改动块')
    map('n', '<leader>hi', gs.preview_hunk_inline, '内联预览改动块')
    map('n', '<leader>hb', function()
      gs.blame_line({ full = true })
    end, '查看当前行 blame')
    map('n', '<leader>hd', gs.diffthis, '与暂存区 diff')
    map('n', '<leader>hD', function()
      gs.diffthis('~')
    end, '与上一提交 diff')
    map('n', '<leader>hq', gs.setqflist, '改动块写入 quickfix')

    -- 文本对象: 选中当前改动块 (如 dah, cah)
    map({ 'o', 'x' }, 'ih', gs.select_hunk, '选中改动块')
  end,
})
