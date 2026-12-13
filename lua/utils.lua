local M = {}

M.get_input = function(day)
    return vim.fn.readfile(vim.fn.expand("%:h") .. "/../inputs/" .. day .. ".txt")
end

M.solve = function(fn, day)
    local input = M.get_input(day)
    local start_time = os.clock()
    local solution = fn(input)
    local duration = os.clock() - start_time
    vim.notify("Solution: " .. solution)
    vim.notify("Runtime: " .. duration .. "s")
end

M.test = function(fn, tests)
    local passed = 0
    for _, test in pairs(tests) do
        local split_input = {}
        local input = test.input
        if input:sub(-1) ~= "\n" then
            input = input .. "\n"
        end
        for line in input:gmatch("(.-)\r?\n") do
            split_input[#split_input + 1] = line
        end
        local res = fn(split_input)
        local pass = vim.inspect(res) == vim.inspect(test.answer)
        if pass then
            passed = passed + 1
        else
            vim.notify("Failed with following input:")
            vim.notify(vim.inspect(split_input))
            vim.notify("Expected: " .. vim.inspect(test.answer))
            vim.notify("Received: " .. vim.inspect(res))
        end
    end
    vim.notify("Passed " .. passed .. "/" .. #tests)
end

M.pretty_print_matrix = function(matrix, str_repl)
    local res = ""
    for i = 1, #matrix do
        for j = 1, #matrix[i] do
            res = res .. matrix[i][j]
        end
        res = res .. "\n"
    end
    if str_repl ~= nil then
        for orig, repl in pairs(str_repl) do
            res, _ = res:gsub(orig, repl)
        end
    end
    vim.notify(res)
end

M.clone_table = function(t)
    local clone = {}
    if type(t) == "table" then
        for k, v in pairs(t) do
            clone[k] = M.clone_table(v)
        end
    else
        clone = t
    end
    return clone
end

return M
