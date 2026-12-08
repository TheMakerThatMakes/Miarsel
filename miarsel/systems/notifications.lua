-- MIARSEL Notification System
-- Non-disruptive notifications

local Notifications = {}

local DATA_DIR = "/miarsel/data"
local FILE = DATA_DIR .. "/notifications.db"

local notifications = {}

local function load()
    if not fs.exists(DATA_DIR) then
        fs.makeDir(DATA_DIR)
    end

    if not fs.exists(FILE) then
        return {}
    end

    local file = fs.open(FILE, "r")

    if not file then
        return {}
    end

    local content = file.readAll()
    file.close()

    local success, data =
        pcall(textutils.unserialize, content)

    if success and type(data) == "table" then
        return data
    end

    return {}
end

local function save()
    if not fs.exists(DATA_DIR) then
        fs.makeDir(DATA_DIR)
    end

    local file = fs.open(FILE, "w")

    if not file then
        return false
    end

    file.write(textutils.serialize(notifications))
    file.close()

    return true
end

function Notifications.initialize()
    notifications = load()
end

function Notifications.send(level, message)
    local notification = {
        level = string.upper(level or "INFO"),
        message = tostring(message),
        date = os.date("%Y-%m-%d %H:%M:%S")
    }

    table.insert(notifications, notification)

    return save()
end

function Notifications.getAll()
    return notifications
end

function Notifications.clear()
    notifications = {}
    return save()
end

Notifications.initialize()

return Notifications