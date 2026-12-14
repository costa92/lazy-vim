# Mason 使用文档

Mason 是 Neovim 的包管理器，用于自动安装和管理 LSP 服务器、linters、formatters 和调试器。

## 基本命令

### 打开 Mason 界面
```vim
:Mason
```

### 核心操作
- `i` - 安装包
- `u` - 更新包  
- `X` - 卸载包
- `U` - 更新所有包
- `c` - 取消安装
- `q` - 退出界面

## 当前配置

### 自动安装的工具

清单只有一份，在 `lua/configs/tools.lua`：

| 字段 | 内容 | 名字用哪一套 |
|------|------|-------------|
| `lsp_servers` | LSP 服务器，交给 mason-lspconfig 的 `ensure_installed` | lspconfig 服务器名（如 `vue_ls`） |
| `mason_tools` | 格式化器，由 `plugins/mason.lua` 的 `config` 用 `mason-registry` 安装 | mason 包名（如 `prettierd`） |

- **mason.nvim 的 settings schema 里没有 `ensure_installed` 字段**，写在 `opts` 里会被静默忽略，所以格式化器是自己用 `mason-registry` 装的。
- mason-lspconfig 的 `automatic_enable` 显式设为 `false`：默认 `true` 会把所有已安装服务器以 lspconfig 原版默认配置自动启用，绕过 `plugins/lsp.lua`，并连带启用已安装但不该启用的 `ts_ls`（与 `vtsls` 冲突）。
- 两个插件都只由 `:Mason` 等命令触发，打开文件时不加载。清单里缺的包在执行 `:Mason` 或 `scripts/deps.sh install` 时才安装。
- Linter 不走 Mason，用系统安装的（见 `scripts/deps.sh` 的 `DEPS` 表）。

## 手动安装工具

### 1. 通过 Mason 界面安装
```vim
:Mason
# 在界面中搜索工具名称，按 'i' 安装
```

### 2. 通过命令行安装
```vim
:MasonInstall <tool-name>
```

## 工具分类

### LSP 服务器
| 语言 | LSP 服务器 | 状态 |
|------|-----------|------|
| Go | gopls | ✅ 自动安装 |
| Lua | lua_ls | ✅ 自动安装 |
| Bash/Shell | bashls | ✅ 自动安装 |
| JSON | jsonls | ✅ 自动安装 |
| Markdown | marksman | ✅ 自动安装 |
| YAML | yamlls | ✅ 自动安装 |
| TOML | taplo | ✅ 自动安装 |
| TypeScript/JavaScript | vtsls | ✅ 自动安装 |
| Vue SFC | vue_ls | ✅ 自动安装 |
| HTML | html | ✅ 自动安装 |
| CSS | cssls | ✅ 自动安装 |
| Python | pylsp/pyright | 🔧 手动安装 |
| Rust | rust_analyzer | 🔧 手动安装 |

### 代码格式化工具
| 语言/格式 | 格式化工具 | 状态 |
|-----------|-----------|------|
| Go | gofumpt | ✅ 自动安装 |
| Shell | shfmt | ✅ 自动安装 |
| JSON/YAML/Markdown | prettier | ✅ 自动安装 |
| Lua | stylua | ✅ 自动安装 |
| Python | black/isort | 🔧 手动安装 |
| JavaScript/TypeScript | prettierd / prettier | ✅ 自动安装 |

### 代码检测工具 (Linters)
| 语言 | Linter | 状态 | 配置位置 |
|------|--------|------|----------|
| Go | golangci-lint | ✅ 启用（系统安装） | nvim-lint.lua |

## 常见问题排查

### 1. 工具安装失败
```vim
:checkhealth mason
```

### 2. 查看安装状态
```vim
:Mason
# 查看工具列表和安装状态
```

### 3. 手动重新安装
```vim
:MasonUninstall <tool-name>
:MasonInstall <tool-name>
```

### 4. 清理缓存
```bash
# 删除 Mason 数据目录
rm -rf ~/.local/share/nvim/mason
```

## 配置文件位置

- **自动安装清单**: `lua/configs/tools.lua`
- **Mason 配置**: `lua/plugins/mason.lua`
- **Linter 配置**: `lua/plugins/nvim-lint.lua`
- **LSP 配置**: `lua/plugins/lsp.lua`（文件类型到服务器的映射在此，逐服务器配置在 `lua/lsp/`）
- **格式化配置**: `lua/plugins/conform.lua`

## 添加新语言支持

### 1. 添加 LSP 服务器
在 `lua/configs/tools.lua` 的 `lsp_servers` 里加一行（用 lspconfig 服务器名，如 `"pyright"`）。

装上还不够 —— `automatic_enable` 已关闭，**必须同时在 `lua/plugins/lsp.lua` 的 `ft_to_servers` 表里把文件类型映射到该服务器**才会真正启用。逐服务器的自定义配置放在 `lua/lsp/<name>.lua`，详见 `lua/lsp/README.md`。

### 2. 添加 Linter
```lua
-- 在 lua/plugins/nvim-lint.lua 中添加
lint.linters_by_ft = {
  go = { "golangcilint" },
  -- 添加新的 linter 配置
  python = { "pylint", "flake8" },
  javascript = { "eslint" },
}
```

### 3. 添加格式化工具
在 `lua/configs/tools.lua` 的 `mason_tools` 里加一行（用 mason 包名，如 `"black"`）。

装完还要在 `lua/plugins/conform.lua` 的 `formatters_by_ft` 里挂到对应文件类型上，否则只是装了不用。

## 有用的命令

```vim
:Mason                    " 打开 Mason 界面
:MasonInstall <tool>      " 安装特定工具
:MasonUninstall <tool>    " 卸载工具
:MasonUpdate             " 更新所有工具
:checkhealth mason       " 检查 Mason 健康状态
:Lint                    " 手动运行 linter（自定义命令）
```

## 快捷键

- `<leader>l` - 手动运行 linter
- `<leader>fm` - 格式化当前文件（或命令 `:Format`）
- `<leader>ca` - 显示代码操作菜单

现在你可以根据需要通过 Mason 安装和管理各种开发工具了！