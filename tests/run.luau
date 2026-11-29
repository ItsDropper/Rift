--!strict

local Version = require("../packages/runtime/src/Version")
local Manifest = require("../packages/runtime/src/Manifest")
local Registry = require("../packages/runtime/src/Registry")
local Resolver = require("../packages/runtime/src/Resolver")
local EventBus = require("../packages/runtime/src/EventBus")
local Loader = require("../packages/runtime/src/Loader")
local ConfigStore = require("../packages/runtime/src/ConfigStore")

local passed = 0
local failed = 0

local function test(name: string, callback: () -> ())
    local ok, reason = pcall(callback)
    if ok then
        passed += 1
        print("PASS " .. name)
    else
        failed += 1
        warn("FAIL " .. name .. ": " .. tostring(reason))
    end
end

local function definition(id: string, version: string?, dependencies: { [string]: string }?, start: ((any) -> ())?, stop: ((any) -> ())?)
    return {
        manifest = {
            id = id,
            name = id,
            version = version or "1.0.0",
            apiVersion = "1",
            dependencies = dependencies or {},
        },
        start = start or function() end,
        stop = stop,
    }
end

local function newLoader(storage: any?)
    local logger = function() end
    return Loader.new({
        Manifest = Manifest,
        Version = Version,
        Registry = Registry,
        Resolver = Resolver,
        EventBus = EventBus,
        ConfigStore = ConfigStore,
        apiVersion = "1",
    }, { logger = logger, storage = storage })
end

test("semantic version parsing and comparison", function()
    assert(Version.isValid("1.2.3"))
    assert(not Version.isValid("1.2"))
    assert(not Version.isValid("1.2.3alpha"))
    assert(not Version.isValid("1.2.3-alpha..2"))
    assert(not Version.isValid("1.2.3-alpha.01"))
    assert(Version.compare("1.2.0", "1.1.9") == 1)
    assert(Version.compare("1.0.0-alpha", "1.0.0") == -1)
    assert(Version.compare("1.0.0-alpha.2", "1.0.0-alpha.10") == -1)
end)

test("semantic version ranges", function()
    assert(Version.satisfies("1.5.0", "^1.2.0"))
    assert(not Version.satisfies("2.0.0", "^1.2.0"))
    assert(Version.satisfies("1.2.9", "~1.2.0"))
    assert(not Version.satisfies("1.3.0", "~1.2.0"))
    assert(Version.satisfies("1.5.0", ">=1.2.0 <2.0.0"))
    assert(not Version.satisfies("2.0.0", ">=1.2.0 <2.0.0"))
    assert(not Version.isValidRange("   "))
end)

test("manifest rejects invalid identifiers and API versions", function()
    local valid, reason = Manifest.validate(definition("valid.mod").manifest, "1", Version)
    assert(valid, reason)
    local invalid = definition("../bad").manifest
    valid = Manifest.validate(invalid, "1", Version)
    assert(not valid)
    local incompatible = definition("valid.mod").manifest
    incompatible.apiVersion = "2"
    valid = Manifest.validate(incompatible, "1", Version)
    assert(not valid)
    local invalidConfig = definition("valid.mod").manifest
    invalidConfig.config = "not-a-table"
    valid = Manifest.validate(invalidConfig, "1", Version)
    assert(not valid)
end)

test("resolver orders dependencies before dependents", function()
    local definitions = {
        app = definition("app", "1.0.0", { core = "^1.0.0" }),
        core = definition("core", "1.2.0"),
    }
    local order, reason = Resolver.resolve(definitions, Version)
    assert(order ~= nil, reason)
    assert(order[1] == "core" and order[2] == "app")
end)

test("resolver rejects missing dependencies and incompatible versions", function()
    local missing = { app = definition("app", "1.0.0", { core = "*" }) }
    local order = Resolver.resolve(missing, Version)
    assert(order == nil)

    local incompatible = {
        app = definition("app", "1.0.0", { core = "^2.0.0" }),
        core = definition("core", "1.5.0"),
    }
    order = Resolver.resolve(incompatible, Version)
    assert(order == nil)
end)

test("resolver rejects dependency cycles", function()
    local definitions = {
        alpha = definition("alpha", "1.0.0", { beta = "*" }),
        beta = definition("beta", "1.0.0", { alpha = "*" }),
    }
    local order, reason = Resolver.resolve(definitions, Version)
    assert(order == nil)
    assert(string.find(reason :: string, "dependency cycle") ~= nil)
end)

test("loader starts in dependency order and stops in reverse", function()
    local loader = newLoader()
    local calls = {}
    local core = definition("core", "1.0.0", {}, function() table.insert(calls, "start-core") end, function() table.insert(calls, "stop-core") end)
    local addon = definition("addon", "1.0.0", { core = "^1.0.0" }, function() table.insert(calls, "start-addon") end, function() table.insert(calls, "stop-addon") end)
    assert(loader:register(addon))
    assert(loader:register(core))
    local ok, reason = loader:loadAll()
    assert(ok, reason)
    assert(table.concat(calls, ",") == "start-core,start-addon")
    assert(loader:getState("core") == "running")
    ok, reason = loader:unloadAll()
    assert(ok, reason)
    assert(table.concat(calls, ",") == "start-core,start-addon,stop-addon,stop-core")
    assert(loader:getPhase() == "stopped")
    assert(loader:unloadAll())
end)

test("loader rolls back started mods after a startup failure", function()
    local loader = newLoader()
    local calls = {}
    assert(loader:register(definition("first", "1.0.0", {}, function() table.insert(calls, "start-first") end, function() table.insert(calls, "stop-first") end)))
    assert(loader:register(definition("second", "1.0.0", {}, function() error("intentional failure") end, function() table.insert(calls, "stop-second") end)))
    local ok = loader:loadAll()
    assert(not ok)
    assert(table.concat(calls, ",") == "start-first,stop-second,stop-first")
    assert(loader:getState("first") == "failed")
    assert(loader:getState("second") == "failed")
    assert(loader:getPhase() == "failed")
end)

test("event subscriptions are scoped to the owning mod", function()
    local loader = newLoader()
    local received = 0
    local listener = definition("listener", "1.0.0", {}, function(context)
        context.events:on("sample", function(value) received += value end)
    end)
    local emitter = definition("emitter", "1.0.0", { listener = "*" }, function(context)
        context.events:emit("sample", 3)
    end)
    assert(loader:register(listener))
    assert(loader:register(emitter))
    assert(loader:loadAll())
    assert(received == 3)
    assert(loader:unloadAll())
    assert(loader.eventBus:emit("sample", 5) == 0)
    assert(received == 3)
end)

test("loader rejects duplicate IDs and registration after startup", function()
    local loader = newLoader()
    assert(loader:register(definition("unique")))
    local ok = loader:register(definition("unique"))
    assert(not ok)
    assert(loader:loadAll())
    ok = loader:register(definition("late"))
    assert(not ok)
end)

print(string.format("Rift runtime tests: %d passed, %d failed", passed, failed))
if failed > 0 then error("Rift runtime test suite failed") end
