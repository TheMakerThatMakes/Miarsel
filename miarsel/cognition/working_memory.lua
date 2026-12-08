-- MIARSEL Short-Term Working Memory (session-local)
local WorkingMemory = {}
local items = {}

function WorkingMemory.put(key, value, importance)
    items[tostring(key)] = {
        value = value, importance = tonumber(importance) or 1,
        touched = os.clock()
    }
end
function WorkingMemory.get(key)
    local item = items[tostring(key)]
    return item and item.value or nil
end
function WorkingMemory.list()
    local result = {}
    for key, item in pairs(items) do
        table.insert(result, { key = key, value = item.value, importance = item.importance })
    end
    table.sort(result, function(a, b) return a.importance > b.importance end)
    return result
end
function WorkingMemory.clear() items = {} end
return WorkingMemory
