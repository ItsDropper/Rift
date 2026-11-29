--!strict
local Loader = require(script.Loader)
return {
    VERSION = "0.1.0-dev",
    API_VERSION = "1",
    new = function(options) return Loader.new(options) end,
}
