-- MIARSEL Incident Management Test

local Incidents = dofile("/miarsel/security/incidents.lua")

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

print("=== MIARSEL INCIDENT TEST ===")

-- Create a test incident.
local success, incident = Incidents.create({
    title = "MIARSEL Test Incident",
    description = "Testing incident creation.",
    category = "test",
    severity = "low",
    source = "Test Suite"
})

test("Incident creation", success and incident ~= nil)

if success then
    local id = incident.id

    test("Incident retrieval", Incidents.get(id) ~= nil)

    test("Incident listing", #Incidents.list("open") > 0)

    test("Incident acknowledgement", Incidents.acknowledge(id))

    local acknowledged = Incidents.get(id)
    test(
        "Acknowledgement saved",
        acknowledged and acknowledged.status == "acknowledged"
    )

    test("Add incident note", Incidents.addNote(id, "Test note."))

    test(
        "Incident severity change",
        Incidents.setSeverity(id, "medium")
    )

    test(
        "Record recurring occurrence",
        Incidents.recordOccurrence(id, "Test occurrence.")
    )

    test("Incident resolution", Incidents.resolve(id, "Test completed."))

    local resolved = Incidents.get(id)
    test(
        "Resolution saved",
        resolved and resolved.status == "resolved"
    )
end

print("")
print("Tests passed: " .. passed)
print("Tests failed: " .. failed)

if failed == 0 then
    print("ALL INCIDENT TESTS PASSED.")
else
    print("SOME TESTS FAILED.")
end