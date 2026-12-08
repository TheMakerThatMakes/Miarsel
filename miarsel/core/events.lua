-- MIARSEL Shared Event System

_G.MIARSEL_EVENTS = _G.MIARSEL_EVENTS or {
    listeners = {}
}

local Events = _G.MIARSEL_EVENTS

function Events.on(eventName, callback)
    Events.listeners[eventName] =
        Events.listeners[eventName] or {}

    table.insert(Events.listeners[eventName], callback)
end

function Events.emit(eventName, data)
    local callbacks = Events.listeners[eventName] or {}

    for _, callback in ipairs(callbacks) do
        local success, err = pcall(callback, data)

        if not success then
            print("MIARSEL Event Error: " .. tostring(err))
        end
    end
end

return Events