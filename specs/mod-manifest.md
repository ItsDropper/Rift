# Rift Mod Manifest — v1

A mod is a trusted ModuleScript returning a definition table.

## Definition

- `manifest`: metadata and compatibility information.
- `start(context)`: required initialization callback.
- `stop(context)`: optional cleanup callback.

## Manifest fields

| Field | Required | Meaning |
|---|---:|---|
| `id` | Yes | Stable identifier matching `^[%w][%w%._%-]*$`, at most 45 characters |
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

## Configuration API

A mod's `context.config` object provides:

- `get(key?)`: return a copied value, or a copied snapshot of the full configuration when no key is supplied.
- `set(key, value)`: update one top-level key and mark the configuration dirty.
- `save()`: explicitly persist the current configuration.
- `reload()`: reload stored data and merge it over the manifest defaults.
- `isDirty()`: report whether unsaved changes exist.

Configuration is isolated by mod ID. Values are copied on read and write and restricted to nested string-keyed tables containing strings, finite numbers, booleans, and tables. Tables cannot contain metatables or cycles; nesting is limited to 16 levels and 1,000 entries. The optional `manifest.config` table defines defaults. Newly introduced defaults are merged into existing saved data.

The server host uses the `RiftConfig_v1` DataStore, with one key per mod. Writes are explicit rather than automatic, so mods should avoid saving on every small change. `save()` and `reload()` return `(success, error?)`. If a read fails or stored data is invalid, Rift logs a warning and keeps defaults in memory. Enable Studio API access when testing DataStores in Studio.

Manifest validation is not a sandbox. Mods execute with the permissions of their Roblox execution context. Configuration is not a permissions boundary.
