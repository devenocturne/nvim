# Neovim 配置 (vim.pack + LSP + blink.cmp)

使用 Neovim 0.11+ 原生 `vim.lsp.config()` / `vim.lsp.enable()` API 与
内置包管理器 `vim.pack` 管理插件, 补全引擎为 blink.cmp v1。

## 环境要求

| 依赖 | 说明 |
| --- | --- |
| Neovim ≥ 0.12 | 本配置目标版本 0.14.0; `vim.pack` 自 0.12 起内置为稳定版, 低版本不可用 |
| Git | `vim.pack` 克隆插件、Mason 下载服务器都需要 |
| curl | blink.cmp 下载预编译 Rust 二进制、Mason 下载服务器时使用 |
| Node.js | pyright、ts_ls、jsonls 等经 npm 安装的服务器需要 |
| Go (可选) | 仅写 Go 时需要; 有 `go` 时 gopls 由 Mason 自动安装, 无 `go` 时自动跳过 (见下文) |
| lazygit (可选) | 仅 `<leader>gg` (snacks.lazygit) 需要; 未安装时该键不可用, 其余功能不受影响 |
| Nerd Font (可选) | 未安装时补全图标会显示为方框/空白, 不影响功能 |

## 快速开始

```sh
# 作为标准配置目录使用:
git clone <本仓库地址> ~/.config/nvim
nvim
```

首次启动时会自动:

1. `vim.pack` 下载 blink.cmp (固定在 1.x 最新版 tag)、friendly-snippets、
   nvim-lspconfig、mason.nvim、mason-lspconfig.nvim,
   并生成 `nvim-pack-lock.json` 锁定版本 (**请提交入 git**, 保证多机一致)。
2. blink.cmp 在 `setup()` 时自动下载与当前 tag 匹配的预编译 Rust
   模糊匹配二进制 (需网络; 下载失败会回退纯 Lua 实现并发出警告)。
3. Mason 按 `ensure_installed` 列表自动安装缺失的 LSP 服务器二进制
   (在交互会话中; 无头模式 `--headless` 不会自动安装)。

可选: 把本仓库克隆在任意目录后用 `nvim -u <路径>/init.lua` 体验,
但 `lsp/lua_ls.lua` 的定制基于 `stdpath('config')`, 正式使用建议按上法安装。

## 目录结构

```text
init.lua                  入口: vim.loader、Leader 键、依次加载各模块
lsp/lua_ls.lua            lua_ls 本地定制 (优先级高于 lspconfig 同名配置)
lua/
  core/
    options.lua           基础选项
    keymaps.lua           通用快捷键
    autocmds.lua          自动命令
  plugins/
    theme.lua             tokyonight-night 主题 (最先加载)
    snacks.lua            snacks.nvim 常用模块 + 搜索/终端等快捷键
    blink.lua             blink.cmp 安装与补全配置
    lsp.lua               Mason + 全部服务器启用 + LspAttach 快捷键
    gitsigns.lua          Git 改动标记 + hunk 操作 (buffer 局部键位)
    oil.lua               Oil 浮动文件管理 (编辑式增删改文件)
    lualine.lua           lualine 状态栏 (craftzdog 布局移植)
    which_key.lua         which-key 按键提示窗 + <leader> 前缀分组
nvim-pack-lock.json       vim.pack 版本锁定 (首次运行自动生成, 纳入 git)
```

## LSP

服务器由三方协作:

- **nvim-lspconfig**: 借用其 `lsp/*.lua` 官方配置 (启动命令、文件类型、
  根目录探测)。不再使用已弃用的 `require('lspconfig').setup()`。
- **mason.nvim / mason-lspconfig**: 负责把服务器二进制下载到本地,
  `:Mason` 界面可查看/安装/更新; `setup({ ensure_installed = ... })`
  在启动时补装缺失的服务器。
- **`vim.lsp.enable(servers)`**: 在 `lua/plugins/lsp.lua` 中显式启用,
  并关闭 mason-lspconfig 的 `automatic_enable` 避免双重启用。

默认启用的服务器: `lua_ls`, `pyright`, `ts_ls`,
`rust_analyzer`, `clangd`, `jsonls`, `yamlls`, `html`, `cssls`,
`bashls`, `dockerls`。其中 lua_ls 额外有本地定制 (`lsp/lua_ls.lua`):
编辑本 NeoVim 配置时感知 `vim.*` 全局告警的真实来源。

**gopls 的特殊处理**: 它不在上面的固定列表里, 而是启动时检测
本机 `go` 是否在 PATH 中——有才加入列表自动安装, 没有则跳过。
原因是 Mason 安装 gopls 不是下载预编译包, 而是执行
`go install golang.org/x/tools/gopls@<版本>`, 本机没有 Go 时
每次启动都会安装失败并弹出报错。装好 Go 后重启即可恢复
自动安装; 若不想装 Go, 直接忽略即可 (打开 `.go` 文件也不会报错)。

