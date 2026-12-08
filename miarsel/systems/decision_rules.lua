-- MIARSEL v0.5.0
-- Built-in Security Decision Rules

local Rules = {}

function Rules.load(Decision)

    if not Decision then
        return false, "Decision Engine not provided."
    end

    local function add(rule)
        local success, message = Decision.registerRule(rule)

        if not success then
            print("[MIARSEL] " .. message)
        end
    end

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

    return true, "Security rules loaded."
end

return Rules