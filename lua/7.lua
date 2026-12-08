local utils = require("lua/utils")
local tests = {
    {
        input = [[A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B]],
        answer = "10185,13797",
    },
}

local tests2 = {
    {
        input = [[KDQ is between JRK and JNNTK
KDQ is between X and JNNTK
JRK is at 4,6]],
        answer = "4,6",
    },
    {
        input = [[A is at 10,20
A is +2,-4 from B
M is at 6,30
M is between B and D
P is between D and Q
P is between E and Q
U is between E and V
U is between W and Y
Z is between Y and K
Z is between V and K
W is +3,+3 from X]],
        answer = "1,33",
    },
}

---@param instruction string
local function parse_instruction(instruction)
    local x, y = instruction:match("is at %+?(-?%d+),%+?(-?%d+)$")
    if x ~= nil then
        return { refs = {}, coords = { x = tonumber(x), y = tonumber(y) } }
    elseif instruction:match("is between") ~= nil then
        local pa, pb = instruction:match("between ([A-Z]*) and ([A-Z]*)")
        return {
            refs = { pa, pb },
            operation = function(a, b)
                return { x = math.floor((a.x + b.x) / 2), y = math.floor((a.y + b.y) / 2) }
            end,
        }
    else
        local tx, ty, pa = instruction:match("is %+?(-?%d+),%+?(-?%d+) from ([A-Z]*)")
        return {
            refs = { pa },
            helpers = { tx = tx, ty = ty },
            operation = function(a)
                return { x = a.x + tonumber(tx), y = a.y + tonumber(ty) }
            end,
        }
    end
end

local function p1(input)
    local shovel_path = {}
    local raw_instructions = {}
    for _, instruction in ipairs(input) do
        local subject = instruction:match("^([A-Z]*) is")
        raw_instructions[subject] = instruction
    end

    local shovel_instruction = parse_instruction(raw_instructions["SHOVEL"])
    local missing_refs = {}
    shovel_path["SHOVEL"] = shovel_instruction
    for _, p in ipairs(shovel_instruction.refs) do
        missing_refs[#missing_refs + 1] = p
    end

    while #missing_refs > 0 do
        local curr = table.remove(missing_refs, 1)
        if shovel_path[curr] == nil then
            local parsed = parse_instruction(raw_instructions[curr])

            for _, p in ipairs(parsed.refs) do
                if shovel_path[p] == nil then
                    missing_refs[#missing_refs + 1] = p
                end
            end
            shovel_path[curr] = parsed
        end
    end

    local function calculate_coords(instruction)
        if instruction.coords ~= nil then
            return instruction.coords
        end

        local rel_coords = {}
        for _, p in ipairs(instruction.refs) do
            rel_coords[#rel_coords + 1] = calculate_coords(shovel_path[p])
        end

        return instruction.operation(rel_coords[1], rel_coords[2])
    end

    local res = calculate_coords(shovel_path["SHOVEL"])
    return res.x .. "," .. res.y
end

local function parse_ambiguous(instruction, original_subject, new_subject)
    if #instruction.refs > 1 then
        local other_ref = vim.tbl_filter(function(a)
            return a ~= new_subject
        end, instruction.refs)[1]

        return {
            refs = { original_subject, other_ref },
            operation = function(a, b)
                return { x = a.x - ((a.x - b.x) / 2), y = a.y - ((a.y - b.y) / 2) }
            end,
        }
    else
        return {
            refs = { original_subject },
            helpers = instruction.helpers,
            operation = function(a)
                return { x = a.x - tonumber(instruction.helpers.tx), y = a.y - tonumber(instruction.helpers.ty) }
            end,
        }
    end
end

-- Does not work, solved it in Z3 but I'm not pushing that trash
local function p2(input)
    local shovel_path = {}
    local raw_instructions = {}
    local ambiguous_instructions = {}
    for _, instruction in ipairs(input) do
        local subject = instruction:match("^([A-Z]*) is")
        if raw_instructions[subject] == nil then
            raw_instructions[subject] = {}
        end
        raw_instructions[subject][#raw_instructions[subject] + 1] = instruction
        if #raw_instructions[subject] > 1 then
            ambiguous_instructions[subject] = true
        end
    end

    local missing_refs = {}

    for ambiguous_instruction, _ in pairs(ambiguous_instructions) do
        local drop = {}
        for i, raw_instruction in pairs(raw_instructions[ambiguous_instruction]) do
            local instruction = parse_instruction(raw_instruction)
            for _, ref in ipairs(instruction.refs) do
                if raw_instructions[ref] == nil and shovel_path[ref] == nil then
                    drop[#drop + 1] = i
                    local disambiguated = parse_ambiguous(instruction, ambiguous_instruction, ref)
                    for _, p in ipairs(disambiguated.refs) do
                        missing_refs[#missing_refs + 1] = p
                    end
                    shovel_path[ref] = disambiguated
                else
                    shovel_path[ambiguous_instruction] = instruction
                    for _, p in ipairs(instruction.refs) do
                        missing_refs[#missing_refs + 1] = p
                    end
                end
            end
        end
        table.sort(drop, function(a, b)
            return a > b
        end)
        for _, i in pairs(drop) do
            table.remove(raw_instructions[ambiguous_instruction], i)
        end
    end

    while #missing_refs > 0 do
        local curr = table.remove(missing_refs, 1)
        if shovel_path[curr] == nil then
            if #raw_instructions[curr] > 0 then
                local parsed = parse_instruction(raw_instructions[curr][1])

                local is_amb = false
                for _, p in ipairs(parsed.refs) do
                    if raw_instructions[p] == nil and shovel_path[p] == nil then
                        is_amb = true
                        local amb = parse_ambiguous(parsed, curr, p)
                        shovel_path[p] = amb
                    end
                    if shovel_path[p] == nil then
                        missing_refs[#missing_refs + 1] = p
                    end
                end
                if not is_amb then
                    shovel_path[curr] = parsed
                end
            end
        end
    end

    local function calculate_coords(label, instruction)
        if instruction.coords ~= nil then
            return instruction.coords
        end

        local rel_coords = {}
        for _, p in ipairs(instruction.refs) do
            rel_coords[#rel_coords + 1] = calculate_coords(p, shovel_path[p])
        end

        local res = instruction.operation(rel_coords[1], rel_coords[2])
        shovel_path[label] = { refs = {}, coords = res }
        return res
    end

    local res = calculate_coords("X", shovel_path["X"])
    return res.x .. "," .. res.y
end

utils.test(p1, tests)
utils.solve(p1, 7)
-- utils.solve(p2, 7)
