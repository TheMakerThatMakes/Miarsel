-- MIARSEL v0.4.0
-- Security and Hardware Monitor

local Monitor = {}

local Events = dofile("/miarsel/core/events.lua")

Monitor.lastInspection = nil

local function getStorage()
    local success, result = pcall(fs.getFreeSpace, "/")

    if success then
        return result
    end

    return "Unknown"
end

local function getPeripherals()
    local devices = {}

    if not peripheral then
        return devices
    end

    local success, names = pcall(peripheral.getNames)

    if not success then
        return devices
    end

    for _, name in ipairs(names) do
        local device = {
            name = name,
            types = {}
        }

        local typeSuccess, types = pcall(
            peripheral.getType,
            name
        )

        if typeSuccess then
            if type(types) == "table" then
                device.types = types
            elseif types then
                device.types = {types}
            end
        end

        table.insert(devices, device)
    end

    return devices
end

function Monitor.inspect()
    local storage = getStorage()
    local peripherals = getPeripherals()

    local report = {
        computerID = os.getComputerID(),
        computerLabel = os.getComputerLabel() or "Unlabelled",
        operatingSystem = os.version(),
        freeStorage = storage,
        peripherals = peripherals,
        peripheralCount = #peripherals,
        timestamp = os.epoch("utc")
    }

    Monitor.lastInspection = report

    Events.emit("security.inspection", report)

    if type(storage) == "number" then
        if storage < 1024 then
            Events.emit("security.warning", {
                message = "Critically low computer storage."
            })
        elseif storage < 10240 then
            Events.emit("security.warning", {
                message = "Computer storage is running low."
            })
        end
    end

    return report
end

function Monitor.getPeripherals()
    return getPeripherals()
end

function Monitor.getLastInspection()
    return Monitor.lastInspection
end

function Monitor.status()
    return Monitor.inspect()
end

return Monitor