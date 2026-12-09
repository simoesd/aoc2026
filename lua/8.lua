local utils = require("lua/utils")

local tests = {
    {
        input = [[Seed: abcde
Password start: 60
Password length: 8]],
        answer = "dceacbed",
    },
}

local function p1(input)
    local seed = input[1]:match(": (.*)$")
    local start = tonumber(input[2]:match("(%d*)$"))
    local length = tonumber(input[3]:match("(%d*)$"))

    local step = 1
    while #seed < start + length do
        seed = seed .. seed:sub(step, step + step - 1):reverse()
        step = step + 1
    end
    local res = seed:sub(start, start + length - 1)
    return res
end

local tests2 = {
    {
        input = [[Seed: abcde
Password start: 60
Password length: 8]],
        answer = "edebcaac",
    },
}

local function p2(input)
    local seed = input[1]:match(": (.*)$")
    local start = tonumber(input[2]:match("(%d*)$")) + 1e14
    local length = tonumber(input[3]:match("(%d*)$"))

    local seed_chars = {}
    local seed_len = 0
    local res = ""

    for char in seed:gmatch(".") do
        seed_len = seed_len + 1
        seed_chars[seed_len] = char
    end

    for i = start, start + length - 1 do
        local char_idx = i
        while char_idx > seed_len do
            local triang_root = math.ceil((1 + math.sqrt(1 + 8 * (char_idx - seed_len))) / 2 - 1)
            local triang_num = math.floor((seed_len + triang_root * (triang_root + 1) / 2) + 0.5)
            char_idx = triang_num - char_idx + triang_root
        end
        res = res .. seed_chars[char_idx]
    end

    return res
end

utils.test(p1, tests)
utils.solve(p1, 8)
utils.test(p2, tests2)
utils.solve(p2, 8)
