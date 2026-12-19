# Changelog

## Unreleased

### M3: character controller and camera (code complete, Studio tuning pending)
- Sprint (Shift / gamepad L3 / touch button) with stamina, crouch toggle (C / R3 / touch button).
- Over-the-shoulder camera: shoulder offset, swap (Q / D-pad right / touch), crouch height, aim zoom (right mouse / L2 / touch toggle); character faces the camera while aiming.
- Pure, tested logic in `Shared/Util/Movement.luau` and `Shared/Util/CameraMath.luau`; tunables in `Config.Movement` and `Config.Camera`.
- Client bootstrap loads every controller with init-then-start.
- StarterPlayer: mouse-lock option off (Shift is sprint), camera zoom 6 to 18 studs.
- Fix: server entry required `script.Parent.World` but World is a child of the Server script; the M2 region would not have built in Studio.
- 55 Lune tests pass.

### M2: Zagros Region 01 greybox (in progress)
- Layout as pure data in `src/shared/World/Layout.luau`: zones, roads, houses, HQ, training targets, outpost, forest trees.
- Deterministic tree placement (fixed seed) with minimum spacing.
- Server builder `src/server/World/RegionBuilder.luau` rebuilds the region on each server start; not saved into the place.
- 30 Lune tests (M1 + M2 layout: bounds, overlaps, road connectivity, house and tower placement, tree spacing, determinism).
- Not yet checked in Studio.

### M1: echo round-trip foundation
- Rojo project skeleton (shared / server / client) with pinned toolchain (`rokit.toml`).
- Shared remote list; server creates remotes from it.
- Server-side echo handler with per-player rate limiting and payload validation.
- Client entry sends an echo on F and prints the validated reply.
- Owner gate stub (inert: `OwnerUserId` unset).
- Lune unit tests (17) for validation, rate limiting, config, remote list, owner stub.
- CI: StyLua, Selene, Rojo build, Lune tests.
- Verified in Roblox Studio on 2026-12-19: F-key echo round-trip printed `[echo] server accepted` five times in the Client output.
