vim9script

def IsSpecialBuf(): bool
  const ft = &filetype
  return ft == 'roxxide_dashboard' || ft == 'roxxide_explorer'
enddef

export def ApplyLineNumbers(in_insert: bool): void
  if IsSpecialBuf()
    setlocal nonumber norelativenumber signcolumn=no
    return
  endif
  if !get(g:, 'roxxide_ln_enabled', true)
    setlocal nonumber norelativenumber
    return
  endif
  setlocal number
  if !in_insert && get(g:, 'roxxide_lr_enabled', true)
    setlocal relativenumber
  else
    setlocal norelativenumber
  endif
enddef

export def Setup(): void
  augroup RoxxideCore
    autocmd!
    autocmd BufEnter,FocusGained,InsertLeave,WinEnter * call roxxide#autocmds#ApplyLineNumbers(false)
    autocmd InsertEnter * call roxxide#autocmds#ApplyLineNumbers(true)
    autocmd BufLeave,FocusLost,WinLeave * {
      if !IsSpecialBuf()
        setlocal norelativenumber
      endif
    }
    autocmd FileType python,sh,bash,tex,plaintex setlocal tabstop=4 shiftwidth=4 softtabstop=4
    autocmd FileType markdown,text,tex,plaintex setlocal wrap linebreak spelllang=en_us
    autocmd BufReadPost * {
      if line("'\"") > 1 && line("'\"") <= line('$') && &filetype !~# 'commit\|roxxide_'
        execute 'normal! g`"'
      endif
    }
  augroup END
enddef
