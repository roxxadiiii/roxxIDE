vim9script

var enabled = true
var timer_id = -1
const delay_ms = 500
const prettier_fts = [
  'javascript',
  'typescript',
  'javascriptreact',
  'typescriptreact',
  'json',
  'jsonc',
  'yaml',
  'html',
  'css',
  'scss',
  'less',
  'markdown',
  'graphql',
]

def FormatWithPrettier(bufnr: number): void
  const file = expand('#' .. string(bufnr) .. ':p')
  if file == ''
    return
  endif
  const original = getbufline(bufnr, 1, '$')
  const tick = getbufvar(bufnr, 'changedtick')
  var out_lines: list<string> = []
  const job = job_start(['prettier', '--stdin-filepath', file], {
    in_io: 'pipe',
    out_cb: (_ch, line) => {
      add(out_lines, line)
    },
    exit_cb: (_job, status) => {
      if status != 0 || empty(out_lines)
        return
      endif
      if !bufexists(bufnr) || getbufvar(bufnr, 'changedtick') != tick
        return
      endif
      if out_lines != original
        const view = winsaveview()
        if bufnr == bufnr('%')
          silent! execute 'keepjumps %delete _'
          setline(1, out_lines)
          winrestview(view)
        endif
      endif
    },
  })
  const ch = job_getchannel(job)
  if ch_status(ch) == 'open'
    ch_sendraw(ch, join(original, "\n") .. "\n")
    ch_close_in(ch)
  endif
enddef

export def Format(bufnr: number = -1): void
  const b = bufnr == -1 ? bufnr('%') : bufnr
  if !bufexists(b) || getbufvar(b, '&buftype') != '' || !getbufvar(b, '&modifiable')
    return
  endif
  const ft = getbufvar(b, '&filetype')
  if executable('prettier') && index(prettier_fts, ft) >= 0
    FormatWithPrettier(b)
  elseif exists(':LspFormat')
    silent! execute 'LspFormat'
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
    Format(b)
  })
enddef

export def Toggle(): void
  enabled = !enabled
  if !enabled && timer_id != -1
    timer_stop(timer_id)
    timer_id = -1
  endif
  echom 'format on save: ' .. (enabled ? 'on' : 'off')
enddef

export def InstallPrettier(): void
  if !executable('npm')
    echohl WarningMsg | echom 'npm not found' | echohl None
    return
  endif
  job_start(['npm', 'install', '-g', 'prettier'], {
    exit_cb: (_job, status) => {
      echom status == 0 ? 'prettier installed' : 'prettier install failed'
    },
  })
enddef

export def Setup(): void
  command! FormatInstall call roxxide#format#InstallPrettier()
  nnoremap <silent> <leader>lf <cmd>call roxxide#format#Format()<CR>
  nnoremap <silent> <leader>af <cmd>call roxxide#format#Toggle()<CR>
  augroup RoxxideFormat
    autocmd!
    autocmd BufWritePost * Schedule()
  augroup END
enddef
