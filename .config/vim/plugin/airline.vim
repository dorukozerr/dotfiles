vim9script
 
g:airline_theme = 'base16_black_metal_venom'
g:airline_left_sep = ''
g:airline_right_sep = ''

g:airline#extensions#tabline#left_sep  = ''
g:airline#extensions#tabline#right_sep = ''
g:airline#extensions#tabline#enabled   = 1
g:airline#extensions#tabline#formatter = 'short_path_improved'

g:airline#extensions#vim9lsp#enabled = 1

g:airline#extensions#fugitiveline#enabled = 1
g:airline#extensions#branch#vcs_checks = ['untracked', 'dirty']

g:airline_powerline_fonts = 0
g:webdevicons_enable_airline_statusline = 0
g:webdevicons_enable_airline_statusline_fileformat = 0

g:airline#extensions#quickfix#quickfix_text = 'Quickfix'
g:airline#extensions#quickfix#location_text = 'Location'

g:airline_section_a = airline#section#create_left(['mode'])
g:airline_section_b = airline#section#create(['%t %m'])
g:airline_section_c = airline#section#create([' '])
g:airline_section_x = airline#section#create(['filetype', ' ', '%{WebDevIconsGetFileTypeSymbol()}', ' '])
g:airline_section_y = airline#section#create([' %{empty(FugitiveHead()) ? "Git Gud" : FugitiveHead()}%{g:git_stats}'])
g:airline_section_z = airline#section#create(['%c/%L'])
