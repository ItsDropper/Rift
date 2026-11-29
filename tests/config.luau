--!strict

local ConfigStore = require("../packages/runtime/src/ConfigStore")

local backing = {}
local storage = {
    get = function(_, key)
        return backing[key]
    end,
    set = function(_, key, value)
        backing[key] = value
    end,
}

local store = ConfigStore.new(storage, function() end)
local config = store:create("example.first", {
    enabled = true,
    theme = "dark",
})
assert(config:get("enabled") == true)
assert(config:set("theme", "light"))
assert(config:set("window", { width = 900 }))
assert(config:isDirty())
assert(config:save())
assert(not config:isDirty())

local restored = store:create("example.first", {
    enabled = false,
    theme = "default",
    newOption = 7,
})
assert(restored:get("theme") == "light")
assert(restored:get("enabled") == true)
assert(restored:get("newOption") == 7)
assert(restored:get("window").width == 900)

local isolated = store:create("example.second", { theme = "blue" })
assert(isolated:get("theme") == "blue")

local snapshot = restored:get()
snapshot.window.width = 1
assert(restored:get("window").width == 900)

local valid = restored:set("callback", function() end)
assert(not valid)
valid = restored:set("infinity", math.huge)
assert(not valid)

local noStorage = ConfigStore.new(nil, function() end):create("example.memory", {})
valid = noStorage:save()
assert(not valid)

local cyclic = {}
cyclic.self = cyclic
local ok = pcall(function()
    store:create("example.cyclic", cyclic)
end)
assert(not ok)

print("Rift config tests: passed")
