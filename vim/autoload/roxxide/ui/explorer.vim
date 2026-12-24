vim9script

var root_dir = ''
var show_hidden = false
var expanded: dict<bool> = {}
var entries: list<dict<any>> = []
var exp_buf = -1
const width = 30

def GetWin(): number
  if exp_buf == -1 || !bufexists(exp_buf)
    return -1
  endif
  return bufwinnr(exp_buf)
enddef

def BuildLines(dir: string, depth: number, out: list<string>): void
  var raw: list<string> = []
  try
    raw = readdir(dir)
  catch
    return
  endtry

  var dirs: list<string> = []
  var files: list<string> = []
  for name in raw
    if !show_hidden && name[0] == '.'
      continue
    endif
    const full = dir .. '/' .. name
    if isdirectory(full)
      add(dirs, name)
    else
      add(files, name)
    endif
  endfor
  sort(dirs)
  sort(files)

  const indent = repeat('  ', depth)
  for name in dirs
    const full = dir .. '/' .. name
    const is_open = get(expanded, full, false)
    const icon = roxxide#ui#icons#DirIcon(is_open)
    add(entries, { path: full, dir: true, name: name })
    add(out, indent .. icon .. ' ' .. name .. '/')
    if is_open
      BuildLines(full, depth + 1, out)
    endif
  endfor
  for name in files
    const full = dir .. '/' .. name
    const icon = roxxide#ui#icons#FileIcon(name)
    add(entries, { path: full, dir: false, name: name })
    add(out, indent .. icon .. ' ' .. name)
  endfor
enddef

