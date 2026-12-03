-- background tags generation
vim.api.nvim_create_user_command('Ctags', function()
    local job = vim.system({ 'ctags', '-R', '.' }, { stdout = false, stderr = false })
    print('generating tags, pid: ' .. job.pid)
end, { nargs = 0 })
