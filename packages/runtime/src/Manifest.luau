--!strict
local Manifest = {}
local function nonEmpty(value: any): boolean
    return type(value) == "string" and #value > 0
end
function Manifest.validate(value: any, runtimeApiVersion: string, Version: any): (boolean, string?)
    if type(value) ~= "table" then return false, "manifest must be a table" end
    if not nonEmpty(value.id) then return false, "manifest.id must be a non-empty string" end
    if not string.match(value.id, "^[%w][%w%._%-]*$") then return false, "manifest.id contains unsupported characters" end
    if #value.id > 45 then return false, "manifest.id must be 45 characters or fewer" end
    if not nonEmpty(value.name) then return false, "manifest.name must be a non-empty string" end
    if not nonEmpty(value.version) or not Version.isValid(value.version) then
        return false, "manifest.version must be a valid semantic version (major.minor.patch)"
    end
    if not nonEmpty(value.apiVersion) or value.apiVersion ~= runtimeApiVersion then
        return false, string.format("unsupported Rift API version %s (runtime supports %s)", tostring(value.apiVersion), runtimeApiVersion)
    end
    if value.config ~= nil and type(value.config) ~= "table" then return false, "manifest.config must be a table" end
    if value.dependencies ~= nil then
        if type(value.dependencies) ~= "table" then return false, "manifest.dependencies must be a table" end
        for id, constraint in value.dependencies do
            if not nonEmpty(id) or not nonEmpty(constraint) or not Version.isValidRange(constraint) then
                return false, "invalid dependency constraint for " .. tostring(id)
            end
        end
    end
    return true, nil
end
return Manifest
