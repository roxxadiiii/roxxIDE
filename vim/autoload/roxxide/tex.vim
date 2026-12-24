vim9script

var auto_compile = true
var compiling = false

def EngineCmd(file: string, dir: string): list<string>
  if executable('latexmk')
    return ['latexmk', '-pdf', '-interaction=nonstopmode', '-synctex=1', '-outdir=' .. dir, file]
  elseif executable('pdflatex')
    return ['pdflatex', '-interaction=nonstopmode', '-synctex=1', '-output-directory=' .. dir, file]
  elseif executable('xelatex')
    return ['xelatex', '-interaction=nonstopmode', '-synctex=1', '-output-directory=' .. dir, file]
  elseif executable('lualatex')
    return ['lualatex', '-interaction=nonstopmode', '-synctex=1', '-output-directory=' .. dir, file]
  endif
  return []
enddef

def PdfPath(file: string): string
  return fnamemodify(file, ':r') .. '.pdf'
enddef

export def View(): void
  const file = expand('%:p')
  const pdf = PdfPath(file)
  if !filereadable(pdf)
    echohl WarningMsg | echom 'pdf not found: ' .. pdf | echohl None
    return
  endif
  if !executable('zathura')
    echohl WarningMsg | echom 'zathura not found' | echohl None
    return
  endif
  const lnum = line('.')
  job_start(['zathura', '--synctex-forward', string(lnum) .. ':1:' .. file, pdf], {
    detach: 1,
  })
enddef

export def Compile(open_viewer: bool = false): void
  const file = expand('%:p')
  if file == ''
    return
  endif
  if compiling
    return
  endif
  const dir = fnamemodify(file, ':h')
  const cmd = EngineCmd(file, dir)
  if empty(cmd)
    echohl WarningMsg | echom 'no latex compiler found' | echohl None
    return
  endif
  compiling = true
  job_start(cmd, {
    exit_cb: (_job, status) => {
      compiling = false
      if status == 0
        echom 'tex compiled'
        if open_viewer
          View()
        endif
      else
        echohl WarningMsg | echom 'tex compile exited with ' .. string(status) | echohl None
      endif
    },
  })
enddef

export def ToggleAuto(): void
  auto_compile = !auto_compile
  echom 'tex auto-compile: ' .. (auto_compile ? 'on' : 'off')
enddef

def AttachBuf(): void
  nnoremap <buffer> <silent> <leader>xc <cmd>call roxxide#tex#Compile(true)<CR>
  nnoremap <buffer> <silent> <leader>xv <cmd>call roxxide#tex#View()<CR>
  nnoremap <buffer> <silent> <leader>xa <cmd>call roxxide#tex#ToggleAuto()<CR>
enddef

export def Setup(): void
  g:vimtex_view_method = 'zathura'
  g:vimtex_compiler_method = executable('latexmk') ? 'latexmk' : 'generic'
  g:vimtex_quickfix_mode = 0

  augroup RoxxideTex
    autocmd!
    autocmd FileType tex,plaintex AttachBuf()
    autocmd BufWritePost *.tex {
      if auto_compile
        Compile(false)
      endif
    }
  augroup END
enddef
