-- MIARSEL Permanent Startup
-- Bootstrap Recovery System

local UPDATER_URL =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/miarsel/updater.lua"

local function downloadUpdater()
    print("MIARSEL: Checking bootstrap updater...")

    if not http or not http.get then
        print("MIARSEL: HTTP unavailable.")
        return false
    end

    local response, err = http.get(UPDATER_URL)

    if not response then
        print("MIARSEL: Updater download failed: " .. tostring(err))
        return false
    end

    local content = response.readAll()
    response.close()

    if not content or content == "" then
        print("MIARSEL: Downloaded updater is empty.")
        return false
    end

    local chunk, syntaxError = load(content, "@miarsel/updater.lua")

    if not chunk then
        print("MIARSEL: Updater validation failed.")
        print(tostring(syntaxError))
        return false
    end

    if not fs.exists("/miarsel") then
        fs.makeDir("/miarsel")
    end

    local file = fs.open("/miarsel/updater.lua", "w")

    if not file then
        print("MIARSEL: Cannot save updater.")
        return false
    end

    file.write(content)
    file.close()

    print("MIARSEL: Bootstrap updater installed.")
    return true
end

-- Recover the updater if it is missing.
if not fs.exists("/miarsel/updater.lua") then
    downloadUpdater()
end

-- Start the normal boot manager.
if not fs.exists("/miarsel/boot.lua") then
    print("MIARSEL boot manager is missing.")
    return
end

shell.run("/miarsel/boot.lua")