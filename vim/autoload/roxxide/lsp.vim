vim9script

const server_defs: list<dict<any>> = [
  { name: 'pyright', filetype: ['python'], path: 'pyright-langserver', args: ['--stdio'] },
  { name: 'texlab', filetype: ['tex', 'plaintex', 'bib'], path: 'texlab', args: [] },
  { name: 'marksman', filetype: ['markdown'], path: 'marksman', args: ['server'] },
  { name: 'bashls', filetype: ['sh', 'bash', 'zsh'], path: 'bash-language-server', args: ['start'] },
  { name: 'lua_ls', filetype: ['lua'], path: 'lua-language-server', args: [] },
  { name: 'cssls', filetype: ['css', 'scss', 'less'], path: 'vscode-css-language-server', args: ['--stdio'] },
]

def RegisterServers(): void
  if !exists('*LspAddServer')
    return
  endif
  var active: list<dict<any>> = []
  for srv in server_defs
    if executable(srv.path)
      add(active, {
        name: srv.name,
        filetype: srv.filetype,
        path: exepath(srv.path),
        args: srv.args,
      })
    endif
  endfor
  if !empty(active)
    call('LspAddServer', [active])
  endif
enddef

def ConfigureOpts(): void
  if !exists('*LspOptionsSet')
    return
  endif
  call('LspOptionsSet', [{
    autoComplete: true,
    completionTextEdit: true,
    condensedCompletionMenu: true,
    showSignature: true,
    semanticHighlight: true,
    showInlayHints: false,
    autoHighlightDiags: true,
    showDiagInPopup: true,
    showDiagWithVirtualText: true,
    diagVirtualTextAlign: 'after',
  }])
enddef

def OnAttach(): void
  nnoremap <buffer> <silent> gd <cmd>LspGotoDefinition<CR>
  nnoremap <buffer> <silent> gD <cmd>LspGotoDeclaration<CR>
  nnoremap <buffer> <silent> gr <cmd>LspShowReferences<CR>
  nnoremap <buffer> <silent> gi <cmd>LspGotoImpl<CR>
  nnoremap <buffer> <silent> K <cmd>LspHover<CR>
  nnoremap <buffer> <silent> <leader>rn <cmd>LspRename<CR>
  nnoremap <buffer> <silent> <leader>ca <cmd>LspCodeAction<CR>
  xnoremap <buffer> <silent> <leader>ca <cmd>LspCodeAction<CR>
  inoremap <buffer> <C-Space> <C-x><C-o>
enddef

export def InstallServers(): void
  if !executable('npm')
    echohl WarningMsg | echom 'npm not found; install language servers via your package manager' | echohl None
    return
  endif
  echom 'installing npm language servers and prettier...'
  job_start(['npm', 'install', '-g', 'pyright', 'bash-language-server', 'vscode-langservers-extracted', 'prettier'], {
    exit_cb: (_job, status) => {
      if status == 0
        echom 'npm lsp tools installed (also install texlab, marksman, lua-language-server via pacman/system pkg)'
      else
        echohl WarningMsg | echom 'npm install exited with ' .. string(status) | echohl None
      endif
    },
  })
enddef

export def Status(): void
  var lines: list<string> = []
  for srv in server_defs
    add(lines, (executable(srv.path) ? '[ok] ' : '[--] ') .. srv.name .. ' (' .. srv.path .. ')')
  endfor
  add(lines, (executable('prettier') ? '[ok] ' : '[--] ') .. 'prettier (prettier)')
  popup_menu(lines, {
    title: ' LSP & Formatter Status ',
    border: [],
    borderchars: ['─', '│', '─', '│', '╭', '╮', '╯', '╰'],
    borderhighlight: ['RoxxideBorder'],
    highlight: 'RoxxidePopup',
    padding: [0, 2, 0, 2],
    cursorline: 1,
  })
enddef

export def Setup(): void
  ConfigureOpts()
  RegisterServers()
  command! LspInstall call roxxide#lsp#InstallServers()
  command! LspStatus call roxxide#lsp#Status()
  nnoremap <silent> <leader>lm <cmd>LspStatus<CR>
  augroup RoxxideLsp
    autocmd!
    autocmd User LspAttached call OnAttach()
  augroup END
enddef
