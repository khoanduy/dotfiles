local o, map = vim.o, vim.keymap.set
local group = vim.api.nvim_create_augroup('init', {})

o.ignorecase = true
o.smartcase = true
o.showmatch = true
o.swapfile = false
o.undofile = true
o.modeline = false
o.title = true
o.wildcharm = 26 -- <C-z>
o.inccommand = 'split'
o.number = true
o.relativenumber = true
o.splitbelow = true
o.splitright = true
o.expandtab = true
o.tabstop = 4
o.softtabstop = -1
o.shiftwidth = 0
o.list = true
o.showbreak = '+++ '
vim.opt.completeopt:append{'menuone', 'noselect'}
vim.opt.wildoptions:append('fuzzy')

-- :find command should search files
o.findfunc = function(arg)
    local out = vim.fn.systemlist('rg --files -. -L -S -g=!.git 2>/dev/null')
    if vim.v.shell_error ~= 0 then return {} end
    return arg == '' and out or vim.fn.matchfuzzy(out, arg)
end
map('n', '<Space>f', ':find ')
map('n', '<Space>F', ':find <C-r><C-w><C-z>')
map('n', '<Space>o', '<Cmd>ls t<CR>:buffer ')

-- extend vim grep abilities with ripgrep
if vim.fn.executable('rg') == 1 then
    o.grepprg = 'rg --vimgrep --hidden $*'
end -- use [--no-ignore] for wildcard
map('n', '<Space>g', ":silent grep! -i ''<Left>")
map('n', '<Space>G', ":silent grep! '<C-r><C-w>'")
map('x', '<Space>g', [["0y:silent grep! '<C-r>0'<Left>]])

-- highlight what have been yanked or pasted
vim.api.nvim_create_autocmd({'TextYankPost', 'TextPutPost'}, {
    group = group,
    callback = function() vim.hl.hl_op{timeout = 128} end,
})

-- yank/paste to/from system clipboard
-- all motions work the same as normal [y]
map({'n', 'x'}, '<Space>y', '"+y')
map({'n', 'x'}, '<Space>p', '"+p')
map('n', '<Space>P', '"+P')

vim.filetype.add{extension = {psql = 'sql'}}

-- open the quickfix window whenever a qf command is executed
vim.api.nvim_create_autocmd('QuickFixCmdPost', {
    group = group,
    pattern = '[^l]*',
    callback = function() vim.cmd.cwindow() end,
})

vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = {'help', 'qf'},
    callback = function(e)
        map('n', 'q', vim.cmd.bdelete, {buf = e.buf})
    end,
})

-- background tags generation
vim.api.nvim_create_user_command('Ctags', function()
    local job = vim.system({'ctags', '-R', '.'}, {stdout = false, stderr = false})
    print('generating tags, pid: ' .. job.pid)
end, {nargs = 0})

-- language server config
vim.diagnostic.config{virtual_text = true, underline = true}
vim.lsp.config('*', {
    on_attach = function(client, bufnr)
        client.server_capabilities.semanticTokensProvider = nil
        vim.lsp.completion.enable(true, client.id, bufnr, {autotrigger = true})
        vim.lsp.inlay_hint.enable(true)
    end,
    detached = true,
})

-- all servers are disabled by default, use [:lsp enable <name>] on demand
vim.lsp.config('clangd', {
    filetypes = {'c', 'cpp', 'objc', 'objcpp', 'cuda'},
    cmd = {'clangd', '--background-index'},
    root_markers = {
        '.clangd', '.clang-tidy', '.clang-format', 'compile_commands.json',
        'compile_flags.txt', 'configure.ac', '.git'
    },
    capabilities = {
        offsetEncoding = {'utf-8', 'utf-16'},
        textDocument = {completion = {editsNearCursor = true}}
    }
})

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
    settings = {gopls = {staticcheck = true}}
})

-- js/ts
vim.lsp.config('tsgo', {
    filetypes = {'javascript', 'typescript'},
    cmd = {'tsc', '--lsp', '--stdio'},
    root_markers = {'tsconfig.json', 'jsconfig.json', 'package.json', '.git'},
})
