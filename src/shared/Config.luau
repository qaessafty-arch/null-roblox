--!strict
-- Client-readable tunables. Never put secrets or authority here; the server decides outcomes.

local Config = {
	EchoMaxLength = 120,
	EchoCooldownSeconds = 0.5,
	EchoMaxPerWindow = 5,
	EchoWindowSeconds = 10,
}

return Config
