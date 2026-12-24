vim9script

var inline_enabled = true

def ApplyOpts(): void
  if !exists('*LspOptionsSet')
    return
  endif
  call('LspOptionsSet', [{
    showDiagWithVirtualText: inline_enabled,
    diagVirtualTextAlign: 'after',
    diagVirtualTextWrap: 'default',
    highlightDiagInline: true,
    showDiagInPopup: true,
    autoHighlightDiags: true,
    diagSignErrorText: roxxide#ui#icons#ErrorIcon(),
    diagSignWarningText: roxxide#ui#icons#WarnIcon(),
    diagSignInfoText: roxxide#ui#icons#InfoIcon(),
    diagSignHintText: roxxide#ui#icons#HintIcon(),
  }])
enddef

export def ToggleInline(): void
  inline_enabled = !inline_enabled
  ApplyOpts()
  echom 'inline diagnostics: ' .. (inline_enabled ? 'on' : 'off')
enddef

export def ShowCurrent(): void
  if exists(':LspDiag')
    execute 'LspDiag current'
  else
    echom 'lsp plugin not installed (:PackInstall)'
  endif
enddef

export def Prev(): void
  if exists(':LspDiag')
    execute 'LspDiag prev'
  endif
enddef

export def Next(): void
  if exists(':LspDiag')
    execute 'LspDiag next'
  endif
enddef

export def Setup(): void
  ApplyOpts()
  nnoremap <silent> <leader>le <cmd>call roxxide#diagnostics#ToggleInline()<CR>
  nnoremap <silent> <leader>ld <cmd>call roxxide#diagnostics#ShowCurrent()<CR>
  nnoremap <silent> [d <cmd>call roxxide#diagnostics#Prev()<CR>
  nnoremap <silent> ]d <cmd>call roxxide#diagnostics#Next()<CR>
enddef
