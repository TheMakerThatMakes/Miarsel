-- MIARSEL Knowledge Awareness
local Awareness = {}

function Awareness.inspect(graph, query)
    local matches = graph.search(query)
    if #matches == 0 then
        return { state = "unknown", query = query, matches = {} }
    end
    return { state = "known", query = query, matches = matches }
end

function Awareness.summary(graph, purpose)
    local nodes, edges = graph.count()
    return {
        concepts = nodes, relationships = edges,
        purpose = purpose.getStatement()
    }
end

return Awareness
