vim9script
 
export def GenerateLoremIpsum(count: number)
  const lorem_words = ['lorem', 'ipsum', 'dolor', 'sit', 'amet', 'consectetur',
    'adipiscing', 'elit', 'sed', 'do', 'eiusmod', 'tempor', 'incididunt',
    'ut', 'labore', 'et', 'dolore', 'magna', 'aliqua', 'enim', 'ad', 'minim',
    'veniam', 'quis', 'nostrud', 'exercitation', 'ullamco', 'laboris', 'nisi',
    'aliquip', 'ex', 'ea', 'commodo', 'consequat', 'duis', 'aute', 'irure',
    'in', 'reprehenderit', 'voluptate', 'velit', 'esse', 'cillum', 'fugiat',
    'nulla', 'pariatur', 'excepteur', 'sint', 'occaecat', 'cupidatat', 'non',
    'proident', 'sunt', 'culpa', 'qui', 'officia', 'deserunt', 'mollit',
    'anim', 'id', 'est', 'laborum']

  var result = []
  var word_count = count

  if word_count >= 2
    add(result, 'Lorem')
    add(result, 'ipsum')
    word_count -= 2
  elseif word_count == 1
    add(result, 'Lorem')
    word_count -= 1
  endif

  while word_count > 0
    add(result, lorem_words[rand() % len(lorem_words)])
    word_count -= 1
  endwhile

  exe 'normal! a' .. join(result, ' ') .. '.'
enddef

var window_zoomed = false
var window_layout = {}

export def BufferToggle()
  if !window_zoomed
    window_layout = {
      width: winwidth(0),
      height: winheight(0),
      win_count: winnr('$')
    }
    if window_layout.win_count > 1
      resize
      vertical resize
      window_zoomed = true
    endif
  else
    wincmd =
    window_zoomed = false
  endif
enddef

export def BufferDeleteCurrent()
  if &filetype ==# 'netrw' && winnr('$') == 1 && tabpagenr('$') == 1
    return
  endif

  var buf = bufnr('%')
  var shown = getwininfo()->filter((_, w) => w.bufnr == buf)->len()

  if shown > 1
    close
    return
  endif

  var listed = buflisted(buf)
  var force = ''
  if listed && getbufvar(buf, '&modified')
    if confirm("Unsaved changes. Discard?", "&Yes\n&No", 2, "W") != 1
      return
    endif
    force = '!'
  endif

  if winnr('$') == 1 && tabpagenr('$') == 1
    if range(1, bufnr('$'))->filter((_, n) => buflisted(n))->len() <= 1
      exe 'qall' .. force
      return
    endif
    if listed
      silent! exe 'bdelete' .. force .. ' ' .. buf
    else
      bprevious
    endif
    return
  endif

  close

  if bufexists(buf) && buflisted(buf)
    silent! exe 'bdelete' .. force .. ' ' .. buf
  endif
enddef

export def ResizeH(direction: string, amount: number)
  var at_right_edge = winnr() == winnr('l')

  if direction ==# 'left'
    exe 'vertical resize ' .. (at_right_edge ? '+' .. amount : '-' .. amount)
  else
    exe 'vertical resize ' .. (at_right_edge ? '-' .. amount : '+' .. amount)
  endif
enddef

export def ResizeV(direction: string, amount: number)
  var at_bottom_edge = winnr() == winnr('j')

  if direction ==# 'up'
    exe 'resize ' .. (at_bottom_edge ? '+' .. amount : '-' .. amount)
  else
    exe 'resize ' .. (at_bottom_edge ? '-' .. amount : '+' .. amount)
  endif
enddef

export def Scratch(cmd: string)
  exe 'ene! | setlocal buftype=nofile bufhidden=wipe noswapfile | r  !' .. cmd
enddef

export def ParseVimScript()
  exe 'ene! | setlocal buftype=nofile bufhidden=wipe noswapfile | r  !vimparse' .. expand('<afile>')
enddef

const LogDir = expand('~/.sandbox/AHMET_IKIZ')

export def LspLinkLogs()
  if !isdirectory(LogDir)
    mkdir(LogDir, 'p')
  endif
  for src in glob('/tmp/lsp-*.log', 0, 1) + glob('/tmp/lsp-*.err', 0, 1)
    + glob('/tmp/tsserver*.log', 0, 1)
    system('ln -sf ' .. shellescape(src) .. ' '
      .. shellescape(LogDir .. '/' .. fnamemodify(src, ':t')))
  endfor
enddef

export def LspProfStart()
  var f = $'/tmp/lsp-prof-{strftime("%H%M%S")}.txt'
  execute 'profile start ' .. f
  for name in ['completion.vim', 'diag.vim', 'lspserver.vim', 'lsp.vim',
    'util.vim', 'offset.vim', 'textedit.vim', 'codeaction.vim']
    var p = globpath(&runtimepath, $'autoload/lsp/{name}')
    if p != ''
      execute 'profile! file ' .. p
    endif
  endfor
  echom $'Profiling to {f} — reproduce the lag, then :LspProfStop'
enddef

export def LspProfStop()
  execute 'profile stop'
  LspLinkLogs()
  echom 'Profile written to /tmp/lsp-prof-*.txt'
enddef
