-- ==========================================
-- MIARSEL v0.1
-- Minecraft, Integrated, Assistant,
-- Regulating, System, Examining Lattice
-- Pronunciation: me-are-sell
-- ==========================================

local VERSION = "0.1.0"

local function setColor(c)
    if term.isColor() then term.setTextColor(c) end
end

local function printColor(message, c)
    setColor(c)
    print(message)
    setColor(colors.white)
end

local function header()
    term.clear()
    term.setCursorPos(1, 1)
    printColor("========================================", colors.cyan)
    printColor("                 MIARSEL", colors.cyan)
    printColor("       Integrated Assistant System", colors.lightGray)
    printColor("========================================", colors.cyan)
    print("")
end

local function say(message)
    print("")
    printColor("MIARSEL: " .. message, colors.lightBlue)
    print("")
end

local function identity()
    say("I am MIARSEL, your Minecraft systems assistant.")
    print("Full name: Minecraft, Integrated, Assistant,")
    print("           Regulating, System, Examining Lattice")
    print("Pronunciation: me-are-sell")
    print("Version: " .. VERSION)
    print("Role: Assistant for the Minecraft security network")
end

local function status()
    say("Current local system status:")
    print("Application: MIARSEL")
    print("Version: " .. VERSION)
    print("Computer ID: " .. os.getComputerID())
    print("Computer label: " .. (os.getComputerLabel() or "Unlabelled"))
    print("CraftOS: " .. os.version())
    print("Network: Not initialized")
    print("Persistent memory: Not implemented")
    print("Autonomous actions: Disabled")
end

local function help()
    say("Available commands:")
    print("  HELP      Show this command list")
    print("  STATUS    Show local system information")
    print("  IDENTITY  Show my identity")
    print("  TIME      Show the computer's date and time")
    print("  CLEAR     Clear the display")
    print("  EXIT      Close MIARSEL")
end

local function runCommand(input)
    local command = string.lower(input or "")

    if command == "" then
        return true
    elseif command == "help" then
        help()
    elseif command == "status" then
        status()
    elseif command == "identity" then
        identity()
    elseif command == "time" then
        say(os.date("%Y-%m-%d %H:%M:%S"))
    elseif command == "clear" then
        header()
    elseif command == "hello" or command == "hi" then
        say("Hello, Administrator. I am online and ready.")
    elseif command == "exit" then
        say("Closing the assistant interface. Goodbye, Administrator.")
        return false
    else
        say("I do not recognize that command yet. Enter HELP for the command list.")
    end

    return true
end

header()
say("Initialization complete.")
say("Good evening, Administrator. MIARSEL is ready.")
print("Enter HELP to see available commands.")
print("")

local running = true
while running do
    setColor(colors.cyan)
    write("ADMINISTRATOR > ")
    setColor(colors.white)
    local ok, input = pcall(read)
    if not ok then
        say("Input error: " .. tostring(input))
        break
    end
    running = runCommand(input)
end
