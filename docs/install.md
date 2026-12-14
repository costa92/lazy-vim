# 安装指南

本文档给出完整的从零安装步骤，含系统依赖、外部工具、验证与常见问题处理。

## 一键检查与安装

仓库克隆（或软链）到 `~/.config/nvim` 后，用脚本检查和安装全部外部依赖，支持 macOS（Homebrew）与 Debian/Ubuntu（apt）：

```bash
~/.config/nvim/scripts/deps.sh check     # 只检查；必需项或 nvim 内部工具缺失时退出码为 1
~/.config/nvim/scripts/deps.sh install   # 安装全部缺失项，随后拉插件、Mason 包、Treesitter 解析器，最后再检查一遍
```

- 依赖清单是 `scripts/deps.sh` 里的 `DEPS` 表，每行给出 Linux 与 macOS 各自的安装方式；增删依赖只改这张表。
- Mason 包与 Treesitter 解析器的清单在 `lua/configs/tools.lua`，nvim 配置和脚本共用。
- Linux 下 `nvim` 和 `tree-sitter` 装到 `~/.local/bin`（官方预编译包，不需要 sudo），其余系统包走 `sudo apt-get`。确保 `~/.local/bin` 在 `PATH` 里。
- `go install` / `npm install -g` 装的工具跟随当前 Go / Node 版本；用 gvm、nvm 切版本后重新跑一次 `check`。
- Chrome/Chromium 与 ollama 只检查、不自动安装。

下面各节是脚本所做事情的手动版本与说明。

## 系统要求

| 项 | 版本 | 说明 |
|----|------|------|
| Neovim | **≥ 0.12** | LSP 走原生 `vim.lsp.config`，nvim-treesitter `main` 分支要求 0.12 |
| Git | 任意较新版本 | 克隆配置、`lazy.nvim` 拉插件 |
| Nerd Font | v3.0+ | 图标显示（JetBrainsMono、FiraCode NF、Hack NF 等任一） |
| 操作系统 | Linux / macOS | Windows 可用但未验证 |

## 分平台安装依赖

先按你的系统装好 **Neovim 本体 + 必需外部工具**，再进入下面的「安装步骤」克隆配置。装完用 `nvim --version | head -1` 确认版本 ≥ 0.12。

### Linux（Debian / Ubuntu）

```bash
sudo apt update
sudo apt install -y git ripgrep fd-find build-essential curl unzip

mkdir -p ~/.local/bin ~/.local/opt
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc   # 确保在 PATH 上（按你的 shell 改）

# Neovim ≥ 0.12 与 tree-sitter CLI ≥ 0.26.1：apt 自带版本过旧，用官方预编译包（arm64 把文件名里的 x86_64 / x64 换成 arm64）
curl -fL https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz | tar -xz -C ~/.local/opt
ln -sf ~/.local/opt/nvim-linux-x86_64/bin/nvim ~/.local/bin/nvim
curl -fL https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-x64.gz | gunzip > ~/.local/bin/tree-sitter
chmod +x ~/.local/bin/tree-sitter

# Debian/Ubuntu 的 fd 二进制名叫 fdfind，建个 fd 别名（fzf-lua 默认找 fd）
ln -sf "$(command -v fdfind)" ~/.local/bin/fd

# Go 与 Node（apt 版本可能偏旧；Go 建议用官方 tarball，Node 建议 nvm/nodesource）
sudo apt install -y golang nodejs npm      # 或参考 go.dev / nodejs.org 装新版

# Nerd Font（以 JetBrainsMono 为例）
mkdir -p ~/.local/share/fonts && cd ~/.local/share/fonts
curl -fLO https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip
unzip -o JetBrainsMono.zip && fc-cache -f
```

> 其他发行版：Fedora `sudo dnf install ripgrep fd-find gcc ...`；Arch `sudo pacman -S ripgrep fd base-devel ...`（Arch 的 fd 二进制就叫 `fd`，无需别名）。Neovim 与 tree-sitter CLI 同样用上面的预编译包。

### macOS（Homebrew）

```bash
# 没有 Homebrew 先装：https://brew.sh
brew install neovim tree-sitter-cli git ripgrep fd go node
xcode-select --install    # C 编译器（Treesitter 编译需要），已装会提示跳过

# Nerd Font
brew install --cask font-jetbrains-mono-nerd-font
```

装完在终端（iTerm2 / Alacritty / kitty / WezTerm 等）设置里把字体选成刚装的 Nerd Font，图标才能正常显示。

## 外部依赖（按使用功能选装）

### 必装

