-- MIARSEL v0.4.0
-- Hardware Management System

local Hardware = {}

Hardware.devices = {}

-- Discover connected peripherals
function Hardware.discover()
    Hardware.devices = {}

    if not peripheral then
        return Hardware.devices
    end

    for _, name in ipairs(peripheral.getNames()) do
        local device = {
            name = name,
            types = {},
            methods = {}
        }

        local success, types = pcall(
            peripheral.getType,
            name
        )

        if success then
            if type(types) == "table" then
                device.types = types
            elseif types then
                device.types = {types}
            end
        end

        local methodSuccess, methods = pcall(
            peripheral.getMethods,
            name
        )

        if methodSuccess and type(methods) == "table" then
            device.methods = methods
        end

        Hardware.devices[name] = device
    end

    return Hardware.devices
end

-- Get all discovered devices
function Hardware.getAll()
    return Hardware.devices
end

-- Inspect one peripheral
function Hardware.inspect(name)
    local device = Hardware.devices[name]

    if not device then
        return nil, "Device not discovered."
    end

    if not peripheral.isPresent(name) then
        return nil, "Device disconnected."
    end

    return {
        name = device.name,
        types = device.types,
        methods = device.methods,
        connected = true
    }
end

-- Check whether a device exists
function Hardware.isConnected(name)
    return peripheral.isPresent(name)
end

-- Check whether a device supports a method
function Hardware.hasMethod(name, method)
    local device = Hardware.devices[name]

    if not device then
        return false
    end

    for _, availableMethod in ipairs(device.methods) do
        if availableMethod == method then
            return true
        end
    end

    return false
end

-- Find devices by peripheral type
function Hardware.findByType(targetType)
    local results = {}

    for name, device in pairs(Hardware.devices) do
        for _, deviceType in ipairs(device.types) do
            if deviceType == targetType then
                table.insert(results, name)
            end
        end
    end

    return results
end

-- Refresh hardware information
function Hardware.refresh()
    return Hardware.discover()
end

-- Initial discovery
Hardware.discover()

return Hardware