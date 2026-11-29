--!strict
-- Loads only trusted ModuleScripts supplied by the experience developer.
-- Rift never fetches remote source or injects into the Roblox client.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rift = require(ReplicatedStorage:WaitForChild("Rift"))
local loader = Rift.new()
local mods = script.Parent:FindFirstChild("Mods")
if mods then
    for _, moduleScript in mods:GetChildren() do
        if moduleScript:IsA("ModuleScript") then
            local ok, definition = pcall(require, moduleScript)
            if ok then
                local registered, reason = loader:register(definition)
                if not registered then warn("[Rift] Rejected mod: " .. tostring(reason)) end
            else
                warn("[Rift] Module error: " .. tostring(definition))
            end
        end
    end
end
local loaded, reason = loader:loadAll()
if not loaded then error("[Rift] Startup aborted: " .. tostring(reason)) end
game:BindToClose(function() loader:unloadAll() end)
