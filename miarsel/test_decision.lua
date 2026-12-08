local Decision = dofile("/miarsel/core/decision.lua")

print("MIARSEL DECISION ENGINE TEST")
print("----------------------------")

-- Register a test rule.
local success, message = Decision.registerRule({
    id = "test_security",
    description = "Detect a simulated security threat.",
    priority = 10,

    condition = function(context)
        return context.threatDetected == true
    end,

    recommend = function(context)
        return {
            action = "investigate",
            reason = "A security threat was detected."
        }
    end
})

print(message)

-- Evaluate a simulated situation.
local report = Decision.evaluate({
    threatDetected = true
})

print("Rules evaluated: " .. report.evaluatedRules)
print("Recommendations: " .. #report.recommendations)

if #report.recommendations > 0 then
    local recommendation = report.recommendations[1]

    print("Recommended action: " .. recommendation.action)
    print("Reason: " .. recommendation.reason)
    print("Priority: " .. recommendation.priority)
end

if #report.errors > 0 then
    print("ERRORS DETECTED:")
    for _, err in ipairs(report.errors) do
        print(err.rule .. ": " .. err.error)
    end
end

print("----------------------------")
print("TEST COMPLETE")