vim9script

if exists('$TMUX')
  g:fzf_layout = { 'tmux': '-p100%,100%' }
else
  g:fzf_layout = { 'window': { 'width': 1, 'height': 1 } }
endif

g:fzf_vim = get(g:, 'fzf_vim', {})

var commit_options = [
  '--preview',
  'echo {} | grep -oE "[a-f0-9]{7,}" | head -1 | xargs -r git show --color=always --format=fuller --stat --patch',
  '--preview-window',
  'right,50%,<80(bottom,50%)'
]

g:fzf_vim.commits_options = commit_options
g:fzf_vim.bcommits_options = copy(commit_options)
