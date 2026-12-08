-- MIARSEL v0.5.0
-- Security Incident Management

local Incidents = {}

local DATA_PATH = "/miarsel/data/incidents.db"

Incidents.records = {}
Incidents.counter = 0

local VALID_SEVERITIES = {
    low = true,
    medium = true,
    high = true,
    critical = true
}

local VALID_STATUSES = {
    open = true,
    acknowledged = true,
    resolved = true
}

local function save()
    if not fs.exists("/miarsel/data") then
        fs.makeDir("/miarsel/data")
    end

    local file = fs.open(DATA_PATH, "w")

    if not file then
        return false, "Unable to save incident database."
    end

    file.write(textutils.serialize({
        records = Incidents.records,
        counter = Incidents.counter
    }))

    file.close()

    return true
end

function Incidents.load()
    if not fs.exists(DATA_PATH) then
        Incidents.records = {}
        Incidents.counter = 0
        return true
    end

    local file = fs.open(DATA_PATH, "r")

    if not file then
        return false, "Unable to read incident database."
    end

    local contents = file.readAll()
    file.close()

    local success, data = pcall(
        textutils.unserialize,
        contents
    )

    if not success or type(data) ~= "table"
        or type(data.records) ~= "table" then
        return false, "Incident database is corrupted."
    end

    Incidents.records = data.records
    Incidents.counter = tonumber(data.counter) or 0

    return true
end

function Incidents.create(details)
    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end
    if type(details) ~= "table" then
        return false, "Incident details must be a table."
    end

    local title = tostring(details.title or "")

    if title == "" then
        return false, "Incident title is required."
    end

    local severity = tostring(details.severity or "medium")
        :lower()

    if not VALID_SEVERITIES[severity] then
        return false, "Invalid incident severity."
    end

    Incidents.counter = Incidents.counter + 1

    local timestamp = os.epoch("utc")

    local id = tostring(timestamp)
        .. "-"
        .. tostring(Incidents.counter)

    local incident = {
        id = id,
        title = title,
        description = tostring(details.description or ""),
        category = tostring(details.category or "general"),
        severity = severity,
        status = "open",
        source = tostring(details.source or "MIARSEL"),
        createdAt = timestamp,
        updatedAt = timestamp,
        occurrences = 1,
        notes = {}
    }

    Incidents.records[id] = incident

    local success, message = save()

    if not success then
        Incidents.records[id] = nil
        Incidents.counter = Incidents.counter - 1
        return false, message
    end

    return true, incident
end

function Incidents.get(id)
    local success, message = Incidents.load()

    if not success then
        return nil, message
    end

    return Incidents.records[tostring(id)]
end

function Incidents.list(status)
    local success, message = Incidents.load()

    if not success then
        return {}
    end
    local result = {}

    for _, incident in pairs(Incidents.records) do
        if not status or incident.status == status then
            table.insert(result, incident)
        end
    end

    table.sort(result, function(a, b)
        return a.createdAt > b.createdAt
    end)

    return result
end

function Incidents.acknowledge(id)
    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end
    local incident = Incidents.get(id)

    if not incident then
        return false, "Incident not found."
    end

    if incident.status == "resolved" then
        return false, "Incident is already resolved."
    end

    incident.status = "acknowledged"
    incident.updatedAt = os.epoch("utc")

    return save()
end

function Incidents.resolve(id, note)
    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end
    local incident = Incidents.get(id)

    if not incident then
        return false, "Incident not found."
    end

    incident.status = "resolved"
    incident.updatedAt = os.epoch("utc")

    if note and tostring(note) ~= "" then
        table.insert(incident.notes, {
            text = tostring(note),
            timestamp = incident.updatedAt
        })
    end

    return save()
end

function Incidents.addNote(id, note)
    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end
    local incident = Incidents.get(id)

    if not incident then
        return false, "Incident not found."
    end

    if type(note) ~= "string" or note == "" then
        return false, "A note is required."
    end

    local timestamp = os.epoch("utc")

    table.insert(incident.notes, {
        text = note,
        timestamp = timestamp
    })

    incident.updatedAt = timestamp

    return save()
end

function Incidents.recordOccurrence(id, description)
    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end
    local incident = Incidents.get(id)

    if not incident then
        return false, "Incident not found."
    end

    incident.occurrences = incident.occurrences + 1
    incident.updatedAt = os.epoch("utc")

    if description and tostring(description) ~= "" then
        table.insert(incident.notes, {
            text = tostring(description),
            timestamp = incident.updatedAt
        })
    end

    return save()
end

function Incidents.setSeverity(id, severity)
    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end
    local incident = Incidents.get(id)

    if not incident then
        return false, "Incident not found."
    end

    severity = tostring(severity or ""):lower()

    if not VALID_SEVERITIES[severity] then
        return false, "Invalid incident severity."
    end

    incident.severity = severity
    incident.updatedAt = os.epoch("utc")

    return save()
end

function Incidents.getSummary()
    local success, message = Incidents.load()

    if not success then
        return {}
    end
    local summary = {
        total = 0,
        open = 0,
        acknowledged = 0,
        resolved = 0,
        critical = 0,
        high = 0,
        medium = 0,
        low = 0
    }

    for _, incident in pairs(Incidents.records) do
        summary.total = summary.total + 1
        summary[incident.status] = summary[incident.status] + 1
        summary[incident.severity] = summary[incident.severity] + 1
    end

    return summary
end

-- Automatically report and track recurring incidents.
function Incidents.report(details)
    if type(details) ~= "table" then
        return false, "Incident details must be a table."
    end

    local loaded, message = Incidents.load()

    if not loaded then
        return false, message
    end

    local category = tostring(details.category or "general")
    local title = tostring(details.title or "")

    if title == "" then
        return false, "Incident title is required."
    end

    -- Update an existing unresolved incident of the same category.
    for id, incident in pairs(Incidents.records) do
        if incident.category == category
            and incident.title == title
            and incident.status ~= "resolved" then

            return Incidents.recordOccurrence(
                id,
                details.description or "Incident detected again."
            ), id
        end
    end

    -- Otherwise create a new incident.
    return Incidents.create(details)
end

Incidents.load()

return Incidents