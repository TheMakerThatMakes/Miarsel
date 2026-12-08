--- MIARSEL v0.5.6
-- Automatic Boot Manager + Recovery

local ROOT = "/miarsel"

term.clear()
term.setCursorPos(1, 1)

print("================================")
print("       MIARSEL BOOT MANAGER")
print("================================")
print("")

-- Download the updater if missing.
if not fs.exists(ROOT .. "/updater.lua") then
    print("Updater missing. Recovering...")

    local url =
        "https://raw.githubusercontent.com/TheMakerThatMakes/Miarsel/main/miarsel/updater.lua"

    local response, err = http.get(url)

    if response then
        local content = response.readAll()
        response.close()

        local chunk, syntaxError = load(content)

        if chunk then
            local file = fs.open(ROOT .. "/updater.lua", "w")
            file.write(content)
            file.close()
            print("Updater recovered.")
        else
            print("Updater invalid: " .. tostring(syntaxError))
        end
    else
        print("Updater download failed: " .. tostring(err))
    end
end

-- Run updater.
if fs.exists(ROOT .. "/updater.lua") then
    print("Checking GitHub...")

    local success, Updater = pcall(
        dofile,
        ROOT .. "/updater.lua"
    )

    if success and type(Updater) == "table" then
        local checkSuccess, updated, restart = pcall(
            Updater.check
        )
    if checkSuccess and updated ~= false then
        print("Update check completed.")
    elseif checkSuccess then
        print("UPDATE FAILED:")
        print(tostring(restart))
    else
        print("UPDATE ERROR:")
        print(tostring(updated))
    end
    else
        print("Updater failed to load.")
    end
else
    print("No updater available.")
end

-- Launch MIARSEL.
if fs.exists(ROOT .. "/main.lua") then
    print("")
    print("Launching MIARSEL...")
    sleep(1)
    shell.run(ROOT .. "/main.lua")
else
    print("")
    print("ERROR: main.lua was not downloaded.")
    print("Check your internet connection and manifest.")
end