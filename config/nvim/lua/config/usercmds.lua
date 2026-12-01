local utils = require('utils')

vim.api.nvim_create_user_command('RunLinter', function()
  local is_npm_project = utils.is_npm_project()
  local is_lua_project = utils.is_lua_project()
  local is_c_project = utils.is_c_project()

  if not is_npm_project and not is_lua_project and not is_c_project then
    -- not valid project, exit early 
    vim.notify('The current working directory is not an npm, lua, or c project', vim.log.levels.WARN)
    return
  end

  local function run_linter(cmd, title, efm)
    local all_lines = {}

    local function collect(_, data, _)
      if not data then
        return
      end
      for _, line in ipairs(data) do
        local cleaned = line:gsub('\r$', '')
        if cleaned ~= '' and not cleaned:match('^>') and not cleaned:match('^npm notice') then
          table.insert(all_lines, cleaned)
        end
      end
    end

    vim.fn.jobstart(cmd, {
      stdout_buffered = true,
      stderr_buffered = true,
      on_stdout = collect,
      on_stderr = collect,
      on_exit = function(_, exit_code)
        if #all_lines == 0 then
          vim.notify(string.format('%s: No issues found (exit %d)', title, exit_code), vim.log.levels.INFO)
          return
        end

        utils.add_results_to_qflist(title, efm, all_lines)

        -- If efm matched 0 items despite output, show the raw lines so format issues are obvious
        if #vim.fn.getqflist() == 0 then
          vim.notify(title .. ': Output did not match errorformat; showing raw lines', vim.log.levels.WARN)
          vim.fn.setqflist({}, ' ', {
            title = title .. ' (raw)',
            lines = all_lines,
            efm = '%m',
          })
          vim.cmd('copen')
        end
      end,
    })
  end

  if is_npm_project then
    local local_eslint = vim.fn.getcwd() .. '/node_modules/.bin/eslint'
    local eslint_cmd = vim.fn.executable(local_eslint) == 1 and local_eslint or 'eslint'
    run_linter(
      { eslint_cmd, '--fix', 'src/**/*.{tsx,ts}', '-f', 'unix' },
      'Eslint results',
      '%f:%l:%c: %m'
    )
  elseif is_lua_project then
    run_linter({ 'luacheck', '.', '-q', '--no-color' }, 'Luacheck results', '%f:%l:%c: %m')
  elseif is_c_project then
    run_linter(
      { 'clang-tidy', '--quiet', '--config-file=.clang-tidy', 'include/*', 'src/*' },
      'Clang-tidy results',
      '%f:%l:%c: %m'
    )
  end
end, {
  desc = 'Run linter and open results in a quickfix list',
})
