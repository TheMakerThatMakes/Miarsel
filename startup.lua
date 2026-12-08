-- MIARSEL Permanent Startup

if not fs.exists("/miarsel/boot.lua") then
    print("MIARSEL boot manager is missing.")
    return
end

shell.run("/miarsel/boot.lua")