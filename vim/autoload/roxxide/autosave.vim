vim9script

var enabled = true
var timer_id = -1
const delay_ms = 10000

def SaveBuf(bufnr: number): void
  if !enabled || !bufexists(bufnr)
    return
  endif
  if getbufvar(bufnr, '&buftype') != '' || !getbufvar(bufnr, '&modified') || !getbufvar(bufnr, '&modifiable')
    return
  endif
  if bufname(bufnr) == '' || getbufvar(bufnr, '&readonly')
    return
  endif
  if bufnr == bufnr('%')
    silent! update
  endif
enddef

def Schedule(): void
  if !enabled
    return
  endif
  if timer_id != -1
    timer_stop(timer_id)
  endif
  const b = bufnr('%')
  timer_id = timer_start(delay_ms, (_) => {
    timer_id = -1
    SaveBuf(b)
  })
enddef

export def Toggle(): void
  enabled = !enabled
  if !enabled && timer_id != -1
    timer_stop(timer_id)
    timer_id = -1
  endif
  echom 'autosave: ' .. (enabled ? 'on' : 'off')
enddef

export def Setup(): void
  nnoremap <silent> <leader>as <cmd>call roxxide#autosave#Toggle()<CR>
  augroup RoxxideAutosave
    autocmd!
    autocmd TextChanged,InsertLeave * Schedule()
  augroup END
enddef
