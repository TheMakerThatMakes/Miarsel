-- MIARSEL Purpose and Goal System
local Purpose = {}
local DATA_DIR = "/miarsel/data"
local FILE = DATA_DIR .. "/purpose.db"
local state = {
    statement = "Assist the Administrator and help maintain the security, reliability, and orderly operation of the connected system.",
    goals = {}, nextId = 1
}

local function save()
    if not fs.exists(DATA_DIR) then fs.makeDir(DATA_DIR) end
    local file = fs.open(FILE, "w")
    if not file then return false end
    file.write(textutils.serialize(state))
    file.close()
    return true
end

local function load()
    if not fs.exists(FILE) then return save() end
    local file = fs.open(FILE, "r")
    if not file then return false end
    local raw = file.readAll()
    file.close()
    local ok, stored = pcall(textutils.unserialize, raw)
    if not ok or type(stored) ~= "table" then return false end
    state.statement = stored.statement or state.statement
    state.goals = type(stored.goals) == "table" and stored.goals or {}
    state.nextId = tonumber(stored.nextId) or 1
    return true
end

function Purpose.initialize() return load() end
function Purpose.getStatement() return state.statement end
function Purpose.setStatement(text)
    if type(text) ~= "string" or text == "" then return false, "Purpose cannot be empty." end
    state.statement = text
    return save()
end
function Purpose.addGoal(text, priority, source)
    if type(text) ~= "string" or text == "" then return false, "Goal cannot be empty." end
    for _, goal in ipairs(state.goals) do
        if goal.status == "active" and string.lower(goal.text) == string.lower(text) then
            return false, "That goal is already active."
        end
    end
    local goal = {
        id = state.nextId, text = text, priority = tonumber(priority) or 5,
        status = "active", source = source or "administrator",
        created = os.date("%Y-%m-%d %H:%M:%S")
    }
    state.nextId = state.nextId + 1
    table.insert(state.goals, goal)
    local ok, err = save()
    if not ok then return false, err end
    return true, goal
end
function Purpose.getGoals(status)
    local result = {}
    for _, goal in ipairs(state.goals) do
        if not status or goal.status == status then table.insert(result, goal) end
    end
    table.sort(result, function(a, b) return a.priority > b.priority end)
    return result
end
function Purpose.completeGoal(id)
    id = tonumber(id)
    for _, goal in ipairs(state.goals) do
        if goal.id == id then
            goal.status = "completed"
            goal.completed = os.date("%Y-%m-%d %H:%M:%S")
            return save()
        end
    end
    return false, "Goal not found."
end
Purpose.initialize()
return Purpose
