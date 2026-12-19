--!strict
-- Pure camera math for the over-the-shoulder camera. No Roblox services, so Lune can test it.

export type Tuning = {
	ShoulderOffsetX: number,
	OffsetY: number,
	CrouchOffsetY: number,
	DefaultFov: number,
	AimFov: number,
	SmoothingRate: number,
}

local CameraMath = {}

-- Camera offset from the head: side is 1 (right shoulder) or -1 (left shoulder).
function CameraMath.offset(side: number, crouched: boolean, t: Tuning): (number, number)
	local y = if crouched then t.CrouchOffsetY else t.OffsetY
	return side * t.ShoulderOffsetX, y
end

function CameraMath.fov(aiming: boolean, t: Tuning): number
	return if aiming then t.AimFov else t.DefaultFov
end

-- Frame-rate independent smoothing toward a target. Never overshoots.
function CameraMath.approach(current: number, target: number, rate: number, dt: number): number
	if dt <= 0 then
		return current
	end
	local alpha = 1 - math.exp(-rate * dt)
	return current + (target - current) * alpha
end

-- Yaw (radians, around +Y) that turns a character's forward (-Z) to face a look direction.
function CameraMath.yawFromLook(lookX: number, lookZ: number): number
	return math.atan2(-lookX, -lookZ)
end

return CameraMath
