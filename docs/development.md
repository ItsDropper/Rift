# Development

## Prerequisites

Install Aftman, then run: aftman install

## Validation

- stylua --check packages examples tests
- selene packages examples
- lune run tests/run.luau
- lune run tests/config.luau
- rojo build default.project.json --output build/Rift.rbxlx

## Conventions

- Use strict Luau in all source files.
- Keep host-specific Roblox integration under runtime/host.
- Annotate public APIs and document compatibility changes.
- Add tests for every runtime contract and regression.
- Never introduce remote source execution or client injection.
- Keep generated artifacts and credentials out of version control.

## Change workflow

Open an issue with acceptance criteria, work on a focused branch, add tests and docs, run the full validation suite, then submit a pull request. CI must pass before merge.
