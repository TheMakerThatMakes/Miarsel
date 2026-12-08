-- MIARSEL v0.5.0
-- Built-in Security Decision Rules

local Decision = dofile("/miarsel/core/decision.lua")

local Rules = {}

local function add(rule)
    local success, message = Decision.registerRule(rule)

    if not success then
        print("[MIARSEL] " .. message)
    end
end

-- Critical security threat
add({
    id = "critical_threat",
    description = "A critical security threat has been detected.",
    priority = 100,

    condition = function(context)
        return context.threatLevel == "critical"
    end,

    recommend = function(context)
        return {
            action = "investigate_immediately",
            reason = "A critical security threat requires immediate investigation."
        }
    end
})

-- Unknown peripheral
add({
    id = "unknown_peripheral",
    description = "An unknown peripheral has connected.",
    priority = 70,

    condition = function(context)
        return context.unknownPeripheral == true
    end,

    recommend = function(context)
        return {
            action = "inspect_peripheral",
            reason = "An unfamiliar peripheral was detected."
        }
    end
})

-- Peripheral disconnected
add({
    id = "peripheral_disconnected",
    description = "A monitored peripheral disconnected.",
    priority = 60,

    condition = function(context)
        return context.peripheralDisconnected == true
    end,

    recommend = function(context)
        return {
            action = "check_connection",
            reason = "A monitored peripheral disconnected."
        }
    end
})

-- Low storage
add({
    id = "low_storage",
    description = "Computer storage is running low.",
    priority = 40,

    condition = function(context)
        return context.lowStorage == true
    end,

    recommend = function(context)
        return {
            action = "inspect_storage",
            reason = "Available computer storage is low."
        }
    end
})

Rules.load = function()
    return #Decision.listRules()
end

return Rules