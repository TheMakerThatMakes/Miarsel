-- MIARSEL v0.5.0
-- Integrated Administrator Core

local VERSION = "0.4.0"

-- INITIALIZATION

term.clear()
term.setCursorPos(1, 1)

print("================================")
print("            MIARSEL")
print("     Administrator Core v0.4")
print("================================")
print("")

-- LOAD MODULES

local Identity = dofile("/miarsel/core/identity.lua")
local Permissions = dofile("/miarsel/core/permissions.lua")
local Events = dofile("/miarsel/core/events.lua")
local Commands = dofile("/miarsel/core/commands.lua")
local HardwareCommands =
    dofile("/miarsel/systems/hardware_commands.lua")

HardwareCommands.register(Commands)
-- TRUSTED DEVICE SYSTEM
local DeviceCommands =
    dofile("/miarsel/systems/device_commands.lua")

DeviceCommands.register(Commands)
local Diagnostics = dofile("/miarsel/core/diagnostics.lua")
local Memory = dofile("/miarsel/core/memory_manager.lua")

local Monitor = dofile("/miarsel/security/monitor.lua")
local Notifications =
    dofile("/miarsel/systems/notifications.lua")
local MonitorService =
    dofile("/miarsel/security/monitor_service.lua")
local Automation =
    dofile("/miarsel/systems/automation.lua")

local CommandCenter =
    dofile("/miarsel/systems/command_center.lua")

-- SESSION

local SESSION_ROLE = "administrator"

local function say(message)
    print("")
    print("MIARSEL: " .. tostring(message))
    print("")
end

local function authorized(permission)
    return Permissions.can(SESSION_ROLE, permission)
end

-- COMMAND REGISTRATION

Commands.register("help", "Display available commands", function()

    print("")
    print("MIARSEL COMMANDS")
    print("------------------------------")
    print("HELP              Show commands")
    print("IDENTITY          Show identity")
    print("STATUS            System status")
    print("DIAGNOSTICS       Run diagnostics")
    print("CENTER            Open command center")
    print("REMEMBER <text>   Save information")
    print("RECALL <word>     Search memories")
    print("MEMORIES          Display memories")
    print("FORGET <id>       Delete memory")
    print("ALERTS            Display notifications")
    print("CLEAR ALERTS      Clear notifications")
    print("INSPECT           Inspect computer")
    print("AUTOMATION        Automation status")
    print("TIME              Display time")
    print("CLEAR             Clear screen")
    print("EXIT              Close MIARSEL")
    print("TRUST <name>       Trust a peripheral")
    print("UNTRUST <name>     Revoke device trust")
    print("TRUSTED            List trusted devices")
    print("")

end)
Commands.register("monitor", "Control security monitoring", function(argument)

    local action = string.lower(argument or "")

    if action == "start" then
        if MonitorService.isRunning() then
            return "Security monitoring is already running."
        end

        return "Security monitoring start requested."

    elseif action == "stop" then
        MonitorService.stop()
        return "Security monitoring stopped."

    elseif action == "status" then
        return "Security monitoring: " ..
            (MonitorService.isRunning() and "RUNNING" or "STOPPED")

    elseif action:match("^interval%s+") then
        local seconds = action:match("^interval%s+(%d+)$")

        if not seconds then
            return "Usage: MONITOR INTERVAL <seconds>"
        end

        local success, message =
            MonitorService.setInterval(seconds)

        if success then
            return "Monitoring interval set to " .. seconds .. " seconds."
        end

        return message
    end

    return "Use MONITOR START, STOP, STATUS, or INTERVAL <seconds>."
end)
Commands.register("identity", "Show identity", function()

    say("I am " .. Identity.name .. ".")
    print(Identity.fullName)
    print("Role: " .. Identity.role)
    print("Pronunciation: me-are-sell")

end)

