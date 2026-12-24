vim9script

export def ToggleLineNumbers(): void
  g:roxxide_ln_enabled = !g:roxxide_ln_enabled
  call roxxide#autocmds#ApplyLineNumbers(false)
enddef

export def ToggleRelativeNumbers(): void
  g:roxxide_lr_enabled = !g:roxxide_lr_enabled
  call roxxide#autocmds#ApplyLineNumbers(false)
enddef

export def Setup(): void
  nnoremap <silent> <Esc> <cmd>nohlsearch<CR>
  nnoremap <silent> <C-h> <C-w>h
  nnoremap <silent> <C-j> <C-w>j
  nnoremap <silent> <C-k> <C-w>k
  nnoremap <silent> <C-l> <C-w>l

  xnoremap <silent> J :m '>+1<CR>gv=gv
  xnoremap <silent> K :m '<-2<CR>gv=gv

  nnoremap <silent> <leader>w <cmd>update<CR>
  nnoremap <silent> <leader>q <cmd>quit<CR>
  nnoremap <silent> <leader>d <cmd>call roxxide#ui#dashboard#Open()<CR>
  nnoremap <silent> <leader>e <cmd>call roxxide#ui#explorer#Toggle()<CR>
  nnoremap <silent> <leader>g <cmd>call roxxide#ui#grep#Open()<CR>
  nnoremap <silent> <leader>fw <cmd>call roxxide#ui#grep#Open(expand('<cword>'))<CR>
  nnoremap <silent> <leader>t <cmd>call roxxide#ui#theme#Picker()<CR>
  nnoremap <silent> <leader>ln <cmd>call roxxide#keymaps#ToggleLineNumbers()<CR>
  nnoremap <silent> <leader>lr <cmd>call roxxide#keymaps#ToggleRelativeNumbers()<CR>

  nnoremap <silent> <leader>pu <cmd>PackUpdate<CR>
  nnoremap <silent> <leader>pc <cmd>PackClean<CR>

  inoremap <expr> <Tab> pumvisible() ? "\<C-n>" : "\<Tab>"
  inoremap <expr> <S-Tab> pumvisible() ? "\<C-p>" : "\<S-Tab>"
  inoremap <expr> <CR> pumvisible() && complete_info(['selected']).selected != -1 ? "\<C-y>" : "\<CR>"
enddef
