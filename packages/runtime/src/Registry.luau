--!strict
local Registry = {}
Registry.__index = Registry
function Registry.new(Manifest: any, Version: any, apiVersion: string)
    return setmetatable({ definitions = {}, Manifest = Manifest, Version = Version, apiVersion = apiVersion }, Registry)
end
function Registry.register(self, definition: any): (boolean, string?)
    if type(definition) ~= "table" then return false, "mod definition must be a table" end
    local valid, reason = self.Manifest.validate(definition.manifest, self.apiVersion, self.Version)
    if not valid then return false, reason end
    local id = definition.manifest.id
    if self.definitions[id] ~= nil then return false, "duplicate mod ID: " .. id end
    if type(definition.start) ~= "function" then return false, "mod " .. id .. " must provide start(context)" end
    if definition.stop ~= nil and type(definition.stop) ~= "function" then return false, "mod " .. id .. " stop(context) must be a function" end
    self.definitions[id] = definition
    return true, nil
end
function Registry.get(self, id: string)
    return self.definitions[id]
end
function Registry.all(self)
    return table.clone(self.definitions)
end
return Registry
