# Rift

Rift is a Fabric-inspired, game-integrated modding framework for Roblox experiences. It provides a versioned Luau runtime API, deterministic mod discovery and loading, dependency validation, lifecycle management, and developer tooling.

> **Platform boundary:** Rift is embedded by an experience developer. It does not inject into, patch, or modify the Roblox client, and it cannot load arbitrary code into experiences that have not integrated Rift.

## Project status

Early development. The repository is being established around explicit runtime contracts and automated validation before feature implementation.

## Architecture

- `packages/runtime`: Luau runtime intended to be embedded in a Roblox experience.
- `packages/studio-plugin`: Roblox Studio authoring and project integration.
- `packages/cli`: local validation and packaging tools.
- `specs`: normative formats and compatibility contracts.
- `examples`: minimal host and mod examples.
- `docs`: architecture, contributor, and security documentation.

## Development

See [CONTRIBUTING.md](CONTRIBUTING.md) and [docs/development.md](docs/development.md). The project uses [Aftman](https://aftman.tw), [Rokit](https://github.com/rojo-rbx/rokit), [Rojo](https://rojo.space), [StyLua](https://github.com/JohnnyMorganz/StyLua), [Selene](https://github.com/Kampfkarren/selene), and [Lune](https://lune-org.github.io/) where appropriate.

## License

MIT. See [LICENSE](LICENSE).
