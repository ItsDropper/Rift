--!strict
local Registry = require(script.Parent.Registry)
local Resolver = require(script.Parent.Resolver)
local Loader = {}
Loader.__index = Loader
local function defaultLogger(level: string, message: string)
    print(string.format("[Rift/%s] %s", level, message))
end
function Loader.new(options)
    return setmetatable({ registry = Registry.new(), states = {}, contexts = {}, logger = if options and options.logger then options.logger else defaultLogger }, Loader)
end
function Loader.register(self, definition: any): (boolean, string?)
    local ok, reason = self.registry:register(definition)
    if ok then
        self.states[definition.manifest.id] = "discovered"
        self.logger("INFO", "Discovered mod " .. definition.manifest.id)
    end
    return ok, reason
end
function Loader.loadAll(self): (boolean, string?)
    local definitions = self.registry:all()
    local order, reason = Resolver.resolve(definitions)
    if order == nil then return false, reason end
    for _, id in order do
        local definition = definitions[id]
        local context = { id = id, name = definition.manifest.name, version = definition.manifest.version, log = function(message: string) self.logger("MOD:" .. id, message) end }
        self.states[id] = "starting"
        self.contexts[id] = context
        local ok, failure = pcall(definition.start, context)
        if not ok then
            self.states[id] = "failed"
            self.logger("ERROR", "Mod " .. id .. " failed to start: " .. tostring(failure))
            return false, "mod " .. id .. " failed to start: " .. tostring(failure)
        end
        self.states[id] = "running"
        self.logger("INFO", "Started mod " .. id)
    end
    return true, nil
end
function Loader.unloadAll(self): (boolean, string?)
    local definitions = self.registry:all()
    local order, reason = Resolver.resolve(definitions)
    if order == nil then return false, reason end
    for index = #order, 1, -1 do
        local id = order[index]
        if self.states[id] == "running" then
            local definition = definitions[id]
            if definition.stop then
                local ok, failure = pcall(definition.stop, self.contexts[id])
                if not ok then self.logger("ERROR", "Mod " .. id .. " failed to stop: " .. tostring(failure)) end
            end
            self.states[id] = "stopped"
            self.logger("INFO", "Stopped mod " .. id)
        end
    end
    return true, nil
end
function Loader.getState(self, id: string): string?
    return self.states[id]
end
return Loader
