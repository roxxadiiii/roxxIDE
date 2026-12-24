vim9script

highlight clear
if exists('syntax_on')
  syntax reset
endif

set background=dark
g:colors_name = 'dracula'

const p = {
  bg: '#282a36',
  bg_alt: '#21222c',
  bg_sel: '#44475a',
  fg: '#f8f8f2',
  fg_dim: '#e2e2dc',
  muted: '#6272a4',
  border: '#44475a',
  red: '#ff5555',
  orange: '#ffb86c',
  yellow: '#f1fa8c',
  green: '#50fa7b',
  cyan: '#8be9fd',
  blue: '#bd93f9',
  purple: '#ff79c6',
  teal: '#8be9fd',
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
Hi('CursorLineNr', p.yellow, '', 'bold')
Hi('LineNr', p.muted)
Hi('SignColumn', p.muted, p.bg)
Hi('VertSplit', p.border, p.bg)
Hi('EndOfBuffer', p.bg, p.bg)
Hi('NonText', p.border)
Hi('SpecialKey', p.muted)
Hi('Visual', '', p.bg_sel)
Hi('Search', p.bg, p.yellow)
Hi('IncSearch', p.bg, p.orange, 'bold')
Hi('MatchParen', p.green, p.bg_sel, 'bold')
Hi('Pmenu', p.fg, p.bg_alt)
Hi('PmenuSel', p.bg, p.blue, 'bold')
Hi('PmenuSbar', '', p.bg_alt)
Hi('PmenuThumb', '', p.border)
Hi('StatusLine', p.fg, p.bg_alt)
Hi('StatusLineNC', p.muted, p.bg)
Hi('TabLine', p.muted, p.bg_alt)
Hi('TabLineFill', p.muted, p.bg)
Hi('TabLineSel', p.blue, p.bg, 'bold')
Hi('Folded', p.muted, p.bg_alt)
Hi('FoldColumn', p.muted, p.bg)
Hi('Directory', p.cyan, '', 'bold')
Hi('Title', p.purple, '', 'bold')
Hi('ErrorMsg', p.red, '', 'bold')
Hi('WarningMsg', p.yellow, '', 'bold')
Hi('MoreMsg', p.green)
Hi('Question', p.cyan)
Hi('Conceal', p.muted)
Hi('Comment', p.muted, '', 'italic')
Hi('Constant', p.blue)
Hi('String', p.yellow)
Hi('Character', p.yellow)
Hi('Number', p.blue)
Hi('Boolean', p.blue)
Hi('Float', p.blue)
Hi('Identifier', p.fg)
Hi('Function', p.green)
Hi('Statement', p.purple)
Hi('Conditional', p.purple)
Hi('Repeat', p.purple)
Hi('Label', p.purple)
Hi('Operator', p.purple)
Hi('Keyword', p.purple, '', 'italic')
Hi('Exception', p.red)
Hi('PreProc', p.purple)
Hi('Include', p.purple)
Hi('Define', p.purple)
Hi('Macro', p.purple)
Hi('Type', p.cyan, '', 'italic')
Hi('StorageClass', p.purple)
Hi('Structure', p.cyan)
Hi('Special', p.purple)
Hi('SpecialChar', p.orange)
Hi('Delimiter', p.fg_dim)
Hi('Todo', p.bg, p.cyan, 'bold')
Hi('Error', p.red, '', 'bold')
Hi('Underlined', p.cyan, '', 'underline')
Hi('DiffAdd', p.green, '#294036')
Hi('DiffChange', p.orange, '#3a3730')
Hi('DiffDelete', p.red, '#42282d')
Hi('DiffText', p.cyan, '#33465a', 'bold')
Hi('LspErrorText', p.red)
Hi('LspWarningText', p.yellow)
Hi('LspInformationText', p.cyan)
Hi('LspHintText', p.green)
Hi('LspErrorVirtualText', p.red)
Hi('LspWarningVirtualText', p.yellow)
Hi('LspInformationVirtualText', p.cyan)
Hi('LspHintVirtualText', p.green)
Hi('LspDiagInlineError', '', '', 'undercurl', p.red)
Hi('LspDiagInlineWarning', '', '', 'undercurl', p.yellow)
Hi('LspDiagInlineInfo', '', '', 'undercurl', p.cyan)
Hi('LspDiagInlineHint', '', '', 'undercurl', p.green)
Hi('RoxxidePopup', p.fg, p.bg_alt)
Hi('RoxxideBorder', p.blue, p.bg_alt)
Hi('RoxxideAccent', p.blue, '', 'bold')
Hi('RoxxideMuted', p.muted)