| 工具 | 装法示例 | 用途 |
|------|---------|------|
| `ripgrep` | `apt install ripgrep` / `brew install ripgrep` | fzf-lua 全局搜索（`<leader>fg`） |
| `fd` | `apt install fd-find` / `brew install fd` | fzf-lua 文件查找（`<leader>o`） |
| `go` | 参考 [go.dev](https://go.dev/dl/) | Go 开发 + gopls |
| `node` + `npm` | 参考 [nodejs.org](https://nodejs.org/) | TypeScript LSP、conform 前端格式化、markdown-preview |
| C 编译器 | `apt install build-essential` / Xcode CLI | Treesitter parser 编译 |
| `tree-sitter` CLI ≥ 0.26.1 | `brew install tree-sitter-cli` / 官方预编译二进制 | 安装 Treesitter parser；缺失时除已装语言外都没有语法高亮 |

### 按需装

| 场景 | 工具 | 装法 |
|------|------|------|
| **Go 调试**（`<leader>Td` / `<leader>d*`） | `dlv` | `go install github.com/go-delve/delve/cmd/dlv@latest` |
| **Markdown 预览**（`<leader>mp`） | `npm` + 自动装 markdown-preview.nvim 依赖 | 首次启动时自动拉 |
| **Markdown 内联渲染 `` ```mermaid ``** | `mmdc` + `imagemagick` + 系统 Chrome | `brew install imagemagick` + `PUPPETEER_SKIP_DOWNLOAD=1 npm i -g @mermaid-js/mermaid-cli`（需 Kitty / WezTerm / Ghostty） |
| **AI 助手**（avante） | API key | 环境变量配 `ANTHROPIC_API_KEY` 等 |

LSP 服务器与格式化器由 Mason 安装，清单在 `lua/configs/tools.lua`，无需手动 `apt install`。

## 安装步骤

```bash
# 1. 备份现有配置
[ -d ~/.config/nvim ] && mv ~/.config/nvim ~/.config/nvim.backup.$(date +%s)
[ -d ~/.local/share/nvim ] && mv ~/.local/share/nvim ~/.local/share/nvim.backup.$(date +%s)

# 2. 克隆配置
git clone git@github.com:costa92/lazy-vim.git ~/.config/nvim

# 3. 启动 Neovim（lazy.nvim 会自动拉取全部插件）
nvim
```

首次启动会看到 `:Lazy` 面板自动弹出下载进度条，耐心等到全部 `●` 状态（约 1-3 分钟）。过程中可能偶发 `press ENTER` 提示，回车继续即可。

## 启动后首次配置

### 1. 装齐 Mason 包与 Treesitter 解析器

```bash
~/.config/nvim/scripts/deps.sh install
```

Treesitter 解析器在启动时自动安装缺失项；Mason 包（LSP 服务器、格式化器）在 `mason.nvim` 加载时才安装，而它只由 `:Mason` 等命令触发。上面的脚本会把两者都装齐并逐项核对，不想跑脚本就在 nvim 里执行一次 `:Mason`。

### 2. 健康检查

```vim
:checkhealth
```

关注几个关键段：
- `:checkhealth lazy` — 插件全部加载
- `:checkhealth nvim-treesitter` — parser 全部就绪
- `:checkhealth mason` — Mason 能找到 PATH
- `:checkhealth neotest` — 测试框架可用
- `:checkhealth dap` — 调试器配置正常
- `:checkhealth snacks` — `Snacks.image` 下 `kitty` / `magick` / `mmdc` 均为 ✅（用于 Markdown 内联渲染 Mermaid）

### 3. Neotest 补丁（自动应用）

`plugins/neotest.lua` 的 `build` hook 会在 neotest-golang 安装/更新后自动跑 `scripts/patch-neotest-golang.lua`。如果之后 Go 测试识别不到（`:Neotest summary` 是空的），在 nvim 里手动重跑并看 `:messages` 的输出：

```vim
:Lazy build neotest-golang
```

详情见 [`CLAUDE.md`](../CLAUDE.md) 的 `Non-Obvious Gotchas`。

## 验证清单

完成安装后，按顺序快速验证：

| 测试 | 操作 | 预期 |
|------|------|------|
| 启动速度 | `nvim` | 1-2 秒内进入 alpha 起始页 |
| 文件树 | `<C-b>` | 左侧弹出 neo-tree |
| 模糊找文件 | `<leader>o` | FZF 悬浮窗，能搜项目文件 |
| 全局搜索 | `<leader>fg` + 输入关键字 | 能跨文件 grep |
| LSP | 打开 `.go` 文件等几秒 | 右下角 fidget 显示 `gopls` 加载进度 |
| 代码补全 | 进 insert 模式打代码 | 弹出 cmp 补全菜单 |
| 定义跳转 | 光标在函数名上按 `gd` | 跳到定义，`<C-o>` 跳回 |
| 格式化 | `:Format` | 文件按 conform 规则格式化 |
| 测试 | 在 `*_test.go` 按 `<leader>TS` | 右侧出现 neotest 摘要树 |
| Git 状态 | 打开 git 仓库里的文件 | 左边栏出现 gitsigns 的 `+`/`~`/`-` |

## 常见问题

### 图标是乱码方块

终端字体没装 Nerd Font。去 [nerdfonts.com](https://www.nerdfonts.com/) 下载任一 Nerd Font，在终端设置里选上。

### `<C-s>` / `<C-q>` 无反应

终端的流控拦截了。永久禁用：
```bash
echo "stty -ixon" >> ~/.zshrc   # 或 ~/.bashrc
source ~/.zshrc
```

### gopls 加载很慢

大型 Go 项目首次索引正常要 1-3 分钟。fidget 会显示进度。如果超过 5 分钟：
```vim
:LspInfo
:LspLog
```
看日志。通常是 `GOPATH` / `GO111MODULE` / 工作区 module root 检测问题。

### 某种语言没有语法高亮

先跑 `scripts/deps.sh check`。解析器缺失通常是因为 `tree-sitter` CLI 不在 `PATH` 上（用 nvm 切换 Node 版本后，npm 全局装的 CLI 会消失），补上 CLI 后重启 nvim 会自动安装，也可以手动：

```vim
:TSInstall <语言>
```

### neotest 找不到 Go 测试

见上面"Neotest 补丁"一节。通常是 tree-sitter-go 和 neotest-golang 查询不匹配。

### avante / AI 功能不工作

需要 API key。把这几个里你用哪个的加到 shell rc：
```bash
export ANTHROPIC_API_KEY=sk-ant-...
export OPENAI_API_KEY=sk-...
```
然后重启终端和 nvim。

### Markdown 中 `` ```mermaid `` 代码块无法渲染

Neovim 内的 `` ```mermaid `` 图表由 `snacks.nvim`（`snacks.image` 模块）调用 `mmdc` 转 PNG，并通过 Kitty 图形协议贴在闭合围栏下方；按以下步骤逐项检查：

1. **安装 `mmdc` 与 `imagemagick`**（跳过 Puppeteer 自带 Chromium 下载，直接复用本机已安装的 Chrome/Chromium，[lua/plugins/snacks.lua](../lua/plugins/snacks.lua) 会自动设置 `PUPPETEER_EXECUTABLE_PATH`）：
   ```bash
   # macOS
   brew install imagemagick
   PUPPETEER_SKIP_DOWNLOAD=1 npm install -g @mermaid-js/mermaid-cli

   # Linux (Debian / Ubuntu)
   sudo apt install -y imagemagick
   PUPPETEER_SKIP_DOWNLOAD=1 npm install -g @mermaid-js/mermaid-cli
   ```
   > 若使用 `nvm` 管理 Node，切换 Node 版本后需在新版本下重新安装一次 `@mermaid-js/mermaid-cli`。
2. **使用支持 Kitty 图形协议的终端**：需在 **Kitty**、**WezTerm** 或 **Ghostty** 中运行 `nvim`（macOS 自带 Terminal.app 不支持）。
3. **如在 tmux 中使用**：需在 `~/.tmux.conf` 中开启透传并重载：
   ```tmux
   set -g allow-passthrough on
   ```
4. **验证与排障**：
   - 在 Neovim 内执行 `:checkhealth snacks`，确认 `Snacks.image` 下的 `kitty`、`magick`、`mmdc` 均为 `✅ OK`。
   - 手动测试命令行渲染是否正常：
     ```bash
     printf 'graph TD\n  A-->B\n' > /tmp/t.mmd && PUPPETEER_EXECUTABLE_PATH="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" mmdc -i /tmp/t.mmd -o /tmp/t.png && ls -lh /tmp/t.png
     ```
   - 若不想在终端内联渲染，也可用 `<leader>mp` 在浏览器中预览 Markdown（内置 Mermaid 支持）。

### 配置改动后插件没重新加载

lazy.nvim 懒加载的插件配置**只在启动时生效**。改完 `lua/plugins/*.lua` 后**必须完全退出**（`:qa`）再启动，不能用 `:source` 或 `:Lazy reload`。

## 卸载

```bash
rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim
# 如果之前备份了：
mv ~/.config/nvim.backup.xxx ~/.config/nvim
```

## 更新

```bash
cd ~/.config/nvim && git pull
nvim +":Lazy sync" +qa   # 更新所有插件到 lazy-lock.json 里的版本
```

想升级某个插件到最新：
```vim
:Lazy update <plugin-name>
```

## 参考链接

- 详细快捷键：[`docs/`](./) 目录下按主题分类的 md 文件
- 字体设置与插件增删/更新/排错：[`fonts-and-plugins.md`](./fonts-and-plugins.md)
- 架构与陷阱说明：[`CLAUDE.md`](../CLAUDE.md)
- 配置迭代规则：修改后必须 `:qa` 重启生效
