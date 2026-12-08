-- MIARSEL foundational self-model and system knowledge.
local Seed = {}

local concepts = {
    { "MIARSEL", "system", "The local Lua-based administrator system." },
    { "Administrator", "role", "The human operator MIARSEL is designed to assist." },
    { "security", "concept", "Protection and monitoring of the connected computer network." },
    { "system", "concept", "The managed computer and its software components." },
    { "network", "concept", "Connected computers and peripherals." },
    { "peripheral", "hardware", "A device connected to a computer." },
    { "incident", "event", "A recorded security or operational issue." },
    { "knowledge", "concept", "Stored concepts, facts, and relationships." },
    { "goal", "concept", "An objective that guides attention and proposed work." },
    { "purpose", "concept", "The guiding objective of the system." },
    { "computer", "hardware", "A computer running the MIARSEL installation." },
    { "hardware", "category", "Physical computer components and connected devices." },
    { "event", "category", "A recorded occurrence or happening." },
    { "reliability", "concept", "The ability of the system to operate consistently." }
}

local relations = {
    { "MIARSEL", "assists", "Administrator" },
    { "MIARSEL", "monitors", "network" },
    { "MIARSEL", "protects", "security" },
    { "MIARSEL", "maintains", "system" },
    { "MIARSEL", "uses", "knowledge" },
    { "MIARSEL", "pursues", "goal" },
    { "peripheral", "is_a", "hardware" },
    { "incident", "is_a", "event" },
    { "computer", "is_a", "hardware" },
    { "security", "supports", "reliability" }
}

function Seed.load(graph)
    for _, item in ipairs(concepts) do
        graph.addConcept(item[1], item[2], item[3], "MIARSEL foundational model")
    end
    for _, item in ipairs(relations) do
        graph.connect(item[1], item[2], item[3], 1, "MIARSEL foundational model")
    end
    return true
end

return Seed
