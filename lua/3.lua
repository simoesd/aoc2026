local utils = require("lua/utils")
local tests = {
    { input = [[#...#
.....
.....
.....
#...#]], answer = 1 },
    { input = [[.#..#
.....
.....
.#..#
.....]], answer = 1 },
    { input = [[.....
.....
.##..
.##..
.....]], answer = 1 },
    { input = [[#.###
.##.#
##.##
.#.#.
.##.#
]], answer = 1 },
    { input = [[#..#
.##.
.##.
#..#]], answer = 2 },
    { input = [[#...#
.....
..#.#
.....
#.#.#]], answer = 2 },
    { input = [[#...#..
.......
..#...#
.......
#...#..
.......
..#...#]], answer = 2 },
    { input = [[.##..
.##.#
.....
#.##.
..##.]], answer = 2 },
    { input = [[#.#.#
.....
#.#.#
.....
#.#.#]], answer = 5 },
    { input = [[#####
#####
#####
#####
#####]], answer = 30 },
}

local function get_matrix(input)
    local matrix = {}
    for _, l in ipairs(input) do
        local line = {}
        for w in l:gmatch(".") do
            line[#line + 1] = w
        end
        matrix[#matrix + 1] = line
    end
    return matrix
end

local function p1(input)
    local matrix = get_matrix(input)
    local squares = 0
    for x = 1, #matrix do
        for y = 1, #matrix[x] do
            if matrix[x][y] == "#" then
                for i = 1, #matrix[x] do
                    if matrix[x + i] ~= nil and matrix[x + i][y + i] ~= nil then
                        if matrix[x][y + i] == "#" and matrix[x + i][y] == "#" and matrix[x + i][y + i] == "#" then
                            squares = squares + 1
                        end
                    end
                end
            end
        end
    end
    return squares
end

local tests2 = {
    { input = [[#...#
.....
.....
.....
#...#]], answer = 1 },
    { input = [[.#...
....#
.....
#....
...#.]], answer = 1 },
    { input = [[..#..
.....
#...#
.....
..#..]], answer = 1 },
    { input = [[....#..
.......
#......
.......
......#
.......
..#....]], answer = 1 },
    { input = [[#..#..#
.......
.......
#..#..#
.......
.......
#..#..#]], answer = 6 },
    { input = [[..#....
....#..
.#....#
...#...
#....#.
..#....
....#..]], answer = 6 },
    { input = [[#.###
.##.#
##.##
.#.#.
.##.#]], answer = 5 },
    { input = [[#######
#######
#######
#######
#######
#######
#######]], answer = 196 },
}

local function p2(input)
    local matrix = get_matrix(input)
    local squares = 0
    for x = 1, #matrix do
        for y = 1, #matrix[x] do
            if matrix[x][y] == "#" then
                local tilts = {}
                for i = 1, #matrix[x] do
                    for j = 0, i - 1 do
                        tilts[#tilts + 1] = { i - j, j }
                    end
                end
                for _, tilt in ipairs(tilts) do
                    local corner2 = { x + tilt[1], y + tilt[2] }
                    local corner3 = { corner2[1] - tilt[2], corner2[2] + tilt[1] }
                    local corner4 = { corner3[1] - tilt[1], corner3[2] - tilt[2] }

                    if
                        --nil checks
                        matrix[corner2[1]] ~= nil
                        and matrix[corner3[1]] ~= nil
                        and matrix[corner4[1]] ~= nil
                        -- square checks
                        and matrix[corner2[1]][corner2[2]] == "#"
                        and matrix[corner3[1]][corner3[2]] == "#"
                        and matrix[corner4[1]][corner4[2]] == "#"
                    then
                        squares = squares + 1
                    end
                end
            end
        end
    end
    return squares
end

utils.test(p1, tests)
utils.test(p2, tests2)
utils.solve(p2, 3)
