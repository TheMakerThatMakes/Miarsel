local Monitor = {}

local Events = dofile("/miarsel/core/events.lua")

local function checkStorage()
    local free = fs.getFreeSpace("/")

    return {
        free = free,
        available = free ~= 0
    }
end

function Monitor.inspect()
    local storage = checkStorage()

    local report = {
        computerID = os.getComputerID(),
        computerLabel = os.getComputerLabel() or "Unnamed",
        computerVersion = os.version(),
        storageFree = storage.free,
        storageAvailable = storage.available,
        time = os.date("%Y-%m-%d %H:%M:%S")
    }

    Events.emit("security.inspection", report)

    if not storage.available then
        Events.emit("security.warning", {
            message = "Storage may be full or unavailable."
        })
    end

    return report
end

function Monitor.status()
    return Monitor.inspect()
end

return Monitor