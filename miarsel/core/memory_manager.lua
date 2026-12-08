local MemoryManager = {}

local Memory = dofile("/miarsel/memory.lua")

function MemoryManager.remember(text)
    return Memory.remember(text)
end

function MemoryManager.record(text)
    return Memory.recordEvent(text)
end

function MemoryManager.search(query)
    return Memory.search(query)
end

function MemoryManager.getAll()
    return Memory.recall()
end

function MemoryManager.forget(id)
    return Memory.forget(id)
end

return MemoryManager