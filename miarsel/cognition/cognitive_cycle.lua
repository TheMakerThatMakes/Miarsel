-- MIARSEL Cognitive Cycle
-- Bounded background processing. It proposes intentions but executes nothing.
local Cycle = {}
local running = false
local cycles = 0
local lastThought = "Cognitive cycle has not run yet."

function Cycle.step(graph, activation, attention, workingMemory, purpose, intent)
    cycles = cycles + 1
    local goals = purpose.getGoals("active")

    -- Generate a small self-maintenance goal when a known concept has no
    -- relationships at all. This is a bounded, inspectable drive, not magic.
    local degree = {}
    for _, edge in ipairs(graph.getEdges()) do
        degree[edge.from] = (degree[edge.from] or 0) + 1
        degree[edge.to] = (degree[edge.to] or 0) + 1
    end
    for _, node in ipairs(graph.list()) do
        if not degree[node.id] then
            local goalText = "Integrate unconnected knowledge concept: " .. node.name
            local exists = false
            for _, goal in ipairs(purpose.getGoals()) do
                if goal.text == goalText then exists = true break end
            end
            if not exists then
                purpose.addGoal(goalText, 3, "self-generated knowledge maintenance")
                break
            end
        end
    end

    goals = purpose.getGoals("active")

    -- Current system priorities provide the initial activation context.
    local concepts = { "MIARSEL", "Administrator", "security", "system", "network", "knowledge" }
    for _, name in ipairs(concepts) do
        local node = graph.getConcept(name)
        if node then activation.pulse(node.id, 0.25) end
    end

    activation.spread(graph, 0.25)
    local focus = attention.select(graph, activation, 6)
    workingMemory.put("current_focus", focus, 3)
    workingMemory.put("active_goal_count", #goals, 2)

    -- Generate one review proposal per active goal; no command or device is executed.
    local created = 0
    for _, goal in ipairs(goals) do
        local text = string.lower(goal.text or "")
        local action = "review_goal"
        local reason = "Review this objective and identify useful next steps."

        if text:find("security", 1, true) or text:find("incident", 1, true) then
            action = "review_security_state"
            reason = "Review recorded incidents and current security-monitoring information."
        elseif text:find("reliable", 1, true) or text:find("operation", 1, true) then
            action = "inspect_system_health"
            reason = "Check whether the computer and connected peripherals are operating reliably."
        elseif text:find("integrate unconnected knowledge concept", 1, true) then
            action = "connect_knowledge"
            reason = "Determine whether this concept has relevant relationships that should be recorded."
        elseif text:find("knowledge", 1, true) then
            action = "identify_knowledge_gaps"
            reason = "Inspect the knowledge graph and identify important concepts or relationships that are not yet known."
        end

        local ok = intent.propose(goal, action, reason, goal.priority)
        if ok then created = created + 1 end
    end

    activation.decay(0.78)
    lastThought = "Cycle " .. cycles .. ": focused on " .. #focus ..
        " concepts, reviewed " .. #goals .. " active goals, created " .. created .. " proposal(s)."
    return {
        cycle = cycles, focus = focus, activeGoals = #goals,
        proposalsCreated = created, thought = lastThought
    }
end

function Cycle.start(graph, activation, attention, workingMemory, purpose, intent, interval)
    if running then return false, "Cognitive cycle is already running." end
    running = true
    interval = tonumber(interval) or 3
    while running do
        local ok, result = pcall(
            Cycle.step, graph, activation, attention, workingMemory,
            purpose, intent
        )
        if ok then
            if os.queueEvent then os.queueEvent("miarsel_thought", result) end
        else
            lastThought = "Cognitive cycle error: " .. tostring(result)
            print(lastThought)
        end
        sleep(interval)
    end
    return true
end

function Cycle.stop() running = false end
function Cycle.isRunning() return running end
function Cycle.status()
    return { running = running, cycles = cycles, lastThought = lastThought }
end

return Cycle
