--!strict
local Manifest = require(script.Parent.Manifest)
local Registry = {}
Registry.__index = Registry
function Registry.new()
    return setmetatable({ definitions = {} }, Registry)
end
function Registry.register(self, definition: any): (boolean, string?)
    if type(definition) ~= "table" then return false, "definition must be a table" end
    local valid, reason = Manifest.validate(definition.manifest)
    if not valid then return false, reason end
    local id = definition.manifest.id
    if self.definitions[id] ~= nil then return false, "duplicate mod ID: " .. id end
    if type(definition.start) ~= "function" then return false, "start(context) is required" end
    if definition.stop ~= nil and type(definition.stop) ~= "function" then return false, "stop must be a function" end
    self.definitions[id] = definition
    return true, nil
end
function Registry.all(self)
    local copy = {}
    for id, definition in self.definitions do copy[id] = definition end
    return copy
end
return Registry
