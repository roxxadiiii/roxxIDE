vim9script

var enabled = true
var defined_groups: dict<bool> = {}
const color_fts = ['css', 'scss', 'less', 'html', 'svg']

def EnsurePropType(hex: string): string
  const name = 'RoxColor_' .. hex[1 :]
  if !has_key(defined_groups, name)
    defined_groups[name] = true
    execute printf('highlight %s guifg=%s guibg=NONE ctermbg=NONE', name, hex)
    if empty(prop_type_get(name))
      prop_type_add(name, { highlight: name, priority: 100 })
    endif
  endif
  return name
enddef

def Clamp(v: number, lo: number, hi: number): number
  return max([lo, min([hi, v])])
enddef

def RgbToHex(r: number, g: number, b: number): string
  return printf('#%02x%02x%02x', Clamp(r, 0, 255), Clamp(g, 0, 255), Clamp(b, 0, 255))
enddef

def HslToRgb(h: float, s: float, l: float): list<number>
  const c = (1.0 - abs(2.0 * l - 1.0)) * s
  const hh = fmod(h, 360.0) / 60.0
  const x = c * (1.0 - abs(fmod(hh, 2.0) - 1.0))
  var r1 = 0.0
  var g1 = 0.0
  var b1 = 0.0
  if hh < 1.0
    r1 = c
    g1 = x
  elseif hh < 2.0
    r1 = x
    g1 = c
  elseif hh < 3.0
    g1 = c
    b1 = x
  elseif hh < 4.0
    g1 = x
    b1 = c
  elseif hh < 5.0
    r1 = x
    b1 = c
  else
    r1 = c
    b1 = x
  endif
  const m = l - c / 2.0
  return [
    float2nr(round((r1 + m) * 255.0)),
    float2nr(round((g1 + m) * 255.0)),
    float2nr(round((b1 + m) * 255.0)),
  ]
enddef

def RgbToHsl(r: number, g: number, b: number): list<number>
  const rf = r / 255.0
  const gf = g / 255.0
  const bf = b / 255.0
  const hi = max([rf, gf, bf])
  const lo = min([rf, gf, bf])
  const d = hi - lo
  const l = (hi + lo) / 2.0
  var h = 0.0
  var s = 0.0
  if d > 0.0001
    s = d / (1.0 - abs(2.0 * l - 1.0))
    if hi == rf
      h = 60.0 * fmod((gf - bf) / d + 6.0, 6.0)
    elseif hi == gf
      h = 60.0 * ((bf - rf) / d + 2.0)
    else
      h = 60.0 * ((rf - gf) / d + 4.0)
    endif
  endif
  return [float2nr(round(h)), float2nr(round(s * 100.0)), float2nr(round(l * 100.0))]
enddef

def NormalizeHex(raw: string): string
  if raw =~# '^#\x\{3}$'
    return '#' .. raw[1] .. raw[1] .. raw[2] .. raw[2] .. raw[3] .. raw[3]
  elseif raw =~# '^#\x\{6}$' || raw =~# '^#\x\{8}$'
    return tolower(raw[0 : 6])
  endif
  return ''
enddef

def ClearBuf(bufnr: number): void
  for name in keys(defined_groups)
    silent! prop_remove({ bufnr: bufnr, type: name, all: true })
  endfor
enddef

export def Refresh(bufnr: number = -1): void
  const b = bufnr == -1 ? bufnr('%') : bufnr
  if !bufexists(b)
    return
  endif
  ClearBuf(b)
  if !enabled
    return
  endif
  const glyph = roxxide#ui#icons#SwatchGlyph()
  const lines = getbufline(b, 1, '$')
  const patterns = [
    { pat: '#\x\{8}\>\|#\x\{6}\>\|#\x\{3}\>', kind: 'hex' },
    { pat: 'rgba\?(\s*\d\+\s*,\s*\d\+\s*,\s*\d\+[^)]*)', kind: 'rgb' },
    { pat: 'hsla\?(\s*\d\+\s*,\s*\d\+%\s*,\s*\d\+%[^)]*)', kind: 'hsl' },
  ]
  for i in range(len(lines))
    const lnum = i + 1
    const text = lines[i]
    for spec in patterns
      var start = 0
      while true
        const pos = matchstrpos(text, spec.pat, start)
        if pos[1] == -1
          break
        endif
        const token = pos[0]
        var hex = ''
        if spec.kind == 'hex'
          hex = NormalizeHex(token)
        elseif spec.kind == 'rgb'
          const m = matchlist(token, '(\s*\(\d\+\)\s*,\s*\(\d\+\)\s*,\s*\(\d\+\)')
          if len(m) >= 4
            hex = RgbToHex(str2nr(m[1]), str2nr(m[2]), str2nr(m[3]))
          endif
        elseif spec.kind == 'hsl'
          const m = matchlist(token, '(\s*\(\d\+\)\s*,\s*\(\d\+\)%\s*,\s*\(\d\+\)%')
          if len(m) >= 4
            const rgb = HslToRgb(str2float(m[1]), str2float(m[2]) / 100.0, str2float(m[3]) / 100.0)
            hex = RgbToHex(rgb[0], rgb[1], rgb[2])
          endif
        endif
        if hex != ''
          const ptype = EnsurePropType(hex)
          prop_add(lnum, pos[1] + 1, { bufnr: b, type: ptype, text: glyph })
        endif
        start = pos[2]
      endwhile
    endfor
  endfor
