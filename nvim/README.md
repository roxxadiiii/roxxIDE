# Minimal Neovim Config

Fast, modular, zero-comment Neovim configuration built around Neovim's native `vim.pack`, `vim.lsp.config`, `vim.lsp.completion`, and `vim.lsp.document_color` APIs.

## Features

- **Built-in package manager** (`vim.pack`) — zero third-party plugin manager bootstrap overhead
- **Minimal dashboard** — centered cat ASCII art, quick actions, version and startup time
- **Tree file explorer** — lightweight sidebar with devicons, hidden file toggle, CRUD actions, and scoped grep
- **Live grep picker** — debounced floating search powered by `ripgrep` (`rg`) with automatic `grep` fallback
- **Terminal transparency** — strips background colors on every `ColorScheme` while preserving foregrounds and styles
- **Colorscheme picker** — `tokyonight`, `dracula`, `rose-pine`, and `decay` with persisted selection
- **Material statusline** — global transparent bar synced with the active colorscheme, mode pill, devicon, git branch, diagnostics, filetype, and cursor position
- **Smart line numbers** — absolute + relative numbers in active normal/visual windows, absolute in insert/unfocused windows, cleanly restored when leaving dashboard/explorer
- **Native LSP + autocomplete** — configured for Python, LaTeX, Markdown, Bash, Lua, and CSS/SCSS/Less with built-in popup suggestions
- **Inline Error Lens** — `tiny-inline-diagnostic.nvim` with transparent modern styling, source display, and multiline support
- **Inline CSS color swatches** — built-in `vim.lsp.document_color` virtual preview blocks next to color codes
- **Delayed autosave & formatting** — 10 s debounced autosave and async `conform.nvim` (`prettier` + LSP fallback) delayed format-on-save (500 ms)
- **LaTeX + Zathura** — `vimtex` + async auto-compile on save (`latexmk` when installed, `pdflatex`/`xelatex`/`lualatex` fallback) with SyncTeX viewer launch
- **Markdown live render** — `render-markdown.nvim` (with `nvim-treesitter`) for styled headings, code blocks, checklists, and callouts directly in the buffer

## Requirements

| Tool | Purpose | Required |
| --- | --- | --- |
| Neovim >= 0.12 | `vim.pack`, `vim.lsp.config`, `vim.lsp.completion`, `vim.lsp.document_color` | Yes |
| Git | `vim.pack` plugin installation and statusline branch | Yes |
| `ripgrep` (`rg`) | Fast live grep and `:grep` (falls back to `grep`) | Recommended |
| Node.js & npm | Installing/running `prettier`, `pyright`, `bashls`, `cssls` | Recommended |
| Nerd Font | Full Material/devicon glyphs and rounded statusline caps (ASCII fallbacks included) | Optional |
| `zathura` | PDF viewer for LaTeX SyncTeX preview | For `.tex` |
| `latexmk` or `pdflatex`/`xelatex`/`lualatex` | LaTeX compilation | For `.tex` |

## Setup Methods

### 1. Run temporarily without modifying `~/.config/nvim`

Point `XDG_CONFIG_HOME` at the parent directory containing `nvim/`:

```bash
XDG_CONFIG_HOME=/home/roxxy/dev/roxxide nvim
```

If your system ships conflicting runtime plugins under `/usr/share/nvim/runtime/plugin`, add `--noplugin`:

```bash
XDG_CONFIG_HOME=/home/roxxy/dev/roxxide nvim --noplugin
```

### 2. Side-by-side profile with `NVIM_APPNAME`

Keep your existing Neovim config untouched:

```bash
ln -s /home/roxxy/dev/roxxide/nvim ~/.config/roxxide-nvim
NVIM_APPNAME=roxxide-nvim nvim
```

Optional shell alias (`~/.bashrc` or `~/.zshrc`):

```bash
alias rvim='NVIM_APPNAME=roxxide-nvim nvim'
```

### 3. Replace your default config (symlink)

Back up your existing config first, then symlink:

```bash
mv ~/.config/nvim ~/.config/nvim.bak
ln -s /home/roxxy/dev/roxxide/nvim ~/.config/nvim
nvim
```

