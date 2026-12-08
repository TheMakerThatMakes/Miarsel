-- MIARSEL v0.5.0
-- Incident Management Commands

local Incidents = dofile("/miarsel/security/incidents.lua")

local IncidentCommands = {}

function IncidentCommands.register(Commands)

    -- Create an incident.
    Commands.register("incident", "Manage security incidents", function(argument)
        argument = tostring(argument or "")

        local action, remaining = argument:match("^(%S+)%s*(.*)$")

        if not action then
            return "Usage: INCIDENT CREATE <severity> <title>"
        end

        action = action:lower()

        if action == "create" then
            local severity, title = remaining:match("^(%S+)%s+(.+)$")

            if not severity or not title then
                return "Usage: INCIDENT CREATE <severity> <title>"
            end

            local success, result = Incidents.create({
                title = title,
                severity = severity,
                category = "manual",
                source = "MIARSEL command"
            })

            if success then
                return "Incident created. ID: " .. result.id
            end

            return result

        elseif action == "ack" then
            local success, message = Incidents.acknowledge(remaining)

            if success then
                return "Incident acknowledged."
            end

            return message

        elseif action == "resolve" then
            local id, note = remaining:match("^(%S+)%s*(.*)$")

            if not id then
                return "Usage: INCIDENT RESOLVE <id> [note]"
            end

            local success, message = Incidents.resolve(id, note)

            if success then
                return "Incident resolved."
            end

            return message

        elseif action == "note" then
            local id, note = remaining:match("^(%S+)%s+(.+)$")

            if not id or not note then
                return "Usage: INCIDENT NOTE <id> <note>"
            end

            local success, message = Incidents.addNote(id, note)

            if success then
                return "Incident note recorded."
            end

            return message

        elseif action == "severity" then
            local id, severity = remaining:match("^(%S+)%s+(%S+)$")

            if not id or not severity then
                return "Usage: INCIDENT SEVERITY <id> <severity>"
            end

            local success, message = Incidents.setSeverity(id, severity)

            if success then
                return "Incident severity updated."
            end

            return message
        end

        return "Unknown incident action."
    end)

    -- List incidents.
    Commands.register("incidents", "List security incidents", function(argument)
        local status = tostring(argument or ""):match("^%s*(%S*)")

        if status == "" then
            status = nil
        else
            status = status:lower()
        end

        if status and status ~= "open"
            and status ~= "acknowledged"
            and status ~= "resolved" then
            return "Valid filters: open, acknowledged, resolved"
        end

        local records = Incidents.list(status)

        print("SECURITY INCIDENTS")
        print("------------------")

        for _, incident in ipairs(records) do
            print(
                incident.id
                .. " | "
                .. incident.severity:upper()
                .. " | "
                .. incident.status:upper()
            )

            print(incident.title)
            print("Occurrences: " .. incident.occurrences)
            print("------------------")
        end

        return "Incidents found: " .. #records
    end)

    -- Show incident statistics.
    Commands.register("incidentstatus", "Show incident statistics", function()
        local summary = Incidents.getSummary()

        print("INCIDENT SUMMARY")
        print("----------------")
        print("Total: " .. summary.total)
        print("Open: " .. summary.open)
        print("Acknowledged: " .. summary.acknowledged)
        print("Resolved: " .. summary.resolved)
        print("Critical: " .. summary.critical)
        print("High: " .. summary.high)
        print("Medium: " .. summary.medium)
        print("Low: " .. summary.low)

        return "Incident statistics retrieved."
    end)

    return true
end

return IncidentCommands