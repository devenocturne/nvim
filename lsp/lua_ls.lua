-- lua_ls 本地定制配置 (位于 stdpath('config') 下, 优先级高于
-- nvim-lspconfig 自带的同名配置, 在编辑本配置仓库本身时生效)
--
-- 思路与 nvim-lspconfig 官方文档推荐的 on_init 写法一致:
-- 当项目根已有 .luarc.json 时尊重项目配置; 否则让服务器感知
-- Neovim 运行时, 从而获得 vim.* 全局提示与准确的诊断。

---@type vim.lsp.Config
return {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = {
    '.luarc.json',
    '.luarc.jsonc',
    '.emmyrc.json',
    '.luacheckrc',
    'stylua.toml',
    '.stylua.toml',
    'selene.toml',
    'selene.yml',
    '.git',
  },
  settings = {
    Lua = {
      codeLens = { enable = true },
      hint = { enable = true, semicolon = 'Disable' },
      diagnostics = { globals = { 'vim' } },
      completion = { callSnippet = 'Replace' },
    },
  },
  on_init = function(client)
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if
        path ~= vim.fn.stdpath('config')
        and (
          vim.uv.fs_stat(path .. '/.luarc.json')
          or vim.uv.fs_stat(path .. '/.luarc.jsonc')
        )
      then
        return
      end
    end

    client.config.settings = client.config.settings or {}
    -- settings.Lua 的推断类型是宽联合类型 (含 string 等),
    -- 直接传给只收 table 的 tbl_deep_extend 会报
    -- param-type-mismatch; 先用 type() 守卫收窄到 table
    local lua_settings = client.config.settings.Lua
    if type(lua_settings) ~= 'table' then
      lua_settings = {}
    end
    client.config.settings.Lua =
      vim.tbl_deep_extend('force', lua_settings, {
        runtime = {
          -- Neovim 使用 LuaJIT
          version = 'LuaJIT',
          -- 让服务器能找到 lua/ 目录下的模块
          path = {
            'lua/?.lua',
            'lua/?/init.lua',
          },
        },
        workspace = {
          checkThirdParty = false,
          library = {
            -- Neovim 运行时自带的类型与 API 注解
            vim.env.VIMRUNTIME,
          },
        },
      })
  end,
}