**新增服务器**: 把名字同时加进 `lua/plugins/lsp.lua` 的 `servers`
列表即可 (其余的 `ensure_installed` 与 `vim.lsp.enable` 共用此列表)。
若服务器名在 lspconfig 与 Mason 包名不一致
(如 `lua_ls` ↔ `lua-language-server`), mason-lspconfig 会按注册表
自动映射。需要逐服务器调参时, 写 `vim.lsp.config('xxx', {...})`
覆盖或在本仓库新建 `lsp/xxx.lua` 完全自定义。

LSP 能力注入: `vim.lsp.config('*', { capabilities = ... })` 把
blink.cmp 的补全能力以 (`get_lsp_capabilities(nil, true)`)
叠加在 Neovim 默认能力之上, 对全部服务器生效。

## 主题

默认主题为 **solarized-osaka** (craftzdog 现行同款, 见
`lua/plugins/theme.lua`, 在其余插件之前加载): tokyonight 系分支,
`vivid` 高对比变体 + 透明背景跟随终端底色; 前端的 TS 类型、
JSX 标签/属性、HTML/CSS 标记与 Lua 的变量/参数/函数语义分组
清晰, 且适配 snacks、blink.cmp、which-key、gitsigns。
`folke/tokyonight.nvim` 同时保留安装, 可用
`:colorscheme tokyonight-night|storm|moon|day` 切换对比;
改回默认只需改 `theme.lua` 末尾的 colorscheme 行并重启。
当前配置未装 treesitter 插件, 主题的 semantic token 配色已对
ts_ls/lua_ls 等 LSP 生效, treesitter 分组即装即用。

## 状态栏

状态栏插件为 **lualine.nvim** (见 `lua/plugins/lualine.lua`),
布局移植 craftzdog 现行 dotfiles: `theme = 'auto'` 跟随主题,
`globalstatus` 全局单行; 左→右依次为 mode、branch、
(项目根目录名)、文件类型图标、相对路径文件名 (已修改时
MatchParen 高亮, 只读时锁图标)、宏录制指示、诊断计数
(awesome 图标)、git 增删改行数 (数据源为 gitsigns 的
`gitsigns_status_dict`)、progress、location。dashboard 与
oil 打开时不画状态栏。图标经 `plugins.icons` 提前 setup 的
mini.icons (含 devicons mock) 提供, 与 snacks picker 共用
同一套图标。

## blink.cmp 补全

- 来源优先级: `lsp` → `path` → `snippets` → `buffer`
- 片段: 内置 `vim.snippet` 引擎 + friendly-snippets 集合
- 模糊匹配: Rust 预编译二进制 (免本地编译), 失败自动回退 Lua
- 签名帮助: 已开启 (`signature.enabled = true`, 默认关闭的实验特性)

关键键位 (`keymap.preset = 'default'`):

| 键 | 作用 |
| --- | --- |
| `<C-space>` | 手动唤出补全菜单 |
| `<C-y>` | 确认选中项 |
| `<C-e>` | 取消补全 |
| `<C-n>` / `<C-p>` / `<Up>` / `<Down>` | 上下选择 |
| `<Tab>` / `<S-Tab>` | 片段占位符前进 / 后退 |
| `<C-k>` | 显示签名帮助 |

## 快捷键

按下 `<leader>` 后停顿约 200ms, which-key 会弹出当前前缀下可用键位
及说明 (内容取自各映射的 `desc`); 也可用 `:WhichKey` 手动打开。
其中 `<leader>b`/`c`/`g`/`h`/`s`/`u` 分别归为
Buffer/Code/Git/Hunk/Search/Toggle 分组 (见 `lua/plugins/which_key.lua`)。

全局 (见 `lua/core/keymaps.lua`): `<leader>w` 保存, `<leader>qq` 退出,
`<Esc>` 清除搜索高亮, `<C-h/j/k/l>` 窗口导航, `<leader>|`/`<leader>-`
分割窗口, `<S-h>`/`<S-l>` 切换 Buffer, 可视模式 `J`/`K` 移动选中行等。

LSP (仅在服务器附加的 Buffer 中生效, 见 `lua/plugins/lsp.lua`):

| 键 | 作用 | 备注 |
| --- | --- | --- |
| `gd` / `gD` / `gi` | 跳转定义 / 声明 / 实现 | |
| `gr` | 查看引用 | 内置 `grr` 亦可 |
| `<leader>ca` | 代码动作 | 内置 `gra` 亦可 |
| `<leader>rn` | 重命名 | 内置 `grn` 亦可 |
| `<leader>f` | 格式化 (异步) | |
| `<leader>d` | 诊断浮窗 | |
| `[d` / `]d` | 上/下一条诊断 (含浮窗) | |
| `K` | 悬停文档 | Neovim 内置 |

Snacks (见 `lua/plugins/snacks.lua`; 搜索默认走 snacks.picker,
文件树走 snacks.explorer 并自动替代 netrw):

