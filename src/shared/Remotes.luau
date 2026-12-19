--!strict
-- The single list of remote names. The server creates every remote from this list.
-- Adding a remote = one line here, plus its handler on the server.

local NAMES: { string } = {
	"Echo",
	"EchoReply",
}

return NAMES
