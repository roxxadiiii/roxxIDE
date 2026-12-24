# Minimal Vim Config

Fast, modular, zero-comment Vim 9 configuration written in pure `vim9script`, ported from the minimal Neovim config.

## Features

- **Native package manager** — manages `pack/roxxide/start/` via `git` (`job_start`) with zero third-party bootstrap overhead
- **Minimal dashboard** — centered cat ASCII art, quick actions, Vim version and startup time
- **Tree file explorer** — lightweight sidebar with devicons, hidden file toggle, CRUD actions, and scoped grep
- **Live grep picker** — debounced floating `popup_create` search powered by `ripgrep` (`rg`) with automatic `grep` fallback
- **Terminal transparency** — strips background colors on every `ColorScheme` while preserving foregrounds and styles
- **Colorscheme picker** — built-in `tokyonight`, `dracula`, `rose-pine`, and `decay` themes with persisted selection
- **Material statusline** — transparent bar synced with the active colorscheme, mode pill, devicon, git branch, diagnostics, filetype, and cursor position
- **Smart line numbers** — absolute + relative numbers in active normal/visual windows, absolute in insert/unfocused windows, cleanly restored when leaving dashboard/explorer
- **LSP + autocomplete** — `yegappan/lsp` configured for Python, LaTeX, Markdown, Bash, Lua, and CSS/SCSS/Less with popup suggestions
- **Inline Error Lens** — `yegappan/lsp` virtual text diagnostics (`after`) with transparent styling and toggle
- **Inline CSS color swatches** — native Vim9 `prop_add` virtual preview blocks next to `#hex`, `rgb()`, and `hsl()` colors plus format converter
- **Delayed autosave & formatting** — 10 s debounced autosave and async `prettier` (with `:LspFormat` fallback) delayed format-on-save (500 ms)
- **LaTeX + Zathura** — `vimtex` settings + async auto-compile on save (`latexmk` when installed, `pdflatex`/`xelatex`/`lualatex` fallback) with SyncTeX viewer launch
- **Markdown live render** — native conceal + styled headings, inline code, checklists, quotes, rules, and callouts directly in the buffer

## Requirements

| Tool | Purpose | Required |
| --- | --- | --- |
| Vim >= 9.0 (9.2 recommended) | `vim9script`, `popupwin`, `textprop`, `timers`, `job`, `termguicolors` | Yes |
| Git | Native package installation and statusline branch | Yes |
| `ripgrep` (`rg`) | Fast live grep and `:grep` (falls back to `grep`) | Recommended |
| Node.js & npm | Installing/running `prettier`, `pyright`, `bash-language-server`, `vscode-css-language-server` | Recommended |
| Nerd Font | Full Material/devicon glyphs and rounded statusline caps (set `g:roxxide_nerd = 0` for ASCII fallbacks) | Optional |
| `zathura` | PDF viewer for LaTeX SyncTeX preview | For `.tex` |
| `latexmk` or `pdflatex`/`xelatex`/`lualatex` | LaTeX compilation | For `.tex` |

## Setup Methods

### 1. Run temporarily without modifying `~/.vim`

```bash
vim -u /home/roxxy/dev/roxxide/vim/vimrc
```

### 2. Replace your default config (symlink)

```bash
mv ~/.vim ~/.vim.bak
ln -s /home/roxxy/dev/roxxide/vim ~/.vim
vim
```

### 3. Copy directly

```bash
mv ~/.vim ~/.vim.bak
cp -r /home/roxxy/dev/roxxide/vim ~/.vim
vim
```

## First Launch & Tooling

All four colorschemes, dashboard, explorer, live grep, statusline, color swatches, autosave, prettier formatting, LaTeX compile/preview, and Markdown rendering work out of the box with zero plugins required.

To install the optional Vim9 LSP client (`yegappan/lsp`) and `vimtex` (`lervag/vimtex`):

```vim
:PackInstall
```

To install npm-based language servers and `prettier`:

```vim
:LspInstall
:FormatInstall
```

For `texlab`, `marksman`, and `lua-language-server`, install them with your system package manager. Check detected binaries anytime with `:LspStatus` (or `<leader>lm`).

## Structure

