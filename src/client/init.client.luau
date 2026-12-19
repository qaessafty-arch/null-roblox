--!strict
-- THE client entry point (M1). Sends one echo on F and prints the server's validated reply.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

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
