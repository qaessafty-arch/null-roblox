--!strict
-- Owner gate. Authority comes only from the server-held numeric UserId, never from client input.
local OwnerConfig = require(script.Parent.Parent.Config.OwnerConfig)

local Owner = {}

function Owner.isOwner(player: Player): boolean
	local ownerId = OwnerConfig.OwnerUserId
	if ownerId == nil then
		return false -- inert until confirmed
	end
	return player.UserId == ownerId
end

return Owner
