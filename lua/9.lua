local utils = require("lua/utils")

local tests = {
    {
        input = [[...#..
......
F...F.
L..7..
......
...#..]],
        answer = 290521,
    },
    { input = [[F-7
|#|
L-J]], answer = 50104 },
    {
        input = [[..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........]],
        answer = 1853455,
    },
    {
        input = [[F7F-.....7
|||F..|L..
..||FJL-..
...LJF-..J
L..7#L..-7
F..JF-.F7|
|F7#L..|||
|||F...JLJ
||||..---7
LJLJL----J]],
        answer = 1853455,
    },
}

local tests2 = {
    {
        input = [[...#..
......
F...F.
L..7..
......
...#..]],
        answer = 662985,
    },
    {
        input = [[F-7#F7
L7|FJ|
FJLJFJ
L7F7L7
FJ|L7|
L-J#LJ]],
        answer = 662985,
    },
    { input = [[F-7
|#|
L-J]], answer = 50104 },
    {
        input = [[..........
.|.F..|...
..|....-..
...L.F-..J
L...#...-.
.....-...|
..7#L..|..
|.........
..||..-.-.
..........]],
        answer = 2663193,
    },
    {
        input = [[F7F-7F7F-7
|||FJ||L7|
||||FJL-J|
|LJLJF---J
L--7#L---7
F--JF-7F7|
|F7#L7||||
|||F7|LJLJ
|||||L---7
LJLJL----J]],
        answer = 2663193,
    },
}

local str_repl = {
    ["#"] = "░",
    ["%."] = "🯰",
    ["F"] = "┌",
    ["7"] = "┐",
    ["J"] = "┘",
    ["L"] = "└",
    ["|"] = "│",
    ["-"] = "─",
}

local function get_matrix(input)
    local padding = { "#" }
    for i = 1, #input[1] do
        padding[#padding + 1] = "#"
    end
    padding[#padding + 1] = "#"

    local matrix = { padding }
    for _, l in ipairs(input) do
        l = "#" .. l .. "#"
        local line = {}
        for w in l:gmatch(".") do
            line[#line + 1] = w
        end
        matrix[#matrix + 1] = line
    end
    matrix[#matrix + 1] = padding

    return matrix
end

local function p1(input)
    local matrix = get_matrix(input)
    local base_times = {
        ["."] = 0,
        ["#"] = 0,
        ["|"] = 2,
        ["-"] = 3,
        ["F"] = 5,
        ["7"] = 7,
        ["L"] = 11,
        ["J"] = 13,
    }

    local solved_none = false
    while not solved_none do
        solved_none = true
        for x = 2, #matrix - 1 do
            for y = 2, #matrix[x] - 1 do
                local xy_poss = {
                    ["|"] = true,
                    ["-"] = true,
                    ["F"] = true,
                    ["7"] = true,
                    ["L"] = true,
                    ["J"] = true,
                }

                if matrix[x][y] == "." then
                    -- Fully ambiguous
                    if
                        matrix[x + 1][y] == "."
                        and matrix[x - 1][y] == "."
                        and matrix[x][y + 1] == "."
                        and matrix[x][y - 1] == "."
                    then
                        goto continue
                    end

                    -- Block right
                    if
                        matrix[x][y + 1] == "#"
                        or matrix[x][y + 1] == "|"
                        or matrix[x][y + 1] == "F"
                        or matrix[x][y + 1] == "L"
                    then
                        xy_poss["-"] = nil
                        xy_poss["F"] = nil
                        xy_poss["L"] = nil
                    end
                    -- Block left
                    if
                        matrix[x][y - 1] == "#"
                        or matrix[x][y - 1] == "|"
                        or matrix[x][y - 1] == "7"
                        or matrix[x][y - 1] == "J"
                    then
                        xy_poss["-"] = nil
                        xy_poss["7"] = nil
                        xy_poss["J"] = nil
                    end
                    -- Block up
                    if
                        matrix[x - 1][y] == "#"
                        or matrix[x - 1][y] == "-"
                        or matrix[x - 1][y] == "L"
                        or matrix[x - 1][y] == "J"
                    then
                        xy_poss["|"] = nil
                        xy_poss["L"] = nil
                        xy_poss["J"] = nil
                    end
                    -- Block down
                    if
                        matrix[x + 1][y] == "#"
                        or matrix[x + 1][y] == "-"
                        or matrix[x + 1][y] == "7"
                        or matrix[x + 1][y] == "F"
                    then
                        xy_poss["|"] = nil
                        xy_poss["7"] = nil
                        xy_poss["F"] = nil
                    end

                    if -- Force right
                        matrix[x][y + 1] == "7"
                        or matrix[x][y + 1] == "J"
                        or matrix[x][y + 1] == "-"
                    then
                        xy_poss["7"] = nil
                        xy_poss["J"] = nil
                        xy_poss["|"] = nil
                    end

                    if -- Force left
                        matrix[x][y - 1] == "F"
                        or matrix[x][y - 1] == "L"
                        or matrix[x][y - 1] == "-"
                    then
                        xy_poss["F"] = nil
                        xy_poss["L"] = nil
                        xy_poss["|"] = nil
                    end

                    if -- Force up
                        matrix[x - 1][y] == "F"
                        or matrix[x - 1][y] == "7"
                        or matrix[x - 1][y] == "|"
                    then
                        xy_poss["F"] = nil
                        xy_poss["7"] = nil
                        xy_poss["-"] = nil
                    end

                    if -- Force down
                        matrix[x + 1][y] == "J"
                        or matrix[x + 1][y] == "L"
                        or matrix[x + 1][y] == "|"
                    then
                        xy_poss["J"] = nil
                        xy_poss["L"] = nil
                        xy_poss["-"] = nil
                    end

                    local poss_count = vim.tbl_count(xy_poss)
                    if poss_count == 1 then
                        for v, _ in pairs(xy_poss) do
                            matrix[x][y] = v
                            solved_none = false
                            break
                        end
                    elseif poss_count == 0 then
                        matrix[x][y] = "#"
                    end
                end

                ::continue::
            end
        end
    end

    local total = 0
    for x = 2, #matrix - 1 do
        for y = 2, #matrix[x] - 1 do
            -- Subtract 2 from each due to the padding rows/columns, as well as the factor starting at 1
            total = total + (base_times[matrix[x][y]] * (x - 1 + ((y - 2) * 1000)))
        end
    end

    return total
end

local pipe_jumps = {}
local jump_width = 0
local dir_ids = { up = 1, down = 2, left = 3, right = 4 }

local function get_jump(x, y, dir)
    return pipe_jumps[((x * jump_width + y) * 4) + dir_ids[dir]]
end

local function would_close_loop(matrix, x, y, char, cache_writes)
    local previous = matrix[x][y]
    matrix[x][y] = char
    jump_width = #matrix[1]
    local pipe_map = {}
    local unvisited_pipes = 0
    for i = 2, #matrix - 1 do
        for j = 2, #matrix[i] - 1 do
            if matrix[i][j] ~= "." and matrix[i][j] ~= "#" then
                if pipe_map[i] == nil then
                    pipe_map[i] = {}
                end
                pipe_map[i][j] = true
                unvisited_pipes = unvisited_pipes + 1
            end
        end
    end

    local dirs = {
        start = {
            ["|"] = { dir = "up", offset = { x = 1, y = 0 } },
            ["L"] = { dir = "left", offset = { x = 0, y = 1 } },
            ["J"] = { dir = "right", offset = { x = 0, y = -1 } },
            ["F"] = { dir = "left", offset = { x = 0, y = 1 } },
            ["7"] = { dir = "right", offset = { x = 0, y = -1 } },
            ["-"] = { dir = "left", offset = { x = 0, y = 1 } },
        },
        up = {
            ["|"] = { dir = "up", offset = { x = 1, y = 0 } },
            ["L"] = { dir = "left", offset = { x = 0, y = 1 } },
            ["J"] = { dir = "right", offset = { x = 0, y = -1 } },
        },
        down = {
            ["|"] = { dir = "down", offset = { x = -1, y = 0 } },
            ["F"] = { dir = "left", offset = { x = 0, y = 1 } },
            ["7"] = { dir = "right", offset = { x = 0, y = -1 } },
        },
        left = {
            ["-"] = { dir = "left", offset = { x = 0, y = 1 } },
            ["J"] = { dir = "down", offset = { x = -1, y = 0 } },
            ["7"] = { dir = "up", offset = { x = 1, y = 0 } },
        },
        right = {
            ["-"] = { dir = "right", offset = { x = 0, y = -1 } },
            ["L"] = { dir = "down", offset = { x = -1, y = 0 } },
            ["F"] = { dir = "up", offset = { x = 1, y = 0 } },
        },
    }

    -- Recursively navigate the circuit. Cached paths only ever end at a "."; when a
    -- cached path is followed, its interior does not need to be visited again.
    local function follow_pipe(i, j, dir)
        if matrix[i][j] == "." then
            return i, j, dir, 0, false
        end

        if pipe_map[i][j] == nil then
            return i, j, dir, 0, true
        end

        local jump = get_jump(i, j, dir)
        if jump ~= nil then
            pipe_map[i][j] = nil
            local end_x, end_y, end_dir, count, looped = follow_pipe(jump.ex, jump.ey, jump.edir)
            return end_x, end_y, end_dir, jump.count + count, looped
        end

        -- As you navigate, remove coords from the full map
        pipe_map[i][j] = nil
        local next_args = dirs[dir][matrix[i][j]]
        local end_x, end_y, end_dir, count, looped =
            follow_pipe(i + next_args.offset.x, j + next_args.offset.y, next_args.dir)

        if cache_writes and not looped then
            pipe_jumps[((i * jump_width + j) * 4) + dir_ids[dir]] = {
                ex = end_x,
                ey = end_y,
                edir = end_dir,
                count = count + 1,
            }
        end

        return end_x, end_y, end_dir, count + 1, looped
    end

    local start_args = dirs.start[matrix[x][y]]
    local start_x, start_y = x + start_args.offset.x, y + start_args.offset.y
    local _, _, _, visited, looped = follow_pipe(start_x, start_y, start_args.dir)
    matrix[x][y] = previous

    return looped and (unvisited_pipes - visited > 0)
end

local function get_possible_chars(matrix, x, y, start, cache_writes)
    local xy_poss = {
        ["|"] = true,
        ["-"] = true,
        ["F"] = true,
        ["7"] = true,
        ["L"] = true,
        ["J"] = true,
    }
    if start ~= nil then
        xy_poss = start
    end

    -- Block right
    if matrix[x][y + 1] == "#" or matrix[x][y + 1] == "|" or matrix[x][y + 1] == "F" or matrix[x][y + 1] == "L" then
        xy_poss["-"] = nil
        xy_poss["F"] = nil
        xy_poss["L"] = nil
    end
    -- Block left
    if matrix[x][y - 1] == "#" or matrix[x][y - 1] == "|" or matrix[x][y - 1] == "7" or matrix[x][y - 1] == "J" then
        xy_poss["-"] = nil
        xy_poss["7"] = nil
        xy_poss["J"] = nil
    end
    -- Block up
    if matrix[x - 1][y] == "#" or matrix[x - 1][y] == "-" or matrix[x - 1][y] == "L" or matrix[x - 1][y] == "J" then
        xy_poss["|"] = nil
        xy_poss["L"] = nil
        xy_poss["J"] = nil
    end
    -- Block down
    if matrix[x + 1][y] == "#" or matrix[x + 1][y] == "-" or matrix[x + 1][y] == "7" or matrix[x + 1][y] == "F" then
        xy_poss["|"] = nil
        xy_poss["7"] = nil
        xy_poss["F"] = nil
    end

    if -- Force right
        matrix[x][y + 1] == "7"
        or matrix[x][y + 1] == "J"
        or matrix[x][y + 1] == "-"
    then
        xy_poss["7"] = nil
        xy_poss["J"] = nil
        xy_poss["|"] = nil
    end

    if -- Force left
        matrix[x][y - 1] == "F"
        or matrix[x][y - 1] == "L"
        or matrix[x][y - 1] == "-"
    then
        xy_poss["F"] = nil
        xy_poss["L"] = nil
        xy_poss["|"] = nil
    end

    if -- Force up
        matrix[x - 1][y] == "F"
        or matrix[x - 1][y] == "7"
        or matrix[x - 1][y] == "|"
    then
        xy_poss["F"] = nil
        xy_poss["7"] = nil
        xy_poss["-"] = nil
    end

    if -- Force down
        matrix[x + 1][y] == "J"
        or matrix[x + 1][y] == "L"
        or matrix[x + 1][y] == "|"
    then
        xy_poss["J"] = nil
        xy_poss["L"] = nil
        xy_poss["-"] = nil
    end

    for char, _ in pairs(xy_poss) do
        if would_close_loop(matrix, x, y, char, cache_writes) then
            xy_poss[char] = nil
        end
    end

    return xy_poss
end

local function find_guaranteed(matrix, cache_writes)
    local solved_none = false
    while not solved_none do
        solved_none = true
        for x = 2, #matrix - 1 do
            for y = 2, #matrix[x] - 1 do
                if
                    matrix[x][y] == "."
                    and not (
                        matrix[x + 1][y] == "."
                        and matrix[x - 1][y] == "."
                        and matrix[x][y + 1] == "."
                        and matrix[x][y - 1] == "."
                    )
                then
                    local possible = get_possible_chars(matrix, x, y, nil, cache_writes)
                    local poss_count = vim.tbl_count(possible)
                    if poss_count == 1 then
                        for v, _ in pairs(possible) do
                            matrix[x][y] = v
                            solved_none = false
                        end
                    elseif poss_count == 0 then
                        return false
                    end
                end
            end
        end
    end

    return true
end

local function p2(input)
    pipe_jumps = {}
    local matrix = get_matrix(input)
    local base_times = {
        ["."] = 0,
        ["#"] = 0,
        ["|"] = 2,
        ["-"] = 3,
        ["F"] = 5,
        ["7"] = 7,
        ["L"] = 11,
        ["J"] = 13,
    }

    find_guaranteed(matrix, true)

    local missing = true
    while missing do
        for x = 2, #matrix - 1 do
            for y = 2, #matrix[x] - 1 do
                if
                    matrix[x][y] == "."
                    and not (
                        matrix[x + 1][y] == "."
                        and matrix[x - 1][y] == "."
                        and matrix[x][y + 1] == "."
                        and matrix[x][y - 1] == "."
                    )
                then
                    local possible = get_possible_chars(matrix, x, y, nil, true)
                    local poss_count = vim.tbl_count(possible)
                    local attempt = {}

                    if poss_count == 1 then
                        attempt = { 1 }
                    else
                        for v, _ in pairs(possible) do
                            local clone = utils.clone_table(matrix)
                            clone[x][y] = v
                            local valid = find_guaranteed(clone, false)
                            if valid then
                                attempt[#attempt + 1] = v
                            end
                        end
                    end

                    if #attempt == 1 then
                        matrix[x][y] = attempt[1]
                        find_guaranteed(matrix, true)
                    end
                end
            end
        end

        missing = false
        for x = 2, #matrix - 1 do
            for y = 2, #matrix[x] - 1 do
                if matrix[x][y] == "." then
                    missing = true
                end
            end
        end
    end

    local total = 0
    for x = 2, #matrix - 1 do
        for y = 2, #matrix[x] - 1 do
            -- Subtract 2 from each due to the padding rows/columns, as well as the factor starting at 1
            total = total + (base_times[matrix[x][y]] * (x - 1 + ((y - 2) * 1000)))
        end
    end

    return total
end

utils.test(p1, tests)
utils.solve(p1, 9)
utils.test(p2, tests2)
utils.solve(p2, 9)
