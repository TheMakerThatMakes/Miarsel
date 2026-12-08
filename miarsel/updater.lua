-- MIARSEL v0.3.0
-- Protected Automatic Updater

local Updater = {}

local BASE_URL =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/miarsel/"

local ROOT = "/miarsel"
local STAGING = ROOT .. "/staging"

local FILES = {
    "main.lua",
    "memory.lua",
    "updater.lua",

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

local RELEASE_FILES = {
    "main.lua",
    "memory.lua",
    "updater.lua",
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

local function ensureDirectory(path)
    local directory = fs.getDir(path)

    if directory ~= "" and not fs.exists(directory) then
        fs.makeDir(directory)
    end
end

local function download(filename)
    local response, err = http.get(BASE_URL .. filename)

    if not response then
        return nil, err
    end

    local content = response.readAll()
    response.close()

    if not content or content == "" then
        return nil, "Empty download: " .. filename
    end

    return content
end

local function readLocalVersion()
    local path = ROOT .. "/version.txt"

    if not fs.exists(path) then
        return "0.0.0"
    end

    local file = fs.open(path, "r")

    if not file then
        return "0.0.0"
    end

    local version = file.readAll()
    file.close()

    return version:gsub("%s+", "")
end

local function validateManifest(content, version)
    local lines = {}

    for line in content:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end

    if lines[1] ~= "MIARSEL_MANIFEST" then
        return false, "Invalid manifest header."
    end

    if lines[2] ~= "version=" .. version then
        return false, "Manifest version mismatch."
    end

    if #lines - 2 ~= #RELEASE_FILES then
        return false, "Incorrect number of release files."
    end

    for index, expected in ipairs(RELEASE_FILES) do
        if lines[index + 2] ~= expected then
            return false, "Manifest mismatch: " .. expected
        end
    end

    return true
end

local function validateLua(filename, content)
    local chunk, err = load(content, "@" .. filename)

    if not chunk then
        return false, err
    end

    return true
end

local function saveFile(path, content)
    ensureDirectory(path)

    local file = fs.open(path, "w")

    if not file then
        return false
    end

    file.write(content)
    file.close()

    return true
end

local function restoreFiles(originals)
    print("MIARSEL: Restoring previous installation...")

    for _, item in ipairs(originals) do
        if fs.exists(item.path) then
            fs.delete(item.path)
        end

        if item.existed and fs.exists(item.backup) then
            ensureDirectory(item.path)
            fs.copy(item.backup, item.path)
        end
    end
end

function Updater.check()
    print("MIARSEL: Checking for updates...")

    if not http or not http.get then
        print("MIARSEL: HTTP unavailable.")
        return false
    end

    local version, versionError = download("version.txt")

    if not version then
        print("MIARSEL: " .. tostring(versionError))
        return false
    end

    version = version:gsub("%s+", "")

    local localVersion = readLocalVersion()

    if version == localVersion then
        print("MIARSEL: Already up to date.")
        return true
    end

    print("MIARSEL: Release found: " .. version)

    local manifest, manifestError = download("manifest.txt")

    if not manifest then
        print("MIARSEL: Manifest download failed.")
        print(tostring(manifestError))
        return false
    end

    local valid, manifestError =
        validateManifest(manifest, version)

    if not valid then
        print("MIARSEL: " .. tostring(manifestError))
        return false
    end

    local downloaded = {}

    for _, filename in ipairs(FILES) do
        print("Downloading " .. filename .. "...")

        local content, err = download(filename)

        if not content then
            print("MIARSEL: Download failed.")
            print(filename .. ": " .. tostring(err))
            return false
        end

        if filename:match("%.lua$") then
            local validLua, syntaxError =
                validateLua(filename, content)

            if not validLua then
                print("MIARSEL: Invalid Lua file.")
                print(filename .. ": " .. tostring(syntaxError))
                return false
            end
        end

        downloaded[filename] = content
    end

    downloaded["manifest.txt"] = manifest
    downloaded["version.txt"] = version

    local timestamp = tostring(os.epoch("utc"))
    local backupRoot =
        ROOT .. "/backups/backup-" .. timestamp

    local stageRoot =
        STAGING .. "/" .. version

    if fs.exists(stageRoot) then
        fs.delete(stageRoot)
    end

    local allFiles = {}

    for filename in pairs(downloaded) do
        table.insert(allFiles, filename)
    end

    table.sort(allFiles)

    for _, filename in ipairs(allFiles) do
        local stagedPath = stageRoot .. "/" .. filename

        if not saveFile(stagedPath, downloaded[filename]) then
            print("MIARSEL: Could not stage " .. filename)
            return false
        end
    end

    local originals = {}

    for _, filename in ipairs(allFiles) do
        local path = ROOT .. "/" .. filename
        local backup = backupRoot .. "/" .. filename

        local existed = fs.exists(path)

        if existed then
            ensureDirectory(backup)

            local success = pcall(fs.copy, path, backup)

            if not success or not fs.exists(backup) then
                print("MIARSEL: Backup failed: " .. filename)
                return false
            end
        end

        table.insert(originals, {
            path = path,
            backup = backup,
            existed = existed
        })
    end

    print("MIARSEL: Backups created.")
    print("MIARSEL: Installing release...")

    for _, filename in ipairs(allFiles) do
        local path = ROOT .. "/" .. filename
        local stagedPath = stageRoot .. "/" .. filename

        local success, err = pcall(function()
            if fs.exists(path) then
                fs.delete(path)
            end

            fs.move(stagedPath, path)
        end)

        if not success or not fs.exists(path) then
            print("MIARSEL: Installation failed.")
            print(tostring(err))

            restoreFiles(originals)

            return false
        end
    end

    fs.delete(stageRoot)

    print("================================")
    print("MIARSEL UPDATE SUCCESSFUL")
    print("Installed version: " .. version)
    print("Previous version: " .. localVersion)
    print("Backups preserved.")
    print("Please restart MIARSEL.")
    print("================================")

    return true
end

return Updater