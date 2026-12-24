vim9script

highlight clear
if exists('syntax_on')
  syntax reset
endif

set background=dark
g:colors_name = 'tokyonight'

const p = {
  bg: '#1a1b26',
  bg_alt: '#24283b',
  bg_sel: '#283457',
  fg: '#c0caf5',
  fg_dim: '#a9b1d6',
  muted: '#565f89',
  border: '#3b4261',
  red: '#f7768e',
  orange: '#ff9e64',
  yellow: '#e0af68',
  green: '#9ece6a',
  cyan: '#7dcfff',
  blue: '#7aa2f7',
  purple: '#bb9af7',
  teal: '#1abc9c',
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
Hi('CursorLine', '', p.bg_alt)
Hi('CursorLineNr', p.orange, '', 'bold')
Hi('LineNr', p.border)
Hi('SignColumn', p.muted, p.bg)
Hi('VertSplit', p.border, p.bg)
Hi('EndOfBuffer', p.bg, p.bg)
Hi('NonText', p.border)
Hi('SpecialKey', p.muted)
Hi('Visual', '', p.bg_sel)
Hi('Search', p.bg, p.yellow)
Hi('IncSearch', p.bg, p.orange, 'bold')
Hi('MatchParen', p.orange, p.bg_sel, 'bold')
Hi('Pmenu', p.fg_dim, p.bg_alt)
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
Hi('Directory', p.blue, '', 'bold')
Hi('Title', p.purple, '', 'bold')
Hi('ErrorMsg', p.red, '', 'bold')
Hi('WarningMsg', p.yellow, '', 'bold')
Hi('MoreMsg', p.green)
Hi('Question', p.cyan)
Hi('Conceal', p.muted)
Hi('Comment', p.muted, '', 'italic')
Hi('Constant', p.orange)
Hi('String', p.green)
Hi('Character', p.green)
Hi('Number', p.orange)
Hi('Boolean', p.orange)
Hi('Float', p.orange)
Hi('Identifier', p.purple)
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
Hi('Type', p.cyan)
Hi('StorageClass', p.purple)
Hi('Structure', p.cyan)
Hi('Special', p.cyan)
Hi('SpecialChar', p.orange)
Hi('Delimiter', p.fg_dim)
Hi('Todo', p.bg, p.yellow, 'bold')
Hi('Error', p.red, '', 'bold')
Hi('Underlined', p.cyan, '', 'underline')
Hi('DiffAdd', p.green, '#20303b')
Hi('DiffChange', p.yellow, '#2c2f3a')
Hi('DiffDelete', p.red, '#37222c')
Hi('DiffText', p.blue, '#394b70', 'bold')
Hi('LspErrorText', p.red)
Hi('LspWarningText', p.yellow)
Hi('LspInformationText', p.cyan)
Hi('LspHintText', p.teal)
Hi('LspErrorVirtualText', p.red)
Hi('LspWarningVirtualText', p.yellow)
Hi('LspInformationVirtualText', p.cyan)
Hi('LspHintVirtualText', p.teal)
Hi('LspDiagInlineError', '', '', 'undercurl', p.red)
Hi('LspDiagInlineWarning', '', '', 'undercurl', p.yellow)
Hi('LspDiagInlineInfo', '', '', 'undercurl', p.cyan)
Hi('LspDiagInlineHint', '', '', 'undercurl', p.teal)
Hi('RoxxidePopup', p.fg, p.bg_alt)
Hi('RoxxideBorder', p.blue, p.bg_alt)
Hi('RoxxideAccent', p.blue, '', 'bold')
Hi('RoxxideMuted', p.muted)
