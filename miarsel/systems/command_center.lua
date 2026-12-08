-- MIARSEL v0.4.0
-- Hardware-Aware Command Center

local CommandCenter = {}

local Identity = dofile("/miarsel/core/identity.lua")
local Monitor = dofile("/miarsel/security/monitor.lua")
local Diagnostics = dofile("/miarsel/core/diagnostics.lua")

local function printLine(text)
    print(tostring(text))
end

function CommandCenter.show()
    term.clear()
    term.setCursorPos(1, 1)

    local report = Monitor.inspect()
    local diagnostic = Diagnostics.run()

    print("================================")
    print("          MIARSEL")
    print("       COMMAND CENTER")
    print("================================")

    printLine("Version: " .. Identity.version)
    printLine("Role: " .. Identity.role)
    printLine("Computer: " .. report.computerID)
    printLine("Label: " .. report.computerLabel)
    printLine("Storage: " .. report.freeStorage)

    print("")
    print("SYSTEM DIAGNOSTICS")
    printLine("Passed: " .. diagnostic.passed)
    printLine("Failed: " .. diagnostic.failed)

    print("")
    print("CONNECTED PERIPHERALS")
    printLine("Total: " .. report.peripheralCount)

    if report.peripheralCount == 0 then
        print("No peripherals detected.")
    else
        for _, device in ipairs(report.peripherals) do
            print("")
            printLine("Device: " .. device.name)

            if #device.types == 0 then
                print("Type: Unknown")
            else
                for _, deviceType in ipairs(device.types) do
                    printLine("Type: " .. deviceType)
                end
            end
        end
    end

    print("")
    print("================================")
    print("       MIARSEL ONLINE")
    print("================================")
end

return CommandCenter