Commands.register("status", "Show system status", function()

    if not authorized("system.status") then
        return "Permission denied."
    end

    local report = Monitor.status()
    local data = Memory.getAll()

    print("SYSTEM STATUS")
    print("------------------------------")
    print("Version: " .. VERSION)
    print("Computer ID: " .. tostring(report.computerID))
    print("Computer: " .. tostring(report.computerLabel))
    print("Free storage: " .. tostring(report.storageFree))

    if type(data) == "table" then
        local facts = data.facts or {}
        local events = data.events or {}

        print("Memory available: YES")
        print("Permanent memories: " .. #facts)
        print("Recorded events: " .. #events)
    else
        print("Memory available: NO")
        print("Memory data could not be loaded.")
    end

end)

Commands.register("diagnostics", "Run diagnostics", function()

    local results = Diagnostics.run()

    print("SYSTEM DIAGNOSTICS")
    print("------------------------------")
    print("Passed: " .. results.passed)
    print("Failed: " .. results.failed)

    for _, item in ipairs(results.files) do
        local status = item.exists and "OK" or "MISSING"
        print(status .. " " .. item.path)
    end

end)

Commands.register("center", "Open command center", function()

    CommandCenter.show()

end)

Commands.register("remember", "Save information", function(argument)

    if not authorized("memory.write") then
        return "Permission denied."
    end

    if argument == "" then
        return "Tell me what to remember."
    end

    local success, result = Memory.remember(argument)

    if success then
        return "Information saved. Entry #" .. result
    end

    return "Unable to save information."

end)

Commands.register("recall", "Search memories", function(argument)

    if not authorized("memory.read") then
        return "Permission denied."
    end

    if argument == "" then
        return "Specify a search term."
    end

    local results = Memory.search(argument)

    if not results then
        return "Memory unavailable."
    end

    if #results == 0 then
        return "No matching memories found."
    end

    for _, entry in ipairs(results) do
        print("#" .. entry.id .. " " .. entry.text)
    end

end)

Commands.register("memories", "Display memories", function()

    if not authorized("memory.read") then
        return "Permission denied."
    end

    local data = Memory.getAll()

    if not data then
        return "Memory unavailable."
    end

    print("PERMANENT MEMORIES")

    for _, entry in ipairs(data.facts) do
        print("#" .. entry.id .. " " .. entry.text)
    end

    print("")
    print("RECORDED EVENTS")

    for _, entry in ipairs(data.events) do
        print("#" .. entry.id .. " " .. entry.text)
    end

end)

Commands.register("forget", "Delete memory", function(argument)

    if not authorized("memory.write") then
        return "Permission denied."
    end

    local success = Memory.forget(argument)

    if success then
        return "Memory deleted."
    end

    return "Memory not found."

end)

Commands.register("alerts", "Display notifications", function()

    if not authorized("security.read") then
        return "Permission denied."
    end

    local alerts = Notifications.getAll()

    if #alerts == 0 then
        return "No notifications."
    end

    for _, alert in ipairs(alerts) do
        print("[" .. alert.level .. "] " .. alert.message)
        print(alert.date)
    end

end)

Commands.register("inspect", "Inspect computer", function()

    local report = Monitor.inspect()

    print("COMPUTER INSPECTION")
    print("------------------------------")
    print("Computer ID: " .. report.computerID)
    print("Computer: " .. report.computerLabel)
    print("Storage: " .. report.storageFree)
    print("Time: " .. report.time)

end)

Commands.register("automation", "Automation status", function()

    print("Automation enabled: " ..
        tostring(Automation.isEnabled()))

    print("Registered rules:")

    for _, rule in ipairs(Automation.getRules()) do
        print("- " .. rule.name ..
            " [" .. tostring(rule.enabled) .. "]")
    end

end)

Commands.register("time", "Display time", function()

    return os.date("%Y-%m-%d %H:%M:%S")

end)

-- STARTUP

say("Initialization complete.")
say("Identity systems online.")
say("Memory systems online.")
say("Security monitoring online.")
say("Decision engine online.")
say("Trusted device registry online.")
say("Automation systems online.")
say("Command center online.")
say("Good evening, Administrator.")

-- MAIN LOOP
local running = true

local function commandLoop()
    while running do

        write("ADMINISTRATOR > ")

        local input = read()
        local normalized = string.lower(input):match("^%s*(.-)%s*$")

        if normalized == "exit" then

            say("Shutting down. Goodbye, Administrator.")
            running = false

        elseif normalized == "clear" then

            term.clear()
            term.setCursorPos(1, 1)

        elseif normalized == "clear alerts" then
            if authorized("security.read") then
                Notifications.clear()
                say("Notifications cleared.")
            else
                say("Permission denied.")
            end

        elseif normalized == "command center" then

            CommandCenter.show()

        else

            local success, result = Commands.execute(input)

            if not success then
                say(result)
            elseif result ~= nil then
                say(result)
            end

        end
    end
end

parallel.waitForAny(
    commandLoop,
    function()
        MonitorService.start()
    end
)