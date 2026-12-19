--!strict
-- Sprint, crouch and stamina on the local character.
-- Roblox lets the client move its own character, so speed is applied here. A server-side
-- speed sanity check is planned before combat (see BUGS_AND_LIMITATIONS.md).
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Movement = require(Shared.Util.Movement)

local MovementController = {}

local model: Movement.Model = { crouched = false, sprintHeld = false }
local state: Movement.State = "Walk"
local stamina: number = Config.Movement.StaminaMax
local humanoid: Humanoid? = nil

function MovementController.isCrouched(): boolean
	return state == "Crouch"
end

function MovementController.getState(): Movement.State
	return state
end

function MovementController.getStamina(): number
	return stamina
end

local function onAction(
	actionName: string,
	inputState: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if actionName == "Sprint" then
		if inputState == Enum.UserInputState.Begin then
			model = Movement.reduce(model, "SprintDown")
		elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
			model = Movement.reduce(model, "SprintUp")
		end
	elseif actionName == "Crouch" then
		if inputState == Enum.UserInputState.Begin then
			model = Movement.reduce(model, "CrouchToggle")
		end
	end
	return Enum.ContextActionResult.Sink
end

local function bindCharacter(character: Model)
	humanoid = nil
	model = { crouched = false, sprintHeld = false }
	state = "Walk"
	stamina = Config.Movement.StaminaMax
	humanoid = character:WaitForChild("Humanoid") :: Humanoid
end

function MovementController.init()
	-- createTouchButton = true gives mobile players on-screen Sprint and Crouch buttons.
	ContextActionService:BindAction("Sprint", onAction, true, Enum.KeyCode.LeftShift, Enum.KeyCode.ButtonL3)
	ContextActionService:BindAction("Crouch", onAction, true, Enum.KeyCode.C, Enum.KeyCode.ButtonR3)
	ContextActionService:SetTitle("Sprint", "Sprint")
	ContextActionService:SetTitle("Crouch", "Crouch")
end

function MovementController.start()
	local player = Players.LocalPlayer
	player.CharacterAdded:Connect(bindCharacter)
	if player.Character then
		task.spawn(bindCharacter, player.Character)
	end

	RunService.Heartbeat:Connect(function(dt: number)
		local h = humanoid
		if h == nil or h.Health <= 0 then
			return
		end
		local moving = h.MoveDirection.Magnitude > 0.1
		state = Movement.resolve(state, model, moving, stamina, Config.Movement)
		stamina = Movement.stamina(stamina, state, dt, Config.Movement)
		h.WalkSpeed = Movement.speed(state, Config.Movement)
	end)
end

return MovementController
