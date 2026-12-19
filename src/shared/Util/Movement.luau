--!strict
-- Pure movement state logic: sprint, crouch and stamina. No Roblox services, so Lune can test it.
-- The client controller feeds it input and applies the result to the Humanoid.

export type State = "Walk" | "Sprint" | "Crouch"
export type Input = "SprintDown" | "SprintUp" | "CrouchToggle"
export type Model = { crouched: boolean, sprintHeld: boolean }
export type Tuning = {
	WalkSpeed: number,
	SprintSpeed: number,
	CrouchSpeed: number,
	StaminaMax: number,
	StaminaDrainPerSecond: number,
	StaminaRegenPerSecond: number,
	SprintStartMinimum: number,
}

local Movement = {}

-- Applies one input to the held-key model. Pressing sprint stands the player up.
function Movement.reduce(model: Model, input: Input): Model
	if input == "SprintDown" then
		return { crouched = false, sprintHeld = true }
	elseif input == "SprintUp" then
		return { crouched = model.crouched, sprintHeld = false }
	else
		return { crouched = not model.crouched, sprintHeld = model.sprintHeld }
	end
end

-- Decides the movement state for this frame.
function Movement.resolve(prev: State, model: Model, moving: boolean, stamina: number, t: Tuning): State
	if model.crouched then
		return "Crouch"
	end
	if model.sprintHeld and moving then
		if prev == "Sprint" and stamina > 0 then
			return "Sprint"
		end
		if prev ~= "Sprint" and stamina >= t.SprintStartMinimum then
			return "Sprint"
		end
	end
	return "Walk"
end

function Movement.speed(state: State, t: Tuning): number
	if state == "Sprint" then
		return t.SprintSpeed
	elseif state == "Crouch" then
		return t.CrouchSpeed
	end
	return t.WalkSpeed
end

-- Drains stamina while sprinting, regenerates otherwise; always within 0..StaminaMax.
function Movement.stamina(current: number, state: State, dt: number, t: Tuning): number
	local nextValue: number
	if state == "Sprint" then
		nextValue = current - t.StaminaDrainPerSecond * dt
	else
		nextValue = current + t.StaminaRegenPerSecond * dt
	end
	return math.clamp(nextValue, 0, t.StaminaMax)
end

return Movement
