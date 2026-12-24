vim9script

export const themes: list<string> = [
  'tokyonight',
  'dracula',
  'rose-pine',
  'decay',
]

def StateFile(): string
  return g:roxxide_state .. '/theme'
enddef

def EnsureState(): void
  if !isdirectory(g:roxxide_state)
    mkdir(g:roxxide_state, 'p')
  endif
enddef

def StripBg(group: string): void
  if hlexists(group)
    silent! execute 'highlight ' .. group .. ' guibg=NONE ctermbg=NONE'
  endif
enddef

export def ApplyTransparency(): void
  const groups = [
    'Normal',
    'NormalNC',
    'NormalFloat',
    'NonText',
    'LineNr',
    'LineNrAbove',
    'LineNrBelow',
    'CursorLineNr',
    'SignColumn',
    'EndOfBuffer',
    'FoldColumn',
    'VertSplit',
    'StatusLine',
    'StatusLineNC',
    'TabLineFill',
    'LspErrorText',
    'LspWarningText',
    'LspInformationText',
    'LspHintText',
    'LspErrorVirtualText',
    'LspWarningVirtualText',
    'LspInformationVirtualText',
    'LspHintVirtualText',
    'RoxxideMuted',
  ]
  for grp in groups
    StripBg(grp)
  endfor
  call roxxide#ui#statusline#ApplyHighlights()
enddef

def SaveTheme(name: string): void
  EnsureState()
  writefile([name], StateFile())
enddef

def LoadTheme(): string
  const path = StateFile()
  if filereadable(path)
    const lines = readfile(path)
    if len(lines) > 0 && index(themes, trim(lines[0])) >= 0
      return trim(lines[0])
    endif
  endif
  return 'tokyonight'
enddef

export def Apply(name: string, save: bool = true): void
  try
    execute 'colorscheme ' .. name
    if save
      SaveTheme(name)
    endif
  catch
    echohl WarningMsg | echom 'colorscheme not found: ' .. name | echohl None
  endtry
enddef

export def Picker(): void
  const current = get(g:, 'colors_name', 'tokyonight')
  popup_menu(themes, {
    title: ' Colorscheme ',
    border: [],
    borderchars: ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
    borderhighlight: ['RoxxideBorder'],
    highlight: 'RoxxidePopup',
    padding: [0, 2, 0, 2],
    minwidth: 24,
    cursorline: 1,
    callback: (_id, idx) => {
      if idx > 0
        Apply(themes[idx - 1], true)
      else
        Apply(current, false)
      endif
    },
  })
enddef

export def Setup(): void
  augroup RoxxideTheme
    autocmd!
    autocmd ColorScheme * call roxxide#ui#theme#ApplyTransparency()
  augroup END
  Apply(LoadTheme(), false)
enddef
