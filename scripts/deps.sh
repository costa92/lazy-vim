#!/usr/bin/env bash
# 本配置的外部依赖检查与一键安装（macOS / Debian 系 Linux）。
#   scripts/deps.sh check     只检查，必需项或 nvim 内部工具缺失时退出码为 1
#   scripts/deps.sh install   安装全部缺失项，装完自动再检查一遍
# 兼容 macOS 自带的 bash 3.2，不要用关联数组等 bash 4 语法。
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
OS="$(uname -s)"
NVIM_DATA="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
NVIM_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
ORIG_PATH="$PATH"
# nvim 启动时会自己把 mason/bin 加进 PATH；~/.local/bin 是本脚本的安装目标
PATH="$HOME/.local/bin:$PATH:$NVIM_DATA/mason/bin"

NVIM_MIN=0.12.0
TREE_SITTER_MIN=0.26.1

# 名称|级别|Linux 安装方式|macOS 安装方式|用途
# 安装方式：apt:包 brew:包 cask:包 go:模块 npm:包 fn:函数名，"-" 表示只检查、需手动处理
DEPS='
git|必需|apt:git|brew:git|克隆配置、lazy.nvim 拉插件
curl|必需|apt:curl|brew:curl|下载解析器源码与工具
tar|必需|apt:tar|-|解压解析器源码
unzip|必需|apt:unzip|-|Mason 解包
cc|必需|apt:build-essential|fn:install_xcode_clt|编译 Treesitter 解析器
make|必需|apt:build-essential|fn:install_xcode_clt|avante.nvim 的 build
nvim|必需|fn:install_nvim_linux|brew:neovim|Neovim 本体，需 >= 0.12
rg|必需|apt:ripgrep|brew:ripgrep|fzf-lua 全局搜索
fd|必需|apt:fd-find|brew:fd|fzf-lua 查找文件
fzf|必需|apt:fzf|brew:fzf|fzf-lua
go|必需|apt:golang-go|brew:go|Go 开发、go install
node|必需|apt:nodejs|brew:node|vtsls 等 LSP 与 prettier 的运行时
npm|必需|apt:npm|brew:node|Mason 安装 node 系工具
tree-sitter|必需|fn:install_tree_sitter_linux|brew:tree-sitter-cli|安装 Treesitter 解析器，需 >= 0.26.1
goimports|必需|go:golang.org/x/tools/cmd/goimports@latest|go:golang.org/x/tools/cmd/goimports@latest|conform 的 Go 格式化
golangci-lint|必需|fn:install_golangci_lint|brew:golangci-lint|nvim-lint 的 Go 检测
dlv|可选|go:github.com/go-delve/delve/cmd/dlv@latest|go:github.com/go-delve/delve/cmd/dlv@latest|Go 调试
lazygit|可选|go:github.com/jesseduffield/lazygit@latest|brew:lazygit|lazygit.nvim
bat|可选|apt:bat|brew:bat|fzf-lua 预览高亮
delta|可选|apt:git-delta|brew:git-delta|fzf-lua 的 git diff 预览
magick|可选|apt:imagemagick|brew:imagemagick|Mermaid 内联渲染
mmdc|可选|npm:@mermaid-js/mermaid-cli|npm:@mermaid-js/mermaid-cli|Mermaid 内联渲染
browser|可选|-|-|mmdc 需要系统里有 Chrome/Chromium 系浏览器
clipboard|可选|fn:install_clipboard_linux|-|系统剪贴板（clipboard=unnamedplus）
nerd-font|可选|fn:install_nerd_font_linux|cask:font-jetbrains-mono-nerd-font|图标显示
ollama|可选|-|-|avante.nvim 的 provider，见 https://ollama.com
'

# $1 >= $2
ver_ge() {
  local IFS=. i
  # shellcheck disable=SC2206
  local a=($1) b=($2)
  for i in 0 1 2; do
    [ "${a[i]:-0}" -gt "${b[i]:-0}" ] && return 0
    [ "${a[i]:-0}" -lt "${b[i]:-0}" ] && return 1
  done
  return 0
}

has() { command -v "$1" >/dev/null 2>&1; }

