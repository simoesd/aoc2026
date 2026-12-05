local utils = require("lua/utils")
local tests = {
    { input = "[9] [*9] [/2] [1->9] [oct] [bksp]", answer = 4268 },
}
local tests2 = {
    { input = "[9] [*9] [/2] [1->9] [oct] [bksp]", answer = 35332647 },
}

---@param button_str string
local function build_button(button_str)
    local f = button_str:sub(1, 1)
    if f == "/" then
        return { t = "div", x = tonumber(button_str:sub(2)), str = button_str }
    elseif f == "*" then
        return { t = "mul", x = tonumber(button_str:sub(2)), str = button_str }
    elseif f == "o" then
        return { t = "oct", str = button_str }
    elseif f == "b" then
        return { t = "del", str = button_str }
    elseif button_str:match("->") then
        return { t = "swp", x = button_str:match("(.*)->"), y = button_str:match("->(.*)"), str = button_str }
    else
        return { t = "app", x = tonumber(button_str), str = button_str }
    end
end

local function apply_button(val, button, clamp)
    local button_ops = {
        div = function(a, b)
            return math.floor(a / b)
        end,
        mul = function(a, b)
            return a * b
        end,
        oct = function(a)
            return tonumber(string.format("%o", a))
        end,
        del = function(a)
            if a < 10 then
                return 0
            else
                return math.floor(a / 10)
            end
        end,
        swp = function(a, x, y)
            local z, _ = tostring(a):gsub(x, y)
            return tonumber(z)
        end,
        app = function(a, b)
            return a == 0 and b or (a * 10) + b
        end,
        noop = function(a)
            return a
        end,
    }

    local res = button_ops[button.t](val, button.x, button.y)
    if clamp and res > 9999 then
        return val
    else
        return res
    end
end

local function p1(input)
    local total = 0
    local found = {}
    local buttons = { { t = "noop", str = "" } }
    for button_str in input[1]:gmatch("%[([^ ]*)%]") do
        buttons[#buttons + 1] = build_button(button_str)
    end

    for x = 1, #buttons do
        for y = 1, #buttons do
            for z = 1, #buttons do
                local res = apply_button(apply_button(apply_button(0, buttons[x]), buttons[y]), buttons[z])
                if not found[res] then
                    found[res] = true
                    total = total + res
                end
            end
        end
    end
    return total
end

local function p2(input)
    local found = { [0] = true }
    local buttons = {}
    for button_str in input[1]:gmatch("%[([^ ]*)%]") do
        buttons[#buttons + 1] = build_button(button_str)
    end

    local function memo_combos(total)
        local new = false
        for v, _ in pairs(found) do
            for _, button in ipairs(buttons) do
                local res = apply_button(v, button, true)
                if not found[res] then
                    found[res] = true
                    total = total + res
                    new = true
                end
            end
        end
        return new and memo_combos(total) or total
    end

    return memo_combos(0)
end

utils.test(p1, tests)
utils.test(p2, tests2)
utils.solve(p1, 5)
utils.solve(p2, 5)
