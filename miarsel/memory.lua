-- MIARSEL v0.2
-- Persistent Memory System

local Memory = {}

local DATA_DIR = "/miarsel/data"
local MEMORY_FILE = DATA_DIR .. "/memory.db"

local function loadMemory()
    if not fs.exists(DATA_DIR) then
        fs.makeDir(DATA_DIR)
    end

    if not fs.exists(MEMORY_FILE) then
        return {
            facts = {},
            events = {},
            nextId = 1
        }
    end

    local file = fs.open(MEMORY_FILE, "r")
    if not file then
        return nil
    end

    local content = file.readAll()
    file.close()

    local success, data = pcall(textutils.unserialize, content)

    if success and type(data) == "table" then
        data.facts = data.facts or {}
        data.events = data.events or {}
        data.nextId = data.nextId or 1
        return data
    end

    return nil
end

local function saveMemory(data)
    if not fs.exists(DATA_DIR) then
        fs.makeDir(DATA_DIR)
    end

    local file = fs.open(MEMORY_FILE, "w")

    if not file then
        return false
    end

    file.write(textutils.serialize(data))
    file.close()

    return true
end

function Memory.remember(text)
    local data = loadMemory()

    if not data then
        return false, "Memory storage could not be loaded."
    end

    local entry = {
        id = data.nextId,
        text = text,
        date = os.date("%Y-%m-%d %H:%M:%S")
    }

    data.nextId = data.nextId + 1

    table.insert(data.facts, entry)

    if not saveMemory(data) then
        return false, "Could not save memory."
    end

    return true, entry.id
end

function Memory.recordEvent(text)
    local data = loadMemory()

    if not data then
        return false, "Memory storage could not be loaded."
    end

    local entry = {
        id = data.nextId,
        text = text,
        date = os.date("%Y-%m-%d %H:%M:%S")
    }

    data.nextId = data.nextId + 1

    table.insert(data.events, entry)

    if not saveMemory(data) then
        return false, "Could not save event."
    end

    return true, entry.id
end

function Memory.recall()
    return loadMemory()
end

function Memory.search(query)
    local data = loadMemory()

    if not data then
        return nil
    end

    local results = {}
    query = string.lower(query or "")

    for _, entry in ipairs(data.facts) do
        if string.find(string.lower(entry.text), query, 1, true) then
            table.insert(results, entry)
        end
    end

    for _, entry in ipairs(data.events) do
        if string.find(string.lower(entry.text), query, 1, true) then
            table.insert(results, entry)
        end
    end

    return results
end

function Memory.forget(id)
    local data = loadMemory()

    if not data then
        return false
    end

    id = tonumber(id)

    for _, category in ipairs({data.facts, data.events}) do
        for i = #category, 1, -1 do
            if category[i].id == id then
                table.remove(category, i)
                return saveMemory(data)
            end
        end
    end

    return false
end

return Memory
