-- MIARSEL startup launcher
-- Keeps the application code separate from the boot entry point.

local app = "/miarsel/main.lua"

if not fs.exists(app) then
    term.clear()
    term.setCursorPos(1, 1)
    print("MIARSEL: application files are missing.")
    print("Expected: " .. app)
    print("Check the installation and reboot.")
    return
end

shell.run(app)
