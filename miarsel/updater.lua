-- MIARSEL v0.4.0
-- Manifest-Driven Automatic Updater

local Updater = {}

local REPO =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/"

local ROOT = "/miarsel"
local STAGING = ROOT .. "/staging"

local function download(path)
    local response, err = http.get(REPO .. path)

    if not response then
        return nil, err
    end

    local content = response.readAll()
    response.close()

    if not content or content == "" then
        return nil, "Empty download: " .. path
    end

    return content
end

local function save(path, content)
    local directory = fs.getDir(path)

    if directory ~= "" and not fs.exists(directory) then
        fs.makeDir(directory)
    end

    local file = fs.open(path, "w")

    if not file then
        return false
    end

    file.write(content)
    file.close()

    return true
end

local function validPath(path)
    if path:find("%.%.") or path:find("\\") then
        return false
    end

    return path == "startup.lua"
        or path:match("^miarsel/[%w_/%-%.]+$") ~= nil
end

local function parseManifest(content)
    local lines = {}

    for line in content:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end

    if lines[1] ~= "MIARSEL_MANIFEST" then
        return nil, "Invalid manifest."
    end

    local version = lines[2] and
        lines[2]:match("^version=(.+)$")

    if not version then
        return nil, "Missing manifest version."
    end

    local files = {}

    for index = 3, #lines do
        local path = lines[index]

        if not validPath(path) then
            return nil, "Invalid file path: " .. path
        end

        table.insert(files, path)
    end

    if #files == 0 then
        return nil, "Manifest contains no files."
    end

    return {
        version = version,
        files = files
    }
end

local function readVersion()
    local path = ROOT .. "/version.txt"

    if not fs.exists(path) then
        return "0.0.0"
    end

    local file = fs.open(path, "r")
    local version = file.readAll()
    file.close()

    return version:gsub("%s+", "")
end

local function validateLua(path, content)
    if not path:match("%.lua$") then
        return true
    end

    local chunk, err = load(content, "@" .. path)

    if not chunk then
        return false, err
    end

    return true
end

function Updater.check()
    print("MIARSEL: Checking for updates...")

    if not http or not http.get then
        return false, "HTTP is unavailable."
    end

    local manifestContent, err =
        download("miarsel/manifest.txt")

    if not manifestContent then
        return false, err
    end

    local manifest, manifestError =
        parseManifest(manifestContent)

    if not manifest then
        return false, manifestError
    end

    local localVersion = readVersion()

    if manifest.version == localVersion then
        print("MIARSEL: Already up to date.")
        return true, false
    end

    print("MIARSEL: New version found: " .. manifest.version)

    local downloaded = {}

    for _, path in ipairs(manifest.files) do
        print("Downloading " .. path .. "...")

        local content, downloadError = download(path)

        if not content then
            return false, downloadError
        end

        local valid, syntaxError = validateLua(path, content)

        if not valid then
            return false, syntaxError
        end

        downloaded[path] = content
    end

    downloaded["miarsel/version.txt"] =
        manifest.version

    downloaded["miarsel/manifest.txt"] =
        manifestContent

    local stage = STAGING .. "/" .. manifest.version

    if fs.exists(stage) then
        fs.delete(stage)
    end

    local backup = ROOT .. "/backups/" ..
        tostring(os.epoch("utc"))

    local originals = {}

    for path, content in pairs(downloaded) do
        local destination = "/" .. path
        local staged = stage .. "/" .. path

        if not save(staged, content) then
            return false, "Could not stage " .. path
        end

        originals[path] = {
            existed = fs.exists(destination),
            backup = backup .. "/" .. path
        }

        if originals[path].existed then
            local directory = fs.getDir(originals[path].backup)

            if not fs.exists(directory) then
                fs.makeDir(directory)
            end

            local success = pcall(
                fs.copy,
                destination,
                originals[path].backup
            )

            if not success or
                not fs.exists(originals[path].backup) then
                return false, "Backup failed: " .. path
            end
        end
    end

    for path in pairs(downloaded) do
        local destination = "/" .. path
        local staged = stage .. "/" .. path

        local success, installError = pcall(function()
            if fs.exists(destination) then
                fs.delete(destination)
            end

            local directory = fs.getDir(destination)

            if not fs.exists(directory) then
                fs.makeDir(directory)
            end

            fs.move(staged, destination)
        end)

        if not success or not fs.exists(destination) then
            print("MIARSEL: Installation failed.")
            print(tostring(installError))
            print("Restoring previous files...")

            for restorePath, item in pairs(originals) do
                local original = "/" .. restorePath

                if fs.exists(original) then
                    fs.delete(original)
                end

                if item.existed and fs.exists(item.backup) then
                    local directory = fs.getDir(original)

                    if not fs.exists(directory) then
                        fs.makeDir(directory)
                    end

                    fs.copy(item.backup, original)
                end
            end

            return false, "Installation rolled back."
        end
    end

    fs.delete(stage)

    print("")
    print("================================")
    print("       MIARSEL UPDATED")
    print("================================")
    print("Installed version: " .. manifest.version)
    print("Previous version: " .. localVersion)
    print("Restarting through boot manager...")

    return true, true
end

return Updater