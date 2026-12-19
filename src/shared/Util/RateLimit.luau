--!strict
-- Sliding-window rate limiter. Time is passed in, so it is pure and testable.

export type Limiter = {
	allow: (self: Limiter, now: number) -> boolean,
}

local RateLimit = {}

function RateLimit.new(maxPerWindow: number, windowSeconds: number): Limiter
	local stamps: { number } = {}
	local limiter = {}
	function limiter.allow(_self: Limiter, now: number): boolean
		local kept: { number } = {}
		for _, t in stamps do
			if now - t < windowSeconds then
				table.insert(kept, t)
			end
		end
		stamps = kept
		if #stamps >= maxPerWindow then
			return false
		end
		table.insert(stamps, now)
		return true
	end
	return limiter :: any
end

return RateLimit
