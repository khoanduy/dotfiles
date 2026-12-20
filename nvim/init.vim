set ignorecase smartcase showmatch sb nu rnu ts=4 sw=0 et
set list wop+=fuzzy spr noswf title noml wcm=<C-z>
set completeopt+=menuone,noselect undofile inccommand=split
let &showbreak = '+++ '

" use the terminal's own text and background colors
hi Normal guifg=NONE guibg=NONE ctermfg=NONE ctermbg=NONE

" :find command should search files
func! s:findfiles(cmdarg, _cmdcomp) abort
	let l:out = systemlist('rg --files -. -L -S -g=!.git 2>/dev/null')
	if v:shell_error != 0 | return [] | endif
	return empty(a:cmdarg) ? l:out : matchfuzzy(l:out, a:cmdarg)
endfunc
set findfunc=s:findfiles
nmap <Space>f :find 
nmap <Space>F :find <C-r><C-w><C-z>

" browse buffers/files
nmap <Space>o <Cmd>ls t<CR>:buffer 
nmap - <Cmd>Explore<CR>
au FileType netrw nmap <buffer> <C-c> <Cmd>Rex<CR>

" extend vim grep abilities with ripgrep
if executable('rg')
	set grepprg=rg\ --vimgrep\ --hidden\ $*
endif " use [--no-ignore] for wildcard
nmap <Space>g :grep! -i ''<Left>
nmap <Space>G :grep! '<C-r><C-w>'
xmap <Space>g "0y:grep! '<C-r>0'<Left>

" highlight what have been yanked
au TextYankPost * silent! lua vim.hl.on_yank{timeout=128}

" yank/paste to/from system clipboard
" all motions work the same as normal [y]
nmap <Space>y "+y
xmap <Space>y "+y
nmap <Space>p "+p
xmap <Space>p "+p
nmap <Space>P "+P

" open the quickfix window whenever a qf command is executed
au QuickFixCmdPost [^l]* cwindow
au FileType help,qf nmap <buffer> q <Cmd>bdelete<CR>
au FileType vim setl ts=8 noet

lua << EOF
vim.filetype.add{pattern={['.*%.log.*']='messages'}, extension={psql='sql'}}

-- background tags generation
vim.api.nvim_create_user_command('Ctags', function()
    local job = vim.system({'ctags', '-R', '.'}, {stdout=false, stderr=false})
    print('generating tags, pid: ' .. job.pid)
end, {nargs=0})

-- language server config
vim.diagnostic.config{virtual_text=true, underline=true}
vim.lsp.config('*', {
    on_attach = function(client, bufnr)
        vim.lsp.completion.enable(true, client.id, bufnr, {autotrigger=true})
        vim.lsp.inlay_hint.enable(true)
    end,
    detached = true,
})

-- all servers are disabled by default, use [:lsp enable <name>] on demand
-- python
vim.lsp.config('pyright', {
    filetypes = {'python'},
    cmd = {'pyright-langserver', '--stdio'},
    root_markers = {
        'pyrightconfig.json', 'pyproject.toml', 'setup.py',
        'setup.cfg', 'requirements.txt', 'Pipfile', '.git'
    },
    settings = {python = {analysis = {
        autoSearchPaths = true,
        diagnosticMode = 'openFilesOnly',
        useLibraryCodeForTypes = true
    }}}
})

-- go
vim.lsp.config('gopls', {
    filetypes = {'go', 'gomod', 'gowork', 'gotmpl'},
    cmd = {'gopls'},
    root_markers = {'go.work', 'go.mod', '.git'},
    settings = {gopls = {
        staticcheck = true,
        semanticTokens = true
    }}
})

-- js/ts
vim.lsp.config('tsgo', {
    filetypes = {'javascript', 'typescript'},
    cmd = {'tsc', '--lsp', '--stdio'},
    root_markers = {'tsconfig.json', 'jsconfig.json', 'package.json', '.git'},
})
EOF