enddef

export def Toggle(): void
  enabled = !enabled
  Refresh()
  echom 'color swatches: ' .. (enabled ? 'on' : 'off')
enddef

export def ConvertAtCursor(): void
  const line = getline('.')
  const col_idx = col('.') - 1
  const pat = '#\x\{6}\>\|#\x\{3}\>\|rgb(\s*\d\+\s*,\s*\d\+\s*,\s*\d\+\s*)\|hsl(\s*\d\+\s*,\s*\d\+%\s*,\s*\d\+%\s*)'
  var start = 0
  var found: list<any> = []
  while true
    const pos = matchstrpos(line, pat, start)
    if pos[1] == -1
      break
    endif
    if col_idx >= pos[1] && col_idx <= pos[2]
      found = pos
      break
    endif
    start = pos[2]
  endwhile
  if empty(found)
    echom 'no color token under cursor'
    return
  endif
  const token = found[0]
  var rgb = [0, 0, 0]
  if token[0] == '#'
    const hex = NormalizeHex(token)
    rgb = [str2nr(hex[1 : 2], 16), str2nr(hex[3 : 4], 16), str2nr(hex[5 : 6], 16)]
  elseif token =~# '^rgb'
    const m = matchlist(token, '(\s*\(\d\+\)\s*,\s*\(\d\+\)\s*,\s*\(\d\+\)')
    rgb = [str2nr(m[1]), str2nr(m[2]), str2nr(m[3])]
  elseif token =~# '^hsl'
    const m = matchlist(token, '(\s*\(\d\+\)\s*,\s*\(\d\+\)%\s*,\s*\(\d\+\)%')
    rgb = HslToRgb(str2float(m[1]), str2float(m[2]) / 100.0, str2float(m[3]) / 100.0)
  endif
  const hsl = RgbToHsl(rgb[0], rgb[1], rgb[2])
  const choices = [
    RgbToHex(rgb[0], rgb[1], rgb[2]),
    printf('rgb(%d, %d, %d)', rgb[0], rgb[1], rgb[2]),
    printf('hsl(%d, %d%%, %d%%)', hsl[0], hsl[1], hsl[2]),
  ]
  const lnum = line('.')
  const c1 = found[1]
  const c2 = found[2]
  popup_menu(choices, {
    title: ' Color Format ',
    border: [],
    borderchars: ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
    borderhighlight: ['RoxxideBorder'],
    highlight: 'RoxxidePopup',
    padding: [0, 1, 0, 1],
    cursorline: 1,
    callback: (_id, idx) => {
      if idx > 0
        const cur = getline(lnum)
        const head = c1 > 0 ? cur[0 : c1 - 1] : ''
        const updated = head .. choices[idx - 1] .. cur[c2 :]
        setline(lnum, updated)
        Refresh()
      endif
    },
  })
enddef

export def Setup(): void
  nnoremap <silent> <leader>lc <cmd>call roxxide#colors#Toggle()<CR>
  nnoremap <silent> <leader>lp <cmd>call roxxide#colors#ConvertAtCursor()<CR>
  augroup RoxxideColors
    autocmd!
    autocmd BufEnter,BufWritePost,TextChanged,TextChangedI * {
      if index(color_fts, &filetype) >= 0
        Refresh()
      endif
    }
  augroup END
enddef