# 只有"命令存在"不足以判断的依赖才在这里单列
check_dep() {
  case "$1" in
    nvim) has nvim && ver_ge "$(nvim --version | sed -n '1s/^NVIM v\([0-9.]*\).*/\1/p')" "$NVIM_MIN" ;;
    tree-sitter) has tree-sitter && ver_ge "$(tree-sitter --version | awk '{print $2}')" "$TREE_SITTER_MIN" ;;
    cc) has cc || has gcc || has clang ;;
    magick) has magick || has convert ;;
    browser)
      has google-chrome || has chromium || has chromium-browser ||
        [ -x "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ] ||
        [ -x "/Applications/Chromium.app/Contents/MacOS/Chromium" ] ||
        [ -x "/Applications/Brave Browser.app/Contents/MacOS/Brave Browser" ] ||
        [ -x "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" ]
      ;;
    clipboard) [ "$OS" = Darwin ] || has xclip || has xsel || has wl-copy ;;
    nerd-font)
      if [ "$OS" = Darwin ]; then
        find "$HOME/Library/Fonts" /Library/Fonts -iname '*nerd*' 2>/dev/null | grep -q .
      else
        has fc-list && fc-list | grep -qi nerd
      fi
      ;;
    *) has "$1" ;;
  esac
}

spec_for() { # $1=linux 列 $2=mac 列
  if [ "$OS" = Darwin ]; then echo "$2"; else echo "$1"; fi
}

linux_arch() { # $1=x86_64 时的名字 $2=arm64 时的名字
  case "$(uname -m)" in
    x86_64) echo "$1" ;;
    aarch64 | arm64) echo "$2" ;;
    *) echo "不支持的架构：$(uname -m)" >&2; return 1 ;;
  esac
}

install_xcode_clt() { xcode-select --install; }

# 装到 ~/.local，不依赖发行版仓库里偏旧的版本，也不需要 sudo
install_nvim_linux() {
  local arch dir
  arch="$(linux_arch x86_64 arm64)" || return 1
  dir="$HOME/.local/opt/nvim-linux-$arch"
  mkdir -p "$HOME/.local/opt" "$HOME/.local/bin" && rm -rf "$dir" &&
    curl -fL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-$arch.tar.gz" |
    tar -xz -C "$HOME/.local/opt" &&
    ln -sf "$dir/bin/nvim" "$HOME/.local/bin/nvim"
}

# 用官方预编译二进制而不是 npm：npm 全局包绑定 Node 版本，nvm 一切换 CLI 就消失
install_tree_sitter_linux() {
  local arch
  arch="$(linux_arch x64 arm64)" || return 1
  mkdir -p "$HOME/.local/bin" &&
    curl -fL "https://github.com/tree-sitter/tree-sitter/releases/latest/download/tree-sitter-linux-$arch.gz" |
    gunzip >"$HOME/.local/bin/tree-sitter" &&
    chmod +x "$HOME/.local/bin/tree-sitter"
}

install_golangci_lint() {
  has go || { echo "需要先有 go" >&2; return 1; }
  curl -sSfL https://golangci-lint.run/install.sh | sh -s -- -b "$(go env GOPATH)/bin"
}

install_clipboard_linux() {
  if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    sudo apt-get install -y wl-clipboard
  else
    sudo apt-get install -y xclip
  fi
}

install_nerd_font_linux() {
  local dir="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
  mkdir -p "$dir" &&
    curl -fL -o "$dir/JetBrainsMono.zip" \
      https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip &&
    unzip -oq "$dir/JetBrainsMono.zip" -d "$dir" && rm -f "$dir/JetBrainsMono.zip" &&
    fc-cache -f
}

# Debian/Ubuntu 的 fd、bat 二进制分别叫 fdfind、batcat
link_debian_aliases() {
  local pair real name
  for pair in fdfind:fd batcat:bat; do
    real="${pair%%:*}" name="${pair##*:}"
    if has "$real" && ! has "$name"; then
      mkdir -p "$HOME/.local/bin" && ln -sf "$(command -v "$real")" "$HOME/.local/bin/$name"
    fi
  done
}

