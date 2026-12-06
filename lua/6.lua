local utils = require("lua/utils")
local tests = {
    { input = [[7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3]], answer = 6 },
}

local tests2 = {
    {
        input = [[7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3]],
        answer = "12,22",
        find = "7",
        known_coords = { ["1"] = { x = 11, y = 20 }, ["2"] = { x = 10, y = 22 }, ["3"] = { x = 12, y = 20 } },
    },
}
p2_extra_input = {
    known_coords = {
        ["1"] = { x = 47, y = 30 },
        ["2"] = { x = 29, y = 59 },
        ["3"] = { x = 56, y = 35 },
    },
    find = "2026",
}

local function build_adj(input)
    local adj = {}
    for _, connection in ipairs(input) do
        local pivot = connection:match("(.*)-")
        if adj[pivot] == nil then
            adj[pivot] = {}
        end
        for target in connection:gmatch("[-,](%d*)") do
            if adj[target] == nil then
                adj[target] = {}
            end
            adj[target][#adj[target] + 1] = pivot
            adj[pivot][#adj[pivot] + 1] = target
        end
    end
    return adj
end

local function find_corners(adj)
    local corners = {}
    for k, v in pairs(adj) do
        if #v == 2 then
            corners[#corners + 1] = k
            if #corners == 3 then
                return corners
            end
        end
    end
end

local function bfs(adj, start)
    local queue = { start }
    local distances = { [start] = 0 }

    while #queue > 0 do
        local curr = table.remove(queue, 1)

        for _, v in ipairs(adj[curr]) do
            if distances[v] == nil then
                distances[v] = distances[curr] + 1
                queue[#queue + 1] = v
            end
        end
    end
    return distances
end

local function p1(input)
    local adj = build_adj(input)
    local corners = find_corners(adj)

    local dist1 = bfs(adj, corners[1])
    local dist2 = bfs(adj, corners[2])
    local dist3 = bfs(adj, corners[3])

    for node, _ in pairs(adj) do
        if dist1[node] == dist2[node] and dist2[node] == dist3[node] then
            return tonumber(node)
        end
    end
end

local function p2(input, known_coords, find)
    local adj = build_adj(input)
    local corners = find_corners(adj)
    local dist_pa, pa = bfs(adj, corners[1]), corners[1]

    local dist_pb, pb = nil, nil

    if dist_pa[corners[2]] > dist_pa[corners[3]] then
        dist_pb, pb = bfs(adj, corners[3]), corners[3]
    else
        dist_pb, pb = bfs(adj, corners[2]), corners[2]
    end

    local full_coords = { [pa] = { x = 0, y = 0 }, [pb] = { x = dist_pa[pb], y = 0 } }
    local queue = { pa }

    while #queue > 0 do
        local curr = table.remove(queue, 1)

        for _, v in ipairs(adj[curr]) do
            if full_coords[v] == nil then
                if dist_pa[v] - dist_pa[curr] == dist_pb[v] - dist_pb[curr] then -- Moving vertically
                    if dist_pa[v] > dist_pa[curr] then -- Moving down
                        full_coords[v] = { x = full_coords[curr].x, y = full_coords[curr].y + 1 }
                    else
                        full_coords[v] = { x = full_coords[curr].x, y = full_coords[curr].y - 1 }
                    end
                else -- Moving horizontally
                    if dist_pa[v] > dist_pa[curr] then -- Moving right
                        full_coords[v] = { x = full_coords[curr].x + 1, y = full_coords[curr].y }
                    else
                        full_coords[v] = { x = full_coords[curr].x - 1, y = full_coords[curr].y }
                    end
                end
                queue[#queue + 1] = v
            end
        end
        local found_all = full_coords[find] ~= nil
        for k, _ in pairs(known_coords) do
            found_all = found_all and (full_coords[k] ~= nil)
        end

        if found_all then
            break
        end
    end

    local orientation_matrixes = {
        { 1, 0, 0, 1 },
        { 0, -1, 1, 0 },
        { -1, 0, 0, -1 },
        { 0, 1, -1, 0 },
        { -1, 0, 0, 1 },
        { 1, 0, 0, -1 },
        { 0, 1, 1, 0 },
        { 0, -1, -1, 0 },
    }

    local function apply(matrix, point)
        return {
            x = matrix[1] * point.x + matrix[2] * point.y,
            y = matrix[3] * point.x + matrix[4] * point.y,
        }
    end

    local transformation = nil
    local x_t = nil
    local y_t = nil

    for _, mat in ipairs(orientation_matrixes) do
        x_t = nil
        y_t = nil
        for p, coords in pairs(known_coords) do
            local transformed_coords = apply(mat, full_coords[p])
            local px_t = coords.x - transformed_coords.x
            local py_t = coords.y - transformed_coords.y
            if x_t == nil and y_t == nil then
                x_t = px_t
                y_t = py_t
            elseif x_t ~= px_t or y_t ~= py_t then
                goto continue
            end
        end

        transformation = mat
        goto brk
        ::continue::
    end
    ::brk::

    local transformed_find = apply(transformation, full_coords[find])
    return transformed_find.x + x_t .. "," .. transformed_find.y + y_t
end

utils.test(p1, tests)
utils.test(function(x)
    return p2(x, tests2[1].known_coords, tests2[1].find)
end, tests2)
utils.solve(p1, 6)
utils.solve(function(x)
    return p2(x, p2_extra_input.known_coords, p2_extra_input.find)
end, 6)
