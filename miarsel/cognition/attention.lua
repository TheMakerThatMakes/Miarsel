-- MIARSEL Attention Selection
local Attention = {}

function Attention.select(graph, activation, limit)
    limit = tonumber(limit) or 8
    local ranked = {}
    for id, strength in pairs(activation.all()) do
        for _, node in ipairs(graph.list()) do
            if node.id == id then
                table.insert(ranked, { node = node, strength = strength })
                break
            end
        end
    end
    table.sort(ranked, function(a, b) return a.strength > b.strength end)
    local selected = {}
    for index = 1, math.min(limit, #ranked) do selected[index] = ranked[index] end
    return selected
end

return Attention
