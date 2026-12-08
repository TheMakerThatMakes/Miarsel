-- MIARSEL v0.4.0
-- Automatic Boot Manager

local ROOT = "/miarsel"

term.clear()
term.setCursorPos(1, 1)

print("================================")
print("       MIARSEL BOOT MANAGER")
print("================================")
print("")

local function launch()
    if not fs.exists(ROOT .. "/main.lua") then
        print("ERROR: MIARSEL main.lua is missing.")
        return
    end

    print("Launching MIARSEL...")
    sleep(1)

    shell.run(ROOT .. "/main.lua")
end

if not fs.exists(ROOT .. "/updater.lua") then
    print("Updater unavailable.")
    print("Starting installed version.")
    launch()
    return
end

local success, Updater = pcall(
    dofile,
    ROOT .. "/updater.lua"
)

if not success or type(Updater) ~= "table" then
    print("Updater could not load.")
    print("Starting installed version.")
    launch()
    return
end

print("Checking for updates...")

local checkSuccess, updated, restart = pcall(
    Updater.check
)

if not checkSuccess then
    print("Update check failed:")
    print(tostring(updated))
    print("Starting installed version.")
elseif updated == false then
    print("No update available.")
elseif updated == true then
    print("Update completed.")
else
    print("Using installed version.")
end

launch()