```text
vim/
├── vimrc
├── colors/
│   ├── decay.vim
│   ├── dracula.vim
│   ├── rose-pine.vim
│   └── tokyonight.vim
└── autoload/
    └── roxxide/
        ├── autocmds.vim
        ├── autosave.vim
        ├── colors.vim
        ├── diagnostics.vim
        ├── format.vim
        ├── keymaps.vim
        ├── lsp.vim
        ├── markdown.vim
        ├── options.vim
        ├── plugins.vim
        ├── tex.vim
        └── ui/
            ├── dashboard.vim
            ├── explorer.vim
            ├── grep.vim
            ├── icons.vim
            ├── statusline.vim
            └── theme.vim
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
| `c` | Open `vimrc` |
| `t` | Open theme picker |
| `u` | Update plugins (`:PackUpdate`) |
| `q` | Quit Vim |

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

| Key | Action |
| --- | --- |
| `<C-j>` / `<C-n>` / `<Down>` / `<Tab>` | Next match |
| `<C-k>` / `<C-p>` / `<Up>` / `<S-Tab>` | Previous match |
| `<CR>` | Jump to selected match |
| `<C-q>` | Send results to quickfix list |
| `<Esc>` / `<C-c>` | Close picker |
| `<BS>` / `<C-w>` / `<C-u>` | Edit / clear query |

### LSP, Diagnostics & Color Swatches

| Key | Mode | Action |
| --- | --- | --- |
| `gd` | `n` | Go to definition (`LspAttached`) |
| `gD` | `n` | Go to declaration (`LspAttached`) |
| `gr` | `n` | Find references (`LspAttached`) |
| `gi` | `n` | Go to implementation (`LspAttached`) |
| `K` | `n` | Hover documentation (`LspAttached`) |
| `<leader>rn` | `n` | Rename symbol (`LspAttached`) |
| `<leader>ca` | `n`, `x` | Code action (`LspAttached`) |
| `<leader>lp` | `n` | Convert color format (`hex` / `rgb` / `hsl`) |
| `<leader>ld` | `n` | Show diagnostic popup |
| `<leader>le` | `n` | Toggle inline Error Lens diagnostics |
| `<leader>lc` | `n` | Toggle inline CSS color swatches |
| `<leader>lm` | `n` | Open LSP & formatter status popup |
| `[d` / `]d` | `n` | Previous / next diagnostic |

### Completion (Insert Mode)

| Key | Action |
| --- | --- |
| `<C-Space>` | Manually trigger LSP completion (`LspAttached`) |
| `<Tab>` / `<S-Tab>` | Select next / previous completion item when popup is open |
| `<CR>` | Accept selected completion item, or insert newline if none selected |

### Formatting, Autosave & Plugins

| Key | Mode | Action |
| --- | --- | --- |
| `<leader>lf` | `n` | Format current buffer (`prettier` / LSP fallback) |
| `<leader>as` | `n` | Toggle 10 s autosave |
| `<leader>af` | `n` | Toggle delayed format-on-save |
| `<leader>pu` | `n` | Update plugins (`:PackUpdate`) |
| `<leader>pc` | `n` | Remove unused plugins (`:PackClean`) |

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
| `:PackInstall` | Clone declared plugins into `pack/roxxide/start/` |
| `:PackUpdate` | Install or pull updates for all declared plugins |
| `:PackClean` | Remove unlisted plugin directories |
| `:LspInstall` | Install `pyright`, `bash-language-server`, `vscode-langservers-extracted`, and `prettier` via `npm` |
| `:LspStatus` | Show detected LSP servers and `prettier` |
| `:FormatInstall` | Install `prettier` via `npm` |

## Usage & Customization

- **ASCII-only icons**: add `let g:roxxide_nerd = 0` before loading `vimrc` if your terminal lacks a Nerd Font.
- **Add a plugin**: append `{ name: 'repo', url: 'https://github.com/owner/repo.git' }` to `specs` in `autoload/roxxide/plugins.vim` and run `:PackInstall`.
- **Add a colorscheme**: drop `colors/<name>.vim` and add `<name>` to `themes` in `autoload/roxxide/ui/theme.vim`. Transparency applies automatically via the `ColorScheme` autocmd.
- **Change autosave delay**: edit `delay_ms` (default `10000`) in `autoload/roxxide/autosave.vim`.
- **Change format-on-save delay**: edit `delay_ms` (default `500`) in `autoload/roxxide/format.vim`.
- **Add an LSP server**: add its entry to `server_defs` in `autoload/roxxide/lsp.vim`.
