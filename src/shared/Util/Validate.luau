--!strict
-- Pure validation for remote payloads. No Roblox services and no script-relative requires,
-- so it runs under Lune in tests as well as in Roblox.

local Validate = {}

-- Returns (true, message) or (false, reason). The caller passes the limit (from Config).
function Validate.echoMessage(payload: unknown, maxLength: number): (boolean, string)
	if typeof(payload) ~= "string" then
		return false, "message must be a string"
	end
	local message = payload :: string
	if #message == 0 then
		return false, "message is empty"
	end
	if #message > maxLength then
		return false, "message is too long"
	end
	if string.find(message, "[%c]") ~= nil then
		return false, "message contains control characters"
	end
	return true, message
end

return Validate
