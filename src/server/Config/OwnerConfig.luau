--!strict
-- Server-only. Never replicated.
-- OwnerUserId stays nil until the owner account is resolved to a numeric UserId
-- AND the user confirms it. While nil, every owner check returns false (inert).
local OwnerConfig = {
	OwnerUserId = nil :: number?,
}

return OwnerConfig
