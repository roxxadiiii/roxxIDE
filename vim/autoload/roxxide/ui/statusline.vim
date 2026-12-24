vim9script

var git_branch = ''
var git_busy = false

def Palette(): dict<string>
  return get(g:, 'roxxide_palette', {
    bg: '#1a1b26',
    bg_alt: '#24283b',
    fg: '#c0caf5',
    muted: '#565f89',
    red: '#f7768e',
    orange: '#ff9e64',
    yellow: '#e0af68',
    green: '#9ece6a',
    cyan: '#7dcfff',
    blue: '#7aa2f7',
    purple: '#bb9af7',
  })
enddef

def Hi(group: string, fg: string, bg: string, attr: string = ''): void
  var cmd = 'highlight ' .. group
  if fg != ''
    cmd ..= ' guifg=' .. fg
  endif
  if bg != ''
    cmd ..= ' guibg=' .. bg
  else
    cmd ..= ' guibg=NONE ctermbg=NONE'
  endif
  if attr != ''
    cmd ..= ' gui=' .. attr .. ' cterm=' .. attr
  else
    cmd ..= ' gui=NONE cterm=NONE'
  endif
  execute cmd
enddef

export def ApplyHighlights(): void
  const p = Palette()
  Hi('RoxStBase', p.fg, '')
  Hi('RoxStMuted', p.muted, '')
  Hi('RoxStFile', p.fg, '', 'bold')
  Hi('RoxStGit', p.purple, '')
  Hi('RoxStFt', p.cyan, '')
  Hi('RoxStPos', p.blue, '', 'bold')
  Hi('RoxStErr', p.red, '')
  Hi('RoxStWarn', p.yellow, '')
  Hi('RoxStInfo', p.cyan, '')
  Hi('RoxStHint', p.green, '')

  Hi('RoxStModeN', p.bg, p.blue, 'bold')
  Hi('RoxStModeNCap', p.blue, '')
  Hi('RoxStModeI', p.bg, p.green, 'bold')
  Hi('RoxStModeICap', p.green, '')
  Hi('RoxStModeV', p.bg, p.purple, 'bold')
  Hi('RoxStModeVCap', p.purple, '')
  Hi('RoxStModeR', p.bg, p.red, 'bold')
  Hi('RoxStModeRCap', p.red, '')
  Hi('RoxStModeC', p.bg, p.orange, 'bold')
  Hi('RoxStModeCCap', p.orange, '')
enddef

def UpdateGitBranch(): void
  if git_busy || !executable('git')
    return
  endif
  git_busy = true
  var result = ''
  job_start(['git', 'rev-parse', '--abbrev-ref', 'HEAD'], {
    out_cb: (_ch, line) => {
      if result == ''
        result = trim(line)
      endif
    },
    exit_cb: (_job, status) => {
      git_busy = false
      const next = status == 0 ? result : ''
      if next != git_branch
        git_branch = next
        silent! execute 'redrawstatus'
      endif
    },
  })
enddef

def ModeInfo(): list<string>
  const m = mode()
  if m ==# 'i' || m ==# 'ic'
    return ['INSERT', 'RoxStModeI', 'RoxStModeICap']
  elseif m ==# 'v' || m ==# 'V' || m ==# "\<C-v>"
    return ['VISUAL', 'RoxStModeV', 'RoxStModeVCap']
  elseif m ==# 'R' || m ==# 'Rc' || m ==# 'Rv'
    return ['REPLACE', 'RoxStModeR', 'RoxStModeRCap']
  elseif m ==# 'c'
    return ['COMMAND', 'RoxStModeC', 'RoxStModeCCap']
  elseif m ==# 't'
    return ['TERM', 'RoxStModeC', 'RoxStModeCCap']
  endif
  return ['NORMAL', 'RoxStModeN', 'RoxStModeNCap']
enddef

def DiagSegment(): string
  if !exists('*lsp#lsp#ErrorCount')
    return ''
  endif
  try
    const counts = call('lsp#lsp#ErrorCount', [])
    const e = get(counts, 'Error', 0)
    const w = get(counts, 'Warn', 0)
    const i = get(counts, 'Info', 0)
    const h = get(counts, 'Hint', 0)
    var out = ''
    if e > 0
      out ..= '%#RoxStErr# ' .. roxxide#ui#icons#ErrorIcon() .. ' ' .. string(e)
    endif
    if w > 0
      out ..= '%#RoxStWarn# ' .. roxxide#ui#icons#WarnIcon() .. ' ' .. string(w)
    endif
    if i > 0
      out ..= '%#RoxStInfo# ' .. roxxide#ui#icons#InfoIcon() .. ' ' .. string(i)
    endif
    if h > 0
      out ..= '%#RoxStHint# ' .. roxxide#ui#icons#HintIcon() .. ' ' .. string(h)
    endif
    return out
  catch
    return ''
  endtry
enddef

export def Render(): string
  const ft = &filetype
  if ft == 'roxxide_dashboard'
    return '%#RoxStMuted# dashboard %=%#RoxStFt#vim ' .. string(v:version / 100) .. '.' .. string(v:version % 100) .. ' '
  endif
  if ft == 'roxxide_explorer'
    return '%#RoxStFt# explorer %=%#RoxStMuted#' .. fnamemodify(getcwd(), ':t') .. ' '
  endif

  const mi = ModeInfo()
  const cl = roxxide#ui#icons#CapLeft()
  const cr = roxxide#ui#icons#CapRight()
  const name = expand('%:t') != '' ? expand('%:t') : '[No Name]'
  const icon = roxxide#ui#icons#FileIcon(name)
  const mod = &modified ? ' ●' : (&readonly ? ' ' : '')
  const git = git_branch != '' ? '%#RoxStGit# ' .. roxxide#ui#icons#GitIcon() .. ' ' .. git_branch : ''
  const diag = DiagSegment()
  const ft_label = ft != '' ? ft : 'plain'

  return '%#' .. mi[2] .. '#' .. cl .. '%#' .. mi[1] .. '# ' .. mi[0] .. ' %#' .. mi[2] .. '#' .. cr
    .. '%#RoxStFile# ' .. icon .. ' ' .. name .. mod
    .. git
    .. diag
    .. '%#RoxStBase#%='
    .. '%#RoxStFt#' .. ft_label .. ' '
    .. '%#RoxStMuted#│ '
    .. '%#RoxStPos#%l:%c %p%% '
enddef

export def Setup(): void
  ApplyHighlights()
  set statusline=%!roxxide#ui#statusline#Render()
  augroup RoxxideStatusline
    autocmd!
    autocmd VimEnter,BufEnter,FocusGained,DirChanged * call timer_start(20, (_) => UpdateGitBranch())
  augroup END
enddef
