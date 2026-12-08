-- MIARSEL v0.4.0
-- Hardware Command Interface

local HardwareCommands = {}

local Hardware = dofile("/miarsel/core/hardware.lua")

local function showDevices()
    local devices = Hardware.refresh()
    local count = 0

    print("MIARSEL HARDWARE REPORT")
    print("==============================")

    for name, device in pairs(devices) do
        count = count + 1

        print("")
        print("Device: " .. name)

        for _, deviceType in ipairs(device.types) do
            print("Type: " .. deviceType)
        end

        print("Available methods: " .. #device.methods)
    end

    if count == 0 then
        print("No peripherals detected.")
    end

    print("")
    print("Total devices: " .. count)
end

local function inspectDevice(name)
    if not name or name == "" then
        print("Usage: HARDWARE INSPECT <device>")
        return
    end

    local device, err = Hardware.inspect(name)

    if not device then
        print("MIARSEL: " .. tostring(err))
        return
    end

    print("DEVICE INSPECTION")
    print("==============================")
    print("Name: " .. device.name)
    print("Connected: " .. tostring(device.connected))

    print("")
    print("Types:")

    for _, deviceType in ipairs(device.types) do
        print("- " .. deviceType)
    end

    print("")
    print("Available methods:")

    for _, method in ipairs(device.methods) do
        print("- " .. method)
    end
end

function HardwareCommands.register(Commands)

    Commands.register(
        "HARDWARE",
        "Inspect and manage connected hardware",
        function(argument)

            argument = tostring(argument or "")
            local action, name = argument:match("^(%S+)%s*(.-)$")

            if not action or action == "" then
                showDevices()
                return
            end

            action = action:upper()

            if action == "REFRESH" then
                showDevices()

            elseif action == "INSPECT" then
                inspectDevice(name)

            elseif action == "FIND" then
                if not name or name == "" then
                    print("Usage: HARDWARE FIND <type>")
                    return
                end

                local results = Hardware.findByType(name)
                
                print("Matching devices:")

                for _, deviceName in ipairs(results) do
                    print("- " .. deviceName)
                end

                if #results == 0 then
                    print("No matching devices found.")
                end

            else
                print("Hardware commands:")
                print("HARDWARE")
                print("HARDWARE REFRESH")
                print("HARDWARE INSPECT <device>")
                print("HARDWARE FIND <type>")
            end
        end
    )
end

return HardwareCommands