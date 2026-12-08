-- MIARSEL v0.2
-- Minecraft, Integrated, Assistant,
-- Regulating, System, Examining Lattice

local VERSION = "0.2.0"
local Updater = dofile("/miarsel/updater.lua")
Updater.check()

local Memory = dofile("/miarsel/memory.lua")

local function say(text)
    print("")
    print("MIARSEL: " .. text)
    print("")
end

local function header()
    term.clear()
    term.setCursorPos(1, 1)

    print("================================")
    print("            MIARSEL")
    print("     Persistent Memory v0.2")
    print("================================")
    print("")
end

local function showHelp()
    say("Available commands:")

    print("HELP                 Show commands")
    print("IDENTITY             Show identity")
    print("STATUS               Show system status")
    print("REMEMBER <text>      Save information")
    print("RECALL <word>        Search memories")
    print("MEMORIES             Display all memories")
    print("FORGET <id>          Delete a memory")
    print("TIME                 Display time")
    print("EXIT                 Close MIARSEL")
end

local function showMemories()
    local data = Memory.recall()

    if not data then
        say("Memory storage is unavailable.")
        return
    end

    say("My permanent memories:")

    for _, entry in ipairs(data.facts) do
        print("#" .. entry.id .. " " .. entry.text)
    end

    say("My recorded events:")

    for _, entry in ipairs(data.events) do
        print("#" .. entry.id .. " " .. entry.text)
    end

    if #data.facts == 0 and #data.events == 0 then
        print("No memories recorded.")
    end
end

local function process(input)
    local command, argument =
        input:match("^(%S+)%s*(.*)$")

    command = string.lower(command or "")
    argument = argument or ""

    if command == "help" then
        showHelp()

    elseif command == "identity" then
        say("I am MIARSEL.")
        print("Minecraft, Integrated, Assistant,")
        print("Regulating, System, Examining Lattice")
        print("Pronunciation: me-are-sell")

    elseif command == "status" then
        local data = Memory.recall()

        say("System status:")
        print("Version: " .. VERSION)
        print("Computer ID: " .. os.getComputerID())
        print("Memory available: " .. tostring(data ~= nil))

        if data then
            print("Permanent memories: " .. #data.facts)
            print("Recorded events: " .. #data.events)
        end

    elseif command == "remember" then
        if argument == "" then
            say("Please tell me what to remember.")
        else
            local success, id = Memory.remember(argument)

            if success then
                say("Information saved to permanent memory. Entry #" .. id)
            else
                say("I couldn't save that information.")
            end
        end

    elseif command == "recall" then
        if argument == "" then
            say("Tell me what you want me to search for.")
        else
            local results = Memory.search(argument)

            if not results then
                say("Memory storage is unavailable.")
            elseif #results == 0 then
                say("I couldn't find anything matching that.")
            else
                say("I found these memories:")

                for _, entry in ipairs(results) do
                    print("#" .. entry.id .. " " .. entry.text)
                end
            end
        end

    elseif command == "memories" then
        showMemories()

    elseif command == "forget" then
        local success = Memory.forget(argument)

        if success then
            say("Memory deleted.")
        else
            say("I couldn't find or delete that memory.")
        end

    elseif command == "time" then
        say(os.date("%Y-%m-%d %H:%M:%S"))

    elseif command == "clear" then
        header()

    elseif command == "hello" or command == "hi" then
        say("Hello, Administrator. I am operational.")

    elseif command == "exit" then
        say("Goodbye, Administrator.")
        return false

    else
        say("I don't recognize that command. Type HELP.")
    end

    return true
end

header()

say("Initialization complete.")
say("Persistent memory system online.")
say("Good evening, Administrator.")

local running = true

while running do
    write("ADMINISTRATOR > ")

    local input = read()

    running = process(input)
end
