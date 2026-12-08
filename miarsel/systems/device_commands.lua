-- MIARSEL v0.5.0
-- Trusted Device Commands

local Registry = dofile("/miarsel/security/device_registry.lua")

local DeviceCommands = {}

function DeviceCommands.register(Commands)

    Commands.register("trust", "Trust a connected peripheral", function(argument)
        local name = tostring(argument or ""):match("^%s*(.-)%s*$")

        if name == "" then
            return "Usage: TRUST <peripheral_name>"
        end

        if not peripheral.isPresent(name) then
            return "That peripheral is not currently connected."
        end

        local success, deviceType = pcall(peripheral.getType, name)

        if not success then
            return "Unable to inspect that peripheral."
        end

        local saved, message = Registry.trust(name, deviceType)

        if saved then
            return "Device trusted: " .. name
        end

        return message
    end)

    Commands.register("untrust", "Revoke device trust", function(argument)
        local name = tostring(argument or ""):match("^%s*(.-)%s*$")

        if name == "" then
            return "Usage: UNTRUST <peripheral_name>"
        end

        local success, message = Registry.revoke(name)

        if success then
            return "Trust revoked: " .. name
        end

        return message
    end)

    Commands.register("trusted", "List trusted devices", function()
        local devices = Registry.list()

        print("TRUSTED DEVICES")
        print("----------------")

        for _, device in ipairs(devices) do
            print(device.name .. " [" .. tostring(device.type) .. "]")
        end

        return "Total trusted devices: " .. #devices
    end)

    return true
end

return DeviceCommands