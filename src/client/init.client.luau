--!strict
-- THE client entry point. Loads every ModuleScript in Controllers/ with a two-phase start
-- (init all, then start all), then wires the M1 echo test.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

-- init.client.luau makes the Client folder itself this LocalScript, so Controllers is a child of `script`.
local controllersFolder = script:WaitForChild("Controllers")
local controllers: { any } = {}
for _, child in controllersFolder:GetChildren() do
	if child:IsA("ModuleScript") then
		table.insert(controllers, require(child) :: any)
	end
end
for _, controller in controllers do
	if typeof(controller.init) == "function" then
		controller.init()
	end
end
for _, controller in controllers do
	if typeof(controller.start) == "function" then
		task.spawn(controller.start)
	end
end

-- M1 echo test: press F; the server validates and replies.
local folder = ReplicatedStorage:WaitForChild("Remotes")
local echo = folder:WaitForChild("Echo") :: RemoteEvent
local echoReply = folder:WaitForChild("EchoReply") :: RemoteEvent

echoReply.OnClientEvent:Connect(function(reply: { ok: boolean, message: string, reason: string? })
	if reply.ok then
		print(`[echo] server accepted: {reply.message}`)
	else
		warn(`[echo] server rejected: {reply.reason or "unknown"}`)
	end
end)

UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F then
		echo:FireServer("hello from the client")
	end
end)
