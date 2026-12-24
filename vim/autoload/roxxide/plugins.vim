vim9script

export const specs: list<dict<string>> = [
  { name: 'lsp', url: 'https://github.com/yegappan/lsp.git' },
  { name: 'vimtex', url: 'https://github.com/lervag/vimtex.git' },
]

def PackDir(): string
  return g:roxxide_root .. '/pack/roxxide/start'
enddef

def EnsureDir(): void
  const dir = PackDir()
  if !isdirectory(dir)
    mkdir(dir, 'p')
  endif
enddef

def RunGit(args: list<string>, label: string): void
  if !executable('git')
    echohl ErrorMsg | echom 'git is required for package management' | echohl None
    return
  endif
  job_start(args, {
    out_cb: (_ch, msg) => {
      if msg != ''
        echom label .. ': ' .. msg
      endif
    },
    err_cb: (_ch, msg) => {
      if msg != ''
        echom label .. ': ' .. msg
      endif
    },
    exit_cb: (_job, status) => {
      if status == 0
        echom label .. ' done'
        silent! packloadall!
        silent! execute 'helptags ALL'
      else
        echohl WarningMsg | echom label .. ' exited with ' .. string(status) | echohl None
      endif
    },
  })
enddef

export def Install(): void
  EnsureDir()
  const base = PackDir()
  for spec in specs
    const target = base .. '/' .. spec.name
    if !isdirectory(target)
      RunGit(['git', 'clone', '--depth', '1', spec.url, target], 'install ' .. spec.name)
    endif
  endfor
enddef

export def Update(): void
  EnsureDir()
  const base = PackDir()
  for spec in specs
    const target = base .. '/' .. spec.name
    if isdirectory(target)
      RunGit(['git', '-C', target, 'pull', '--ff-only'], 'update ' .. spec.name)
    else
      RunGit(['git', 'clone', '--depth', '1', spec.url, target], 'install ' .. spec.name)
    endif
  endfor
enddef

export def Clean(): void
  const base = PackDir()
  if !isdirectory(base)
    echom 'no plugins installed'
    return
  endif
  var keep: dict<bool> = {}
  for spec in specs
    keep[spec.name] = true
  endfor
  var removed = 0
  for entry in readdir(base)
    if !has_key(keep, entry)
      delete(base .. '/' .. entry, 'rf')
      removed += 1
      echom 'removed ' .. entry
    endif
  endfor
  if removed == 0
    echom 'no unused plugins'
  endif
enddef

export def Setup(): void
  command! PackInstall call roxxide#plugins#Install()
  command! PackUpdate call roxxide#plugins#Update()
  command! PackClean call roxxide#plugins#Clean()
enddef