| 键 | 作用 |
| --- | --- |
| `<leader>e` | 资源管理器 |
| `<leader>sf` / `sg` / `sw` | 搜索文件 / 内容 / 光标词 (sw 支持选区) |
| `<leader>sb` / `sr` / `sh` / `sd` | Buffer 列表 / 最近文件 / 帮助 / 诊断列表 |
| `<leader>t` 或 `<C-/>` | 浮动终端 (开关式) |
| `<leader>gg` / `<leader>gB` | Lazygit 界面 (需 lazygit) / 在浏览器打开当前文件 |
| `<leader>z` | 禅模式 |
| `<leader>.` | Scratch 临时笔记 |
| `<leader>n` / `<leader>un` | 通知历史 / 关闭所有通知 |
| `<leader>uw`/`us`/`uL`/`ul`/`ud`/`ug` | 自动换行/拼写/相对行号/行号/诊断/缩进线开关 |
| `]]` / `[[` | 下一处 / 上一处 LSP 引用 |
| `<leader>cR` | LSP 感知重命名文件 |

另自动启用: 启动仪表盘、美化输入框与通知、大文件保护、
缩进线与作用域高亮、平滑滚动、状态列、打开目录接管 netrw 等。

Gitsigns / Oil (仅在 git 文件的 buffer 中, 见 `lua/plugins/gitsigns.lua`
与 `lua/plugins/oil.lua`; snacks.explorer 仍负责打开目录,
Oil 只通过浮动窗做编辑式文件增删改):

| 键 | 作用 |
| --- | --- |
| `]c` / `[c` | 下一处 / 上一处改动块 (diff 模式回退内置跳转) |
| `<leader>hs` / `hr` | 暂存 / 还原改动块 (可视模式作用于选区) |
| `<leader>hS` / `hu` / `hR` | 暂存整文件 / 撤销暂存 / 还原整文件 |
| `<leader>hp` / `hi` | 预览改动块 (浮窗 / 内联) |
| `<leader>hb` | 查看当前行 blame (完整信息) |
| `<leader>hd` / `hD` | 与暂存区 / 与上一提交 diff |
| `<leader>hq` | 全部改动块写入 quickfix |
| `ih` (文本对象) | 选中当前改动块 |
| `<leader>o` | Oil 浮动文件管理 (改文件名后 `:w` 生效; `q` 关闭, `g.` 显示隐藏文件) |

## 维护命令

```vim
:packupdate          " 更新全部 vim.pack 插件 (blink 仍停留在 1.x)
:Mason               " 查看/安装/更新 LSP 服务器
:checkhealth vim.lsp " 诊断 LSP 客户端与配置问题
:LspInstall lua_ls   " 手动安装某个服务器 (mason-lspconfig 提供)
```

更新后 `nvim-pack-lock.json` 会变化, 记得提交该文件。

## 故障排查

- **启动时报 Rust fuzzy matcher warning**: 说明预编译二进制未下载成功。
  检查网络/curl 可用性后重启; 或确认插件是按 tag 安装的
  (`:packupdate` 后查看 lockfile 中 blink.cmp 的版本)。
- **启动时报 `failed to install gopls`**: Mason 安装 gopls 实际是运行
  `go install golang.org/x/tools/gopls@<版本>`, 需要本机装有 `go`
  且能访问 Go module proxy。先确认 `go version` 有输出; 若有 Go
  仍失败, 用 `:MasonLog` 看具体报错, 常见原因是 Go 版本过旧而
  `GOTOOLCHAIN=local` (无法自动下载 gopls 要求的新工具链, 保持
  默认的 `auto` 即可) 或 `go env GOPROXY` 的代理不可达。也可手动
  执行 `go install golang.org/x/tools/gopls@latest` 并确保
  `$(go env GOPATH)/bin` 在 PATH 中。本机不需要写 Go 时, 本配置
  已在无 `go` 时自动跳过 gopls 的安装与启用, 不会再报错。
- **启动时报 `module 'lazy.stats' not found` (snacks dashboard)**: snacks
  默认 dashboard 的 startup 区直接 `require('lazy.stats')`, 而本配置用
  `vim.pack` 没有 lazy.nvim。已在 `lua/plugins/snacks.lua` 用
  `dashboard.sections` 整体替换默认区并排除 startup 区
  (保留 header/keys/recent_files/projects), 不要改回默认 sections。
- **lua_ls 对 `vim.opt.xxx = 普通值` 报 assign-type-mismatch**: 上游把
  `vim.opt` 字段一律类型化为 `vim.Option` 对象, 直接赋布尔/数字/字符串
  会被判定为类型不匹配。本配置 `lua/core/options.lua` 的普通赋值均改用
  类型精确的 `vim.o` (语义一致), 仅 `:append()` 等列表操作保留 `vim.opt`。
- **某文件无补全/无诊断**: 多半服务器没装或没启动。先 `:Mason` 确认
  对应二进制已安装, 再 `:checkhealth vim.lsp` 看该服务器报错,
  常见原因是项目缺根标记文件 (如 `pyproject.toml`、`.git`)。
- **图标显示为空白方框**: 终端字体非 Nerd Font;
  在 `lua/plugins/blink.lua` 把 `nerd_font_variant` 改 `'normal'`
  或换用已有的等宽 Nerd Font 字体。
