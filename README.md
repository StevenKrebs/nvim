# A modern and simplistic neovim config

With the release of nvim v.0.12 I decided to explore what it means to run a custom nvim config instead of my usual reliance on community distributions.
This config is inspired by [LazyVim](https://www.lazyvim.org/). `init.lua` declares the plugins and loads the editor settings from `lua/`.

## Requirements

| Dependency                                                                    | Purpose                                 |
| ----------------------------------------------------------------------------- | --------------------------------------- |
| [Neovim](https://neovim.io/) ≥ 0.12                                           | Uses `vim.pack`, native LSP APIs        |
| [ripgrep](https://github.com/BurntSushi/ripgrep)                              | File/text search (Snacks picker)        |
| [tree-sitter-cli](https://github.com/tree-sitter/tree-sitter/tree/master/cli) ≥ 0.26.1 | Compile Tree-sitter parsers |
| A C compiler, `curl`, and `tar`                                               | Download and build Tree-sitter parsers  |
| [lazygit](https://github.com/jesseduffield/lazygit)                           | Git TUI integration                     |
| A [Nerd Font](https://www.nerdfonts.com/)                                     | Icons via mini.icons                    |

### Optional

I use Rex with [zsh](https://www.zsh.org/) and [Starship](https://starship.rs/).

Sidekick runs interactive coding agents in a Neovim split. Install the agent CLIs you use, such as `codex` and `claude`, on PATH.

### LSP

LSP server configs live in `lsp/<name>.lua` — no plugin required. Neovim 0.12's native `vim.lsp.config` / `vim.lsp.enable` APIs load them automatically.

LSP servers must be installed manually (e.g. via Nix). Formatters and linters are only needed for the languages you use:

| Language          | Formatter      | Linter       | LSP                                                                      |
| ----------------- | -------------- | ------------ | ------------------------------------------------------------------------ |
| Nix               | `nixfmt`       | `statix`     | `nixd`                                                                   |
| Python            | `ruff`         | `ruff`       | `basedpyright`                                                           |
| Lua               | `stylua`       | —            | `lua-language-server`                                                    |
| Shell             | `shfmt`        | `shell-lsp` (or `shellcheck` if unavailable) | `shell-lsp` (Bash, Zsh, POSIX sh, Dash, Ksh)       |
| Rust              | —              | —            | `rust-analyzer`                                                          |
| Go                | —              | —            | `gopls`                                                                  |
| JS/TS             | `prettier`     | —            | `typescript-language-server`                                             |
| JSON/YAML/HTML/MD | `prettier`     | —            | `vscode-langservers-extracted`, `yaml-language-server`, `markdown-oxide` |
| CSS / Tailwind    | `prettier`     | —            | `vscode-langservers-extracted`, `tailwindcss`                            |
| TOML              | `taplo`        | —            | `taplo`                                                                  |
| C/C++             | `clang-format` | —            | `clangd`                                                                 |
| Ruby              | `rubocop`      | `rubocop`    | `ruby-lsp`                                                               |
| Perl              | `perltidy`     | `perlcritic` | `pls` (PLS, configured as `perlls`)                                        |
| PHP               | —              | —            | `intelephense`                                                           |
| SQL               | —              | —            | `sqls`                                                                   |
| Java              | —              | —            | `jdtls`                                                                  |
| Zig               | `zig fmt`      | —            | `zls`                                                                    |
| Dockerfile        | —              | —            | `dockerfile-language-server`                                             |

Dotfiles users can launch Neovim with the JDK and `jdtls` from a Java project directory:

```bash
nix develop ~/.dotfiles/.config/nix#java -c nvim .
```

Shell LSP is installed from a tagged release of
[`stubbedev/shell-lsp`](https://github.com/stubbedev/shell-lsp). `nixupdate` and
`nixupgrade` advance the pin to the latest published release.
It attaches only to shell buffers; existing Nix and Dockerfile servers stay in use.
`shfmt` remains the formatter for `sh` buffers; other shell buffers use LSP
formatting through Conform's fallback. Shell LSP provides editor diagnostics;
Neovim runs ShellCheck on `sh` buffers only when `shell-lsp` is unavailable.

### DAP

Debug adapters are only needed for the languages you want to debug:

| Language | Adapter                        |
| -------- | ------------------------------ |
| JS / TS  | `js-debug` (`vscode-js-debug`) |
| Python   | `debugpy` (or `uv` on PATH)    |

## Installation

**Dotfiles users:** Follow the main dotfiles enrollment guide. Stow links this config into `~/.config/nvim`; skip the standalone clone.

**Standalone install:** With the prerequisites above available on PATH, run:

```bash
git clone https://github.com/StevenKrebs/nvim ~/.config/nvim
nvim
```

Plugins are fetched automatically via `vim.pack` on first launch. Treesitter parsers are compiled after the `nvim-treesitter` plugin installs.

## Features

- **Built-in plugin manager** — `vim.pack` with a lockfile (`nvim-pack-lock.json`) for reproducible installs
- **Plugin update watcher** — vahti.nvim checks for available updates at most once a day without applying them automatically
- **Native LSP** — Neovim's built-in LSP APIs with per-server configs in `lsp/`, inlay hints, and breadcrumbs
- **blink.cmp** — ghost text completion with Tab cycling, doc popups, muted Kanagawa theme
- **Terminal-first workflow** — external tools stay in terminal splits instead of editor-specific plugins
- **Auto-format on save** — via conform.nvim, per filetype
- **Tree-sitter** — syntax highlighting and text objects for the configured languages
- **Git** — gitsigns, fugitive, lazygit, and Snacks git pickers
- **DAP** — JS/TS debugging with source maps and Python debugging (`<leader>d`)
- **Tests** — neotest with adapters for Python, Rust, Jest, and Vitest (`<leader>t`)
- **Session persistence** — auto-save/restore via persistence.nvim
- **Enhanced UI** — native Neovim `ui2` cmdline/messages with custom message history helpers; Snacks dashboard with hidden statusline; Variable column guide
- **Colorscheme** — Kanagawa Wave on a graphite background in Rex; ChatGPT Graphite elsewhere
- **which-key** — press `<leader>?` in any buffer to browse available keymaps

## Plugins

| Plugin                        | Purpose in this config                                                      |
| ----------------------------- | --------------------------------------------------------------------------- |
| `mini.nvim`                   | Icons mock for plugin compatibility, plus pairs, surround, and text objects |
| `snacks.nvim`                 | Dashboard, picker, explorer, notifier, git helpers, lazygit, and indent UI  |
| `blink.lib`                   | Shared utility library required by `blink.cmp` v2                           |
| `blink.cmp`                   | Completion engine with ghost text and documentation popups                  |
| `conform.nvim`                | Format-on-save and manual formatting                                        |
| `nvim-lint`                   | External linter integration                                                 |
| `plenary.nvim`                | Async/job dependency used by neotest                                        |
| `nvim-treesitter`             | Syntax highlighting and parser-backed editing                               |
| `nvim-treesitter-textobjects` | Treesitter text objects and parameter swapping                              |
| `gitsigns.nvim`               | Inline git hunks and hunk actions                                           |
| `Comment.nvim`                | Comment toggling                                                            |
| `vim-fugitive`                | Git commands and diff workflow                                              |
| `persistence.nvim`            | Session save and restore                                                    |
| `nvim-dap`                    | Core debug adapter protocol support                                         |
| `autodap.nvim`                | Project-aware debug configurations for Node, Python, and C/C++              |
| `nvim-nio`                    | Async dependency for DAP UI                                                 |
| `nvim-dap-ui`                 | Debug panels and controls                                                   |
| `nvim-dap-virtual-text`       | Inline variable values while debugging                                      |
| `FixCursorHold.nvim`          | CursorHold timing fix required by neotest                                   |
| `neotest`                     | Editor-native test runner UI                                                |
| `neotest-python`              | Python test adapter (pytest / unittest)                                     |
| `neotest-rust`                | Rust test adapter                                                           |
| `neotest-jest`                | Jest adapter for JS / TS projects                                           |
| `neotest-vitest`              | Vitest adapter for JS / TS projects                                         |
| `kanagawa.nvim`               | Colorscheme                                                                 |
| `bufferline.nvim`             | Buffer tabs                                                                 |
| `lualine.nvim`                | Statusline                                                                  |
| `nvim-navic`                  | LSP breadcrumbs in the statusline                                           |
| `vim-illuminate`              | Repeated symbol highlighting                                                |
| `render-markdown.nvim`        | Rich markdown rendering                                                     |
| `flash.nvim`                  | Fast jump motion and treesitter selection                                   |
| `which-key.nvim`              | Keymap discovery                                                            |
| `todo-comments.nvim`          | TODO/FIXME highlighting and navigation                                      |
| `trouble.nvim`                | Diagnostics, quickfix, and location list UI                                 |
| `vahti.nvim`                  | Background update checks for `vim.pack` plugins                             |
| `sidekick.nvim`               | Coding agent terminals and editor context                                  |
| `nvim.undotree`               | Built-in optional undo history viewer                                       |
| `nvim.difftool`               | Built-in optional diff helper                                               |

## Key Bindings

`<leader>` is `Space`. `<localleader>` is `\`.

### Buffers (`<leader>b` / `[b`)

| Key                         | Action                      |
| --------------------------- | --------------------------- |
| `<leader>bd`                | Delete current buffer       |
| `<leader>bj`                | Pick buffer                 |
| `<leader>bl` / `<leader>br` | Delete buffers left / right |
| `<leader>bp`                | Toggle pin                  |
| `<leader>bD`                | Delete all buffers          |
| `<leader>bP`                | Delete non-pinned buffers   |
| `[b` / `]b`                 | Prev / next buffer          |
| `[B` / `]B`                 | Move buffer prev / next     |
| `<S-h>` / `<S-l>`           | Prev / next buffer          |

### Find (`<leader>f`)

| Key          | Action        |
| ------------ | ------------- |
| `<leader>ff` | Find files    |
| `<leader>fg` | Grep          |
| `<leader>fb` | Buffers       |
| `<leader>fr` | Recent files  |
| `<leader>fh` | Help          |
| `<leader>fd` | Diagnostics   |
| `<leader>e`  | File explorer |

### Git (`<leader>g`)

| Key                         | Action                   |
| --------------------------- | ------------------------ |
| `<leader>gg` / `<leader>gG` | Lazygit (root / cwd)     |
| `<leader>gl` / `<leader>gL` | Git log (root / cwd)     |
| `<leader>gb` / `<leader>gf` | Git blame / file history |
| `<leader>gB` / `<leader>gY` | Browse (open / copy URL) |
| `<leader>gc` / `<leader>gd` | Fugitive commit / diff   |
| `<leader>gD`                | Git diff split           |
| `<leader>gs`                | Review changed files     |
| `<leader>gr`                | Review branch commits and file diffs against upstream |
| `<leader>gt`                | Diff tool                |
| `<leader>gw`                | Git write (stage)        |

Git hunk shortcuts:

| Key                           | Action                  |
| ----------------------------- | ----------------------- |
| `]h` / `[h`                   | Next / prev hunk        |
| `]H` / `[H`                   | Last / first hunk       |
| `<leader>ghb`                 | Blame line              |
| `<leader>ghd`                 | Diff this               |
| `<leader>ghp`                 | Preview hunk            |
| `<leader>ghr` / `<leader>ghs` | Reset / stage hunk      |
| `<leader>ghu`                 | Undo stage hunk         |
| `<leader>ghD`                 | Diff this against `~`   |
| `<leader>ghR` / `<leader>ghS` | Reset / stage buffer    |
| `ih`                          | Select hunk text object |

### Terminal

| Key         | Action                     |
| ----------- | -------------------------- |
| `<leader>z` | Open bottom terminal split |

### Coding agents

On the dashboard, press `a` under Sessions to open an agent in a full-window float. If more than one choice is available, Sidekick opens its picker.

From an editor buffer, press `Space a a` to open an agent in a right-hand split. You can reopen the same session from either place. Use `Space a f` to send the current file and `Space a v` in Visual mode to send a selection. In the agent terminal, press `Ctrl-q` to enter Normal mode, then `q` to hide the window and keep the session running.

OpenCode appears first in the agent picker. To open it directly, run `:Sidekick cli show name=opencode`. New agents start in Neovim's current working directory. Editor session restore opens the saved files and layout. Use Sidekick to open or resume the coding agent.

Use `Space g s` to preview changes and jump to a file. Use `]h` and `[h` to move between hunks, `Space g h p` to preview a hunk inline, and `Space g D` to open a side-by-side diff. Save editor changes before asking an agent to work on the same file so it reads the contents you intend.

### UI

| Key         | Action                                                                 |
| ----------- | ---------------------------------------------------------------------- |
| `<leader>h` | Cycle `colorcolumn`: `off` (default) -> `72` -> `80` -> `100` -> `120` |
| `<leader>m` | Trigger manual format                                                  |
| `<leader>u` | Undotree                                                               |
| `<leader>?` | Buffer-local keymaps                                                   |

Markdown buffers enable spell checking and text formatting while inheriting
the shared `colorcolumn`/`textwidth` setting. The default remains off;
`<leader>h` cycles both values together.

### Windows

| Key           | Action                    |
| ------------- | ------------------------- |
| `<C-h/j/k/l>` | Move across Neovim splits |
| `<C-w>q`      | Quit window               |
| `<leader>wq`  | Quit window               |

### Dashboard

The Snacks dashboard is the startup screen. Closing the last file returns to the dashboard when Neovim lands in an empty buffer, without restarting the editor or stopping terminal jobs. The dashboard shows grouped actions, recent files, detected projects, and the current Neovim version.

Vahti checks plugin remotes five seconds after startup if it hasn't checked in the last 24 hours. It never updates plugins automatically. Use `:VahtiCheck` to check immediately, then `:PackUpdate` or `:lua vim.pack.update()` to review and apply available updates. In the dashboard, `u` checks for updates and `U` opens the update review. If the startup check is still running, a follow-up check reports that it is already in progress.

| Key | Action                |
| --- | --------------------- |
| `n` | New file              |
| `f` | Find file             |
| `g` | Find text             |
| `a` | Open Agent            |
| `r` | Restore session       |
| `l` | Last session          |
| `s` | Select session        |
| `c` | Browse config         |
| `u` | Check plugin updates  |
| `U` | Review plugin updates |
| `q` | Quit                  |

Dashboard session actions use the default `persistence.nvim` behavior:

- `r` restores the session for the current working directory, using branch-aware session files when available.
- `l` restores the most recently saved session overall.
- `s` opens `persistence.nvim`'s built-in session chooser.

### Sessions (`<leader>q`)

| Key          | Action                  |
| ------------ | ----------------------- |
| `<leader>qd` | Don't save session      |
| `<leader>ql` | Restore last session    |
| `<leader>qs` | Restore current session |

### Completion (Insert Mode)

| Key         | Action                      |
| ----------- | --------------------------- |
| `<Tab>`     | Next suggestion             |
| `<S-Tab>`   | Previous suggestion         |
| `<CR>`      | Accept suggestion           |
| `<C-e>`     | Dismiss                     |
| `<C-Space>` | Trigger completion manually |

### Code (`<leader>c` / LSP)

| Key          | Action                       |
| ------------ | ---------------------------- |
| `<leader>ca` | Code action                  |
| `<leader>cl` | LSP definitions / references |
| `<leader>cr` | Rename symbol                |
| `<leader>cs` | Symbols                      |
| `gd`         | Go to definition             |
| `gD`         | Go to declaration            |
| `gr`         | References                   |
| `gi`         | Implementation               |
| `gy`         | Type definition              |
| `K`          | Hover docs                   |
| `[d` / `]d`  | Prev / next diagnostic       |

### Debug (`<leader>d`)

JS/TS debugging uses `js-debug` (`vscode-js-debug`) on PATH, with source maps enabled for TypeScript. Python uses `debugpy` from the project or system Python, and falls back to `uv` when available. The UI opens and closes automatically with the session.

| Key          | Action                 |
| ------------ | ---------------------- |
| `<leader>db` | Toggle breakpoint      |
| `<leader>dB` | Conditional breakpoint |
| `<leader>dc` | Continue               |
| `<leader>di` | Step into              |
| `<leader>do` | Step over              |
| `<leader>dO` | Step out               |
| `<leader>dq` | Terminate              |
| `<leader>du` | Toggle UI              |
| `<leader>de` | Eval expression        |
| `<leader>dr` | REPL toggle            |
| `<leader>dl` | Run last               |
| `<F5>`       | Continue               |
| `<F10>`      | Step over              |
| `<F11>`      | Step into              |

**Adapter configs (JS/TS):** Launch file (Node), Attach (Node), Launch Chrome (`http://localhost:3000`).

**Adapter config (Python):** Launch file (Python).

### Test (`<leader>t`)

Neotest is configured for Python, Rust, Jest, and Vitest. Rust runs use `cargo-nextest`. Debug runs reuse `nvim-dap` when the active adapter supports it.

| Key          | Action              |
| ------------ | ------------------- |
| `<leader>ta` | Attach to test      |
| `<leader>td` | Debug nearest test  |
| `<leader>tf` | Run file tests      |
| `<leader>tn` | Run nearest test    |
| `<leader>to` | Open test output    |
| `<leader>tO` | Toggle output panel |
| `<leader>tr` | Run project tests   |
| `<leader>ts` | Toggle summary      |
| `<leader>tx` | Stop tests          |

### Diagnostics (`<leader>x`)

| Key                         | Action                   |
| --------------------------- | ------------------------ |
| `<leader>xx`                | Toggle all diagnostics   |
| `<leader>xX`                | Buffer diagnostics       |
| `<leader>xL` / `<leader>xQ` | Location / quickfix list |

### Messages (`<leader>sn`)

| Key               | Action                                              |
| ----------------- | --------------------------------------------------- |
| `<leader>snl`     | Last editor message                                 |
| `<leader>snh`     | Message history                                     |
| `<leader>sna`     | Messages + notification history                     |
| `<leader>snd`     | Dismiss active notifications                        |
| `<S-Enter>`       | Run command-line command in a split (`:` cmdline)   |
| `<C-f>` / `<C-b>` | Scroll the active floating window (`i` / `n` / `s`) |

### Todo

| Key          | Action           |
| ------------ | ---------------- |
| `<leader>st` | Todo comments    |
| `[t` / `]t`  | Prev / next todo |

### Motion

| Key         | Action                           |
| ----------- | -------------------------------- |
| `s` / `S`   | Flash jump / treesitter select   |
| `r` / `R`   | Flash remote / treesitter search |
| `]]` / `[[` | Next / prev reference            |
| `<C-s>`     | Toggle Flash search (cmdline)    |

## Customization

LSP server settings live in `lsp/` as individual files (e.g. `lsp/basedpyright.lua`, `lsp/markdown_oxide.lua`). Each file returns a table with `cmd`, `filetypes`, `root_markers`, and optionally `settings` or `capabilities`. Add a new file and add the server name to `vim.lsp.enable({...})` in [`lua/plugins/lsp.lua`](lua/plugins/lsp.lua).

That module also holds the `conform.nvim` formatter settings, `nvim-lint` mappings, and the Tree-sitter parser list.
