-- MIARSEL v0.5.0
-- Trusted Device Registry

local Registry = {}

local DATA_PATH = "/miarsel/data/trusted_devices.db"

Registry.devices = {}

local function save()
    if not fs.exists("/miarsel/data") then
        fs.makeDir("/miarsel/data")
    end

    local file = fs.open(DATA_PATH, "w")

    if not file then
        return false, "Could not save device registry."
    end

    file.write(textutils.serialize(Registry.devices))
    file.close()

    return true
end

function Registry.load()
    if not fs.exists(DATA_PATH) then
        Registry.devices = {}
        return true
    end

    local file = fs.open(DATA_PATH, "r")

    if not file then
        return false, "Could not read device registry."
    end

    local contents = file.readAll()
    file.close()

    local success, data = pcall(textutils.unserialize, contents)

    if not success or type(data) ~= "table" then
        return false, "Device registry is corrupted."
    end

    Registry.devices = data

    return true
end

function Registry.trust(name, deviceType)
    if type(name) ~= "string" then
        return false, "Invalid device name."
    end

    Registry.devices[name] = {
        name = name,
        type = deviceType or "unknown",
        trustedAt = os.epoch("utc")
    }

    return save()
end

function Registry.revoke(name)
    if not Registry.devices[name] then
        return false, "Device is not registered."
    end

    Registry.devices[name] = nil

    return save()
end

function Registry.isTrusted(name)
    local success = Registry.load()

    if not success then
        return false
    end

    return Registry.devices[name] ~= nil
end

function Registry.get(name)
    return Registry.devices[name]
end

function Registry.list()
    local result = {}

    for name, device in pairs(Registry.devices) do
        table.insert(result, device)
    end

    return result
end

Registry.load()

return Registry