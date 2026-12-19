--!strict
-- THE server entry point (M1). Creates remotes from the shared list and serves the echo round-trip.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local Validate = require(Shared.Util.Validate)
local RateLimit = require(Shared.Util.RateLimit)
local Types = require(Shared.Types)

-- Create remotes once, from one list.
local folder = Instance.new("Folder")
folder.Name = "Remotes"
folder.Parent = ReplicatedStorage
for _, name in Remotes do
	local remote = Instance.new("RemoteEvent")
	remote.Name = name
	remote.Parent = folder
end

local echo = folder:WaitForChild("Echo") :: RemoteEvent
local echoReply = folder:WaitForChild("EchoReply") :: RemoteEvent

local limiters: { [Player]: RateLimit.Limiter } = {}
Players.PlayerRemoving:Connect(function(player: Player)
	limiters[player] = nil
end)

echo.OnServerEvent:Connect(function(player: Player, payload: unknown)
	local now = workspace:GetServerTimeNow()
	local limiter = limiters[player]
	if limiter == nil then
		limiter = RateLimit.new(Config.EchoMaxPerWindow, Config.EchoWindowSeconds)
		limiters[player] = limiter
	end
	if not limiter:allow(now) then
		local reply: Types.EchoReply = { ok = false, message = "", reason = "rate limited" }
		echoReply:FireClient(player, reply)
		return
	end
	local ok, result = Validate.echoMessage(payload, Config.EchoMaxLength)
	local reply: Types.EchoReply
	if ok then
		reply = { ok = true, message = result }
	else
		reply = { ok = false, message = "", reason = result }
	end
	echoReply:FireClient(player, reply)
end)

-- Build the Zagros Region 01 greybox once the remotes are ready (M2).
-- init.server.luau makes the Server folder itself this Script, so World is a child of `script`.
require(script.World.RegionBuilder).build()
