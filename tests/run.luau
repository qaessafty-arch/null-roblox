--!strict
-- M1 unit tests for pure logic. Run with: lune run tests/run.luau
-- These do not need Roblox Studio. Studio playtests are tracked separately in README.md.

local Validate = require("../src/shared/Util/Validate")
local RateLimit = require("../src/shared/Util/RateLimit")
local Config = require("../src/shared/Config")
local Remotes = require("../src/shared/Remotes")
local OwnerConfig = require("../src/server/Config/OwnerConfig")

local passed = 0
local failed = 0

local function check(name: string, cond: boolean, detail: string?)
	if cond then
		passed += 1
		print(`PASS {name}`)
	else
		failed += 1
		print(`FAIL {name}{if detail then " -- " .. detail else ""}`)
	end
end

local max = Config.EchoMaxLength

-- Validate.echoMessage
do
	local ok, msg = Validate.echoMessage("hello", max)
	check("echo accepts a normal string", ok and msg == "hello")
	local ok2 = Validate.echoMessage(42, max)
	check("echo rejects a number", ok2 == false)
	local ok3 = Validate.echoMessage(nil, max)
	check("echo rejects nil", ok3 == false)
	local ok4 = Validate.echoMessage("", max)
	check("echo rejects empty string", ok4 == false)
	local ok5 = Validate.echoMessage(string.rep("a", max + 1), max)
	check("echo rejects string over the limit", ok5 == false)
	local ok6 = Validate.echoMessage(string.rep("a", max), max)
	check("echo accepts string exactly at the limit", ok6 == true)
	local ok7 = Validate.echoMessage("bad\nline", max)
	check("echo rejects control characters", ok7 == false)
	local ok8 = Validate.echoMessage("tab\there", max)
	check("echo rejects tab control character", ok8 == false)
end

-- RateLimit
do
	local limiter = RateLimit.new(3, 10)
	check("limiter allows 1st", limiter:allow(0) == true)
	check("limiter allows 2nd", limiter:allow(1) == true)
	check("limiter allows 3rd", limiter:allow(2) == true)
	check("limiter blocks 4th inside window", limiter:allow(3) == false)
	check("limiter allows again after window passes", limiter:allow(12) == true)
end

-- Config / remote list / owner stub
do
	check("config max length is positive", Config.EchoMaxLength > 0)
	check("remote list includes Echo", table.find(Remotes, "Echo") ~= nil)
	check("remote list includes EchoReply", table.find(Remotes, "EchoReply") ~= nil)
	check("owner id is unset (inert) until confirmed", OwnerConfig.OwnerUserId == nil)
end

print(`\n{passed} passed, {failed} failed`)
-- selene: allow(undefined_variable) -- `process` is a Lune global, not in Selene's luau std.
if failed > 0 then
	process.exit(1)
end
