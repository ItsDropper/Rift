# Architecture

Rift is embedded into an experience by its developer. It does not provide a universal client-side loader, inject code into the Roblox client, patch game processes, or bypass platform permissions. The host explicitly supplies trusted ModuleScripts. The runtime never downloads and executes source text.

## Runtime responsibilities

1. Validate manifests before registration.
2. Reject duplicate identifiers and invalid callbacks.
3. Resolve dependencies deterministically before startup.
4. Start mods in dependency order.
5. Stop mods in reverse dependency order.
6. Isolate lifecycle callback failures and report diagnostics.

## Design constraints

- Server-authoritative by default.
- No remote code execution.
- Explicit capabilities; no implicit privilege escalation.
- Stable public API separated from internal implementation.
- Deterministic ordering and reproducible packages.
- Mods are trusted code, not sandboxed code.
