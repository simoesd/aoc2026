local utils = require("lua/utils")

local function get_occ(input)
    local occ = {}
    for _, v in ipairs(input) do
        if occ[v] == nil then
            occ[v] = { n = tonumber(v), v = 0 }
        end
        occ[v].v = occ[v].v + 1
    end
    return occ
end

local function p1(input)
    local occ = vim.tbl_values(get_occ(input))
    table.sort(occ, function(a, b)
        return a.v > b.v
    end)
    return occ[1].n * occ[2].n * occ[3].n
end

local function p2(input)
    local occ = vim.tbl_values(get_occ(input))
    table.sort(occ, function(a, b)
        return a.v < b.v
    end)
    return occ[1].n * occ[2].n * occ[3].n
end

utils.solve(p1, 1)
utils.solve(p2, 1)
