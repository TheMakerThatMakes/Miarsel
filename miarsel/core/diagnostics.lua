local Diagnostics = {}

local requiredFiles = {
    "/miarsel/main.lua",
    "/miarsel/memory.lua",
    "/miarsel/updater.lua",
    "/miarsel/core/identity.lua",
    "/miarsel/core/permissions.lua",
    "/miarsel/core/events.lua",
    "/miarsel/core/commands.lua",
    "/miarsel/security/monitor.lua",
    "/miarsel/systems/notifications.lua",
    "/miarsel/systems/automation.lua",
    "/miarsel/cognition/graph.lua",
    "/miarsel/cognition/activation.lua",
    "/miarsel/cognition/attention.lua",
    "/miarsel/cognition/working_memory.lua",
    "/miarsel/cognition/reasoning.lua",
    "/miarsel/cognition/purpose.lua",
    "/miarsel/cognition/intent.lua",
    "/miarsel/cognition/awareness.lua",
    "/miarsel/cognition/language.lua",
    "/miarsel/cognition/cognitive_cycle.lua",
    "/miarsel/cognition/seed.lua"
}

function Diagnostics.run()
    local results = {
        passed = 0,
        failed = 0,
        files = {}
    }

    for _, path in ipairs(requiredFiles) do
        local exists = fs.exists(path)

        table.insert(results.files, {
            path = path,
            exists = exists
        })

        if exists then
            results.passed = results.passed + 1
        else
            results.failed = results.failed + 1
        end
    end

    return results
end

return Diagnostics