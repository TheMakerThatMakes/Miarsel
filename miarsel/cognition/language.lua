-- MIARSEL Language Interface
-- Deterministic command interpretation; not a language model.
local Language = {}

local function trim(value)
    return tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

function Language.learn(graph, statement)
    local left, right = statement:match("^(.-)%s+is%s+related%s+to%s+(.+)$")
    if left and right then
        left, right = trim(left), trim(right)
        if left == "" or right == "" then return false, "I could not parse that relationship." end
        graph.addConcept(left)
        graph.addConcept(right)
        local ok, result = graph.connect(left, "related_to", right, 1, "administrator statement")
        return ok, ok and "Relationship learned." or result
    end

    local subject, category = statement:match("^(.-)%s+is%s+an?%s+(.+)$")
    if not subject then
        subject, category = statement:match("^(.-)%s+is%s+(.+)$")
    end
    if subject and category then
        subject, category = trim(subject), trim(category)
        if subject == "" or category == "" then return false, "I could not parse that statement." end
        graph.addConcept(subject, "concept", "", "administrator statement")
        graph.addConcept(category, "category", "", "administrator statement")
        local ok, result = graph.connect(subject, "is_a", category, 1, "administrator statement")
        if ok then return true, "I have connected " .. subject .. " to " .. category .. " as a classification." end
        return false, result
    end
    return false, "I could not understand that fact. Try: LEARN <thing> is a <category>."
end

function Language.ask(graph, reasoning, query)
    query = trim(query)
    local lower = string.lower(query)
    if lower == "" then return "Ask me something about information stored in my knowledge graph." end

    local subject = query:match("^[Ww]hat do you know about%s+(.+)%??$")
        or query:match("^[Tt]ell me about%s+(.+)$")
        or query:match("^[Ww]hat is%s+(.+)%??$")
    if subject then
        subject = trim(subject):gsub("%?$", "")
        local explanation = reasoning.explain(graph, subject)
        if not explanation then
            return "I do not currently have a concept named '" .. subject .. "' in my knowledge graph."
        end
        local lines = { explanation.concept.name .. " is stored as " .. explanation.concept.kind .. "." }
        if explanation.concept.description ~= "" then table.insert(lines, explanation.concept.description) end
        if #explanation.relationships == 0 then
            table.insert(lines, "I have no recorded relationships for it yet.")
        else
            for _, item in ipairs(explanation.relationships) do
                table.insert(lines, explanation.concept.name .. " " .. item.relation .. " " .. item.concept.name .. ".")
            end
        end
        return table.concat(lines, "\n")
    end

    local thing, category = query:match("^[Ii]s%s+(.+)%s+an?%s+(.+)%??$")
    if thing and category then
        category = trim(category):gsub("%?$", "")
        local result, detail = reasoning.isA(graph, trim(thing), category)
        if result then return "Yes. My knowledge graph classifies " .. trim(thing) .. " as " .. category .. "." end
        if type(detail) == "string" and detail:find("do not know", 1, true) then return detail end
        return "I cannot confirm that. " .. tostring(detail)
    end

    if lower == "who are you" or lower == "what are you" then
        return "I am MIARSEL, the Minecraft Integrated Assistant, Regulating System, Examining Lattice. My purpose is to assist the Administrator and help maintain system security and reliability."
    end

    return "I can answer questions about concepts and relationships stored in my knowledge graph. I do not have general human-level language understanding."
end

return Language
