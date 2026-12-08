-- MIARSEL v0.4.0
-- Automatic Repository Synchronization

local Updater = {}

local REPO =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/"

local ROOT = "/miarsel"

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

local function readFile(path)
    if not fs.exists(path) then
        return nil
    end

    local file = fs.open(path, "r")

    if not file then
        return nil
    end

    local content = file.readAll()
    file.close()

    return content
end

local function saveFile(path, content)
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
    if type(path) ~= "string" then
        return false
    end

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
        return nil, "Missing version."
    end

    local files = {}

    for i = 3, #lines do
        local path = lines[i]

        if not validPath(path) then
            return nil, "Invalid path: " .. path
        end

        table.insert(files, path)
    end

    if #files == 0 then
        return nil, "Manifest is empty."
    end

    return {
        version = version,
        files = files
    }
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

    print("MIARSEL: Checking GitHub...")

    if not http or not http.get then
        return false, "HTTP unavailable."
    end

    -- DOWNLOAD AND VALIDATE LATEST MANIFEST

    print("MIARSEL: Downloading latest manifest...")

    local manifestContent, err =
        download("miarsel/manifest.txt")

    if not manifestContent then
        return false, "Manifest download failed: " .. tostring(err)
    end

print("MIARSEL: Validating manifest...")

local manifest, manifestError =
    parseManifest(manifestContent)

if not manifest then
    return false, "Manifest rejected: " .. tostring(manifestError)
end

-- Reject duplicate paths.
local seen = {}

for _, path in ipairs(manifest.files) do
    if seen[path] then
        return false, "Duplicate manifest entry: " .. path
    end

    seen[path] = true
end

print("MIARSEL: Manifest valid.")
print("Repository version: " .. manifest.version)

    -- Always compare actual file contents.
    -- Version numbers alone are not enough.

    local updates = {}

    for _, path in ipairs(manifest.files) do

        print("Checking: " .. path)

        local content, downloadError = download(path)

        if not content then
            return false, downloadError
        end

        local valid, syntaxError =
            validateLua(path, content)

        if not valid then
            return false, syntaxError
        end

        local localPath = "/" .. path
        local existing = readFile(localPath)

        if existing ~= content then
            updates[path] = content
        end
    end
    -- Save manifest only after all listed files downloaded
    -- and passed validation.

    if not saveFile(ROOT .. "/manifest.txt", manifestContent) then
        return false, "Could not save validated manifest."
    end

    print("MIARSEL: Manifest saved.")

    -- Synchronize release information too.
    updates["miarsel/version.txt"] =
        manifest.version

    updates["miarsel/manifest.txt"] =
        manifestContent

    -- Remove files that do not actually need changing.
    for path, content in pairs(updates) do
        if readFile("/" .. path) == content then
            updates[path] = nil
        end
    end

    local count = 0

    for _ in pairs(updates) do
        count = count + 1
    end

    if count == 0 then
        print("MIARSEL: All files are current.")
        return true, false
    end

    print("MIARSEL: " .. count .. " file(s) need updating.")

    -- Prepare staging and backup directories.
    local id = tostring(os.epoch and os.epoch("utc") or math.floor(os.clock() * 1000))

    local stage = ROOT .. "/staging/" .. id
    local backup = ROOT .. "/backups/" .. id

    fs.makeDir(stage)
    fs.makeDir(backup)

    local originals = {}

    -- Stage and back up every changed file.
    for path, content in pairs(updates) do

        local staged = stage .. "/" .. path
        local destination = "/" .. path
        local backupPath = backup .. "/" .. path

        if not saveFile(staged, content) then
            fs.delete(stage)
            fs.delete(backup)

            return false, "Staging failed: " .. path
        end

        originals[path] = {
            existed = fs.exists(destination),
            backup = backupPath
        }

        if fs.exists(destination) then

            local directory = fs.getDir(backupPath)

            if not fs.exists(directory) then
                fs.makeDir(directory)
            end

            local success = pcall(
                fs.copy,
                destination,
                backupPath
            )

            if not success or not fs.exists(backupPath) then
                fs.delete(stage)
                fs.delete(backup)

                return false, "Backup failed: " .. path
            end
        end
    end

    -- Install staged files.
    for path in pairs(updates) do

        local destination = "/" .. path
        local staged = stage .. "/" .. path

        local success, installError = pcall(function()

            local directory = fs.getDir(destination)

            if not fs.exists(directory) then
                fs.makeDir(directory)
            end

            if fs.exists(destination) then
                fs.delete(destination)
            end

            fs.move(staged, destination)

        end)

        if not success or not fs.exists(destination) then

            print("Installation failed.")
            print(tostring(installError))
            print("Restoring previous installation...")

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

            fs.delete(stage)

            return false, "Installation rolled back."
        end
    end

    fs.delete(stage)

    print("")
    print("================================")
    print("       MIARSEL SYNCHRONIZED")
    print("================================")

    print("Version: " .. manifest.version)
    print("Files updated: " .. count)

    return true, true
end

return Updater