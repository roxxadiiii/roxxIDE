vim9script

highlight clear
if exists('syntax_on')
  syntax reset
endif

set background=dark
g:colors_name = 'decay'

const p = {
  bg: '#101419',
  bg_alt: '#15191f',
  bg_sel: '#1c2128',
  fg: '#b6beca',
  fg_dim: '#8f98a6',
  muted: '#485263',
  border: '#242a33',
  red: '#e05f65',
  orange: '#f1cf8a',
  yellow: '#f1cf8a',
  green: '#78dba9',
  cyan: '#74bee9',
  blue: '#70a5eb',
  purple: '#c68aee',
  teal: '#74bee9',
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
Hi('CursorLineNr', p.green, '', 'bold')
Hi('LineNr', p.muted)
Hi('SignColumn', p.muted, p.bg)
Hi('VertSplit', p.border, p.bg)
Hi('EndOfBuffer', p.bg, p.bg)
Hi('NonText', p.border)
Hi('SpecialKey', p.muted)
Hi('Visual', '', p.border)
Hi('Search', p.bg, p.yellow)
Hi('IncSearch', p.bg, p.green, 'bold')
Hi('MatchParen', p.green, p.bg_sel, 'bold')
Hi('Pmenu', p.fg, p.bg_alt)
Hi('PmenuSel', p.bg, p.green, 'bold')
Hi('PmenuSbar', '', p.bg_alt)
Hi('PmenuThumb', '', p.border)
Hi('StatusLine', p.fg, p.bg_alt)
Hi('StatusLineNC', p.muted, p.bg)
Hi('TabLine', p.muted, p.bg_alt)
Hi('TabLineFill', p.muted, p.bg)
Hi('TabLineSel', p.green, p.bg, 'bold')
Hi('Folded', p.muted, p.bg_alt)
Hi('FoldColumn', p.muted, p.bg)
Hi('Directory', p.blue, '', 'bold')
Hi('Title', p.green, '', 'bold')
Hi('ErrorMsg', p.red, '', 'bold')
Hi('WarningMsg', p.yellow, '', 'bold')
Hi('MoreMsg', p.green)
Hi('Question', p.cyan)
Hi('Conceal', p.muted)
Hi('Comment', p.muted, '', 'italic')
Hi('Constant', p.yellow)
Hi('String', p.green)
Hi('Character', p.green)
Hi('Number', p.yellow)
Hi('Boolean', p.orange)
Hi('Float', p.yellow)
Hi('Identifier', p.red)
Hi('Function', p.blue)
Hi('Statement', p.purple)
Hi('Conditional', p.purple)
Hi('Repeat', p.purple)
Hi('Label', p.blue)
Hi('Operator', p.cyan)
Hi('Keyword', p.purple, '', 'italic')
Hi('Exception', p.red)
Hi('PreProc', p.cyan)
Hi('Include', p.purple)
Hi('Define', p.purple)
Hi('Macro', p.cyan)
Hi('Type', p.yellow)
Hi('StorageClass', p.purple)
Hi('Structure', p.yellow)
Hi('Special', p.cyan)
Hi('SpecialChar', p.orange)
Hi('Delimiter', p.fg_dim)
Hi('Todo', p.bg, p.yellow, 'bold')
Hi('Error', p.red, '', 'bold')
Hi('Underlined', p.cyan, '', 'underline')
Hi('DiffAdd', p.green, '#1b2b27')
Hi('DiffChange', p.yellow, '#28271e')
Hi('DiffDelete', p.red, '#2d1c1f')
Hi('DiffText', p.blue, '#1e2c3d', 'bold')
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
Hi('RoxxideBorder', p.green, p.bg_alt)
Hi('RoxxideAccent', p.green, '', 'bold')
Hi('RoxxideMuted', p.muted)
