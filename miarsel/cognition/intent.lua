-- MIARSEL Intent and Deliberation Queue
-- Intents are proposals only. They never execute system actions.
local Intent = {}
local DATA_DIR = "/miarsel/data"
local FILE = DATA_DIR .. "/intents.db"
local records = { items = {}, nextId = 1 }

local function save()
    if not fs.exists(DATA_DIR) then fs.makeDir(DATA_DIR) end
    local file = fs.open(FILE, "w")
    if not file then return false end
    file.write(textutils.serialize(records))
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
    if ok and type(stored) == "table" then
        records.items = type(stored.items) == "table" and stored.items or {}
        records.nextId = tonumber(stored.nextId) or 1
        return true
    end
    return false
end
function Intent.initialize() return load() end
function Intent.propose(goal, action, reason, priority)
    if type(goal) ~= "table" then return false, "A goal is required." end
    for _, item in ipairs(records.items) do
        if (item.status == "pending" or item.status == "accepted") and item.goalId == goal.id then
            return false, "A proposal for this goal is already pending."
        end
    end
    local item = {
        id = records.nextId, goalId = goal.id, goal = goal.text,
        action = action or "review_goal", reason = reason or "Goal requires consideration.",
        priority = tonumber(priority) or goal.priority or 1,
        status = "pending", created = os.date("%Y-%m-%d %H:%M:%S")
    }
    records.nextId = records.nextId + 1
    table.insert(records.items, item)
    local ok, err = save()
    if not ok then return false, err end
    return true, item
end
function Intent.list(status)
    local result = {}
    for _, item in ipairs(records.items) do
        if not status or item.status == status then table.insert(result, item) end
    end
    table.sort(result, function(a, b) return a.priority > b.priority end)
    return result
end
function Intent.setStatus(id, status)
    if status ~= "accepted" and status ~= "rejected" and status ~= "completed" then
        return false, "Status must be accepted, rejected, or completed."
    end
    id = tonumber(id)
    for _, item in ipairs(records.items) do
        if item.id == id then
            if item.status ~= "pending" and status ~= "completed" then
                return false, "Only pending proposals can be accepted or rejected."
            end
            item.status = status
            item.updated = os.date("%Y-%m-%d %H:%M:%S")
            return save()
        end
    end
    return false, "Proposal not found."
end
Intent.initialize()
return Intent
