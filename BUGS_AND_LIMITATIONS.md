# Bugs and limitations

## Known limitations (M1)
- Studio warning during play: `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type`. Not from the echo code; appears to come from Studio's default content. Not investigated yet.
- Roblox Studio MCP and Roblox web APIs are not reachable from the authoring sandbox.
- Selene's Roblox standard library is downloaded at lint time; it cannot be fetched in the sandbox, so Roblox-side files are only linted in CI.
- Roblox-side Luau (`init.server.luau`, `init.client.luau`, `Owner.luau`) is not type-checked locally; `luau-analyze` with Roblox types is not installed.
- Owner account `MHADEKU7Y` is not resolved to a UserId and is not enabled.

- Movement speed is applied on the client (Roblox replicates the local character from the client). A server-side speed sanity check is planned before combat.
- Crouch lowers speed and camera only; there is no crouch animation until M4.
- Aim rotation sets the root CFrame each frame; it may jitter while moving and needs tuning in Studio.
- Mobile buttons use default ContextActionService positions; customizable layout comes with the UI milestone.

## Open bugs
- None known. Verification is limited as above.
