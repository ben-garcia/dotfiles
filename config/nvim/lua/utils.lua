local M = {}

-- Checks whether the current working directory is an npm project.
M.is_npm_project = function()
  return vim.fn.filereadable('package.json') == 1
    and vim.fn.isdirectory('node_modules') == 1
    -- both eslint 8 and eslint 9
    and (
      vim.fn.filereadable('.eslintrc.js') == 1
      or vim.fn.filereadable('.eslintrc.json') == 1
      or vim.fn.filereadable('eslint.config.js') == 1
      or vim.fn.filereadable('eslint.config.mjs') == 1
      or vim.fn.filereadable('eslint.config.cjs') == 1
    )
end

-- Checks whether the cwd is a lua project
M.is_lua_project = function()
  -- enough for neovim's config files
  return vim.fn.isdirectory('lua') == 1
    and vim.fn.filereadable('init.lua') == 1
    and vim.fn.filereadable('.luacheckrc') == 1
end

-- Check whether the cwd is a c project
M.is_c_project = function()
  return vim.fn.filereadable('.clang-tidy') == 1
    and vim.fn.filereadable('Makefile') == 1
    and vim.fn.isdirectory('include') == 1
    and vim.fn.isdirectory('src') == 1
end

-- Create a new quickfix list out of the output of an external command.
--
-- title - string title of the quickfix list window
-- efm - string errorformat
-- results - string[] output of an external command
--
-- return nothing
M.add_results_to_qflist = function(title, efm, results)
  vim.fn.setqflist({}, ' ', {
    efm = efm,
    lines = results,
    title = title,
  })

  if #vim.fn.getqflist() > 0 then
    vim.cmd('copen')
  end
end

return M
