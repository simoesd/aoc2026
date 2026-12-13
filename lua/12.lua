local utils = require("lua/utils")

local NSEW = {
    N = { x = 0, y = -1, opposite = "S" },
    E = { x = 1, y = 0, opposite = "W" },
    S = { x = 0, y = 1, opposite = "N" },
    W = { x = -1, y = 0, opposite = "E" },
}

local tests = {
    {
        input = [[Room "T":

92tt9
2929t
TTt2T
ttt29
99t9t

##.##
##..#
..#..
#...#
##.##


Room "t":

t9tt9
9t2tt
t9t9t
tt22t
9tt29

##.##
##..#
..#..
#..##
##.##


Room "9":

92229
ttt9t
t2ttt
t9t29
9tt9t

##.##
###.#
..#..
#.###
##.##


Room "2":

92299
222t2
222t2
9t222
29229

##.##
#..##
..#..
##..#
##.##]],
        answer = 19472200,
    },
}

local function p1(input, base_room, expansion_count)
    local mundane_rooms = {}
    local recursive_rooms = {}
    local current_room = nil
    local is_mundane = false
    --tmp
    local doors = {}
    local row_doors = {}
    local x, y = 0, 0
    for _, line in ipairs(input) do
        if line ~= "" then
            local room = line:match('Room "(.)":')
            if room ~= nil then
                if current_room ~= nil then
                    for _, door in ipairs(row_doors) do
                        doors[current_room].S = door
                    end
                end
                current_room = room
                mundane_rooms[current_room] = {}
                recursive_rooms[current_room] = {}
                doors[current_room] = {}
                row_doors = {}
                x, y = 0, 0
            else
                local row = {}
                for tile in line:gmatch(".") do
                    is_mundane = tile == "#" or tile == "."
                    row[#row + 1] = tile
                end
                if is_mundane then
                    y = y + 1
                    row_doors = {}
                    for col, tile in ipairs(row) do
                        x = col
                        if tile == "." then
                            if y == 1 or x == 1 or x == #row then
                                local direction = y == 1 and "N" or (x == 1 and "W" or "E")
                                doors[current_room][direction] = { x = x, y = y }
                            else
                                row_doors[#row_doors + 1] = { x = x, y = y }
                            end
                        end
                    end
                    mundane_rooms[current_room][#mundane_rooms[current_room] + 1] = row
                else
                    recursive_rooms[current_room][#recursive_rooms[current_room] + 1] = row
                end
            end
        end
    end
    if current_room ~= nil then
        for _, door in ipairs(row_doors) do
            doors[current_room].S = door
        end
    end

    local door_distances = {
        ["."] = {
            N = { E = 1, S = 1, W = 1 },
            E = { N = 1, S = 1, W = 1 },
            S = { N = 1, E = 1, W = 1 },
            W = { N = 1, E = 1, S = 1 },
        },
    }

    local function calculate_distances(room_layout, starts, from_side)
        local num_cols = #room_layout[1]
        local best = {}
        local queue = {}
        local side_distances = from_side and {} or nil
        local transition_cost = from_side and 1 or 0

        local function enqueue(x, y, entry, distance)
            local key = (y * num_cols + x) .. entry
            if best[key] == nil or distance < best[key] then
                best[key] = distance
                queue[#queue + 1] = { x = x, y = y, entry = entry, distance = distance }
            end
        end

        if starts ~= nil then
            for _, start in ipairs(starts) do
                enqueue(start.x, start.y, start.entry, 0)
            end
        elseif from_side == "N" or from_side == "S" then
            local y = from_side == "N" and 1 or #room_layout
            for x = 1, num_cols do
                enqueue(x, y, from_side, 0)
            end
        else
            local x = from_side == "W" and 1 or num_cols
            for y = 1, #room_layout do
                enqueue(x, y, from_side, 0)
            end
        end

        local head = 1
        while head <= #queue do
            local state = queue[head]
            head = head + 1
            local key = (state.y * num_cols + state.x) .. state.entry
            if best[key] == state.distance then
                local costs = door_distances[room_layout[state.y][state.x]]
                for to, offset in pairs(NSEW) do
                    local cost = costs and costs[state.entry] and costs[state.entry][to]
                    local next_x, next_y = state.x + offset.x, state.y + offset.y
                    local next_row = room_layout[next_y]
                    local next_tile = next_row and next_row[next_x]
                    if cost then
                        if next_tile and door_distances[next_tile] then
                            enqueue(next_x, next_y, offset.opposite, state.distance + cost + transition_cost)
                        elseif not next_tile and side_distances and to ~= from_side then
                            local candidate = state.distance + cost
                            if side_distances[to] == nil or candidate < side_distances[to] then
                                side_distances[to] = candidate
                            end
                        end
                    end
                end
            end
        end

        return best, side_distances
    end

    for room, room_layout in pairs(mundane_rooms) do
        door_distances[room] = {}
        local num_cols = #room_layout[1]
        for from_direction, start in pairs(doors[room]) do
            local best = calculate_distances(room_layout, {
                { x = start.x, y = start.y, entry = from_direction },
            })
            door_distances[room][from_direction] = {}
            for to_direction, goal in pairs(doors[room]) do
                local distance = nil
                for entry in pairs(NSEW) do
                    local candidate = best[(goal.y * num_cols + goal.x) .. entry]
                    if candidate and (distance == nil or candidate < distance) then
                        distance = candidate
                    end
                end
                door_distances[room][from_direction][to_direction] = distance ~= 0 and distance or nil
            end
        end
    end

    for _ = 1, expansion_count - 1 do
        local recursive_door_distances = {}
        for room, room_layout in pairs(recursive_rooms) do
            recursive_door_distances[room] = {}
            for from_direction in pairs(NSEW) do
                local _, side_distances = calculate_distances(room_layout, nil, from_direction)
                recursive_door_distances[room][from_direction] = side_distances
            end
        end

        for room, room_distances in pairs(recursive_door_distances) do
            door_distances[room] = room_distances
        end
    end

    local base_room_layout = recursive_rooms[base_room]
    local _, side_distances = calculate_distances(base_room_layout, nil, "W")
    return side_distances.E
end

utils.test(function(input)
    return p1(input, "T", 9)
end, tests)
utils.solve(function(input)
    return p1(input, "T", 9)
end, 12)
