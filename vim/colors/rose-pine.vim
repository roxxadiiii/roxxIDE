vim9script

highlight clear
if exists('syntax_on')
  syntax reset
endif

set background=dark
g:colors_name = 'rose-pine'

const p = {
  bg: '#191724',
  bg_alt: '#1f1d2e',
  bg_sel: '#26233a',
  fg: '#e0def4',
  fg_dim: '#908caa',
  muted: '#6e6a86',
  border: '#403d52',
  red: '#eb6f92',
  orange: '#ea9a97',
  yellow: '#f6c177',
  green: '#31748f',
  cyan: '#9ccfd8',
  blue: '#c4a7e7',
  purple: '#ebbcba',
  teal: '#9ccfd8',
}

g:roxxide_palette = p

def Hi(group: string, fg: string = '', bg: string = '', attr: string = '', sp: string = ''): void
  var cmd = 'highlight ' .. group
  if fg != ''
    cmd ..= ' guifg=' .. fg
  endif
  if bg != ''
    cmd ..= ' guibg=' .. bg
  endif
  if attr != ''
    cmd ..= ' gui=' .. attr .. ' cterm=' .. attr
  else
    cmd ..= ' gui=NONE cterm=NONE'
  endif
  if sp != ''
    cmd ..= ' guisp=' .. sp
  endif
  execute cmd
enddef

Hi('Normal', p.fg, p.bg)
Hi('NormalFloat', p.fg, p.bg_alt)
Hi('CursorLine', '', p.bg_sel)
Hi('CursorLineNr', p.fg, '', 'bold')
Hi('LineNr', p.muted)
Hi('SignColumn', p.muted, p.bg)
Hi('VertSplit', p.border, p.bg)
Hi('EndOfBuffer', p.bg, p.bg)
Hi('NonText', p.border)
Hi('SpecialKey', p.muted)
Hi('Visual', '', p.border)
Hi('Search', p.bg, p.yellow)
Hi('IncSearch', p.bg, p.purple, 'bold')
Hi('MatchParen', p.red, p.bg_sel, 'bold')
Hi('Pmenu', p.fg_dim, p.bg_alt)
Hi('PmenuSel', p.fg, p.border, 'bold')
Hi('PmenuSbar', '', p.bg_alt)
Hi('PmenuThumb', '', p.muted)
Hi('StatusLine', p.fg, p.bg_alt)
Hi('StatusLineNC', p.muted, p.bg)
Hi('TabLine', p.muted, p.bg_alt)
Hi('TabLineFill', p.muted, p.bg)
Hi('TabLineSel', p.purple, p.bg, 'bold')
Hi('Folded', p.muted, p.bg_alt)
Hi('FoldColumn', p.muted, p.bg)
Hi('Directory', p.cyan, '', 'bold')
Hi('Title', p.blue, '', 'bold')
Hi('ErrorMsg', p.red, '', 'bold')
Hi('WarningMsg', p.yellow, '', 'bold')
Hi('MoreMsg', p.cyan)
Hi('Question', p.yellow)
Hi('Conceal', p.muted)
Hi('Comment', p.muted, '', 'italic')
Hi('Constant', p.yellow)
Hi('String', p.yellow)
Hi('Character', p.yellow)
Hi('Number', p.yellow)
Hi('Boolean', p.purple)
Hi('Float', p.yellow)
Hi('Identifier', p.fg)
Hi('Function', p.purple)
Hi('Statement', p.green)
Hi('Conditional', p.green)
Hi('Repeat', p.green)
Hi('Label', p.green)
Hi('Operator', p.fg_dim)
Hi('Keyword', p.green, '', 'italic')
Hi('Exception', p.green)
Hi('PreProc', p.blue)
Hi('Include', p.green)
Hi('Define', p.blue)
Hi('Macro', p.blue)
Hi('Type', p.cyan)
Hi('StorageClass', p.green)
Hi('Structure', p.cyan)
Hi('Special', p.red)
Hi('SpecialChar', p.purple)
Hi('Delimiter', p.fg_dim)
Hi('Todo', p.bg, p.purple, 'bold')
Hi('Error', p.red, '', 'bold')
Hi('Underlined', p.blue, '', 'underline')
Hi('DiffAdd', p.cyan, '#21313a')
Hi('DiffChange', p.purple, '#2d2638')
Hi('DiffDelete', p.red, '#36212c')
Hi('DiffText', p.yellow, '#3d332d', 'bold')
Hi('LspErrorText', p.red)
Hi('LspWarningText', p.yellow)
Hi('LspInformationText', p.cyan)
Hi('LspHintText', p.blue)
Hi('LspErrorVirtualText', p.red)
Hi('LspWarningVirtualText', p.yellow)
Hi('LspInformationVirtualText', p.cyan)
Hi('LspHintVirtualText', p.blue)
Hi('LspDiagInlineError', '', '', 'undercurl', p.red)
Hi('LspDiagInlineWarning', '', '', 'undercurl', p.yellow)
Hi('LspDiagInlineInfo', '', '', 'undercurl', p.cyan)
Hi('LspDiagInlineHint', '', '', 'undercurl', p.blue)
Hi('RoxxidePopup', p.fg, p.bg_alt)
Hi('RoxxideBorder', p.blue, p.bg_alt)
Hi('RoxxideAccent', p.purple, '', 'bold')
Hi('RoxxideMuted', p.muted)
