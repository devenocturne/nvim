-- lualine 状态栏: 按 craftzdog (Takuya Matsuyama) 现行 dotfiles
-- 的布局移植 (plugins/ui.lua + utils/lualine.lua 的三个组件)
-- 文档: https://github.com/nvim-lualine/lualine.nvim
--
-- 布局: mode | branch | 项目根 + 文件图标 + 相对路径文件 |
--       宏录制 + 诊断 + git diff | progress | location
-- theme = 'auto' 跟随当前 colorscheme; globalstatus 为全局单行。

vim.pack.add({
  'https://github.com/nvim-lualine/lualine.nvim',
})

-- lualine 的 filetype 图标经 nvim-web-devicons 接口获取,
-- 用 mini.icons 的 mock 适配 (mini.icons 本体已在
-- plugins.oil 中 setup, 这里仅在未加载时补 setup 并做 mock)
if not _G.MiniIcons then
  require('mini.icons').setup()
end
require('mini.icons').mock_nvim_web_devicons()

-- 图标: 与 craftzdog utils/icons.lua 相同的 Nerd Font 码点
-- (Neovim 的 LuaJIT 没有 utf8 库, 用 vim.fn.nr2char 生成;
--  避免在源文件中直接写不可见的私有区字符)
local function icon(codepoint)
  return vim.fn.nr2char(codepoint) .. ' '
end
local icons = {
  diagnostics = {
    error = icon(0xf057),
    warn = icon(0xf071),
    info = icon(0xf05a),
    hint = icon(0xf0eb),
  },
  git = {
    added = icon(0xf0fe),
    modified = icon(0xf14b),
    removed = icon(0xf146),
  },
}

-- 项目根标记: 覆盖前端与 Lua 仓库 (与 craftzdog 一致)
local root_markers = {
  '.git',
  'lua',
  'package.json',
  'Makefile',
  'Cargo.toml',
  'go.mod',
  'pyproject.toml',
}

local function normalize(path)
  return (vim.uv.fs_realpath(path) or path):gsub('/$', '')
end

local function get_cwd()
  return vim.uv.cwd() or vim.fn.getcwd()
end

local function get_root()
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then
    path = get_cwd()
  end
  local found = vim.fs.find(root_markers, {
    path = vim.fs.dirname(path),
    upward = true,
  })[1]
  if found then
    return normalize(vim.fs.dirname(found))
  end
  return normalize(get_cwd())
end

-- 项目根目录名组件: 根目录即 cwd 时隐藏 (信息冗余), 否则显示
local root_icon = vim.fn.nr2char(0xf126d) .. ' '
local function root_component()
  local function name()
    local root = get_root()
    if root == normalize(get_cwd()) then
      return nil
    end
    return vim.fs.basename(root)
  end
  return {
    function()
      return root_icon .. (name() or '')
    end,
    cond = function()
      return name() ~= nil
    end,
    color = function()
      return { fg = Snacks.util.color('Special') }
    end,
  }
end

-- 相对 cwd 的路径组件: 目录部分不变色, 文件名加粗显示;
-- buffer 已修改时文件名改用 MatchParen 高亮; 只读时加锁图标
-- (solarized-osaka 未定义 Bold 组, 补一个纯加粗版本供文件名使用)
vim.api.nvim_set_hl(0, 'Bold', { bold = true })
local lock_icon = ' ' .. vim.fn.nr2char(0xf033e) .. ' '
local function pretty_path()
  return function(self)
    local path = vim.fn.expand('%:p')
    if path == '' then
      return ''
    end
    path = normalize(path)
    local cwd = normalize(get_cwd())
    if path:sub(1, #cwd) == cwd then
      path = path:sub(#cwd + 2)
    end
    local sep = package.config:sub(1, 1)
    local parts = vim.split(path, '[\\/]')
    local filename = parts[#parts]
    local dir = ''
    if #parts > 1 then
      dir = table.concat(vim.list_slice(parts, 1, #parts - 1), sep) .. sep
    end
    local hl_group = 'lualine_c_normal'
    if self and self.options and self.options.section then
      hl_group = 'lualine_' .. self.options.section .. '_normal'
    end
    local file_hl = vim.bo.modified and 'MatchParen' or 'Bold'
    local result = dir
      .. '%#'
      .. file_hl
      .. '#'
      .. filename
      .. '%#'
      .. hl_group
      .. '#'
    if vim.bo.readonly or not vim.bo.modifiable then
      result = result .. lock_icon
    end
    return result
  end
end

-- 宏录制指示: 录制中时在状态栏右侧闪现寄存器名
-- (靠 refresh.events 的 RecordingEnter/Leave 立即刷新)
local macro_icon = vim.fn.nr2char(0xf044b) .. ' '
local function macro_recording()
  return {
    function()
      return macro_icon .. vim.fn.reg_recording()
    end,
    cond = function()
      return vim.fn.reg_recording() ~= ''
    end,
    color = function()
      return {
        fg = Snacks.util.color('DiagnosticError'),
        gui = 'bold',
      }
    end,
  }
end

require('lualine').setup({
  options = {
    icons_enabled = true,
    theme = 'auto', -- 跟随当前 colorscheme (solarized-osaka)
    globalstatus = true, -- 全局单行状态栏
    disabled_filetypes = {
      -- dashboard 与 oil 打开时不在底部多画一条状态栏
      statusline = {
        'dashboard',
        'alpha',
        'ministarter',
        'snacks_dashboard',
        'oil',
      },
    },
    refresh = {
      events = {
        'WinEnter',
        'BufEnter',
        'BufWritePost',
        'SessionLoadPost',
        'FileChangedShellPost',
        'VimResized',
        'Filetype',
        'CursorMoved',
        'CursorMovedI',
        'ModeChanged',
        'RecordingEnter',
        'RecordingLeave',
      },
    },
  },
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch' },
    lualine_c = {
      root_component(),
      {
        'filetype',
        icon_only = true,
        separator = '',
        padding = { left = 1, right = 0 },
      },
      { pretty_path() },
    },
    lualine_x = {
      macro_recording(),
      {
        'diagnostics',
        symbols = icons.diagnostics,
      },
      {
        'diff',
        symbols = icons.git,
        source = function()
          local gitsigns = vim.b.gitsigns_status_dict
          if gitsigns then
            return {
              added = gitsigns.added,
              modified = gitsigns.changed,
              removed = gitsigns.removed,
            }
          end
        end,
      },
    },
    lualine_y = {
      { 'progress', separator = ' ', padding = { left = 1, right = 1 } },
    },
    lualine_z = {
      { 'location', padding = { left = 1, right = 1 } },
    },
  },
})
