# Bugs and limitations

## Known limitations (M1)
- Studio warning during play: `ContentId: rbxassetid://203785492 failed due to: Asset type does not match requested type`. Not from the echo code; appears to come from Studio's default content. Not investigated yet.
- Roblox Studio MCP and Roblox web APIs are not reachable from the authoring sandbox.
- Selene's Roblox standard library is downloaded at lint time; it cannot be fetched in the sandbox, so Roblox-side files are only linted in CI.
- Roblox-side Luau (`init.server.luau`, `init.client.luau`, `Owner.luau`) is not type-checked locally; `luau-analyze` with Roblox types is not installed.
- Owner account `MHADEKU7Y` is not resolved to a UserId and is not enabled.

## Open bugs
- None known. Verification is limited as above.
