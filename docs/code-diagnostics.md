# 代码诊断和质量检查快捷键指南

本文档详细介绍了所有与代码质量检查、错误诊断和 LSP 功能相关的快捷键。

> 默认状态：诊断**默认开启**，LSP/linter 的错误会在对应行以虚拟文本、左侧符号和下划线显示（样式见 `lua/plugins/diagnostics.lua`）。用 `<leader>td` 可随时全局开关。inlay hints 不显示（因 `lua/lsp/gopls.lua` 未配置 gopls `hints`，并非 `init.lua` 那行 `vim.lsp.inlay_hint.enable(false)` 的作用——实测该行并未生效）。
>
> 此前 `init.lua` 中有 `vim.diagnostic.enable(false)` 全局禁用诊断，导致 LSP 已产出的错误在行内完全不显示（数据存在但不渲染）。该行已移除。

## LSP 核心功能

### 代码导航
| 快捷键 | 功能描述 |
|--------|----------|
| `gd` | 跳转到定义 |
| `gr` | 查看引用 |
| `gi` | 跳转到实现 |
| `<leader>D` | 跳转到类型定义 |
| `K` | 显示悬浮文档/帮助信息 |

### 代码操作
| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>rn` | 重命名符号 |
| `<leader>ca` | 显示代码操作菜单 |
| `<leader>fm` | 格式化当前文件（命令 `:Format`，由 conform.nvim 提供） |

## 诊断导航

### 快速导航
| 快捷键 | 功能描述 |
|--------|----------|
| `[d` | 跳转到上一个诊断 |
| `]d` | 跳转到下一个诊断 |

### 诊断显示
| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>e` | 显示当前行诊断（浮动窗口） |
| `<leader>q` | 打开诊断 quickfix 列表 |
| `<leader>td` | 全局开关诊断显示 |

> 该键位在普通文件和 Git 文件中含义一致；Gitsigns 的“显示已删除行”已迁移到 `<leader>tD`。

## 代码质量检查

### 手动检测
| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>l` | 手动运行代码检测（Lint） |

### 命令
| 命令 | 功能描述 |
|------|----------|
| `:Lint` | 手动运行当前缓冲区的代码检测 |
| `:Mason` | 打开 Mason 工具管理界面 |

## Trouble 诊断界面

### 主要界面
| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>xx` | 打开/关闭 Trouble 诊断界面 |
| `<leader>xX` | 显示当前缓冲区诊断 |

### 专项功能
| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>cs` | 显示符号列表（Trouble） |
| `<leader>cl` | 显示 LSP 定义/引用（Trouble） |
| `<leader>xL` | 位置列表（Trouble） |
| `<leader>xQ` | Quickfix 列表（Trouble） |

## FZF 增强搜索

### LSP 功能增强版
| 快捷键 | 功能描述 |
|--------|----------|
| `<leader>fd` | FZF LSP 定义搜索 |
| `<leader>fR` | FZF LSP 引用搜索 |
| `<leader>fi` | FZF LSP 实现搜索 |
| `<leader>fS` | FZF 文档符号搜索 |
| `<leader>fW` | FZF 工作区符号搜索 |

## 自动化功能

### 自动检测触发条件
- **文件保存时（BufWritePost）**：自动运行相应语言的 linter

> 说明：`lua/plugins/nvim-lint.lua` 只在 `BufWritePost` 触发，未绑定"进入缓冲区/退出插入模式"等事件。

### 支持的检测工具
> 当前 `nvim-lint.lua` 里只有 **Go** 生效，其余 linter 均被注释/禁用，需按下方"配置自定义"启用后才会运行。

| 语言 | 检测工具 | 状态 |
|------|----------|------|
| Go | golangci-lint | ✅ 启用（使用系统安装的 golangci-lint） |
| Shell | shellcheck | ❌ 未启用（`nvim-lint.lua` 中已注释） |
| YAML | yamllint | ❌ 未启用（同上） |
| JSON | jsonlint | ❌ 未启用（同上） |
| Lua | luacheck | ❌ 未启用（同上） |
| Markdown | markdownlint | ❌ 未启用（同上） |
| Dockerfile | hadolint | ❌ 未启用（显式禁用 `dockerfile = {}`） |

## 诊断标识说明

### 符号含义
| 符号 | 含义 |
|------|------|
| ✘ | 错误（Error） |
| ▲ | 警告（Warning） |
| ⚑ | 提示（Hint） |
| » | 信息（Info） |

## 使用技巧

### 日常工作流程
1. **编写代码**：正常编码
2. **实时反馈**：保存时自动检测问题
3. **快速导航**：使用 `[d` / `]d` 在问题间跳转
4. **查看详情**：`<leader>e` 查看详细错误信息
5. **批量查看**：`<leader>xx` 打开 Trouble 界面统一处理

### 高效排错
1. **优先级处理**：错误 > 警告 > 提示 > 信息
2. **批量修复**：`<leader>ca` 查看可用的自动修复
3. **手动检测**：`<leader>l` 强制重新检测
4. **工具管理**：`:Mason` 安装/更新检测工具

### 搜索调试
- 使用 `<leader>fS` 快速定位函数和变量（文档符号）
- `<leader>fR` 查看某个函数的所有使用位置（引用）
- `<leader>fd` 找到符号的定义位置

## 常见场景

### Go 开发
```
1. 编写代码 → 保存时自动运行 golangci-lint
2. 发现问题 → 使用 [d/]d 导航到错误位置
3. 查看详情 → <leader>e 显示具体错误信息
4. 修复代码 → <leader>ca 查看可用修复建议
```

### 配置文件编辑
```
1. 编辑 YAML/JSON → LSP 提供 schema 校验和诊断
2. 格式问题 → 使用 <leader>fm 格式化
3. 批量查看 → <leader>xx 统一处理所有诊断
```

### 脚本开发
```
1. 编写 Shell 脚本 → bashls 提供语言诊断
2. 使用 <leader>fm 调用 shfmt 格式化
3. 如需 shellcheck，先在 nvim-lint.lua 中启用并安装工具
```

## 配置自定义

### 添加新的 Linter
1. 在 `lua/plugins/nvim-lint.lua` 中添加配置
2. 更新 Mason 确保工具自动安装
3. 重启 Neovim 生效

### 调整检测频率
- 修改 autocmd 触发条件
- 可以设置为仅保存时检测以提升性能

## 故障排除

### 常见问题
- **Linter 未运行**：检查 `:Mason` 中工具是否已安装
- **诊断不显示**：确认文件类型是否在支持列表中
- **性能问题**：可临时禁用某些检测工具

### 调试命令
- `:checkhealth` - 检查 Neovim 健康状态
- `:LspInfo` - 查看 LSP 客户端状态
- `:Mason` - 管理检测工具安装
