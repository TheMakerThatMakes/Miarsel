-- MIARSEL Symbolic Reasoning
local Reasoning = {}

function Reasoning.isA(graph, subject, category, maxDepth)
    maxDepth = tonumber(maxDepth) or 12
    local start = graph.getConcept(subject)
    local target = string.lower(tostring(category or ""))
    if not start then return false, "I do not know the concept '" .. tostring(subject) .. "'." end
    local queue = { { id = start.id, depth = 0 } }
    local visited = { [start.id] = true }
    local nodes = graph.list()
    local edges = graph.getEdges()
    while #queue > 0 do
        local current = table.remove(queue, 1)
        if current.depth < maxDepth then
            for _, edge in ipairs(edges) do
                if edge.from == current.id and (edge.relation == "is_a" or edge.relation == "is") then
                    for _, node in ipairs(nodes) do
                        if node.id == edge.to then
                            if node.key == target then return true, node end
                            if not visited[node.id] then
                                visited[node.id] = true
                                table.insert(queue, { id = node.id, depth = current.depth + 1 })
                            end
                            break
                        end
                    end
                end
            end
        end
    end
    return false, "No known classification connects those concepts."
end

function Reasoning.explain(graph, name)
    local node = graph.getConcept(name)
    if not node then return nil end
    return { concept = node, relationships = graph.getRelated(name) }
end

function Reasoning.infer(graph, subject, relation)
    return graph.getRelated(subject, relation)
end

return Reasoning
