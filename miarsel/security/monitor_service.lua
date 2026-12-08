-- MIARSEL v0.4.0
-- Continuous Security Monitoring Service

local MonitorService = {}

local Monitor = dofile("/miarsel/security/monitor.lua")
local Events = dofile("/miarsel/core/events.lua")

local Notifications = dofile(
    "/miarsel/systems/notifications.lua"
)

local Memory = dofile("/miarsel/memory.lua")

MonitorService.running = false
MonitorService.interval = 5
MonitorService.devices = {}

-- Safely notify MIARSEL
local function notify(level, message)
    if Notifications and Notifications.send then
        pcall(Notifications.send, level, message)
    end

    print("[MIARSEL] " .. message)
end

-- Safely record events
local function record(message)
    if Memory and Memory.recordEvent then
        pcall(Memory.recordEvent, message)
    end
end

-- Safely publish security events
local function emit(event, data)
    if Events and Events.emit then
        pcall(Events.emit, event, data)
    end
end

-- Discover connected peripherals
local function discoverDevices()
    local devices = {}

    if not peripheral or not peripheral.getNames then
        return devices
    end

    for _, name in ipairs(peripheral.getNames()) do
        local success, deviceType = pcall(
            peripheral.getType,
            name
        )

        devices[name] = {
            name = name,
            types = success and deviceType or "unknown"
        }
    end

    return devices
end

-- Compare current peripherals with previous inspection
local function compareDevices(current)
    for name, device in pairs(current) do

        if not MonitorService.devices[name] then

            local message =
                "Peripheral connected: " .. name

            notify("INFO", message)
            record(message)

            emit("security.peripheral_connected", {
                name = name,
                device = device
            })
        end
    end

    for name in pairs(MonitorService.devices) do

        if not current[name] then

            local message =
                "Peripheral disconnected: " .. name

            notify("WARNING", message)
            record(message)

            emit("security.peripheral_disconnected", {
                name = name
            })
        end
    end

    MonitorService.devices = current
end

-- Perform one security inspection
function MonitorService.inspect()

    local current = discoverDevices()

    compareDevices(current)

    if Monitor and Monitor.inspect then
        local success, result = pcall(Monitor.inspect)

        if success then
            return result
        else
            notify("WARNING",
                "Inspection error: " .. tostring(result))
        end
    end

    return {
        peripherals = current,
        peripheralCount = #peripheral.getNames()
    }
end

-- Start continuous monitoring
function MonitorService.start()

    if MonitorService.running then
        return false, "Monitoring is already running."
    end

    MonitorService.devices = discoverDevices()
    MonitorService.running = true

    notify("INFO", "Continuous security monitoring started.")

    while MonitorService.running do

        local success, err = pcall(
            MonitorService.inspect
        )

        if not success then
            notify("WARNING",
                "Monitoring error: " .. tostring(err))
        end

        if MonitorService.running then
            os.sleep(MonitorService.interval)
        end
    end

    return true
end

-- Stop monitoring
function MonitorService.stop()

    MonitorService.running = false

    notify("INFO", "Security monitoring stopped.")

    return true
end

-- Change inspection interval
function MonitorService.setInterval(seconds)

    seconds = tonumber(seconds)

    if not seconds or seconds < 1 then
        return false, "Interval must be at least one second."
    end

    MonitorService.interval = seconds

    return true
end

-- Check monitoring status
function MonitorService.isRunning()
    return MonitorService.running
end

return MonitorService