run_spec() { # 单个依赖的非批量安装
  local kind="${1%%:*}" arg="${1#*:}"
  case "$kind" in
    go) has go && go install "$arg" ;;
    npm) has npm && PUPPETEER_SKIP_DOWNLOAD=1 npm install -g "$arg" ;;
    cask) brew install --cask "$arg" ;;
    fn) "$arg" ;;
    *) return 1 ;;
  esac
}

# 返回 0 表示必需的系统依赖齐全
check_system() {
  local name level linux mac purpose failed=0
  echo "== 系统依赖（$OS）"
  while IFS='|' read -r name level linux mac purpose <&3; do
    [ -n "$name" ] || continue
    if check_dep "$name"; then
      printf '  [ok]   %s\n' "$name"
    else
      printf '  [缺失] %s（%s）：%s\n' "$name" "$level" "$purpose"
      [ "$level" = 必需 ] && failed=1
    fi
  done 3<<EOF
$DEPS
EOF
  return $failed
}

# 返回 0 表示插件、Mason 包、Treesitter 解析器齐全
nvim_stage() { # $1=check|install
  echo "== nvim 内部（插件 / Mason 包 / Treesitter 解析器）"
  if ! check_dep nvim; then
    echo "  [跳过] 没有可用的 nvim（需 >= $NVIM_MIN）"
    return 1
  fi
  if [ ! -f "$NVIM_CONFIG/lua/configs/tools.lua" ]; then
    echo "  [跳过] $NVIM_CONFIG 不是本配置，先把仓库克隆或软链到那里"
    return 1
  fi
  if [ "$1" = install ]; then
    nvim --headless "+Lazy! restore" +qa
    echo
  elif [ ! -d "$NVIM_DATA/lazy/mason-lspconfig.nvim" ]; then
    echo "  [缺失] 插件尚未安装"
    return 1
  fi
  # 末尾的 cquit 是兜底：Lua 脚本正常时会自己退出，报错时 headless nvim 不会退出、会一直挂住
  NVIM_DEPS_MODE="$1" nvim --headless -c "luafile $ROOT/scripts/nvim-deps.lua" -c "cquit 1"
}

do_check() {
  local failed=0
  check_system || failed=1
  nvim_stage check || failed=1
  case ":$ORIG_PATH:" in
    *":$HOME/.local/bin:"*) ;;
    *) [ -d "$HOME/.local/bin" ] && echo "提示：~/.local/bin 不在 PATH 里，装在那里的工具对 nvim 不可见" ;;
  esac
  return $failed
}

do_install() {
  local name level linux mac purpose spec pkgs="" others=""
  local pm=""
  if [ "$OS" = Darwin ]; then
    has brew || { echo "需要先安装 Homebrew：https://brew.sh" >&2; return 1; }
    pm=brew
  elif has apt-get; then
    pm=apt
  else
    echo "非 Debian 系发行版：标注 apt: 的依赖请用本机包管理器手动安装" >&2
  fi

  while IFS='|' read -r name level linux mac purpose <&3; do
    [ -n "$name" ] || continue
    check_dep "$name" && continue
    spec="$(spec_for "$linux" "$mac")"
    case "$spec" in
      "$pm":*) pkgs="$pkgs ${spec#*:}" ;;
      -) echo "需手动处理：$name —— $purpose" ;;
      *) others="$others $name=$spec" ;;
    esac
  done 3<<EOF
$DEPS
EOF

  # 包管理器的包合并成一条命令装，比逐个装快
  if [ -n "$pkgs" ]; then
    echo "== 安装系统包：$pkgs"
    if [ "$pm" = brew ]; then
      # shellcheck disable=SC2086
      brew install $pkgs
    else
      # shellcheck disable=SC2086
      sudo apt-get update && sudo apt-get install -y $pkgs
      link_debian_aliases
    fi
  fi

  for spec in $others; do
    name="${spec%%=*}"
    echo "== 安装 $name"
    run_spec "${spec#*=}" || echo "  安装失败：$name" >&2
  done

  nvim_stage install
  echo
  do_check
}

case "${1:-}" in
  check) do_check ;;
  install) do_install ;;
  *)
    echo "用法：$0 check|install" >&2
    exit 2
    ;;
esac
