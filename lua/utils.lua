local M = {}

M.get_input = function(day)
    return vim.fn.readfile(vim.fn.expand("%:h") .. "/../inputs/" .. day .. ".txt")
end

M.solve = function(fn, day)
    vim.notify(fn(M.get_input(day)))
end

return M
