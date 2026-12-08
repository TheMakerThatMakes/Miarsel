-- MIARSEL Cognitive Graph
-- Persistent concepts and directed relationships.

local Graph = {}
local DATA_DIR = "/miarsel/data"
local FILE = DATA_DIR .. "/knowledge.db"
local data = { nodes = {}, edges = {}, nextId = 1 }

local function normalize(value)
    return string.lower(tostring(value or "")):gsub("^%s+", ""):gsub("%s+$", "")
end

local function save()
    if not fs.exists(DATA_DIR) then fs.makeDir(DATA_DIR) end
    local temp = FILE .. ".tmp"
    local handle = fs.open(temp, "w")
    if not handle then return false, "Cannot open knowledge storage." end
    handle.write(textutils.serialize(data))
    handle.close()
    if fs.exists(FILE) then fs.delete(FILE) end
    fs.move(temp, FILE)
    return true
end

local function load()
    if not fs.exists(FILE) then return true end
    local handle = fs.open(FILE, "r")
    if not handle then return false end
    local raw = handle.readAll()
    handle.close()
    local ok, saved = pcall(textutils.unserialize, raw)
    if not ok or type(saved) ~= "table" then return false end
    data.nodes = type(saved.nodes) == "table" and saved.nodes or {}
    data.edges = type(saved.edges) == "table" and saved.edges or {}
    data.nextId = tonumber(saved.nextId) or 1
    return true
end

local function findIndex(name)
    local key = normalize(name)
    for index, node in ipairs(data.nodes) do
        if node.key == key then return index, node end
    end
end

function Graph.initialize()
    return load()
end

function Graph.addConcept(name, kind, description, source)
    name = tostring(name or ""):gsub("^%s+", ""):gsub("%s+$", "")
    if name == "" then return false, "Concept name is empty." end
    local index, existing = findIndex(name)
    if existing then
        if kind and kind ~= "" then existing.kind = kind end
        if description and description ~= "" then existing.description = description end
        if source and source ~= "" then existing.source = source end
        existing.updated = os.date("%Y-%m-%d %H:%M:%S")
        local ok, err = save()
        return ok, existing, err
    end
    local node = {
        id = data.nextId, name = name, key = normalize(name),
        kind = kind or "concept", description = description or "",
        source = source or "administrator",
        created = os.date("%Y-%m-%d %H:%M:%S")
    }
    data.nextId = data.nextId + 1
    table.insert(data.nodes, node)
    local ok, err = save()
    if not ok then return false, err end
    return true, node
end

function Graph.getConcept(name)
    local _, node = findIndex(name)
    return node
end

function Graph.connect(fromName, relation, toName, strength, source)
    local from = Graph.getConcept(fromName)
    local to = Graph.getConcept(toName)
    if not from or not to then return false, "Both concepts must exist first." end
    relation = normalize(relation)
    if relation == "" then return false, "Relationship is empty." end
    for _, edge in ipairs(data.edges) do
        if edge.from == from.id and edge.to == to.id and edge.relation == relation then
            edge.strength = math.max(tonumber(edge.strength) or 1, tonumber(strength) or 1)
            local ok, err = save()
            return ok, edge, err
        end
    end
    local edge = {
        from = from.id, to = to.id, relation = relation,
        strength = tonumber(strength) or 1, source = source or "administrator"
    }
    table.insert(data.edges, edge)
    local ok, err = save()
    if not ok then return false, err end
    return true, edge
end

function Graph.getRelated(name, relation)
    local node = Graph.getConcept(name)
    local results = {}
    if not node then return results end
    relation = relation and normalize(relation) or nil
    for _, edge in ipairs(data.edges) do
        if edge.from == node.id and (not relation or edge.relation == relation) then
            for _, candidate in ipairs(data.nodes) do
                if candidate.id == edge.to then
                    table.insert(results, { concept = candidate, relation = edge.relation, strength = edge.strength })
                    break
                end
            end
        end
    end
    return results
end

function Graph.search(query)
    local key = normalize(query)
    local results = {}
    if key == "" then return results end
    for _, node in ipairs(data.nodes) do
        if node.key:find(key, 1, true) or normalize(node.description):find(key, 1, true) then
            table.insert(results, node)
        end
    end
    return results
end

function Graph.list()
    local result = {}
    for _, node in ipairs(data.nodes) do table.insert(result, node) end
    return result
end

function Graph.getEdges()
    local result = {}
    for _, edge in ipairs(data.edges) do table.insert(result, edge) end
    return result
end

function Graph.count()
    return #data.nodes, #data.edges
end

function Graph.clear()
    data = { nodes = {}, edges = {}, nextId = 1 }
    return save()
end

Graph.initialize()
return Graph
