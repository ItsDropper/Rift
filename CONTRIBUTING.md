# Contributing

Read docs/architecture.md and docs/development.md before changing runtime contracts. Significant API changes should be discussed in an issue before implementation.

Pull requests should be focused, include tests for new behavior and regressions, document public API changes, and explain compatibility impact. Do not commit generated place files, credentials, or user data.

All Luau must pass StyLua, Selene, the Lune test suite, and the Rojo build. Do not add arbitrary remote code execution, exploit executors, injection, or security bypasses.
