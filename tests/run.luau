--!strict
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
test("Lune test runner is available", function() assert(type("Rift") == "string") end)
print(string.format("Tests: %d passed, %d failed", passed, failed))
if failed > 0 then error("Rift tests failed") end
