local Automation = {}

local Events = dofile("/miarsel/core/events.lua")
local Notifications = dofile("/miarsel/systems/notifications.lua")
local Memory = dofile("/miarsel/memory.lua")

local enabled = true

local rules = {}

function Automation.addRule(name, eventName, message)
    table.insert(rules, {
        name = name,
        event = eventName,
        message = message,
        enabled = true
    })
end

local function handleEvent(eventName, data)
    if not enabled then
        return
    end

    for _, rule in ipairs(rules) do
        if rule.enabled and rule.event == eventName then
            if eventName == "security.warning" then
            Memory.recordEvent(
            "Security warning: " .. tostring(data.message)
            )
            end
            local message = rule.message

            if type(data) == "table" and data.message then
                message = message .. " " .. tostring(data.message)
            end

            Notifications.send("WARNING", message)
        end
    end
end

function Automation.initialize()
    Events.on("security.warning", function(data)
        handleEvent("security.warning", data)
    end)

    Events.on("security.inspection", function(data)
        handleEvent("security.inspection", data)
    end)

    Automation.addRule(
        "Security Warning",
        "security.warning",
        "MIARSEL detected a security warning:"
    )
end

function Automation.setEnabled(value)
    enabled = value == true
end

function Automation.isEnabled()
    return enabled
end

function Automation.getRules()
    return rules
end

Automation.initialize()

return Automation