--!strict
local Manifest = require(script.Manifest)
local Version = require(script.Version)
local Registry = require(script.Registry)
local Resolver = require(script.Resolver)
local EventBus = require(script.EventBus)
local Loader = require(script.Loader)
local ConfigStore = require(script.ConfigStore)
local Rift = { VERSION = "0.3.0-dev", API_VERSION = "1" }
function Rift.new(options: any?)
    return Loader.new({
        Manifest = Manifest,
        Version = Version,
        Registry = Registry,
        Resolver = Resolver,
        EventBus = EventBus,
        ConfigStore = ConfigStore,
        apiVersion = Rift.API_VERSION,
    }, options)
end
return Rift
