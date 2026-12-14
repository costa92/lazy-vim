# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Personal Neovim configuration written in Lua, managed by `lazy.nvim`. Primary focus is Go development (`gopls` + `go.nvim`), with general LSP/Treesitter/lint support for other languages.

## Entry Point & Load Order

`init.lua` loads three modules in strict order, then applies the colorscheme:

1. `lua/configs/basic.lua` — `vim.opt` settings
2. `lua/configs/lazy.lua` — bootstraps `lazy.nvim` and declares plugin specs with lazy-loading triggers (`event`/`cmd`/`ft`/`keys`)
3. `lua/configs/keymaps.lua` — global keymaps + `LspAttach` autocmd that installs LSP keymaps *only on real buffers* (explicitly excludes `neo-tree`, `neo-tree-popup`, `NvimTree`, `alpha`, `dashboard`)

Leader = `<Space>`, local leader = `\`. Both are set in `lua/configs/lazy.lua` *before* `lazy.setup()` (required — keymaps registered before leader is set bind to the wrong key). `basic.lua` intentionally does **not** set leader — do not add it back there.

## Plugin System Conventions

- Each plugin lives in its own file under `lua/plugins/<name>.lua` returning a lazy spec table.
- To add a plugin: create `lua/plugins/<name>.lua` (returning the spec **with its `event`/`cmd`/`ft`/`keys` trigger inside it**) then add a plain `{ import = "plugins/<name>" }` line to `lua/configs/lazy.lua`. Choose the trigger by role (UI → `VeryLazy`, LSP → `BufReadPre`/`BufNewFile`, filetype-specific → `ft`, command-driven → `cmd`, keymap-driven → `keys`).
- **The trigger MUST live inside the plugin file's spec, not on the `{ import = ... }` line.** Handlers written as `{ import = "plugins/x", cmd = "..." }` in `lazy.lua` are **silently ignored** by this setup (verified: they do not propagate to the imported spec), so the plugin falls back to `lazy = false` and **eager-loads at startup**. This bit a whole batch of plugins (neo-tree, lsp, mason, Comment, blame, toggleterm, surround, treesitter-textobjects, bqf, fidget, notify, render-markdown, visual-multi) — all were declared with an import-line trigger yet loaded eagerly until their trigger was moved in-file. To check what actually loads at startup: `:lua for n,p in pairs(require("lazy.core.config").plugins) do if p.lazy==false then print(n) end end`. Keep triggers out of `lazy.lua` import lines (any left there are inert legacy).
- **Do not put `lazy = false` inside a plugin file** unless eager load is intended (colorscheme, treesitter main branch, snacks.nvim). It overrides any in-file trigger.
- **mason is command-triggered only.** `mason.nvim` and `mason-lspconfig.nvim` load on `:Mason`/`:MasonInstall`/… and are **not** loaded when a file opens. Servers still resolve because `plugins/lsp.lua`'s `init` prepends `mason/bin` to `PATH` directly. Consequence: packages missing from `lua/configs/tools.lua` are only installed when `:Mason` runs or via `scripts/deps.sh install`. Do not give mason a `VeryLazy`/file-open trigger — it was removed to keep first file open fast.
- Use `opts = {...}` or `config = function() ... end`, **not both**. When a `config` function exists, the `opts` table is ignored (this bit `blame.nvim` before — the `-w` option was silently dropped).
- **Do not rely on `:source` or `:Lazy reload`** for config changes — lazy-loaded plugin opts only apply at startup. Always fully quit (`:qa`) and restart when iterating on plugin config.
- `lazy.lua` explicitly disables many built-in Vim plugins for startup speed (`netrw`, `matchit`, `man`, `health`, `editorconfig`, etc.). If you add a feature that depends on one of those, re-enable it here.
- Plugin update checker is disabled (`checker.enabled = false`); upgrades are manual via `:Lazy sync`.

## LSP / Tooling Pipeline

- **Mason** (`plugins/mason.lua`) installs LSP servers and formatters listed in `lua/configs/tools.lua`. Linters are system-installed (`scripts/deps.sh`), not Mason packages.
- **LSP** configs are split — `plugins/lsp.lua` holds the `ft_to_servers` map and registers each server on first `FileType` match; each server's diffs live in `lua/lsp/<name>.lua` and return a **`vim.lsp.Config` table** (not a function). Setup goes through Neovim 0.11+ native `vim.lsp.config`/`vim.lsp.enable`, **not** the deprecated `require("lspconfig")[name].setup()` framework (removed in nvim-lspconfig v3.0.0). Servers with no file (`taplo`, `marksman`, `vue_ls`) just use plugin defaults.
- **TypeScript/Vue** is served by `vtsls` + `vue_ls`; `ts_ls` is gone and **must not** be re-added (vtsls and ts_ls cannot both be enabled). `.vue` needs *both* clients — `vue_ls` handles template/CSS and forwards `<script>` TS requests to `vtsls`, so `vtsls`'s `filetypes` must include `vue`. See `docs/ts_ls-fix.md`.
- **mason-lspconfig's `automatic_enable` is set to `false`** (`plugins/mason.lua`). Left at its default `true`, it calls `vim.lsp.enable()` on *every installed* server with stock lspconfig defaults — which bypasses `plugins/lsp.lua` entirely (making all of `lua/lsp/` dead) and silently revives uninstalled-but-still-present servers like `ts_ls`. Do not remove this line.
- **mason.nvim has no `ensure_installed` option.** Its settings schema simply lacks the field, so a list passed via `opts` is silently ignored — this is why `gofumpt`/`shfmt`/`prettier`/`prettierd`/`stylua` went uninstalled for a long time. `plugins/mason.lua` now installs `tools.lua`'s `mason_tools` itself via `mason-registry` in its `config`. (mason-**lspconfig**'s `ensure_installed` *is* real — don't confuse the two, and note it takes lspconfig server names while mason takes package names.)
- **Formatting** runs via `conform.nvim`. `format_after_save` is **enabled** (`plugins/conform.lua`), so buffers format asynchronously after `:w` (`lsp_format = "fallback"`) without blocking the write. Manual triggers also exist: the `Format` command and `<leader>fm`.
- **Linting** (`nvim-lint`) runs on `BufWritePost` only; only Go (`golangcilint`) is enabled. `<leader>l` / `:Lint` runs it manually.
- Diagnostics are **enabled by default**; display style (virtual text / signs / underline) is configured in `plugins/diagnostics.lua` and `plugins/go-vim.lua`. `<leader>td` toggles them globally. A previous `vim.diagnostic.enable(false)` in `init.lua` silently suppressed all inline errors — diagnostics were still produced and stored, just never rendered — do not reintroduce it (see `docs/gopls-fix.md`).
- Inlay hints are not rendered, but **not** because of `vim.lsp.inlay_hint.enable(false)` in `init.lua` — that line does not actually flip `is_enabled` (verified: it still reports `true` at runtime). Nothing renders because `lsp/gopls.lua` never configures gopls `hints`, so no hints are produced. Don't trust that line to disable anything.

## External Dependencies

`scripts/deps.sh check|install` checks / installs every external tool this config needs (macOS via Homebrew, Debian/Ubuntu via apt). The dependency list is the `DEPS` table in that script — add a row there when a plugin needs a new external tool. Mason packages and Treesitter parsers are listed once in `lua/configs/tools.lua`, read by `plugins/mason.lua`, `plugins/treesitter-fix.lua` and `scripts/nvim-deps.lua`; do not copy those lists elsewhere.

nvim-treesitter (`main` branch) needs the `tree-sitter` CLI (≥ 0.26.1) to install parsers. `treesitter-fix.lua` decides what is missing from nvim-treesitter's own install registry, **not** by scanning `runtimepath` for `parser/*.so`: a stray `.so` loads fine but has no queries (they are only linked on install), so `vim.treesitter.start()` succeeds, regex syntax is turned off, and the buffer renders with no colour at all.

## Non-Obvious Gotchas

### Only ONE `config` survives per plugin across lazy spec fragments

lazy.nvim merges every spec fragment that names the same plugin, but single-valued fields
like `config` and `init` **do not merge — the last fragment wins and the others are dropped
silently**. `neovim/nvim-lspconfig` is named in five places (`lsp.lua`, `dotenv.lua`,
`diagnostics.lua`, `cmp.lua`, `go-vim.lua`).

This already caused a total, invisible failure: `dotenv.lua` hung a `config` on
`nvim-lspconfig` purely to register `.env` autocmds, which clobbered `plugins/lsp.lua`'s
`config`. **Every server in `lua/lsp/` was dead** — gopls ran with stock defaults
(`gofumpt`/`hoverKind`/`completionBudget` all `nil`) and everything still *looked* fine
because mason-lspconfig's `automatic_enable` was quietly starting the servers with plugin
defaults. `diagnostics.lua` lost the same race (`severity_sort`/custom signs never applied).

Rules:
- Never attach a `config` to `nvim-lspconfig` outside `plugins/lsp.lua`.
- Code that needs no plugin (autocmds, `vim.diagnostic.config`) belongs at file scope or in
  `init`, not in a borrowed `config`. `dotenv.lua` uses `init`; `diagnostics.lua` calls
  `vim.diagnostic.config` at file scope.
- To check who actually won:
  `:lua =require("lazy.core.config").plugins["nvim-lspconfig"]._.frags` shows the fragment
  count; verify the intended config ran by asserting on a value only it sets (e.g. gopls's
  `settings.gopls.gofumpt`), not merely that a client attached.

### neo-tree ↔ nvim-rooter interaction

`plugins/root.lua` loads `nvim-rooter.lua` with `cd_scope = "global"` and `trigger_patterns = {'*'}`, which auto-changes Neovim's global cwd on BufEnter. Neo-tree's default `filesystem.bind_to_cwd = true` is a **two-way** binding between cwd and tree root — so any path that changes cwd pulls the tree root with it, and any tree root change pushes cwd. In this config `bind_to_cwd = false` and `cwd_target = {sidebar = "none", current = "none"}` are set explicitly in `plugins/neo-tree.lua` to break the loop. **Do not re-enable `bind_to_cwd` without also neutralizing `nvim-rooter`.**

### Terminal Ctrl-h == BS

Most terminals send the same byte (0x08) for `Ctrl+h` and `<BS>`. Neo-tree's default `<BS>` = `navigate_up` would climb to `/` when the user presses the global `<C-h>` window-switch shortcut inside the tree. Current config:

- `<BS>` / `<bs>` mapped to `"noop"` in all three neo-tree mapping scopes (top-level, `filesystem`, `buffers`) — official disable keyword is `"noop"`, not `"none"`.
- A `FileType` autocmd on `neo-tree`/`neo-tree-popup` uses `vim.schedule` to install buffer-local overrides *after* neo-tree sets its own mappings (`<BS>` → `<Nop>`, `<C-h>` → `<C-w>h`, plus `<Nop>`s for `gd`/`gr`/`gi`/`gD`/`K` so LSP keys don't fire inside the tree).
- `<C-b>` is remapped to `close_window` inside neo-tree (default is `scroll_preview`, which shadows the global `:Neotree toggle` keymap).

If you see the tree root drifting or window-switch keys misbehaving inside neo-tree, check both these paths before adding more hacks.

### Global keymap pitfalls

`<C-h>` is globally mapped for window navigation (`keymaps.lua`). Insert-mode `<C-l>` = `<ESC>A` (jump to line end) is intentional. Insert-mode `<C-h>` is **left as Backspace** — a previous `<C-h>` = `<ESC>I` (jump to line start) was removed because in most terminals `<C-h>` and `<BS>` share byte 0x08, so mapping it would hijack the Backspace key. The end-of-file `<C-H>` → `<BS>` mapping keeps that explicit.

### VimLeavePre force-cleanup (intentional)

Two `VimLeavePre` autocmds exist and **should not be removed**:

- `lua/configs/keymaps.lua` — force-stops all LSP clients (`vim.lsp.stop_client(id, true)`) and terminates any active DAP session. `gopls` shutdown on a large workspace can take 1-2 seconds; without force, `:q!` hangs that long.
- `lua/plugins/neotest.lua` — calls `require("neotest").run.stop()` to kill `go test` subprocesses. Otherwise `:q!` waits for the Go test process to exit.

If `:q!` ever becomes laggy again, check these are still present and firing (`:verbose autocmd VimLeavePre`).

### neotest-golang query patch (auto-applied)

`lua/plugins/neotest.lua` declares a `build` hook on the `neotest-golang` dependency that runs `scripts/patch-neotest-golang.lua`. The script is **conditional and self-healing** — it does *not* blindly strip anything. The compatibility issue is that `tree-sitter-go`'s `statement_list` handling drifts by version: on the mainline / `nvim-treesitter` **main** parser it is a **named** node, so the upstream queries `(block (statement_list X))` compile as-is; on some other versions `_statement_list` is anonymous and those queries fail with `Impossible pattern` / `Invalid node type "statement_list"`, needing the wrapper stripped to `(block X)`.

The script therefore: (1) `git checkout`s the 6 query files back to upstream original, (2) for each, compiles the query against the **actual** loaded go parser, (3) strips `(statement_list ...)` **only if** the original fails to compile *and* the stripped form compiles, (4) otherwise leaves the original (also the fallback when the go parser isn't installed yet). This fixes an earlier bug where the old *unconditional* strip broke discovery on the main-branch parser (stripped `(block (short_var_declaration))` → `Impossible pattern` → **zero tests discovered**). Because the script uses `vim.treesitter`, the build hook runs it via `dofile` **inside the current nvim process**, not a standalone `lua` interpreter. Re-runs automatically on `:Lazy sync`. If tests stop being discovered, run `:Lazy build neotest-golang` and check `:messages` for the script's output.

### Mermaid 渲染（snacks.image × render-markdown）

nvim 内的 mermaid 图由 `plugins/snacks.lua`（启用 `image`、`bigfile`、`quickfile`，`priority = 1000`）经 `mmdc` 转 PNG，再用 kitty unicode 占位符以 `virt_lines` 挂在**闭合 ``` 行下方**。`render-markdown.nvim` 本身不画图。

- **外部依赖**：需安装 `imagemagick`（`magick`）与 `@mermaid-js/mermaid-cli`（`mmdc`，推荐 `PUPPETEER_SKIP_DOWNLOAD=1 npm install -g @mermaid-js/mermaid-cli`；使用 `nvm` 时切换 Node 版本需重装）；在 tmux 中需开启 `set -g allow-passthrough on`；终端需支持 Kitty Graphics Protocol（Kitty / WezTerm / Ghostty）。
- **`render-markdown` 的 `code.border` 必须不是 `'hide'`**（当前 `'thin'`，见 `plugins/render-markdown-fix.lua`）。默认 `'hide'` 会用 `conceal_lines` 整行隐藏围栏行，挂在其上的图随之消失——且一切看似正常：`:checkhealth snacks` 全绿、kitty 对传图/放置都回 `OK`、`nvim_buf_get_extmarks` 里 `virt_lines` 也在，只是 TUI 一个占位符都不输出。
- **snacks 是有意 `lazy = false`**。`image` 在 `BufReadPre` 时 setup，用 `ft = "markdown"` 懒加载会错过首个打开的 md。
- `mmdc` 默认找 puppeteer 自带的 `chrome-headless-shell`，本机下载不下来；`snacks.lua` 的 `init` 会自动按候选列表探测系统 Chromium 系浏览器（含 macOS `/Applications/Google Chrome.app/...`、Chromium、Brave、Edge 等）并设置 `PUPPETEER_EXECUTABLE_PATH`。
- 图只在可见区域内生成；排查时先看 `:checkhealth snacks` 确认 `mmdc`/`magick`/`kitty` 全绿，再用 `vim.fn.screenstring()` 看网格里有没有 `U+10EEEE` 占位符，比问"看到了什么"可靠。

浏览器预览（`<leader>mp`，markdown-preview.nvim）是独立链路，自带 mermaid 10.2.3。其 `build` 必须先 `require("lazy").load(...)` 再调 `mkdp#util#install()`——懒加载插件 build 时不在 runtimepath，直接调会 `E117`。

### Go test defaults

`neotest-golang` is configured with `-timeout=30s` instead of Go's default 10-minute timeout. This makes hung tests visible fast (panic with goroutine dump at 30s instead of silent spinner). Override per-run with `:Neotest run extra_args={'-timeout=5m'}`. Also `warn_test_name_dupes = false` silences a `Press ENTER` prompt on duplicate `t.Run` names.

## Reference Docs

Detailed keybinding references live in `docs/` (`navigation-keymaps.md`, `neo-tree-keymaps.md`, `git-commands.md`, `code-diagnostics.md`, etc.) and are the source of truth for user-facing shortcuts — the README.md summarizes them.

## Theme

Active theme is set in `init.lua` (`tokyonight-night`). Alternative (`gruvbox`) is installed and lazy-loaded; switch by editing `vim.cmd.colorscheme(...)` in `init.lua`.
