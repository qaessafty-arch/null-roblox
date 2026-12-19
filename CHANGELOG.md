# Changelog

## Unreleased

### M1: echo round-trip foundation
- Rojo project skeleton (shared / server / client) with pinned toolchain (`rokit.toml`).
- Shared remote list; server creates remotes from it.
- Server-side echo handler with per-player rate limiting and payload validation.
- Client entry sends an echo on F and prints the validated reply.
- Owner gate stub (inert: `OwnerUserId` unset).
- Lune unit tests (17) for validation, rate limiting, config, remote list, owner stub.
- CI: StyLua, Selene, Rojo build, Lune tests.
- Not yet verified in Roblox Studio.