### 4. Copy directly

```bash
mv ~/.config/nvim ~/.config/nvim.bak
cp -r /home/roxxy/dev/roxxide/nvim ~/.config/nvim
nvim
```

## First Launch & Tooling

1. Start Neovim. `vim.pack` prompts to install the declared plugins (`dracula.nvim`, `tokyonight.nvim`, `rose-pine`, `decay`, `nvim-web-devicons`, `mason.nvim`, `tiny-inline-diagnostic.nvim`, `conform.nvim`, `vimtex`, `nvim-treesitter`, `render-markdown.nvim`).
2. Install all configured LSP servers and `prettier` in one command:
   ```vim
   :LspInstall
   ```
   Or install individually:
   ```vim
   :Mason
   :FormatInstall
   ```
   `prettier` can also be installed globally with `npm install -g prettier`.
3. For live Markdown rendering, install the Treesitter parsers once:
   ```vim
   :TSInstall markdown markdown_inline
   ```

## Structure

```text
nvim/
├── init.lua
├── nvim-pack-lock.json
└── lua/
    ├── core/
    │   ├── autocmds.lua
    │   ├── autosave.lua
    │   ├── format.lua
    │   ├── keymaps.lua
    │   ├── lsp.lua
    │   ├── markdown.lua
    │   ├── options.lua
    │   ├── plugins.lua
    │   └── tex.lua
    └── ui/
        ├── dashboard.lua
        ├── diagnostics.lua
        ├── explorer.lua
        ├── grep.lua
        ├── icons.lua
        ├── statusline.lua
        └── theme.lua
```

## Keybindings

Leader key: `<Space>`

### General & Navigation

| Key | Mode | Action |
| --- | --- | --- |
| `<Esc>` | `n` | Clear search highlight |
| `<C-h>` / `<C-j>` / `<C-k>` / `<C-l>` | `n` | Move between windows |
| `J` / `K` | `v` | Move selected lines down / up |
| `<leader>w` | `n` | Save file |
| `<leader>q` | `n` | Quit window |
| `<leader>d` | `n` | Open dashboard |
| `<leader>e` | `n` | Toggle file explorer |
| `<leader>g` | `n` | Open live grep picker |
| `<leader>fw` | `n` | Grep word under cursor |
| `<leader>t` | `n` | Open colorscheme picker |
| `<leader>ln` | `n` | Toggle line numbers |
| `<leader>lr` | `n` | Toggle relative line numbers |

### Dashboard

| Key | Action |
| --- | --- |
| `n` | New empty file |
| `f` | Open file prompt |
| `e` | Open explorer |
| `g` | Open live grep |
| `r` | Open recent files |
| `c` | Open `init.lua` |
| `t` | Open theme picker |
| `u` | Update plugins (`vim.pack.update`) |
| `q` | Quit Neovim |

### Explorer

| Key | Action |
| --- | --- |
| `<CR>` / `l` / `o` | Open file or expand/collapse folder |
| `h` | Collapse folder or move to parent |
| `-` | Move root up one directory |
| `cd` | Set selected folder as root |
| `a` | Create file or folder (end with `/` for folder) |
| `r` | Rename entry |
| `d` | Delete entry (with confirmation) |
| `H` | Toggle hidden dotfiles |
| `/` / `g` | Grep inside current directory |
| `R` | Refresh tree |
| `q` | Close explorer |

### Live Grep Picker

| Key | Mode | Action |
| --- | --- | --- |
| `<C-j>` / `<C-n>` / `<Down>` / `<Tab>` | `n`, `i` | Next match |
| `<C-k>` / `<C-p>` / `<Up>` / `<S-Tab>` | `n`, `i` | Previous match |
| `<CR>` | `n`, `i` | Jump to selected match |
| `<C-q>` | `n`, `i` | Send results to quickfix list |
| `<Esc>` / `<C-c>` | `n`, `i` | Close picker |
| `q` | `n` | Close picker |

### LSP, Diagnostics & Color Swatches

