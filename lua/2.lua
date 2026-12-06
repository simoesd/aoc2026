local utils = require("lua/utils")

local map = { r = 1, o = 2, y = 3, g = 4, b = 5, v = 6 }

local function calc_dist(cmd, pos)
    local dist = 0
    if cmd <= pos then
        dist = (7 - pos)
        pos = 1
    end
    return dist + (cmd - pos)
end

local function p1(input)
    local parsed = vim.split(input[1], "")
    local pos = 1
    local steps = 0

    for _, raw_cmd in ipairs(parsed) do
        local cmd = map[raw_cmd]
        steps = steps + calc_dist(cmd, pos)
        pos = cmd
    end

    return steps
end

local function p2(input)
    local order = { "r", "v", "b", "g", "y", "o" }

    local occ = {}
    for _, v in ipairs(vim.split(input[1], "")) do
        if occ[v] == nil then
            occ[v] = 0
        end
        occ[v] = occ[v] + 1
    end
    local steps, pos = 0, 1

    for _, cmd in pairs(order) do
        steps = steps + calc_dist(map[cmd], pos) + (((occ[cmd] or 0) - 1) * 6)
        pos = map[cmd]
    end

    return steps
end

utils.solve(p2, 2)
