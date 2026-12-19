--!strict
-- Client-readable tunables. Never put secrets or authority here; the server decides outcomes.

local Config = {
	EchoMaxLength = 120,
	EchoCooldownSeconds = 0.5,
	EchoMaxPerWindow = 5,
	EchoWindowSeconds = 10,

	Movement = {
		WalkSpeed = 14,
		SprintSpeed = 22,
		CrouchSpeed = 7,
		StaminaMax = 100,
		StaminaDrainPerSecond = 25,
		StaminaRegenPerSecond = 15,
		-- Sprint can only start with at least this much stamina; it continues until empty.
		SprintStartMinimum = 15,
	},

	Camera = {
		ShoulderOffsetX = 1.75,
		OffsetY = 0.5,
		CrouchOffsetY = -1.0,
		DefaultFov = 70,
		AimFov = 55,
		SmoothingRate = 12,
	},
}

return Config
