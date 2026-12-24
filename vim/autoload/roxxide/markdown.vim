vim9script

var render_enabled = true

def ApplyHighlights(): void
  const p = get(g:, 'roxxide_palette', {
    red: '#f7768e',
    orange: '#ff9e64',
    yellow: '#e0af68',
    green: '#9ece6a',
    cyan: '#7dcfff',
    blue: '#7aa2f7',
    purple: '#bb9af7',
    muted: '#565f89',
    bg_alt: '#24283b',
  })
  execute printf('highlight RoxMdH1 guifg=%s gui=bold cterm=bold', p.purple)
  execute printf('highlight RoxMdH2 guifg=%s gui=bold cterm=bold', p.blue)
  execute printf('highlight RoxMdH3 guifg=%s gui=bold cterm=bold', p.cyan)
  execute printf('highlight RoxMdH4 guifg=%s gui=bold cterm=bold', p.green)
  execute printf('highlight RoxMdH5 guifg=%s gui=bold cterm=bold', p.yellow)
  execute printf('highlight RoxMdH6 guifg=%s gui=bold cterm=bold', p.orange)
  execute printf('highlight RoxMdCode guifg=%s guibg=%s', p.green, p.bg_alt)
  execute printf('highlight RoxMdQuote guifg=%s gui=italic cterm=italic', p.muted)
  execute printf('highlight RoxMdCheckTodo guifg=%s gui=bold cterm=bold', p.orange)
  execute printf('highlight RoxMdCheckDone guifg=%s gui=bold cterm=bold', p.green)
  execute printf('highlight RoxMdRule guifg=%s', p.muted)
  execute printf('highlight RoxMdCallout guifg=%s gui=bold cterm=bold', p.cyan)
enddef

def ApplyBuffer(): void
  if !render_enabled
    setlocal conceallevel=0
    silent! call clearmatches()
    return
  endif
  ApplyHighlights()
  setlocal conceallevel=2
  setlocal concealcursor=nc
  silent! call clearmatches()
  call matchadd('RoxMdH1', '^# .*')
  call matchadd('RoxMdH2', '^## .*')
  call matchadd('RoxMdH3', '^### .*')
  call matchadd('RoxMdH4', '^#### .*')
  call matchadd('RoxMdH5', '^##### .*')
  call matchadd('RoxMdH6', '^###### .*')
  call matchadd('RoxMdQuote', '^>.*')
  call matchadd('RoxMdRule', '^---\+\s*$')
  call matchadd('RoxMdCheckTodo', '- \[ \]')
  call matchadd('RoxMdCheckDone', '- \[[xX]\]')
  call matchadd('RoxMdCallout', '\[!\(NOTE\|TIP\|IMPORTANT\|WARNING\|CAUTION\)\]')
  call matchadd('RoxMdCode', '`[^`]\+`')
enddef

export def Toggle(): void
  render_enabled = !render_enabled
  ApplyBuffer()
  echom 'markdown render: ' .. (render_enabled ? 'on' : 'off')
enddef

def AttachBuf(): void
  nnoremap <buffer> <silent> <leader>mr <cmd>call roxxide#markdown#Toggle()<CR>
  ApplyBuffer()
enddef

export def Setup(): void
  augroup RoxxideMarkdown
    autocmd!
    autocmd FileType markdown AttachBuf()
    autocmd ColorScheme * {
      if &filetype == 'markdown' && render_enabled
        ApplyHighlights()
      endif
    }
  augroup END
enddef