export def Refresh(): void
  const win = GetWin()
  if win == -1
    return
  endif
  if root_dir == ''
    root_dir = getcwd()
  endif
  entries = []
  var lines: list<string> = [roxxide#ui#icons#DirIcon(true) .. ' ' .. fnamemodify(root_dir, ':t') .. '/']
  add(entries, { path: root_dir, dir: true, name: fnamemodify(root_dir, ':t') })
  BuildLines(root_dir, 1, lines)

  const cur_win = winnr()
  const saved_line = win == cur_win ? line('.') : 1
  if win != cur_win
    win_gotoid(win_getid(win))
  endif
  setlocal modifiable
  silent! :%delete _
  setline(1, lines)
  setlocal nomodifiable
  call cursor(min([saved_line, len(lines)]), 1)
  if win != cur_win
    win_gotoid(win_getid(cur_win))
  endif
enddef

def CurrentEntry(): dict<any>
  const idx = line('.') - 1
  if idx >= 0 && idx < len(entries)
    return entries[idx]
  endif
  return {}
enddef

export def OpenEntry(): void
  const item = CurrentEntry()
  if empty(item)
    return
  endif
  if item.dir
    if item.path == root_dir
      return
    endif
    expanded[item.path] = !get(expanded, item.path, false)
    Refresh()
  else
    var target_win = -1
    for w in range(1, winnr('$'))
      if getbufvar(winbufnr(w), '&filetype') != 'roxxide_explorer'
        target_win = w
        break
      endif
    endfor
    if target_win == -1
      execute 'rightbelow vnew ' .. fnameescape(item.path)
    else
      win_gotoid(win_getid(target_win))
      execute 'edit ' .. fnameescape(item.path)
    endif
  endif
enddef

export def CollapseOrParent(): void
  const item = CurrentEntry()
  if empty(item)
    return
  endif
  if item.dir && get(expanded, item.path, false)
    expanded[item.path] = false
    Refresh()
    return
  endif
  const parent = fnamemodify(item.path, ':h')
  for idx in range(len(entries))
    if entries[idx].path == parent
      call cursor(idx + 1, 1)
      break
    endif
  endfor
enddef

export def RootUp(): void
  root_dir = fnamemodify(root_dir, ':h')
  Refresh()
enddef

export def SetRoot(): void
  const item = CurrentEntry()
  if !empty(item) && item.dir
    root_dir = item.path
    Refresh()
  endif
enddef

export def ToggleHidden(): void
  show_hidden = !show_hidden
  Refresh()
enddef

def BaseDir(): string
  const item = CurrentEntry()
  if empty(item)
    return root_dir
  endif
  return item.dir ? item.path : fnamemodify(item.path, ':h')
enddef

export def Create(): void
  const dir = BaseDir()
  const name = input('Create (end with / for dir): ')
  if name == ''
    return
  endif
  const target = dir .. '/' .. name
  if name[len(name) - 1] == '/'
    mkdir(target, 'p')
  else
    const parent = fnamemodify(target, ':h')
    if !isdirectory(parent)
      mkdir(parent, 'p')
    endif
    writefile([], target)
  endif
  expanded[dir] = true
  Refresh()
enddef

export def Rename(): void
  const item = CurrentEntry()
  if empty(item) || item.path == root_dir
    return
  endif
  const next = input('Rename to: ', item.path, 'file')
  if next == '' || next == item.path
    return
  endif
  rename(item.path, next)
  Refresh()
enddef

export def Remove(): void
  const item = CurrentEntry()
  if empty(item) || item.path == root_dir
    return
  endif
  const ans = confirm('Delete ' .. item.name .. '?', "&Yes\n&No", 2)
  if ans == 1
    delete(item.path, item.dir ? 'rf' : '')
    Refresh()
  endif
enddef

export def GrepHere(): void
  const dir = BaseDir()
  call roxxide#ui#grep#Open('', dir)
enddef

export def Close(): void
  const win = GetWin()
  if win != -1
    execute ':' .. string(win) .. 'close'
  endif
enddef

export def Toggle(): void
  const win = GetWin()
  if win != -1
    Close()
    return
  endif
  if root_dir == ''
    root_dir = getcwd()
  endif
  topleft vnew
  execute 'vertical resize ' .. string(width)
  exp_buf = bufnr('%')
  setlocal buftype=nofile bufhidden=wipe noswapfile nobuflisted nomodifiable
  setlocal nonumber norelativenumber signcolumn=no nowrap winfixwidth cursorline
  setlocal filetype=roxxide_explorer
  silent! file [Explorer]

  nnoremap <buffer> <silent> <CR> <cmd>call roxxide#ui#explorer#OpenEntry()<CR>
  nnoremap <buffer> <silent> l <cmd>call roxxide#ui#explorer#OpenEntry()<CR>
  nnoremap <buffer> <silent> o <cmd>call roxxide#ui#explorer#OpenEntry()<CR>
  nnoremap <buffer> <silent> h <cmd>call roxxide#ui#explorer#CollapseOrParent()<CR>
  nnoremap <buffer> <silent> - <cmd>call roxxide#ui#explorer#RootUp()<CR>
  nnoremap <buffer> <silent> cd <cmd>call roxxide#ui#explorer#SetRoot()<CR>
  nnoremap <buffer> <silent> a <cmd>call roxxide#ui#explorer#Create()<CR>
  nnoremap <buffer> <silent> r <cmd>call roxxide#ui#explorer#Rename()<CR>
  nnoremap <buffer> <silent> d <cmd>call roxxide#ui#explorer#Remove()<CR>
  nnoremap <buffer> <silent> H <cmd>call roxxide#ui#explorer#ToggleHidden()<CR>
  nnoremap <buffer> <silent> / <cmd>call roxxide#ui#explorer#GrepHere()<CR>
  nnoremap <buffer> <silent> g <cmd>call roxxide#ui#explorer#GrepHere()<CR>
  nnoremap <buffer> <silent> R <cmd>call roxxide#ui#explorer#Refresh()<CR>
  nnoremap <buffer> <silent> q <cmd>call roxxide#ui#explorer#Close()<CR>

  Refresh()
enddef
