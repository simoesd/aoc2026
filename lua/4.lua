local utils = require("lua/utils")
local tests = {
    { input = "rgbrgbrgbr", answer = 3 },
    { input = "?rv", answer = 2 },
    { input = "o??v???y", answer = 5 },
    { input = "??bg?v??", answer = 4 },
    { input = "??b?????", answer = 1 },
    { input = "???", answer = 1 },
    { input = [[rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
]], answer = 16 },
}

local function p1(input)
    local min_inst = 0
    for _, barcode in ipairs(input) do
        local invalid_windows = {}
        for i = 1, #barcode do
            local color = barcode:sub(i, i)

            if color ~= "?" then
                for k = 1, #barcode - i do
                    for j = k, #barcode - i, k do
                        if not invalid_windows[k] then
                            local offset_color = barcode:sub(i + j, i + j)

                            if offset_color ~= "?" and offset_color ~= color then
                                invalid_windows[k] = true
                            end
                        end
                    end
                end
            end
        end

        for i = 1, #barcode do
            if not invalid_windows[i] then
                min_inst = min_inst + i
                break
            end
        end
    end

    return min_inst
end

local tests2 = {
    { input = [[rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
]], answer = 16 },
    { input = "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r", answer = 16 },
}

local function p2(input)
    -- lol
    local concat = ""
    for _, line in ipairs(input) do
        concat = concat .. line
    end
    return p1({ concat })
end

utils.test(p1, tests)
utils.test(p2, tests2)
utils.solve(p1, 4)
utils.solve(p2, 4)