| Key | Mode | Action |
| --- | --- | --- |
| `gd` | `n` | Go to definition (`LspAttach`) |
| `gD` | `n` | Go to declaration (`LspAttach`) |
| `gr` | `n` | Find references (`LspAttach`) |
| `gi` | `n` | Go to implementation (`LspAttach`) |
| `K` | `n` | Hover documentation (`LspAttach`) |
| `<leader>rn` | `n` | Rename symbol (`LspAttach`) |
| `<leader>ca` | `n` | Code action (`LspAttach`) |
| `<leader>lp` | `n` | Change color presentation (`documentColor`-capable LSP) |
| `<leader>ld` | `n` | Open diagnostic float |
| `<leader>le` | `n` | Toggle inline Error Lens diagnostics |
| `<leader>lc` | `n` | Toggle inline CSS color swatches |
| `<leader>lm` | `n` | Open Mason |
| `[d` / `]d` | `n` | Previous / next diagnostic |

### Completion (Insert Mode)

| Key | Action |
| --- | --- |
| `<C-Space>` | Manually trigger LSP suggestions (`LspAttach`) |
| `<Tab>` / `<S-Tab>` | Select next / previous completion item when popup is open |
| `<CR>` | Accept selected completion item, or insert newline if none selected |

### Formatting, Autosave & Plugins

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>lf` | `n` | Format current buffer (`prettier` / LSP fallback) |
| `<leader>as` | `n` | Toggle 10 s autosave |
| `<leader>af` | `n` | Toggle delayed format-on-save |
| `<leader>pu` | `n` | Update plugins (`vim.pack.update`) |
| `<leader>pc` | `n` | Remove unused plugins (`vim.pack.del`) |

### LaTeX & Markdown (Buffer-local)

| Key | Filetype | Action |
| --- | --- | --- |
| `<leader>xc` | `tex`, `plaintex` | Compile and open in Zathura |
| `<leader>xv` | `tex`, `plaintex` | Open PDF in Zathura with SyncTeX |
| `<leader>xa` | `tex`, `plaintex` | Toggle LaTeX auto-compile on save |
| `<leader>mr` | `markdown` | Toggle live Markdown rendering |

## Commands

| Command | Action |
| --- | --- |
| `:Mason` | Open Mason UI |
| `:LspInstall` | Install `pyright`, `texlab`, `marksman`, `bash-language-server`, `lua-language-server`, `css-lsp`, and `prettier` |
| `:FormatInstall` | Install `prettier` via Mason |

## Configured LSP Servers & Formatters

| Language | LSP Server | Formatter |
| --- | --- | --- |
| Python | `pyright` | LSP fallback |
| LaTeX | `texlab` | LSP fallback |
| Markdown | `marksman` | `prettier` |
| Bash / Shell | `bashls` | LSP fallback |
| Lua | `lua_ls` | LSP fallback |
| CSS / SCSS / Less | `cssls` | `prettier` |
| JS / TS / JSX / TSX / JSON / YAML / HTML / GraphQL | — | `prettier` |

## Usage & Customization

- **Add a plugin**: append `{ src = "https://github.com/owner/repo", name = "repo" }` to `specs` in `lua/core/plugins.lua` and restart Neovim.
- **Remove a plugin**: delete it from `specs`, restart Neovim, then press `<leader>pc`.
- **Add a colorscheme**: install it in `lua/core/plugins.lua` and add its name to `themes` in `lua/ui/theme.lua`. Transparency applies automatically to every colorscheme via the `ColorScheme` autocmd.
- **Change autosave delay**: edit `delay_ms` (default `10000`) in `lua/core/autosave.lua`.
- **Change format-on-save delay**: edit `delay_ms` (default `500`) in `lua/core/format.lua`.
- **Add an LSP server**: add its config entry to `servers` and package name to `mason_packages` in `lua/core/lsp.lua`.
- **Color swatch style**: `lua/core/lsp.lua` enables `vim.lsp.document_color` with `style = "virtual"` (or `"■ "` when Nerd Font icons are unavailable). Other built-in styles: `"background"`, `"foreground"`.
- **Note on `lua/plugins/init.lua`**: if your system ships NvChad runtime plugins and you launch without `--noplugin`, NvChad may generate `lua/plugins/init.lua` automatically. It is not used by this config and can be deleted if launching with `--noplugin`.
