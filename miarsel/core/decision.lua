--[[
    MIARSEL v0.5.0
    Decision Engine
    File: miarsel/core/decision.lua

    Evaluates situations and produces recommendations.
    Does NOT execute actions automatically.
]]

local Decision = {}

Decision.version = "0.5.0"
Decision.rules = {}
Decision.lastReport = nil

-- Register a decision rule.
function Decision.registerRule(rule)
    if type(rule) ~= "table" then
        return false, "Rule must be a table."
    end

    if type(rule.id) ~= "string" then
        return false, "Rule must have an ID."
    end

    if type(rule.condition) ~= "function" then
        return false, "Rule must have a condition function."
    end

    if type(rule.recommend) ~= "function" then
        return false, "Rule must have a recommendation function."
    end

    for _, existing in ipairs(Decision.rules) do
        if existing.id == rule.id then
            return false, "A rule with this ID already exists."
        end
    end

    rule.priority = tonumber(rule.priority) or 1
    rule.description = rule.description or "No description provided."

    table.insert(Decision.rules, rule)

    return true, "Rule registered: " .. rule.id
end

-- Remove a registered rule.
function Decision.removeRule(id)
    for index, rule in ipairs(Decision.rules) do
        if rule.id == id then
            table.remove(Decision.rules, index)
            return true, "Rule removed."
        end
    end

    return false, "Rule not found."
end

-- Evaluate all registered rules against a situation.
function Decision.evaluate(context)
    context = context or {}

    local report = {
        timestamp = os.epoch and os.epoch("utc") or os.clock(),
        recommendations = {},
        errors = {},
        evaluatedRules = 0
    }

    for _, rule in ipairs(Decision.rules) do
        report.evaluatedRules = report.evaluatedRules + 1

        local success, matches = pcall(rule.condition, context)

        if not success then
            table.insert(report.errors, {
                rule = rule.id,
                error = tostring(matches)
            })

        elseif matches then
            local recommendationSuccess, recommendation =
                pcall(rule.recommend, context)

            if recommendationSuccess then
                if type(recommendation) == "string" then
                    recommendation = {
                        action = recommendation
                    }
                end

                if type(recommendation) == "table" then
                    recommendation.rule = rule.id
                    recommendation.priority = rule.priority
                    recommendation.description = rule.description

                    table.insert(
                        report.recommendations,
                        recommendation
                    )
                end
            else
                table.insert(report.errors, {
                    rule = rule.id,
                    error = tostring(recommendation)
                })
            end
        end
    end

    -- Highest-priority recommendations appear first.
    table.sort(report.recommendations, function(a, b)
        return a.priority > b.priority
    end)

    Decision.lastReport = report

    return report
end

-- Return the most recent evaluation.
function Decision.getLastReport()
    return Decision.lastReport
end

-- List registered rules.
function Decision.listRules()
    local result = {}

    for _, rule in ipairs(Decision.rules) do
        table.insert(result, {
            id = rule.id,
            description = rule.description,
            priority = rule.priority
        })
    end

    return result
end

-- Clear all registered rules.
function Decision.clearRules()
    Decision.rules = {}
    Decision.lastReport = nil

    return true
end

return Decision