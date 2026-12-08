-- MIARSEL Spreading Activation Engine
local Activation = {}
local levels = {}

function Activation.pulse(id, amount)
    amount = tonumber(amount) or 1
    levels[id] = math.min(10, (levels[id] or 0) + amount)
end

function Activation.spread(graph, factor)
    factor = tonumber(factor) or 0.35
    local additions = {}
    for _, edge in ipairs(graph.getEdges()) do
        local active = levels[edge.from] or 0
        if active > 0.05 then
            local amount = active * factor * (tonumber(edge.strength) or 1)
            additions[edge.to] = (additions[edge.to] or 0) + amount
        end
    end
    for id, amount in pairs(additions) do
        levels[id] = math.min(10, (levels[id] or 0) + amount)
    end
end

function Activation.decay(rate)
    rate = tonumber(rate) or 0.82
    for id, value in pairs(levels) do
        value = value * rate
        if value < 0.025 then levels[id] = nil else levels[id] = value end
    end
end

function Activation.get(id) return levels[id] or 0 end
function Activation.all()
    local result = {}
    for id, value in pairs(levels) do result[id] = value end
    return result
end
function Activation.clear() levels = {} end
return Activation
