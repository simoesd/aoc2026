local utils = require("lua/utils")

local tests = {
    {
        input = [[acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359]],
        answer = 3545,
    },
}

local function p1(input, acc)
    for _, instruction in ipairs(input) do
        local operand_a, operand_b = instruction:match("^acc = (%S*) [+-] (%S*)")
        local comp, comp_value = instruction:match(".-if acc ([<>]) (%S*)$")
        if comp ~= nil then
            local parsed_value = tonumber(comp_value)
            if (comp == "<" and not (acc < parsed_value)) or (comp == ">" and not (acc > parsed_value)) then
                goto continue
            end
        end

        if operand_a == "acc" then
            acc = acc + tonumber(operand_b)
        else
            acc = tonumber(operand_a) - acc
        end
        ::continue::
    end
    return acc
end

local tests2 = {
    {
        input = [[acc = acc + 48 if acc < 460
acc = 1538 - acc
acc = 2109 - acc if acc > 1055
acc = acc + 513
acc = acc + -8 if acc > 1554
acc = 3937 - acc
acc = 4773 - acc if acc > 2385
acc = acc + 1 if acc > 2380
acc = 4765 - acc if acc < 2382
acc = acc + -1 if acc < 2384
acc = 4769 - acc if acc < 2385
acc = acc + -359]],
        answer = 40,
    },
}

local function split_by_condition(low, high, comp, threshold)
    local true_low, true_high = low, high
    local false_low, false_high = low, high

    if comp == "<" then
        true_high = math.min(true_high, threshold - 1)
        false_low = math.max(false_low, threshold)
    else
        true_low = math.max(true_low, threshold + 1)
        false_high = math.min(false_high, threshold)
    end

    return true_low, true_high, false_low, false_high
end

local function reverse_fork(input, low_acc, high_acc, start)
    for i = start, 1, -1 do
        local instruction = input[i]
        local operand_a, operand_b = instruction:match("^acc = (%S*) [+-] (%S*)")
        local b = tonumber(operand_b)

        local tmp_low, tmp_high
        if operand_a == "acc" then
            tmp_low = low_acc - b
            tmp_high = high_acc - b
        else
            local a = tonumber(operand_a)
            tmp_low = a - high_acc
            tmp_high = a - low_acc
        end

        local comp, comp_value = instruction:match(".-if acc ([<>]) (%S*)$")
        if comp == nil then
            low_acc, high_acc = tmp_low, tmp_high
        else
            local threshold = tonumber(comp_value)

            local applied_low, applied_high, _, _ = split_by_condition(tmp_low, tmp_high, comp, threshold)
            local _, _, skipped_low, skipped_high = split_by_condition(low_acc, high_acc, comp, threshold)

            local has_applied = applied_low <= applied_high
            local has_skipped = skipped_low <= skipped_high

            if has_applied and has_skipped then
                if applied_high + 1 == skipped_low then
                    low_acc, high_acc = applied_low, skipped_high
                elseif skipped_high + 1 == applied_low then
                    low_acc, high_acc = skipped_low, applied_high
                else
                    return reverse_fork(input, applied_low, applied_high, i - 1)
                        + reverse_fork(input, skipped_low, skipped_high, i - 1)
                end
            elseif has_applied then
                low_acc, high_acc = applied_low, applied_high
            elseif has_skipped then
                low_acc, high_acc = skipped_low, skipped_high
            else
                return 0
            end
        end
    end

    return high_acc - low_acc + 1
end

local function p2(input, acc)
    return reverse_fork(input, acc, acc, #input)
end

utils.test(function(input)
    return p1(input, 2026)
end, tests)
utils.solve(function(input)
    return p1(input, 2026)
end, 11)

utils.test(function(input)
    return p2(input, 2026)
end, tests2)
utils.solve(function(input)
    return p2(input, 2026)
end, 11)
