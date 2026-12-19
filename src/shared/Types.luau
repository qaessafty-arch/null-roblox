--!strict
-- Types shared by server and client. Keep payload shapes here so both sides agree.

export type EchoRequest = {
	message: string,
}

export type EchoReply = {
	ok: boolean,
	message: string,
	reason: string?,
}

return {}
