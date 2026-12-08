-- MIARSEL v0.5.0
-- Security Monitoring + Decision Engine Integration

local MonitorService = {}

local Monitor = dofile("/miarsel/security/monitor.lua")
local Events = dofile("/miarsel/core/events.lua")
local Notifications = dofile("/miarsel/systems/notifications.lua")
local Memory = dofile("/miarsel/memory.lua")
local Incidents = dofile("/miarsel/security/incidents.lua")
local Registry = dofile("/miarsel/security/device_registry.lua")

-- Decision Engine
local Decision = dofile("/miarsel/core/decision.lua")
local DecisionRules = dofile("/miarsel/systems/decision_rules.lua")

local rulesLoaded, rulesMessage = DecisionRules.load(Decision)

MonitorService.running = false
MonitorService.interval = 5
MonitorService.devices = {}
MonitorService.lastDecision = nil
MonitorService.storageWarningActive = false

local function notify(level, message)
    if Notifications and Notifications.send then
        pcall(Notifications.send, level, message)
    end
end

local function record(message)
    if Memory and Memory.recordEvent then
        pcall(Memory.recordEvent, message)
    end
end

local function emit(event, data)
    if Events and Events.emit then
        pcall(Events.emit, event, data)
    end
end

-- Evaluate a real security situation.
function MonitorService.evaluate(context)
    if not rulesLoaded then
        return false, rulesMessage
    end

    local report = Decision.evaluate(context)
    MonitorService.lastDecision = report

    for _, recommendation in ipairs(report.recommendations) do
        local message =
            "Decision: " .. tostring(recommendation.action)
            .. " | Priority: " .. tostring(recommendation.priority)
            .. " | " .. tostring(recommendation.reason)

        notify("WARNING", message)
        record(message)

        emit("security.decision", recommendation)
    end

    return report
end

-- Discover connected peripherals.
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

-- Compare peripheral connections.
local function compareDevices(current)
    for name, device in pairs(current) do
       if not MonitorService.devices[name] then
        local message = "Peripheral connected: " .. name

        notify("INFO", message)
        record(message)

        emit("security.peripheral_connected", {
            name = name,
            device = device
        })

        -- Check whether the peripheral is trusted.
        if not Registry.isTrusted(name) then
            Incidents.report({
                title = "Unrecognized peripheral detected: " .. name,
                description = "An untrusted peripheral was connected. Device type: "
                    .. tostring(device.types),
                category = "unknown_peripheral",
                severity = "medium",
                source = "Security Monitor"
            })
        end
    end
    end

    for name in pairs(MonitorService.devices) do
        if not current[name] then
            local message = "Peripheral disconnected: " .. name

            Incidents.report({
            title = "Peripheral disconnected: " .. name,
            description = "A previously connected peripheral was disconnected.",
            category = "peripheral_disconnection",
            severity = "medium",
            source = "Security Monitor"
            })
            notify("WARNING", message)
            record(message)

            emit("security.peripheral_disconnected", {
                name = name
            })

            MonitorService.evaluate({
                peripheralDisconnected = true,
                peripheralName = name
            })
        end
    end

    MonitorService.devices = current
end

-- Perform one security inspection.
function MonitorService.inspect()
    local current = discoverDevices()

    compareDevices(current)

    local success, result = pcall(Monitor.inspect)

    if not success then
        notify("WARNING", "Inspection error: " .. tostring(result))
        return nil
    end

    -- Detect low storage.
    local lowStorage = type(result.freeStorage) == "number"
        and result.freeStorage < 10240

    if lowStorage and not MonitorService.storageWarningActive then
        MonitorService.storageWarningActive = true
        Incidents.report({
            title = "Computer storage critically low",
            description = "Available storage: " .. tostring(result.freeStorage),
            category = "low_storage",
            severity = "high",
            source = "Security Monitor"
        })
        MonitorService.evaluate({
            lowStorage = true,
            freeStorage = result.freeStorage
        })

    elseif not lowStorage then
        MonitorService.storageWarningActive = false
    end

    return result
end

function MonitorService.start()
    if MonitorService.running then
        return false, "Monitoring is already running."
    end

    MonitorService.devices = discoverDevices()
    MonitorService.running = true

    notify("INFO", "Continuous security monitoring started.")

    while MonitorService.running do
        local success, err = pcall(MonitorService.inspect)

        if not success then
            notify("WARNING", "Monitoring error: " .. tostring(err))
        end

        if MonitorService.running then
            os.sleep(MonitorService.interval)
        end
    end

    return true
end

function MonitorService.stop()
    MonitorService.running = false
    notify("INFO", "Security monitoring stopped.")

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

function MonitorService.getLastDecision()
    return MonitorService.lastDecision
end

return MonitorService