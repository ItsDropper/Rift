--!strict
local fs = require("@lune/fs")
local serde = require("@lune/serde")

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

test("Rojo project file is valid JSON", function()
    local project = serde.decode("json", fs.readFile("default.project.json"))
    assert(project.name == "Rift")
    assert(type(project.tree) == "table")
end)

test("runtime core modules exist", function()
    for _, path in {
        "packages/runtime/src/init.luau",
        "packages/runtime/src/Manifest.luau",
        "packages/runtime/src/Registry.luau",
        "packages/runtime/src/Resolver.luau",
        "packages/runtime/src/Loader.luau",
    } do
        assert(fs.isFile(path), "missing runtime module: " .. path)
    end
end)

test("host bootstrap and sample mod exist", function()
    assert(fs.isFile("packages/runtime/host/server/init.server.luau"))
    assert(fs.isFile("examples/mods/hello-rift/init.luau"))
end)

print(string.format("Repository checks: %d passed, %d failed", passed, failed))
if failed > 0 then
    error("Rift repository checks failed")
end
