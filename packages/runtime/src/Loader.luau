--!strict
local Loader = {}
Loader.__index = Loader
local function defaultLogger(level: string, message: string)
    print(string.format("[Rift/%s] %s", level, message))
end
function Loader.new(dependencies: any, options: any?)
    assert(type(dependencies) == "table", "Loader dependencies are required")
    assert(
        dependencies.Registry ~= nil
            and dependencies.Resolver ~= nil
            and dependencies.EventBus ~= nil
            and dependencies.Manifest ~= nil
            and dependencies.Version ~= nil
            and dependencies.ConfigStore ~= nil
            and type(dependencies.apiVersion) == "string",
        "Registry, Resolver, EventBus, Manifest, Version, ConfigStore, and API version are required"
    )
    local logger = if options and options.logger then options.logger else defaultLogger
    return setmetatable({
        registry = dependencies.Registry.new(dependencies.Manifest, dependencies.Version, dependencies.apiVersion),
        resolver = dependencies.Resolver,
        eventBus = dependencies.EventBus.new(logger),
        configStore = dependencies.ConfigStore.new(options and options.storage, logger),
        logger = logger,
        states = {},
        contexts = {},
        order = nil,
        phase = "idle",
    }, Loader)
end
function Loader.register(self, definition: any): (boolean, string?)
    if self.phase ~= "idle" then return false, "mods cannot be registered after loading has begun" end
    local ok, reason = self.registry:register(definition)
    if ok then
        self.states[definition.manifest.id] = "discovered"
        self.logger("INFO", "Discovered mod " .. definition.manifest.id)
    end
    return ok, reason
end
function Loader.getContext(self, id: string)
    return self.contexts[id]
end
function Loader.getState(self, id: string): string?
    return self.states[id]
end
function Loader.getStates(self)
    return table.clone(self.states)
end
function Loader.getPhase(self): string
    return self.phase
end
function Loader.createContext(self, id: string, manifest: any)
    return {
        id = id,
        name = manifest.name,
        version = manifest.version,
        apiVersion = manifest.apiVersion,
        log = function(message: string) self.logger("MOD:" .. id, tostring(message)) end,
        config = self.configStore:create(id, manifest.config or {}),
        events = {
            on = function(_, eventName: string, callback: (...any) -> ())
                return self.eventBus:subscribe(id, eventName, callback)
            end,
            emit = function(_, eventName: string, ...)
                return self.eventBus:emit(eventName, ...)
            end,
        },
    }
end
function Loader.rollback(self, started: { string })
    for index = #started, 1, -1 do
        local id = started[index]
        local definition = self.registry:get(id)
        if definition and definition.stop then
            local ok, failure = pcall(definition.stop, self.contexts[id])
            if not ok then self.logger("ERROR", string.format("Rollback of %s failed: %s", id, tostring(failure))) end
        end
        self.eventBus:disconnectOwner(id)
        self.states[id] = "failed"
        self.logger("WARN", "Rolled back mod " .. id)
    end
end
function Loader.loadAll(self): (boolean, string?)
    if self.phase ~= "idle" then return false, "loader can only be started once; current phase is " .. self.phase end
    local order, reason = self.resolver.resolve(self.registry:all(), self.registry.Version)
    if order == nil then
        self.phase = "failed"
        for id in self.states do self.states[id] = "failed" end
        self.logger("ERROR", "Dependency resolution failed: " .. tostring(reason))
        return false, reason
    end
    self.order = order
    self.phase = "starting"
    local started = {}
    for _, id in order do
        local definition = self.registry:get(id)
        local contextOk, contextOrError = pcall(self.createContext, self, id, definition.manifest)
        if not contextOk then
            self.states[id] = "failed"
            self.logger("ERROR", string.format("Could not create context for %s: %s", id, tostring(contextOrError)))
            self:rollback(started)
            self.phase = "failed"
            return false, string.format("could not create context for %s: %s", id, tostring(contextOrError))
        end
        local context = contextOrError
        self.contexts[id] = context
        self.states[id] = "starting"
        local ok, failure = pcall(definition.start, context)
        if not ok then
            self.states[id] = "failed"
            self.logger("ERROR", string.format("Mod %s failed to start: %s", id, tostring(failure)))
            table.insert(started, id)
            self:rollback(started)
            self.phase = "failed"
            return false, string.format("mod %s failed to start: %s", id, tostring(failure))
        end
        table.insert(started, id)
        self.states[id] = "running"
        self.logger("INFO", "Started mod " .. id)
    end
    self.phase = "running"
    self.logger("INFO", string.format("Rift started %d mod(s)", #order))
    return true, nil
end
function Loader.unloadAll(self): (boolean, string?)
    if self.phase == "stopped" then return true, nil end
    if self.phase ~= "running" and self.phase ~= "failed" then return false, "loader cannot unload from phase " .. self.phase end
    self.phase = "stopping"
    local errors = {}
    for index = #(self.order or {}), 1, -1 do
        local id = (self.order :: { string })[index]
        if self.states[id] == "running" then
            local definition = self.registry:get(id)
            if definition and definition.stop then
                local ok, failure = pcall(definition.stop, self.contexts[id])
                if not ok then
                    local message = string.format("Mod %s failed to stop: %s", id, tostring(failure))
                    table.insert(errors, message)
                    self.logger("ERROR", message)
                end
            end
            self.eventBus:disconnectOwner(id)
            self.states[id] = "stopped"
            self.logger("INFO", "Stopped mod " .. id)
        end
    end
    self.phase = "stopped"
    if #errors > 0 then return false, table.concat(errors, "\n") end
    return true, nil
end
return Loader
