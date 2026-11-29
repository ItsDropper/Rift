--!strict

local Version = {}

export type ParsedVersion = {
    major: number,
    minor: number,
    patch: number,
    prerelease: string?,
}

local function parse(value: string): ParsedVersion?
    local major, minor, patch = string.match(value, "^(%d+)%.(%d+)%.(%d+)$")
    local prerelease = nil
    if major == nil then
        major, minor, patch, prerelease = string.match(value, "^(%d+)%.(%d+)%.(%d+)%-([%w%.%-]+)$")
    end
    if major == nil then return nil end

    for _, component in { major, minor, patch } do
        if #component > 1 and string.sub(component, 1, 1) == "0" then return nil end
    end

    if prerelease ~= nil then
        if string.sub(prerelease, 1, 1) == "." or string.sub(prerelease, -1) == "." or string.find(prerelease, "%.%.") then
            return nil
        end
        for identifier in string.gmatch(prerelease, "[^%.]+") do
            if string.match(identifier, "^[%w%-]+$") == nil then return nil end
            if string.match(identifier, "^%d+$") and #identifier > 1 and string.sub(identifier, 1, 1) == "0" then
                return nil
            end
        end
    end

    return {
        major = tonumber(major) :: number,
        minor = tonumber(minor) :: number,
        patch = tonumber(patch) :: number,
        prerelease = prerelease,
    }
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

    local leftParts, rightParts = {}, {}
    for part in string.gmatch(a.prerelease, "[^%.]+") do table.insert(leftParts, part) end
    for part in string.gmatch(b.prerelease, "[^%.]+") do table.insert(rightParts, part) end
    for index = 1, math.max(#leftParts, #rightParts) do
        local lp, rp = leftParts[index], rightParts[index]
        if lp == nil then return -1 end
        if rp == nil then return 1 end
        local ln, rn = tonumber(lp), tonumber(rp)
        if ln ~= nil and rn ~= nil then
            if ln < rn then return -1 end
            if ln > rn then return 1 end
        elseif ln ~= nil then
            return -1
        elseif rn ~= nil then
            return 1
        elseif lp ~= rp then
            return if lp < rp then -1 else 1
        end
    end
    return 0
end

local function splitComparator(token: string): (string, string)
    local prefix = string.sub(token, 1, 2)
    if prefix == ">=" or prefix == "<=" then return prefix, string.sub(token, 3) end
    prefix = string.sub(token, 1, 1)
    if prefix == ">" or prefix == "<" or prefix == "=" then return prefix, string.sub(token, 2) end
    return "=", token
end

local function testComparator(version: string, token: string): boolean
    local operator, target = splitComparator(token)
    if not Version.isValid(target) then return false end
    local comparison = Version.compare(version, target)
    if operator == ">=" then return comparison >= 0 end
    if operator == "<=" then return comparison <= 0 end
    if operator == ">" then return comparison > 0 end
    if operator == "<" then return comparison < 0 end
    return comparison == 0
end

function Version.isValidRange(range: any): boolean
    if type(range) ~= "string" or string.match(range, "^%s*$") then return false end
    if range == "*" then return true end
    local first = string.sub(range, 1, 1)
    if first == "^" or first == "~" then return Version.isValid(string.sub(range, 2)) end

    local tokenCount = 0
    for token in string.gmatch(range, "%S+") do
        local _, target = splitComparator(token)
        if not Version.isValid(target) then return false end
        tokenCount += 1
    end
    return tokenCount > 0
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
