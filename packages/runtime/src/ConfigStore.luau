--!strict

local ConfigStore = {}
ConfigStore.__index = ConfigStore

local MAX_DEPTH = 16
local MAX_ENTRIES = 1000

local function validateValue(value: any, seen: { [table]: boolean }, depth: number, count: { number }): (boolean, string?)
    local kind = typeof(value)
    if kind == "nil" or kind == "boolean" or kind == "string" then
        return true, nil
    end
    if kind == "number" then
        if value ~= value or value == math.huge or value == -math.huge then
            return false, "configuration numbers must be finite"
        end
        return true, nil
    end
    if kind ~= "table" then
        return false, "configuration values must contain only strings, numbers, booleans, and tables"
    end
    if depth >= MAX_DEPTH then
        return false, "configuration exceeds maximum nesting depth"
    end
    if getmetatable(value) ~= nil then
        return false, "configuration tables cannot have metatables"
    end
    if seen[value] then
        return false, "configuration tables cannot contain cycles"
    end

    seen[value] = true
    for key, child in value do
        if type(key) ~= "string" then
            seen[value] = nil
            return false, "configuration table keys must be strings"
        end
        count[1] += 1
        if count[1] > MAX_ENTRIES then
            seen[value] = nil
            return false, "configuration exceeds maximum entry count"
        end
        local valid, reason = validateValue(child, seen, depth + 1, count)
        if not valid then
            seen[value] = nil
            return false, reason
        end
    end
    seen[value] = nil
    return true, nil
end

local function clone(value: any): any
    if type(value) ~= "table" then
        return value
    end
    local result = {}
    for key, child in value do
        result[key] = clone(child)
    end
    return result
end


local function merge(defaults: any, stored: any): any
    local result = clone(defaults)
    for key, value in stored do
        if type(result[key]) == "table" and type(value) == "table" then
            result[key] = merge(result[key], value)
        else
            result[key] = clone(value)
        end
    end
    return result
end

local function validateConfig(value: any): (boolean, string?)
    if type(value) ~= "table" then
        return false, "configuration must be a table"
    end
    return validateValue(value, {}, 0, { 0 })
end

local Config = {}
Config.__index = Config

function Config.get(self, key: string?): any
    if key == nil then
        return clone(self.data)
    end
    if type(key) ~= "string" then
        return nil
    end
    return clone(self.data[key])
end

function Config.set(self, key: string, value: any): (boolean, string?)
    if type(key) ~= "string" or key == "" then
        return false, "configuration key must be a non-empty string"
    end
    local valid, reason = validateValue(value, {}, 0, { 0 })
    if not valid then
        return false, reason
    end
    self.data[key] = clone(value)
    self.dirty = true
    return true, nil
end

function Config.isDirty(self): boolean
    return self.dirty
end

function Config.save(self): (boolean, string?)
    if self.store.storage == nil then
        return false, "no persistent storage adapter is configured"
    end
    local ok, failure = pcall(self.store.storage.set, self.store.storage, self.storageKey, clone(self.data))
    if not ok then
        return false, tostring(failure)
    end
    self.dirty = false
    return true, nil
end

function Config.reload(self): (boolean, string?)
    if self.store.storage == nil then
        return false, "no persistent storage adapter is configured"
    end
    local ok, stored = pcall(self.store.storage.get, self.store.storage, self.storageKey)
    if not ok then
        return false, tostring(stored)
    end
    if stored == nil then
        self.data = clone(self.defaults)
        self.dirty = false
        return true, nil
    end
    local valid, reason = validateConfig(stored)
    if not valid then
        return false, "stored configuration is invalid: " .. tostring(reason)
    end
    self.data = merge(self.defaults, stored)
    self.dirty = false
    return true, nil
end

function ConfigStore.new(storage: any?, logger: ((string, string) -> ())?)
    if storage ~= nil then
        assert(type(storage.get) == "function" and type(storage.set) == "function", "storage adapter must implement get(key) and set(key, value)")
    end
    return setmetatable({
        storage = storage,
        logger = logger or function(level: string, message: string)
            print(string.format("[Rift/%s] %s", level, message))
        end,
    }, ConfigStore)
end

function ConfigStore.create(self, modId: string, defaults: any)
    local valid, reason = validateConfig(defaults)
    assert(valid, "invalid config defaults for " .. modId .. ": " .. tostring(reason))
    local config = setmetatable({
        store = self,
        storageKey = "mod:" .. modId,
        defaults = clone(defaults),
        data = clone(defaults),
        dirty = false,
    }, Config)
    if self.storage ~= nil then
        local loaded, failure = config:reload()
        if not loaded then
            self.logger("WARN", "Could not load config for " .. modId .. ": " .. tostring(failure))
        end
    end
    return config
end

return ConfigStore
