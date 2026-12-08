-- MIARSEL Boot Manager
-- Handles updating and launching MIARSEL.

local ROOT = "/miarsel"

term.clear()
term.setCursorPos(1, 1)

print("================================")
print("       MIARSEL BOOT MANAGER")
print("================================")
print("")

-- Check that the updater exists.
if not fs.exists(ROOT .. "/updater.lua") then
    print("ERROR: Updater not found.")
    print("Please check MIARSEL installation.")
    return
end

-- Load updater.
local success, Updater = pcall(
    dofile,
    ROOT .. "/updater.lua"
)

if not success or type(Updater) ~= "table" then
    print("ERROR: Could not load updater.")
    print(tostring(Updater))
    return
end

-- Check for updates.
print("Checking for the latest MIARSEL version...")

local updateSuccess, updateResult = pcall(
    Updater.check
)

if not updateSuccess then
    print("Update error: " .. tostring(updateResult))
    print("Continuing with installed version.")
end

-- Launch MIARSEL.
if not fs.exists(ROOT .. "/main.lua") then
    print("ERROR: Main program not found.")
    return
end

print("")
print("Starting MIARSEL...")
sleep(1)

shell.run(ROOT .. "/main.lua")