-- MIARSEL Automatic Updater

local Updater = {}

local BASE_URL =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/miarsel/"

local VERSION_URL =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/miarsel/version.txt"

local DATA_DIR = "/miarsel"
local VERSION_FILE = DATA_DIR .. "/version.txt"

local FILES = {
    local FILES = {
    "main.lua",
    "memory.lua",
    "updater.lua",
    "version.txt",

    "core/identity.lua",
    "core/permissions.lua",
    "core/events.lua",
    "core/commands.lua",
    "core/diagnostics.lua",
    "core/memory_manager.lua",

    "security/monitor.lua",

    "systems/notifications.lua",
    "systems/automation.lua",
    "systems/command_center.lua"
}
}

local function download(url)
    local response = http.get(url)

    if not response then
        return nil
    end

    local content = response.readAll()
    response.close()

    return content
end

local function saveFile(path, content)
    local file = fs.open(path, "w")

    if not file then
        return false
    end

    file.write(content)
    file.close()

    return true
end

function Updater.check()
    print("MIARSEL: Checking for updates...")

    if not http then
        print("MIARSEL: Internet unavailable.")
        return false
    end

    local remoteVersion = download(VERSION_URL)

    if not remoteVersion then
        print("MIARSEL: Update server unavailable.")
        return false
    end

    remoteVersion = remoteVersion:gsub("%s+", "")

    local localVersion = "0.0.0"

    if fs.exists(VERSION_FILE) then
        local file = fs.open(VERSION_FILE, "r")
        localVersion = file.readAll():gsub("%s+", "")
        file.close()
    end

    if remoteVersion == localVersion then
        print("MIARSEL: Already up to date.")
        return true
    end

    print("MIARSEL: Update found!")
    print("Current version: " .. localVersion)
    print("Latest version: " .. remoteVersion)

    local downloaded = {}

    for _, filename in ipairs(FILES) do
        print("Downloading " .. filename .. "...")

        local content = download(BASE_URL .. filename)

        if not content then
            print("MIARSEL: Download failed.")
            return false
        end

        downloaded[filename] = content
    end

    for filename, content in pairs(downloaded) do
        local path = DATA_DIR .. "/" .. filename
        local temporary = path .. ".update"

        if not saveFile(temporary, content) then
            print("MIARSEL: Could not save update.")
            return false
        end
    end

    for filename in pairs(downloaded) do
        local path = DATA_DIR .. "/" .. filename
        local temporary = path .. ".update"

        if fs.exists(path) then
            fs.delete(path)
        end

        fs.move(temporary, path)
    end

    saveFile(VERSION_FILE, remoteVersion)

    print("MIARSEL: Update installed!")
    print("Restart MIARSEL to use the new version.")

    return true
end

return Updater
