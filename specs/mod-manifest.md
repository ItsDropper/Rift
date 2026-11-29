# Rift Mod Manifest — v1

A mod is a trusted ModuleScript returning a definition table with a manifest, a required start(context) callback, and an optional stop(context) callback.

Required manifest fields:
- id: stable identifier matching ^[%w][%w%._%-]*$
- name: human-readable name
- version: mod version
- apiVersion: Rift API compatibility version

Optional fields:
- dependencies: map of mod IDs to version constraints

Only the * dependency constraint is currently supported. Other constraints fail closed. Mods start in dependency order and stop in reverse dependency order. A lifecycle callback failure is reported to the host. Manifest validation does not sandbox mod code.
