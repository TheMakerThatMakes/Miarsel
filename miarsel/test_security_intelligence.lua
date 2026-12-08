-- MIARSEL v0.5.0
-- Security Intelligence Integration Test

local Decision = dofile("/miarsel/core/decision.lua")
local Rules = dofile("/miarsel/systems/decision_rules.lua")
local Registry = dofile("/miarsel/security/device_registry.lua")

local passed = 0
local failed = 0

local function test(name, condition)
    if condition then
        print("[PASS] " .. name)
        passed = passed + 1
    else
        print("[FAIL] " .. name)
        failed = failed + 1
    end
end

print("MIARSEL SECURITY INTELLIGENCE TEST")
print("----------------------------------")

-- Test 1: Load security decision rules.
local loaded, message = Rules.load(Decision)
test("Security rules load", loaded == true)

-- Test 2: Check all four rules.
test("Four security rules registered", #Decision.listRules() == 4)

-- Test 3: Evaluate simultaneous security problems.
local report = Decision.evaluate({
    threatLevel = "critical",
    unknownPeripheral = true,
    peripheralDisconnected = true,
    lowStorage = true
})

test("Four recommendations generated",
    #report.recommendations == 4)

-- Test 4: Check priority ordering.
local correctlyOrdered = true

for i = 2, #report.recommendations do
    if report.recommendations[i - 1].priority
        < report.recommendations[i].priority then
        correctlyOrdered = false
    end
end

test("Recommendations correctly prioritized", correctlyOrdered)

-- Test 5: Register a trusted device.
local deviceName = "miarsel_test_device"

local trusted = Registry.trust(deviceName, "test")
test("Device can be trusted", trusted == true)

-- Test 6: Check trust recognition.
test("Trusted device recognized",
    Registry.isTrusted(deviceName) == true)

-- Test 7: Check persistent storage.
local ReloadedRegistry =
    dofile("/miarsel/security/device_registry.lua")

test("Trust survives registry reload",
    ReloadedRegistry.isTrusted(deviceName) == true)

-- Test 8: Revoke trust.
local revoked = ReloadedRegistry.revoke(deviceName)

test("Device trust can be revoked", revoked == true)

test("Revoked device is no longer trusted",
    ReloadedRegistry.isTrusted(deviceName) == false)

-- Test 9: Check error reporting.
test("No decision rule errors",
    #report.errors == 0)

print("----------------------------------")
print("PASSED: " .. passed)
print("FAILED: " .. failed)

if failed == 0 then
    print("SECURITY INTELLIGENCE TEST PASSED")
else
    print("SECURITY INTELLIGENCE TEST FAILED")
end