-- MIARSEL v0.5.7
-- Automatic Boot Manager + Recovery

local ROOT = "/miarsel"

local REPO =
    "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/"

term.clear()
term.setCursorPos(1, 1)

print("================================")
print("       MIARSEL BOOT MANAGER")
print("================================")
print("")

-- Ensure installation directory exists.
if not fs.exists(ROOT) then
    fs.makeDir(ROOT)
end

-- STEP 1: DOWNLOAD LATEST UPDATER

print("Downloading latest updater...")

local updaterContent = nil
local response = nil
local downloadError = nil

if http and http.get then
    local requestSuccess, result, err = pcall(
        http.get,
        REPO .. "miarsel/updater.lua"
    )

    if requestSuccess and result then
        response = result
        updaterContent = response.readAll()
        response.close()
    else
        downloadError = err or result
    end
else
    downloadError = "HTTP unavailable."
end

-- STEP 2: VALIDATE AND INSTALL UPDATER

if updaterContent and updaterContent ~= "" then

    local chunk, syntaxError = load(
        updaterContent,
        "@miarsel/updater.lua"
    )

    if chunk then

        local temporary = ROOT .. "/updater.download"
        local backup = ROOT .. "/updater.backup"

        local file = fs.open(temporary, "w")

        if file then
            file.write(updaterContent)
            file.close()

            if fs.exists(backup) then
                fs.delete(backup)
            end

            if fs.exists(ROOT .. "/updater.lua") then
                fs.move(ROOT .. "/updater.lua", backup)
            end

            local installed, installError = pcall(
                fs.move,
                temporary,
                ROOT .. "/updater.lua"
            )

            if installed and fs.exists(ROOT .. "/updater.lua") then
                print("Latest updater installed.")

                if fs.exists(backup) then
                    fs.delete(backup)
                end
            else
                print("Updater installation failed.")
                print(tostring(installError))

                if fs.exists(backup) then
                    fs.move(backup, ROOT .. "/updater.lua")
                end

                if fs.exists(temporary) then
                    fs.delete(temporary)
                end
            end
        else
            print("Could not save updater.")
        end
    else
        print("Downloaded updater is invalid:")
        print(tostring(syntaxError))
    end
else
    print("Could not download latest updater.")
    print(tostring(downloadError))
end

-- STEP 3: LOAD UPDATER

if not fs.exists(ROOT .. "/updater.lua") then
    print("")
    print("FATAL: No working updater available.")
    print("MIARSEL installation cannot continue.")
    return
end

print("")
print("Loading updater...")

local loadSuccess, Updater = pcall(
    dofile,
    ROOT .. "/updater.lua"
)

if not loadSuccess or type(Updater) ~= "table"
    or type(Updater.check) ~= "function" then

    print("FATAL: Updater could not load.")
    print(tostring(Updater))
    return
end

-- STEP 4: SYNCHRONIZE REPOSITORY

print("")
print("Synchronizing MIARSEL with GitHub...")

local callSuccess, updateSuccess, updateResult = pcall(
    Updater.check
)

if not callSuccess then
    print("")
    print("FATAL: Updater crashed.")
    print(tostring(updateSuccess))
    return
end

if not updateSuccess then
    print("")
    print("FATAL: Synchronization failed.")
    print(tostring(updateResult))
    print("MIARSEL will not launch.")
    return
end

if updateResult then
    print("")
    print("MIARSEL successfully updated.")
else
    print("")
    print("MIARSEL is already up to date.")
end

-- STEP 5: LAUNCH

if not fs.exists(ROOT .. "/main.lua") then
    print("")
    print("FATAL: main.lua is missing.")
    print("Installation incomplete.")
    return
end

print("")
print("================================")
print("       STARTING MIARSEL")
print("================================")

sleep(1)

shell.run(ROOT .. "/main.lua")