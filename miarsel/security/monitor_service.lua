-- MIARSEL v0.4.0
-- Continuous Security Monitoring

local MonitorService = {}

local Monitor = dofile("/miarsel/security/monitor.lua")
local Events = dofile("/miarsel/core/events.lua")
local Notifications = dofile("/miarsel/systems/notifications.lua")
local Memory = dofile("/miarsel/memory.lua")

MonitorService.running = false
MonitorService.interval = 5
MonitorService.devices = {}

local function getConnectedDevices()
    local devices = {}

    for _, device in ipairs(Monitor.getPeripherals()) do
        devices[device.name] = device
    end

    return devices
end

local function compareDevices(current)
    for name, device in pairs(current) do
        if not MonitorService.devices[name] then
            local message = "Peripheral connected: " .. name

            Notifications.send("INFO", message)
            Memory.recordEvent(message)

            Events.emit("security.peripheral_connected", {
                name = name,
                device = device
            })
        end
    end

    for name in pairs(MonitorService.devices) do
        if not current[name] then
            local message = "Peripheral disconnected: " .. name

            Notifications.send("WARNING", message)
            Memory.recordEvent(message)

            Events.emit("security.peripheral_disconnected", {
                name = name
            })
        end
    end

    MonitorService.devices = current
end

function MonitorService.inspect()
    local report = Monitor.inspect()

    compareDevices(getConnectedDevices())

    return report
end

function MonitorService.start()
    if MonitorService.running then
        return false, "Monitoring is already running."
    end

    MonitorService.devices = getConnectedDevices()
    MonitorService.running = true

    Notifications.send(
        "INFO",
        "Continuous security monitoring started."
    )

    while MonitorService.running do
        local success, err = pcall(function()
            MonitorService.inspect()
        end)

        if not success then
            print("MIARSEL Monitoring Error: " .. tostring(err))
        end

        if MonitorService.running then
            os.sleep(MonitorService.interval)
        end
    end

    return true
end

function MonitorService.stop()
    MonitorService.running = false

    Notifications.send(
        "INFO",
        "Continuous security monitoring stopped."
    )

    return true
end

function MonitorService.setInterval(seconds)
    seconds = tonumber(seconds)

    if not seconds or seconds < 1 then
        return false, "Interval must be at least one second."
    end

    MonitorService.interval = seconds

    return true
end

function MonitorService.isRunning()
    return MonitorService.running
end

return MonitorService