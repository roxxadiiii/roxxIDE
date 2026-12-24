vim9script

def UseNerd(): bool
  return get(g:, 'roxxide_nerd', 1) == 1
enddef

const nerd_ext = {
  lua: '',
  vim: '',
  py: '',
  js: '',
  ts: '',
  jsx: '',
  tsx: '',
  json: '',
  html: '',
  css: '',
  scss: '',
  less: '',
  md: '',
  tex: '󰙩',
  sh: '',
  bash: '',
  zsh: '',
  yaml: '',
  yml: '',
  toml: '',
  txt: '󰈙',
  pdf: '',
  png: '',
  jpg: '',
  svg: '󰜡',
  git: '',
}

export def FileIcon(name: string): string
  if !UseNerd()
    return '*'
  endif
  const ext = tolower(fnamemodify(name, ':e'))
  return get(nerd_ext, ext, '󰈔')
enddef

export def DirIcon(open: bool): string
  if !UseNerd()
    return open ? 'v' : '>'
  endif
  return open ? '' : ''
enddef

export def GitIcon(): string
  return UseNerd() ? '' : 'git:'
enddef

export def CapLeft(): string
  return UseNerd() ? '' : ''
enddef

export def CapRight(): string
  return UseNerd() ? '' : ''
enddef

export def ErrorIcon(): string
  return UseNerd() ? '' : 'E:'
enddef

export def WarnIcon(): string
  return UseNerd() ? '' : 'W:'
enddef

export def InfoIcon(): string
  return UseNerd() ? '' : 'I:'
enddef

export def HintIcon(): string
  return UseNerd() ? '󰌵' : 'H:'
enddef

export def SwatchGlyph(): string
  return UseNerd() ? '󱓻 ' : '■ '
enddef
