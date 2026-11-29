--!strict
local Manifest = {}
local function nonEmpty(value: any): boolean
    return type(value) == "string" and #value > 0
end
function Manifest.validate(value: any): (boolean, string?)
    if type(value) ~= "table" then return false, "manifest must be a table" end
    if not nonEmpty(value.id) then return false, "manifest.id must be non-empty" end
    if not string.match(value.id, "^[%w][%w%._%-]*$") then return false, "invalid manifest.id" end
    if not nonEmpty(value.name) then return false, "manifest.name must be non-empty" end
    if not nonEmpty(value.version) then return false, "manifest.version must be non-empty" end
    if not nonEmpty(value.apiVersion) then return false, "manifest.apiVersion must be non-empty" end
    if value.dependencies ~= nil then
        if type(value.dependencies) ~= "table" then return false, "dependencies must be a table" end
        for id, constraint in value.dependencies do
            if not nonEmpty(id) or not nonEmpty(constraint) then return false, "invalid dependency entry" end
        end
    end
    return true, nil
end
return Manifest
