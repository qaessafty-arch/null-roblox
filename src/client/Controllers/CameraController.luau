--!strict
-- Over-the-shoulder third-person camera on top of Roblox's default camera:
-- shoulder offset, shoulder swap, crouch height and aim zoom.
-- PC: hold right mouse to aim (not sunk, so the default camera drag still works), Q swaps shoulder.
-- Mobile: on-screen Aim (toggle) and Swap buttons. Gamepad: L2 aim, D-pad right swaps.
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local CameraMath = require(Shared.Util.CameraMath)
local MovementController = require(script.Parent.MovementController)

local CameraController = {}

local side = 1
local aiming = false
local currentX = 0
local currentY = 0
local currentFov: number = Config.Camera.DefaultFov

function CameraController.isAiming(): boolean
	return aiming
end

local function onAction(
	actionName: string,
	inputState: Enum.UserInputState,
	input: InputObject
): Enum.ContextActionResult
	if actionName == "SwapShoulder" then
		if inputState == Enum.UserInputState.Begin then
			side = -side
		end
	elseif actionName == "Aim" then
		if input.UserInputType == Enum.UserInputType.Touch then
			if inputState == Enum.UserInputState.Begin then
				aiming = not aiming
			end
		elseif inputState == Enum.UserInputState.Begin then
			aiming = true
		elseif inputState == Enum.UserInputState.End or inputState == Enum.UserInputState.Cancel then
			aiming = false
		end
	end
	return Enum.ContextActionResult.Sink
end

function CameraController.init()
	ContextActionService:BindAction("SwapShoulder", onAction, true, Enum.KeyCode.Q, Enum.KeyCode.DPadRight)
	ContextActionService:BindAction("Aim", onAction, true, Enum.KeyCode.ButtonL2)
	ContextActionService:SetTitle("SwapShoulder", "Swap")
	ContextActionService:SetTitle("Aim", "Aim")

	UserInputService.InputBegan:Connect(function(input: InputObject, _processed: boolean)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			aiming = true
		end
	end)
	UserInputService.InputEnded:Connect(function(input: InputObject, _processed: boolean)
		if input.UserInputType == Enum.UserInputType.MouseButton2 then
			aiming = false
		end
	end)
end

function CameraController.start()
	local player = Players.LocalPlayer
	local tuning = Config.Camera

	RunService:BindToRenderStep("NullCamera", Enum.RenderPriority.Camera.Value + 1, function(dt: number)
		local camera = Workspace.CurrentCamera
		local character = player.Character
		if camera == nil or character == nil then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if humanoid == nil or humanoid.Health <= 0 then
			return
		end

		local targetX, targetY = CameraMath.offset(side, MovementController.isCrouched(), tuning)
		local targetFov = CameraMath.fov(aiming, tuning)
		currentX = CameraMath.approach(currentX, targetX, tuning.SmoothingRate, dt)
		currentY = CameraMath.approach(currentY, targetY, tuning.SmoothingRate, dt)
		currentFov = CameraMath.approach(currentFov, targetFov, tuning.SmoothingRate, dt)

		humanoid.CameraOffset = Vector3.new(currentX, currentY, 0)
		camera.FieldOfView = currentFov

		-- While aiming, the character faces where the camera looks.
		if aiming and root ~= nil then
			humanoid.AutoRotate = false
			local look = camera.CFrame.LookVector
			local yaw = CameraMath.yawFromLook(look.X, look.Z)
			root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
		else
			humanoid.AutoRotate = true
		end
	end)
end

return CameraController
