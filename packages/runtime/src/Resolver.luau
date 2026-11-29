--!strict
local Resolver = {}
function Resolver.resolve(definitions: { [string]: any }): ({ string }?, string?)
    local ids = {}
    for id in definitions do table.insert(ids, id) end
    table.sort(ids)
    local state: { [string]: number } = {}
    local ordered = {}
    local function visit(id: string, stack: { string }): (boolean, string?)
        if state[id] == 2 then return true, nil end
        if state[id] == 1 then
            table.insert(stack, id)
            return false, "dependency cycle: " .. table.concat(stack, " -> ")
        end
        local definition = definitions[id]
        if definition == nil then return false, "missing dependency: " .. id end
        state[id] = 1
        table.insert(stack, id)
        local deps = definition.manifest.dependencies or {}
        local depIds = {}
        for depId, constraint in deps do
            if constraint ~= "*" then return false, "unsupported constraint for " .. depId end
            table.insert(depIds, depId)
        end
        table.sort(depIds)
        for _, depId in depIds do
            if definitions[depId] == nil then return false, "missing dependency " .. depId .. " required by " .. id end
            local ok, reason = visit(depId, stack)
            if not ok then return false, reason end
        end
        table.remove(stack)
        state[id] = 2
        table.insert(ordered, id)
        return true, nil
    end
    for _, id in ids do
        local ok, reason = visit(id, {})
        if not ok then return nil, reason end
    end
    return ordered, nil
end
return Resolver
