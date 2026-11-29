--!strict
local Resolver = {}
function Resolver.resolve(definitions: { [string]: any }, Version: any): ({ string }?, string?)
    local ids = {}
    for id in definitions do table.insert(ids, id) end
    table.sort(ids)
    local state: { [string]: number } = {}
    local ordered = {}
    local function visit(id: string, stack: { string }): (boolean, string?)
        if state[id] == 2 then return true, nil end
        if state[id] == 1 then
            local cycle = table.clone(stack)
            table.insert(cycle, id)
            return false, "dependency cycle: " .. table.concat(cycle, " -> ")
        end
        local definition = definitions[id]
        if definition == nil then return false, "missing dependency: " .. id end
        state[id] = 1
        table.insert(stack, id)
        local dependencies = definition.manifest.dependencies or {}
        local dependencyIds = {}
        for dependencyId in dependencies do table.insert(dependencyIds, dependencyId) end
        table.sort(dependencyIds)
        for _, dependencyId in dependencyIds do
            local dependency = definitions[dependencyId]
            if dependency == nil then return false, string.format("mod %s requires missing dependency %s", id, dependencyId) end
            local constraint = dependencies[dependencyId]
            local dependencyVersion = dependency.manifest.version
            if not Version.satisfies(dependencyVersion, constraint) then
                return false, string.format("mod %s requires %s %s, but %s is installed", id, dependencyId, constraint, dependencyVersion)
            end
            local ok, reason = visit(dependencyId, stack)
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
