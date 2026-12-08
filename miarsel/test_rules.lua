local Decision = dofile("/miarsel/core/decision.lua")
local Rules = dofile("/miarsel/systems/decision_rules.lua")

print("MIARSEL SECURITY RULES TEST")
print("----------------------------")

-- Load all built-in security rules.
local success, message = Rules.load(Decision)
print(message)

if not success then
    print("TEST FAILED")
    return
end

-- Simulate four security problems at once.
local report = Decision.evaluate({
    threatLevel = "critical",
    unknownPeripheral = true,
    peripheralDisconnected = true,
    lowStorage = true
})

print("Rules evaluated: " .. report.evaluatedRules)
print("Recommendations: " .. #report.recommendations)

print("----------------------------")
print("RECOMMENDATIONS")

for _, recommendation in ipairs(report.recommendations) do
    print(
        recommendation.priority
        .. " | "
        .. recommendation.action
    )
    print("Reason: " .. recommendation.reason)
end

print("----------------------------")

if #report.errors > 0 then
    print("ERRORS:")
    for _, err in ipairs(report.errors) do
        print(err.rule .. ": " .. err.error)
    end
    print("TEST FAILED")
elseif #report.recommendations == 4 then
    print("TEST PASSED")
else
    print("TEST FAILED: Expected 4 recommendations.")
end