# NULL-ROBLOX (The Kurdish Frontier, Roblox adaptation)

Roblox adaptation of the NULL-METHOLOGY design. The Godot 4.7 project is a separate
project and is not part of this repository. Nothing here modifies or migrates it.

## Status: M1 (verified in Roblox Studio)

| Item | Status |
| --- | --- |
| Rojo project maps `src/shared`, `src/server`, `src/client` to Roblox services | Verified: `rojo build` succeeds offline |
| Pure logic (validation, rate limiting, config) | Verified: 17 Lune tests pass |
| Formatting | Verified: StyLua check passes |
| Lint, Roblox std | Runs in CI (needs internet for Roblox API dump; blocked in the authoring sandbox) |
| Echo round-trip in Studio (F key, server validates, reply printed) | Verified in Studio 2026-12-19: Output shows `[echo] server accepted: hello from the client` (x5) |
| Owner gate | Inert stub. `OwnerUserId` is unset until the account is resolved and confirmed |

## M1 scope

Spawn-to-echo: a player presses F; the client sends a message; the server rate-limits,
validates and replies; the client prints the validated reply. It proves the remote boundary
and the server-authoritative pattern before any gameplay exists.

## Layout

```
src/shared/       ReplicatedStorage/Shared   (types, config, remote names, pure utils, World/Layout)
src/server/       ServerScriptService/Server (entry: init.server.luau; Systems/, Config/, World/RegionBuilder)
src/client/       StarterPlayerScripts/Client (entry: init.client.luau; Controllers/)
tests/run.luau    Lune unit tests for pure logic
```

## Toolchain

Pinned in `rokit.toml`: Rojo 7.4.4, StyLua 2.0.2, Selene 0.27.1, Lune 0.8.9.
Install with Rokit, then:

```
stylua --check src tests
selene src tests          # uses selene.toml (roblox std; needs internet)
rojo build default.project.json -o build.rbxlx
lune run tests/run.luau
```

Local lint of the pure modules without the Roblox std download:
`selene --config selene.pure.toml <pure files>`.

## Controls (M3)

| Action | PC | Gamepad | Mobile |
| --- | --- | --- | --- |
| Sprint (hold) | Left Shift | L3 | Sprint button |
| Crouch (toggle) | C | R3 | Crouch button |
| Aim | Hold right mouse | Hold L2 | Aim button (toggle) |
| Swap shoulder | Q | D-pad right | Swap button |
| Echo test | F | | |

## Security notes

- Server decides outcomes. Clients send requests only.
- Every remote payload is type-checked, length-limited and rate-limited on the server.
- Owner authority will come only from a server-held numeric UserId (see `src/server/Config/OwnerConfig.luau`).
