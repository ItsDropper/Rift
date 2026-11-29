# Rift

Rift is a Fabric-inspired, experience-integrated mod framework for Roblox. It provides a Luau runtime, mod manifests, semantic-version dependency resolution, deterministic startup, lifecycle rollback, event communication, and developer tooling.

> **Platform boundary:** Rift is embedded by an experience developer. It does not inject into, patch, or modify the Roblox client. It cannot load code into experiences that have not integrated Rift.

## Current capabilities

- Server-side discovery of trusted ModuleScripts in `ServerStorage/RiftMods`.
- Strict manifest and Rift API-version validation.
- Semantic version constraints for dependencies (`*`, exact versions, `^`, `~`, and comparator ranges).
- Deterministic dependency ordering and cycle/missing-dependency detection.
- Protected startup and shutdown callbacks.
- Reverse-order rollback when startup fails.
- Per-mod lifecycle state and structured logging.
- Mod-scoped event subscriptions with automatic cleanup on unload.
- Per-mod configuration defaults, isolated in-memory state, and explicit persistent save/reload through Roblox DataStoreService.

## Repository layout

- `packages/runtime`: Luau runtime and Roblox host integration.
- `packages/studio-plugin`: planned Studio authoring integration.
- `packages/cli`: planned local validation and packaging tools.
- `specs`: public formats and compatibility contracts.
- `examples`: working sample mods.
- `tests`: Lune-based runtime tests.

## Quick start

1. Install the pinned tools with `aftman install`.
2. Build the project with `rojo build default.project.json --output build/Rift.rbxlx`.
3. Open the place in Roblox Studio.
4. Add trusted mod ModuleScripts under `ServerStorage/RiftMods`.
5. Each ModuleScript must return a definition with a `manifest`, `start(context)`, and optional `stop(context)`. The optional `manifest.config` table defines default configuration values. Mods access their own values through `context.config:get(key)` and `context.config:set(key, value)`, and explicitly persist changes with `context.config:save()`.

Example:

```luau
return {
    manifest = {
        id = "example.my-mod",
        name = "My Mod",
        version = "1.0.0",
        apiVersion = "1",
        dependencies = {},
        config = { enabled = true, greeting = "Hello" },
    },

    start = function(context)
        context.log("Mod started")
        local greeting = context.config:get("greeting")
        context.log(greeting)
        context.config:set("enabled", true)
        local saved, reason = context.config:save()
        if not saved then context.log("Config save failed: " .. tostring(reason)) end
        context.events:on("example:ready", function(value)
            context.log("Received " .. tostring(value))
        end)
    end,

    stop = function(context)
        context.log("Mod stopped")
    end,
}
```

The server host stores configuration in the `RiftConfig_v1` DataStore. Enable Studio API access for testing DataStores; when storage is unavailable, Rift logs a warning and keeps defaults in memory. Configuration writes are explicit and should be scheduled thoughtfully to respect Roblox DataStore budgets.\n\nMods are trusted code, not sandboxed plugins. Do not install untrusted ModuleScripts into a production experience.

## Development

See [docs/architecture.md](docs/architecture.md), [docs/development.md](docs/development.md), and [CONTRIBUTING.md](CONTRIBUTING.md). CI runs StyLua, Selene, runtime tests, and a Rojo build.

## License

MIT. See [LICENSE](LICENSE).
