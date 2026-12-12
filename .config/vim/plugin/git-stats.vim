vim9script

g:git_stats = ""

var git_stats_throttle = 0

def UpdateStats(force = false) 
  g:git_stats = GetGitStats(force)
  redrawstatus
enddef


def GetGitStats(force = false): string
  if !force && localtime() - git_stats_throttle < 2
    return g:git_stats
  endif

  git_stats_throttle = localtime()

  var status = system('git status --porcelain 2>/dev/null')
  if v:shell_error != 0
    return ''
  endif

  var files = len(filter(split(status, '\n'), 'v:val !~ "^!"'))
  var additions = 0
  var deletions = 0

  var diff = system('git diff HEAD --numstat 2>/dev/null')
  for line in split(diff, '\n')
    var stats = split(line)
    if len(stats) >= 2
      additions += str2nr(stats[0])
      deletions += str2nr(stats[1])
    endif
  endfor

  for status_line in split(status, '\n')
    if status_line =~ '^??'
      var file = substitute(status_line, '^??\s\+', '', '')
      var file_content = system('wc -l < ' .. shellescape(file) .. ' 2>/dev/null')
      if v:shell_error == 0
        additions += str2nr(trim(file_content))
      endif
    endif
  endfor

  return printf('  +%d -%d 󱁻 %d', additions, deletions, files)
enddef

augroup GitStatsUpdate
  autocmd!
  autocmd BufWritePost * UpdateStats(true)
  autocmd VimEnter * UpdateStats()
  autocmd BufEnter * UpdateStats()
  autocmd BufLeave * UpdateStats()
augroup END
