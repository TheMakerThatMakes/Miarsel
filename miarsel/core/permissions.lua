local Permissions = {}

local roles = {
    administrator = {
        ["system.status"] = true,
        ["memory.read"] = true,
        ["memory.write"] = true,
        ["security.read"] = true,
        ["security.configure"] = true,
        ["automation.read"] = true,
        ["automation.execute"] = true,
        ["network.read"] = true,
        ["network.control"] = true,
        ["system.update"] = true
    },

    operator = {
        ["system.status"] = true,
        ["memory.read"] = true,
        ["security.read"] = true,
        ["automation.read"] = true,
        ["network.read"] = true
    },

    observer = {
        ["system.status"] = true,
        ["security.read"] = true,
        ["network.read"] = true
    }
}

function Permissions.can(role, action)
    local permissions = roles[role]

    if not permissions then
        return false
    end

    return permissions[action] == true
end

function Permissions.getRoles()
    return roles
end

return Permissions