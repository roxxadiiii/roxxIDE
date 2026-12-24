vim9script

const cat = [
  '      /\_/\  ',
  '     ( o.o ) ',
  '      > ^ <  ',
]

const actions = [
  ['n', 'New file'],
  ['f', 'Find file'],
  ['e', 'Explorer'],
  ['g', 'Live grep'],
  ['r', 'Recent files'],
  ['c', 'Config (vimrc)'],
  ['t', 'Theme picker'],
  ['u', 'Update plugins'],
  ['q', 'Quit'],
]

def Center(text: string, width: number): string
  const pad = max([0, (width - strdisplaywidth(text)) / 2])
  return repeat(' ', pad) .. text
enddef

export def OpenRecent(): void
  var items: list<string> = []
  for f in v:oldfiles
    const p = expand(f)
    if filereadable(p) && len(items) < 20
      add(items, p)
    endif
  endfor
  if empty(items)
    echom 'no recent files'
    return
  endif
  popup_menu(items, {
    title: ' Recent Files ',
    border: [],
    borderchars: ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
    borderhighlight: ['RoxxideBorder'],
    highlight: 'RoxxidePopup',
    padding: [0, 2, 0, 2],
    maxheight: 15,
    cursorline: 1,
    callback: (_id, idx) => {
      if idx > 0
        execute 'edit ' .. fnameescape(items[idx - 1])
      endif
    },
  })
enddef

export def FindFile(): void
  const path = input('Open file: ', '', 'file')
  if path != ''
    execute 'edit ' .. fnameescape(path)
  endif
enddef

export def Open(): void
  enew
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted nomodifiable
  setlocal nonumber norelativenumber nocursorline signcolumn=no
  setlocal filetype=roxxide_dashboard

  const w = winwidth(0)
  const h = winheight(0)
  const elapsed = exists('g:roxxide_start') ? reltimefloat(reltime(g:roxxide_start)) * 1000.0 : 0.0
  const ver = printf('Vim %d.%d  ·  %.1f ms', v:version / 100, v:version % 100, elapsed)

  var lines: list<string> = []
  for l in cat
    add(lines, Center(l, w))
  endfor
  add(lines, '')
  add(lines, Center('roxxide vim', w))
  add(lines, '')
  for item in actions
    add(lines, Center(printf('%s   %-16s', item[0], item[1]), w))
  endfor
  add(lines, '')
  add(lines, Center(ver, w))

  const top = max([1, (h - len(lines)) / 2])
  var padded = repeat([''], top) + lines

  setlocal modifiable
  silent! :%delete _
  setline(1, padded)
  setlocal nomodifiable

  nnoremap <buffer> <silent> n <cmd>enew<CR>
  nnoremap <buffer> <silent> f <cmd>call roxxide#ui#dashboard#FindFile()<CR>
  nnoremap <buffer> <silent> e <cmd>call roxxide#ui#explorer#Toggle()<CR>
  nnoremap <buffer> <silent> g <cmd>call roxxide#ui#grep#Open()<CR>
  nnoremap <buffer> <silent> r <cmd>call roxxide#ui#dashboard#OpenRecent()<CR>
  nnoremap <buffer> <silent> c <cmd>execute 'edit ' .. fnameescape(g:roxxide_root .. '/vimrc')<CR>
  nnoremap <buffer> <silent> t <cmd>call roxxide#ui#theme#Picker()<CR>
  nnoremap <buffer> <silent> u <cmd>PackUpdate<CR>
  nnoremap <buffer> <silent> q <cmd>qa<CR>

  silent! call clearmatches()
  call matchadd('RoxxideAccent', 'roxxide vim')
  call matchadd('RoxxideMuted', 'Vim \d\+\.\d\+.*ms')
  call cursor(top + 6, 1)
enddef

export def Setup(): void
  augroup RoxxideDashboard
    autocmd!
    autocmd VimEnter * {
      if argc() == 0 && line2byte('$') == -1 && expand('%') == '' && &buftype == ''
        Open()
      endif
    }
    autocmd VimResized * {
      if &filetype == 'roxxide_dashboard'
        Open()
      endif
    }
  augroup END
enddef
