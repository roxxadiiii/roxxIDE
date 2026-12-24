vim9script

export def Setup(): void
  if has('termguicolors')
    set termguicolors
  endif

  set encoding=utf-8
  set hidden
  set mouse=a
  set number
  set relativenumber
  set cursorline
  set signcolumn=yes
  set showmode
  set noshowmode
  set laststatus=2
  set ruler
  set cmdheight=1
  set scrolloff=8
  set sidescrolloff=8
  set wrap
  set linebreak
  set breakindent
  set splitright
  set splitbelow
  set ignorecase
  set smartcase
  set hlsearch
  set incsearch
  set expandtab
  set tabstop=2
  set shiftwidth=2
  set softtabstop=2
  set smartindent
  set autoindent
  set completeopt=menu,menuone,noselect,noinsert
  set shortmess+=cI
  set updatetime=250
  set timeoutlen=400
  set ttimeoutlen=10
  set confirm
  set noswapfile
  set nobackup
  set nowritebackup
  set wildmenu
  set wildmode=longest:full,full
  set backspace=indent,eol,start
  set fillchars=vert:│,eob:\ ,fold:·
  set list
  set listchars=tab:»\ ,trail:·,nbsp:␣
  set foldmethod=indent
  set foldlevelstart=99
  set concealcursor=
  set conceallevel=2
  set termwinsize=0x0
  set nrformats-=octal

  if has('persistent_undo')
    const undodir = g:roxxide_state .. '/undo'
    if !isdirectory(undodir)
      mkdir(undodir, 'p')
    endif
    execute 'set undodir=' .. fnameescape(undodir)
    set undofile
  endif

  if executable('rg')
    set grepprg=rg\ --vimgrep\ --smart-case\ --hidden\ --glob\ !.git
    set grepformat=%f:%l:%c:%m
  else
    set grepprg=grep\ -rnI\ --exclude-dir=.git
    set grepformat=%f:%l:%m
  endif

  filetype plugin indent on
  syntax enable

  g:netrw_banner = 0
  g:netrw_liststyle = 3
  g:roxxide_nerd = exists('g:roxxide_nerd') ? g:roxxide_nerd : 1
  g:roxxide_ln_enabled = true
  g:roxxide_lr_enabled = true
enddef
