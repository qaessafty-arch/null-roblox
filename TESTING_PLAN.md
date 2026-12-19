# Testing plan

| Layer | Tool | Runs where | Status |
| --- | --- | --- | --- |
| Formatting | StyLua `--check` | CI, local | passing |
| Lint | Selene, Roblox std | CI | configured; needs internet |
| Lint (pure modules) | Selene, `luau` std (`selene.pure.toml`) | local | passing |
| Unit tests (pure logic) | Lune (`tests/run.luau`) | CI, local | 55 passing (M1, M2 layout, M3 movement and camera) |
| Project build | `rojo build` | CI, local | passing |
| Remote round-trip, spawn | Roblox Studio playtest | Studio only | passing (2026-12-19: echo x5 in Client Output) |

Every milestone needs a Studio evidence entry (screenshot or log) before it is called done.
