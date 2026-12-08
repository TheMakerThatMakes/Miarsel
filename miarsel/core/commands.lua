local Commands = {}

local registry = {}

function Commands.register(name, description, callback)
    registry[string.lower(name)] = {
        name = name,
        description = description,
        callback = callback
    }
end

function Commands.execute(input)
    local name, argument =
        input:match("^(%S+)%s*(.*)$")

    name = string.lower(name or "")
    argument = argument or ""

    local command = registry[name]

    if not command then
        return false, "Unknown command: " .. name
    end

    local success, result = pcall(
        command.callback,
        argument
    )

    if not success then
        return false, "Command error: " .. tostring(result)
    end

    return true, result
end

function Commands.getAll()
    return registry
end

return Commands