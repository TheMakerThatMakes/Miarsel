local Identity = {}

Identity.name = "MIARSEL"
Identity.fullName =
    "Minecraft, Integrated, Assistant, Regulating, System, Examining Lattice"

Identity.version = "0.6.0"
Identity.role = "Central Administrator"
Identity.ownerTitle = "Administrator"

function Identity.getInfo()
    return {
        name = Identity.name,
        fullName = Identity.fullName,
        version = Identity.version,
        role = Identity.role
    }
end

return Identity