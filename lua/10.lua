local utils = require("lua/utils")

local tests = {
    {
        input = [[###################
#@#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################]],
        answer = 8,
    },
    {
        input = [[###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################]],
        answer = 28,
    },
    {
        input = [[#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################]],
        answer = 36,
    },
    {
        input = [[#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################]],
        answer = 48,
    },
    {
        input = [[###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################]],
        answer = 48384,
    },
}

local str_repl = {
    ["#"] = "░",
    ["%."] = " ",
    ["S"] = "",
    ["@"] = "",
}

local function p1(input)
    local matrices = { [1] = {} }
    local robots = { [1] = {} }
    local shelters = { [1] = {} }
    local curr_region = 1
    local x = 1
    for _, line in ipairs(input) do
        local y = 1
        if line == "" then
            curr_region = curr_region + 1
            matrices[curr_region] = {}
            robots[curr_region] = {}
            shelters[curr_region] = {}
            x = 1
            y = 1
        else
            local row = {}
            for tile in line:gmatch(".") do
                if tile == "@" then
                    robots[curr_region][#robots[curr_region] + 1] = { x = x, y = y }
                elseif tile == "S" then
                    shelters[curr_region][#shelters[curr_region] + 1] = { x = x, y = y }
                end

                row[#row + 1] = tile
                y = y + 1
            end
            matrices[curr_region][#matrices[curr_region] + 1] = row
            x = x + 1
        end
    end

    local dirs = {
        { 1, 0 },
        { -1, 0 },
        { 0, 1 },
        { 0, -1 },
    }

    local visited = {}
    local function set_visited(x, y)
        if visited[x] == nil then
            visited[x] = {}
        end
        visited[x][y] = true
    end

    local found_distances = {}

    local function flood_fill(curr_region, component, coords, distance)
        set_visited(coords.x, coords.y)
        for _, offset in ipairs(dirs) do
            -- Call flood_fill for all coords + offset if ".", no backtracking
            local x = coords.x + offset[1]
            local y = coords.y + offset[2]
            if visited[x] == nil then
                visited[x] = {}
            end
            if visited[x][y] == nil then
                local tile = matrices[curr_region][x][y]
                if tile == "." then
                    flood_fill(curr_region, component, { x = x, y = y }, distance + 1)
                elseif tile == "@" then
                    -- store the distance somewhere
                    for robot, r_coords in pairs(robots[curr_region]) do
                        if r_coords.x == x and r_coords.y == y then
                            if found_distances[curr_region][robot] == nil then
                                found_distances[curr_region][robot] = {}
                            end
                            found_distances[curr_region][robot][component] = distance
                            break
                        end
                    end
                    return
                end
            end
        end
    end

    local res = 1

    for i = 1, #matrices do
        local optimal = 0
        found_distances[i] = {}
        for component, shelter_coords in ipairs(shelters[i]) do
            visited = {}
            flood_fill(i, component, shelter_coords, 1)
            -- add up the distances for each robot
            for _, distances in pairs(found_distances[i]) do
                optimal = optimal + (distances[component] or 0)
            end
        end
        res = res * optimal
    end

    return res
end

local tests2 = {
    {
        input = [[###################
#@#...#.....#.....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################]],
        answer = 8,
    },
    {
        input = [[###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################]],
        answer = 21,
    },
    {
        input = [[#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################]],
        answer = 16,
    },
    {
        input = [[#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################]],
        answer = 34,
    },
    {
        input = [[###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################]],
        answer = 11424,
    },
}

local function p2(input)
    local matrices = { [1] = {} }
    local robots = { [1] = {} }
    local shelters = { [1] = {} }
    local curr_region = 1
    local x = 1
    for _, line in ipairs(input) do
        local y = 1
        if line == "" then
            curr_region = curr_region + 1
            matrices[curr_region] = {}
            robots[curr_region] = {}
            shelters[curr_region] = {}
            x = 1
            y = 1
        else
            local row = {}
            for tile in line:gmatch(".") do
                if tile == "@" then
                    robots[curr_region][#robots[curr_region] + 1] = { x = x, y = y }
                elseif tile == "S" then
                    shelters[curr_region][#shelters[curr_region] + 1] = { x = x, y = y }
                end

                row[#row + 1] = tile
                y = y + 1
            end
            matrices[curr_region][#matrices[curr_region] + 1] = row
            x = x + 1
        end
    end
    local dirs = {
        { 1, 0 },
        { -1, 0 },
        { 0, 1 },
        { 0, -1 },
    }

    local function heap_push(heap, node)
        heap[#heap + 1] = node
        local index = #heap
        while index > 1 do
            local parent = math.floor(index / 2)
            if heap[parent].f <= heap[index].f then
                break
            end
            heap[parent], heap[index] = heap[index], heap[parent]
            index = parent
        end
    end

    local function heap_pop(heap)
        local top = heap[1]
        local last = heap[#heap]
        heap[#heap] = nil
        if #heap > 0 then
            heap[1] = last
            local index = 1
            while true do
                local left = index * 2
                local right = left + 1
                local smallest = index
                if left <= #heap and heap[left].f < heap[smallest].f then
                    smallest = left
                end
                if right <= #heap and heap[right].f < heap[smallest].f then
                    smallest = right
                end
                if smallest == index then
                    break
                end
                heap[index], heap[smallest] = heap[smallest], heap[index]
                index = smallest
            end
        end
        return top
    end

    local res = 1

    for i = 1, #matrices do
        local matrix = matrices[i]
        local stride = #matrix[1] + 1

        local function cell_key(cell_x, cell_y)
            return cell_x * stride + cell_y
        end

        local next_cell = {}
        for cell_x, row in ipairs(matrix) do
            for cell_y, tile in ipairs(row) do
                if tile ~= "#" then
                    local key = cell_key(cell_x, cell_y)
                    next_cell[key] = {}
                    for d, offset in ipairs(dirs) do
                        local nx = cell_x + offset[1]
                        local ny = cell_y + offset[2]
                        local target = matrix[nx] and matrix[nx][ny]
                        if target and target ~= "#" then
                            next_cell[key][d] = cell_key(nx, ny)
                        else
                            next_cell[key][d] = key
                        end
                    end
                end
            end
        end

        local function distances_from(origin)
            local dist = { [cell_key(origin.x, origin.y)] = 0 }
            local queue = { origin }
            local head = 1
            while head <= #queue do
                local cell = queue[head]
                head = head + 1
                local key = cell_key(cell.x, cell.y)
                for _, offset in ipairs(dirs) do
                    local nx = cell.x + offset[1]
                    local ny = cell.y + offset[2]
                    local target = matrix[nx] and matrix[nx][ny]
                    if target and target ~= "#" then
                        local nkey = cell_key(nx, ny)
                        if dist[nkey] == nil then
                            dist[nkey] = dist[key] + 1
                            queue[#queue + 1] = { x = nx, y = ny }
                        end
                    end
                end
            end
            return dist
        end

        local function find_shelter(start)
            local seen = { [cell_key(start.x, start.y)] = true }
            local queue = { start }
            local head = 1
            while head <= #queue do
                local cell = queue[head]
                head = head + 1
                if matrix[cell.x][cell.y] == "S" then
                    return cell
                end
                for _, offset in ipairs(dirs) do
                    local nx = cell.x + offset[1]
                    local ny = cell.y + offset[2]
                    local target = matrix[nx] and matrix[nx][ny]
                    if target and target ~= "#" then
                        local key = cell_key(nx, ny)
                        if seen[key] == nil then
                            seen[key] = true
                            queue[#queue + 1] = { x = nx, y = ny }
                        end
                    end
                end
            end
        end

        local start_state = {}
        local target_state = {}
        local robot_distances = {}
        for r, robot in ipairs(robots[i]) do
            start_state[r] = cell_key(robot.x, robot.y)
            local shelter = find_shelter(robot)
            target_state[r] = cell_key(shelter.x, shelter.y)
            robot_distances[r] = distances_from(shelter)
        end

        local function state_key(state)
            return table.concat(state, ",")
        end

        local function is_goal(state)
            for r = 1, #target_state do
                if state[r] ~= target_state[r] then
                    return false
                end
            end
            return true
        end

        local function heuristic(state)
            local h = 0
            for r = 1, #state do
                local dist = robot_distances[r][state[r]] or 0
                if dist > h then
                    h = dist
                end
            end
            return h
        end

        local start_key = state_key(start_state)
        local heap = {}
        local best = { [start_key] = 0 }
        heap_push(heap, {
            f = heuristic(start_state),
            g = 0,
            key = start_key,
            state = start_state,
        })

        local optimal = 0
        while #heap > 0 do
            local node = heap_pop(heap)
            if node.g == best[node.key] then
                if is_goal(node.state) then
                    optimal = node.g
                    break
                end
                for d = 1, #dirs do
                    local next_state = {}
                    for r = 1, #node.state do
                        next_state[r] = next_cell[node.state[r]][d]
                    end
                    local key = state_key(next_state)
                    local g = node.g + 1
                    if best[key] == nil or g < best[key] then
                        best[key] = g
                        heap_push(heap, {
                            f = g + heuristic(next_state),
                            g = g,
                            key = key,
                            state = next_state,
                        })
                    end
                end
            end
        end

        res = res * optimal
    end

    return res
end

-- utils.test(p1, tests)
-- utils.solve(p1, 10)
utils.test(p2, tests2)
utils.solve(p2, 10)
