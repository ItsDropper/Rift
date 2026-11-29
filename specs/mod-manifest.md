# Rift Mod Manifest — v1

A mod is a trusted ModuleScript returning a definition table.

## Definition

- `manifest`: metadata and compatibility information.
- `start(context)`: required initialization callback.
- `stop(context)`: optional cleanup callback.

## Manifest fields

| Field | Required | Meaning |
|---|---:|---|
| `id` | Yes | Stable identifier matching `^[%w][%w%._%-]*$` |
| `name` | Yes | Human-readable mod name |
| `version` | Yes | Semantic version in `major.minor.patch` form |
| `apiVersion` | Yes | Exact Rift API version; currently `1` |
| `dependencies` | No | Map of mod IDs to semantic-version constraints |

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

Manifest validation is not a sandbox. Mods execute with the permissions of their Roblox execution context.
