# Rift Mod Manifest — v1

A mod is a trusted ModuleScript returning a definition table.

## Definition

- `manifest`: metadata and compatibility information.
- `start(context)`: required initialization callback.
- `stop(context)`: optional cleanup callback.

## Manifest fields

| Field | Required | Meaning |
|---|---:|---|
| `id` | Yes | Stable identifier matching `^[%w][%w%._%-]*# Rift Mod Manifest — v1

A mod is a trusted ModuleScript returning a definition table.

## Definition

- `manifest`: metadata and compatibility information.
- `start(context)`: required initialization callback.
- `stop(context)`: optional cleanup callback.

## Manifest fields

| Field | Required | Meaning |
|---|---:|---|
| `id` | Yes | , at most 45 characters |
| `name` | Yes | Human-readable mod name |
| `version` | Yes | Semantic version in `major.minor.patch` form |
| `apiVersion` | Yes | Exact Rift API version; currently `1` |
| `dependencies` | No | Map of mod IDs to semantic-version constraints |
| `config` | No | JSON-like table of default configuration values owned by this mod |

## Dependency constraints

Supported forms:

- `*`: any version.
- `1.2.3`: exact version.
- `^1.2.3`: compatible major range.
- `~1.2.3`: compatible minor range.
- `>=1.2.0 <2.0.0`: whitespace-separated comparator range.

Prerelease identifiers follow semantic-version identifier rules. Build metadata and OR-ranges are not currently supported.

## Lifecycle

1. The host requires each trusted ModuleScript and registers its returned definition.
2. Rift validates manifests and rejects duplicate IDs.
3. Rift resolves all dependencies and checks installed versions.
4. Mods start in deterministic dependency order.
5. If a start callback fails, already-started mods are stopped in reverse order.
6. On shutdown, running mods stop in reverse dependency order.

A mod's `context.events` object provides `on(eventName, callback)` and `emit(eventName, ...)`. Event listeners are scoped to their owner and automatically disconnected when that mod stops.



A mod's `context.config` object provides `get(key?)`, `set(key, value)`, `save()`, `reload()`, and `isDirty()`. Values are isolated per mod, copied on read/write, and restricted to nested string-keyed tables containing strings, finite numbers, booleans, and tables. Configuration defaults are merged with stored values so newly introduced defaults are available after updates. `save()` and `reload()` return `(success, error?)`. The server host persists data in the `RiftConfig_v1` DataStore using one key per mod; writes are explicit rather than automatic. If a stored value is invalid or a read fails, Rift logs a warning and retains defaults in memory.

The optional `manifest.config` field is runtime configuration, not a permissions boundary. Mods remain trusted code and can access the Roblox services available to their execution context.

Manifest validation is not a sandbox. Mods execute with the permissions of their Roblox execution context.
