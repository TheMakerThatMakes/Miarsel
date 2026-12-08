local CommandCenter = {}

local Identity = dofile("/miarsel/core/identity.lua")
local Monitor = dofile("/miarsel/security/monitor.lua")
local Diagnostics = dofile("/miarsel/core/diagnostics.lua")

function CommandCenter.show()
    term.clear()
    term.setCursorPos(1, 1)

    local report = Monitor.inspect()
    local diagnostics = Diagnostics.run()

    print("================================")
    print("       MIARSEL COMMAND CENTER")
    print("================================")
    print("")

    print("Identity: " .. Identity.name)
    print("Version: " .. Identity.version)
    print("Role: " .. Identity.role)
    print("")

    print("Computer ID: " .. report.computerID)
    print("Computer: " .. report.computerLabel)
    print("Free storage: " .. report.storageFree)
    print("")

    print("DIAGNOSTICS")
    print("Passed: " .. diagnostics.passed)
    print("Failed: " .. diagnostics.failed)

    for _, item in ipairs(diagnostics.files) do
        local status = item.exists and "OK" or "MISSING"
        print(status .. " " .. item.path)
    end

    print("")
    print("================================")
end

return CommandCenter