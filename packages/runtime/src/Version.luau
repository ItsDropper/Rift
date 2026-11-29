--!strict
local Version = {}
export type ParsedVersion = { major: number, minor: number, patch: number, prerelease: string? }
local function parse(value: string): ParsedVersion?
    local major, minor, patch, prerelease = string.match(value, "^(%d+)%.(%d+)%.(%d+)%-?([%w%.%-]*)$")
    if major == nil then return nil end
    return { major = tonumber(major) :: number, minor = tonumber(minor) :: number, patch = tonumber(patch) :: number, prerelease = if prerelease == "" then nil else prerelease }
end
Version.parse = parse
function Version.isValid(value: any): boolean
    return type(value) == "string" and parse(value) ~= nil
end
function Version.compare(left: string, right: string): number
    local a, b = parse(left), parse(right)
    assert(a ~= nil and b ~= nil, "Version.compare requires valid semantic versions")
    for _, field in { "major", "minor", "patch" } do
        local av, bv = a[field], b[field]
        if av < bv then return -1 end
        if av > bv then return 1 end
    end
    if a.prerelease == b.prerelease then return 0 end
    if a.prerelease == nil then return 1 end
    if b.prerelease == nil then return -1 end
    if a.prerelease < b.prerelease then return -1 end
    if a.prerelease > b.prerelease then return 1 end
    return 0
end
local function testComparator(version: string, token: string): boolean
    local operator, target = string.match(token, "^(>=|<=|>|<|=)(.+)$")
    if operator == nil then operator, target = "=", token end
    if not Version.isValid(target) then return false end
    local comparison = Version.compare(version, target)
    if operator == ">=" then return comparison >= 0 end
    if operator == "<=" then return comparison <= 0 end
    if operator == ">" then return comparison > 0 end
    if operator == "<" then return comparison < 0 end
    return comparison == 0
end
function Version.isValidRange(range: any): boolean
    if type(range) ~= "string" or range == "" then return false end
    if range == "*" then return true end
    local first = string.sub(range, 1, 1)
    if first == "^" or first == "~" then return Version.isValid(string.sub(range, 2)) end
    for token in string.gmatch(range, "%S+") do
        local _, target = string.match(token, "^(>=|<=|>|<|=)(.+)$")
        if target == nil then target = token end
        if not Version.isValid(target) then return false end
    end
    return true
end
function Version.satisfies(version: string, range: string): boolean
    if not Version.isValid(version) or not Version.isValidRange(range) then return false end
    if range == "*" then return true end
    local first = string.sub(range, 1, 1)
    if first == "^" or first == "~" then
        local baseText = string.sub(range, 2)
        local base = parse(baseText) :: ParsedVersion
        if Version.compare(version, baseText) < 0 then return false end
        local upper: ParsedVersion
        if first == "~" then
            upper = { major = base.major, minor = base.minor + 1, patch = 0 }
        elseif base.major > 0 then
            upper = { major = base.major + 1, minor = 0, patch = 0 }
        elseif base.minor > 0 then
            upper = { major = 0, minor = base.minor + 1, patch = 0 }
        else
            upper = { major = 0, minor = 0, patch = base.patch + 1 }
        end
        return Version.compare(version, string.format("%d.%d.%d", upper.major, upper.minor, upper.patch)) < 0
    end
    for token in string.gmatch(range, "%S+") do
        if not testComparator(version, token) then return false end
    end
    return true
end
return Version
