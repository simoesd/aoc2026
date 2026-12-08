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
    local subject = instruction:match("^([A-Z]*) is")
    local x, y = instruction:match("is at %+?(-?%d+),%+?(-?%d+)$")
    if x ~= nil then
        return { subject = subject, refs = {}, coords = { x = tonumber(x), y = tonumber(y) } }
    elseif instruction:match("is between") ~= nil then
        local pa, pb = instruction:match("between ([A-Z]*) and ([A-Z]*)")
        return {
            subject = subject,
            refs = { pa, pb },
            operation = function(a, b)
                return { x = (a.x + b.x) / 2, y = (a.y + b.y) / 2 }
            end,
        }
    else
        local tx, ty, pa = instruction:match("is %+?(-?%d+),%+?(-?%d+) from ([A-Z]*)")
        return {
            subject = subject,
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
            subject = new_subject,
            refs = { original_subject, other_ref },
            operation = function(a, b)
                return { x = a.x - ((a.x - b.x) / 2), y = a.y - ((a.y - b.y) / 2) }
            end,
        }
    else
        return {
            subject = new_subject,
            refs = { original_subject },
            helpers = instruction.helpers,
            operation = function(a)
                return { x = a.x - tonumber(instruction.helpers.tx), y = a.y - tonumber(instruction.helpers.ty) }
            end,
        }
    end
end

local function p2(input, find)
    local all_refs = {}
    local main_subjects = {}
    local parsed_instructions = {
        coords = {},
        offset = {},
        between = {},
    }
    local ref_type_key = {
        [1] = "offset",
        [2] = "between",
    }
    local total_count = 0

    for _, raw_instruction in ipairs(input) do
        local instruction = parse_instruction(raw_instruction)
        local subject = instruction.subject
        main_subjects[subject] = true
        total_count = total_count + 1

        if parsed_instructions.coords[subject] == nil then
            if #instruction.refs == 0 then
                parsed_instructions.coords[subject] = instruction
                parsed_instructions.offset[subject] = nil
                parsed_instructions.between[subject] = nil
            else
                local key = ref_type_key[#instruction.refs]
                if parsed_instructions[key][subject] == nil then
                    parsed_instructions[key][subject] = {}
                end
                parsed_instructions[key][subject][#parsed_instructions[key][subject] + 1] = instruction
            end
        end

        if all_refs[subject] == nil then
            all_refs[subject] = {}
        end
        for _, ref in ipairs(instruction.refs) do
            if all_refs[ref] == nil then
                all_refs[ref] = {}
            end
            all_refs[ref][#all_refs[ref] + 1] = subject
        end
    end

    for ref, subjects in pairs(all_refs) do
        for _, subject in ipairs(subjects) do
            for _, type in ipairs(ref_type_key) do
                for _, instruction in ipairs(parsed_instructions[type][subject] or {}) do
                    if vim.list_contains(instruction.refs, ref) then
                        total_count = total_count + 1
                        local disambiguated = parse_ambiguous(instruction, subject, ref)

                        local key = ref_type_key[#disambiguated.refs]
                        if parsed_instructions[key][ref] == nil then
                            parsed_instructions[key][ref] = {}
                        end
                        parsed_instructions[key][ref][#parsed_instructions[key][ref] + 1] = disambiguated
                    end
                end
            end
        end
    end

    -- TODO merge chained operations?

    local limit = 0
    while parsed_instructions.coords[find] == nil do
        local drop = {}

        for subject, instructions in pairs(parsed_instructions.offset) do
            for _, instruction in ipairs(instructions) do
                local ref_coords = parsed_instructions.coords[instruction.refs[1]]
                if ref_coords ~= nil then
                    parsed_instructions.coords[subject] = { coords = instruction.operation(ref_coords.coords) }
                    drop[#drop + 1] = subject

                    if subject == find then
                        goto exit
                    else
                        goto continue_offset
                    end
                end
            end
            ::continue_offset::
        end

        vim.tbl_map(function(x)
            parsed_instructions.offset[x] = nil
            parsed_instructions.between[x] = nil
        end, drop)
        drop = {}

        for subject, instructions in pairs(parsed_instructions.between) do
            for _, instruction in ipairs(instructions) do
                local ref_a_coords = parsed_instructions.coords[instruction.refs[1]]
                local ref_b_coords = parsed_instructions.coords[instruction.refs[2]]
                if ref_a_coords ~= nil and ref_b_coords ~= nil then
                    parsed_instructions.coords[subject] =
                        { coords = instruction.operation(ref_a_coords.coords, ref_b_coords.coords) }
                    drop[#drop + 1] = subject

                    if subject == find then
                        goto exit
                    else
                        goto continue_between
                    end
                end
            end
            ::continue_between::
        end

        vim.tbl_map(function(x)
            parsed_instructions.offset[x] = nil
            parsed_instructions.between[x] = nil
        end, drop)

        limit = limit + 1
        if limit > 4000 then
            break
        end
    end

    ::exit::

    local res = parsed_instructions.coords[find]
    return res.x .. "," .. res.y
end

utils.test(p1, tests)
utils.solve(p1, 7)
-- utils.test(p2, tests2)
-- utils.solve(function(input)
--     p2(input, "X")
-- end, 7)
