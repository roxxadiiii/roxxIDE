vim9script

var win_id = -1
var query = ''
var search_dir = ''
var results: list<dict<any>> = []
var selected = 0
var debounce_timer = -1
var active_job: any = v:null
var match_id = -1
const max_results = 200

def StopJob(): void
  if type(active_job) == v:t_job && job_status(active_job) == 'run'
    silent! job_stop(active_job)
  endif
  active_job = v:null
enddef

def Render(): void
  if win_id == -1
    return
  endif
  const total = len(results)
  const w = max([50, min([100, &columns - 10])])
  const header = '> ' .. query .. '▏'
  const sep = repeat('─', w - 2)
  var lines: list<string> = [header, sep]

  if match_id != -1
    silent! matchdelete(match_id, win_id)
    match_id = -1
  endif
  if total == 0
    add(lines, query == '' ? '  Type to search...' : '  No matches')
  else
    const show = min([total, 14])
    const start = max([0, min([selected - show + 1, total - show])])
    for i in range(start, start + show - 1)
      const r = results[i]
      const prefix = i == selected ? '▸ ' : '  '
      const label = printf('%s%s:%d  %s', prefix, r.short, r.lnum, r.text)
      add(lines, strpart(label, 0, w - 2))
    endfor
    const hl_line = selected - start + 3
    match_id = matchaddpos('PmenuSel', [[hl_line]], 10, -1, { window: win_id })
  endif

  popup_settext(win_id, lines)
  popup_setoptions(win_id, { title: printf(' Grep (%d) · %s ', total, fnamemodify(search_dir, ':t')) })
enddef

def ParseLine(line: string): dict<any>
  const m = matchlist(line, '^\([^:]\+\):\(\d\+\):\(\d\+\):\(.*\)$')
  if len(m) >= 5
    return {
      file: m[1],
      short: fnamemodify(m[1], ':.'),
      lnum: str2nr(m[2]),
      col: str2nr(m[3]),
      text: trim(m[4]),
    }
  endif
  const m2 = matchlist(line, '^\([^:]\+\):\(\d\+\):\(.*\)$')
  if len(m2) >= 4
    return {
      file: m2[1],
      short: fnamemodify(m2[1], ':.'),
      lnum: str2nr(m2[2]),
      col: 1,
      text: trim(m2[3]),
    }
  endif
  return {}
enddef

def RunSearch(): void
  StopJob()
  results = []
  selected = 0
  if query == ''
    Render()
    return
  endif
  var cmd: list<string> = []
  if executable('rg')
    cmd = ['rg', '--vimgrep', '--smart-case', '--hidden', '--glob', '!.git', '--', query, search_dir]
  else
    cmd = ['grep', '-rnI', '--exclude-dir=.git', '-i', '--', query, search_dir]
  endif
  active_job = job_start(cmd, {
    out_cb: (_ch, line) => {
      if len(results) >= max_results
        StopJob()
        return
      endif
      const item = ParseLine(line)
      if !empty(item)
        add(results, item)
      endif
    },
    exit_cb: (_job, _status) => {
      active_job = v:null
      Render()
    },
  })
enddef

def ScheduleSearch(): void
  if debounce_timer != -1
    timer_stop(debounce_timer)
  endif
  debounce_timer = timer_start(80, (_) => {
    debounce_timer = -1
    RunSearch()
  })
enddef

def Close(): void
  StopJob()
  if debounce_timer != -1
    timer_stop(debounce_timer)
    debounce_timer = -1
  endif
  if win_id != -1
    popup_close(win_id)
    win_id = -1
    match_id = -1
  endif
enddef

def JumpSelected(): void
  if selected >= 0 && selected < len(results)
    const r = results[selected]
    Close()
    execute 'edit ' .. fnameescape(r.file)
    call cursor(r.lnum, max([1, r.col]))
    normal! zz
  endif
enddef

def ToQuickfix(): void
  var qf: list<dict<any>> = []
  for r in results
    add(qf, { filename: r.file, lnum: r.lnum, col: r.col, text: r.text })
  endfor
  Close()
  setqflist(qf, 'r')
  copen
enddef

def Filter(_id: number, key: string): bool
  if key == "\<Esc>" || key == "\<C-c>"
    Close()
    return true
  elseif key == "\<CR>"
    JumpSelected()
    return true
  elseif key == "\<C-q>"
    ToQuickfix()
    return true
  elseif key == "\<C-j>" || key == "\<C-n>" || key == "\<Down>" || key == "\<Tab>"
    if len(results) > 0
      selected = (selected + 1) % len(results)
      Render()
    endif
    return true
  elseif key == "\<C-k>" || key == "\<C-p>" || key == "\<Up>" || key == "\<S-Tab>"
    if len(results) > 0
      selected = (selected - 1 + len(results)) % len(results)
      Render()
    endif
    return true
  elseif key == "\<BS>"
    if len(query) > 0
      query = strcharpart(query, 0, strchars(query) - 1)
      Render()
      ScheduleSearch()
    endif
    return true
  elseif key == "\<C-u>"
    query = ''
    Render()
    ScheduleSearch()
    return true
  elseif key == "\<C-w>"
    query = substitute(query, '\S\+\s*$', '', '')
    Render()
    ScheduleSearch()
    return true
  elseif strchars(key) == 1 && char2nr(key) >= 32
    query ..= key
    Render()
    ScheduleSearch()
    return true
  endif
  return true
enddef

export def Open(initial: string = '', dir: string = ''): void
  Close()
  query = initial
  search_dir = dir != '' ? dir : getcwd()
  results = []
  selected = 0
  const w = max([50, min([100, &columns - 10])])
  win_id = popup_create([], {
    line: 'cursor',
    pos: 'center',
    fixed: 1,
    minwidth: w,
    maxwidth: w,
    minheight: 16,
    maxheight: 16,
    border: [],
    borderchars: ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
    borderhighlight: ['RoxxideBorder'],
    highlight: 'RoxxidePopup',
    padding: [0, 1, 0, 1],
    mapping: 0,
    filter: Filter,
  })
  call popup_move(win_id, { line: max([2, (&lines - 18) / 2]), col: max([2, (&columns - w) / 2]) })
  Render()
  if query != ''
    RunSearch()
  endif
enddef
