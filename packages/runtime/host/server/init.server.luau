--!strict

-- Server-authoritative host integration. Mods are trusted ModuleScripts supplied
-- by the experience developer; Rift does not fetch or execute remote source.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local DataStoreService = game:GetService("DataStoreService")
local Rift = require(ReplicatedStorage:WaitForChild("Rift"))

local dataStore = DataStoreService:GetDataStore("RiftConfig_v1")
local storage = {
    get = function(_, key: string)
        return dataStore:GetAsync(key)
    end,
    set = function(_, key: string, value: any)
        dataStore:UpdateAsync(key, function()
            return value
        end)
    end,
}

local loader = Rift.new({ storage = storage })
local modsFolder = ServerStorage:WaitForChild("RiftMods")
local modules = modsFolder:GetChildren()

table.sort(modules, function(left, right)
    return left.Name < right.Name
end)

for _, moduleScript in modules do
    if moduleScript:IsA("ModuleScript") then
        local ok, definition = pcall(require, moduleScript)
        if not ok then
            warn(string.format("[Rift] Could not require %s: %s", moduleScript:GetFullName(), tostring(definition)))
        else
            local registered, reason = loader:register(definition)
            if not registered then
                warn(string.format("[Rift] Rejected %s: %s", moduleScript:GetFullName(), tostring(reason)))
            end
        end
    end
end

local loaded, reason = loader:loadAll()
if not loaded then
    error("[Rift] Startup aborted: " .. tostring(reason))
end

game:BindToClose(function()
    local unloaded, unloadReason = loader:unloadAll()
    if not unloaded then
        warn("[Rift] Shutdown completed with errors: " .. tostring(unloadReason))
    end
end)
