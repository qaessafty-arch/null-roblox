--!strict
-- M1 unit tests for pure logic. Run with: lune run tests/run.luau
-- These do not need Roblox Studio. Studio playtests are tracked separately in README.md.

local Validate = require("../src/shared/Util/Validate")
local RateLimit = require("../src/shared/Util/RateLimit")
local Config = require("../src/shared/Config")
local Remotes = require("../src/shared/Remotes")
local OwnerConfig = require("../src/server/Config/OwnerConfig")
local Layout = require("../src/shared/World/Layout")
local Movement = require("../src/shared/Util/Movement")
local CameraMath = require("../src/shared/Util/CameraMath")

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

-- Zagros Region 01 layout (M2)
do
	local B = Layout.BOUNDS
	local known =
		{ spawn = true, junction = true, village = true, hq = true, training = true, outpost = true, forest = true }
	local inBounds = true
	local kindsOk = true
	for _, z in Layout.zones do
		if math.abs(z.x) + z.w / 2 > B or math.abs(z.z) + z.d / 2 > B then
			inBounds = false
		end
		if not known[z.kind] then
			kindsOk = false
		end
	end
	check("zones lie inside region bounds", inBounds)
	check("zones use known kinds", kindsOk)

	local overlap = false
	for i, a in Layout.zones do
		for j, b in Layout.zones do
			if j > i and math.abs(a.x - b.x) < (a.w + b.w) / 2 and math.abs(a.z - b.z) < (a.d + b.d) / 2 then
				overlap = true
			end
		end
	end
	check("zone footprints do not overlap", not overlap)

	local namesOk = true
	for _, r in Layout.roads do
		if Layout.zone(r.a) == nil or Layout.zone(r.b) == nil then
			namesOk = false
		end
	end
	check("roads reference existing zones", namesOk)

	local adj: { [string]: { string } } = {}
	for _, z in Layout.zones do
		adj[z.name] = {}
	end
	for _, r in Layout.roads do
		table.insert(adj[r.a], r.b)
		table.insert(adj[r.b], r.a)
	end
	local seen: { [string]: boolean } = { Spawn = true }
	local queue = { "Spawn" }
	local qi = 1
	while qi <= #queue do
		local cur = queue[qi]
		qi += 1
		for _, n in adj[cur] do
			if not seen[n] then
				seen[n] = true
				table.insert(queue, n)
			end
		end
	end
	local connected = true
	for _, z in Layout.zones do
		if not seen[z.name] then
			connected = false
		end
	end
	check("every zone is reachable from Spawn by roads", connected)

	local village = Layout.zone("Village") :: Layout.Zone
	local hqZone = Layout.zone("HQ") :: Layout.Zone
	local forest = Layout.zone("Forest") :: Layout.Zone
	local houseInside = true
	local houseCount = 0
	local hs: { Layout.Box } = {}
	for _, b in Layout.boxes() do
		if b.kind == "house" then
			houseCount += 1
			table.insert(hs, b)
			if
				math.abs(b.x - village.x) + b.w / 2 > village.w / 2
				or math.abs(b.z - village.z) + b.d / 2 > village.d / 2
			then
				houseInside = false
			end
		end
	end
	check("six houses are built", houseCount == 6)
	check("houses sit inside the village footprint", houseInside)

	local houseOverlap = false
	for i, a in hs do
		for j, b in hs do
			if j > i and math.abs(a.x - b.x) < (a.w + b.w) / 2 and math.abs(a.z - b.z) < (a.d + b.d) / 2 then
				houseOverlap = true
			end
		end
	end
	check("houses do not overlap each other", not houseOverlap)

	local towersInside = true
	for _, b in Layout.boxes() do
		if b.kind == "hq_tower" then
			if
				math.abs(b.x - hqZone.x) + b.w / 2 > hqZone.w / 2
				or math.abs(b.z - hqZone.z) + b.d / 2 > hqZone.d / 2
			then
				towersInside = false
			end
		end
	end
	check("HQ towers sit inside the HQ footprint", towersInside)

	local pts = Layout.treePositions()
	check("forest has the full tree count", #pts == Layout.TREE_COUNT, `got {#pts}`)
	local spacingOk = true
	local inForest = true
	for i, a in pts do
		if math.abs(a.x - forest.x) > forest.w / 2 or math.abs(a.z - forest.z) > forest.d / 2 then
			inForest = false
		end
		for j, b in pts do
			if j > i and (a.x - b.x) ^ 2 + (a.z - b.z) ^ 2 < Layout.TREE_MIN_SPACING ^ 2 then
				spacingOk = false
			end
		end
	end
	check("trees stay inside the forest", inForest)
	check("trees keep minimum spacing", spacingOk)

	local again = Layout.treePositions()
	local same = #again == #pts
	for i = 1, #pts do
		if same and (again[i].x ~= pts[i].x or again[i].z ~= pts[i].z) then
			same = false
		end
	end
	check("tree layout is deterministic", same)
end

-- Movement (M3)
do
	local t = Config.Movement
	local m = { crouched = false, sprintHeld = false }
	m = Movement.reduce(m, "CrouchToggle")
	check("crouch toggle turns crouch on", m.crouched == true)
	m = Movement.reduce(m, "SprintDown")
	check("pressing sprint stands the player up", m.crouched == false and m.sprintHeld == true)
	m = Movement.reduce(m, "SprintUp")
	check("releasing sprint clears sprint", m.sprintHeld == false)

	local crouched = { crouched = true, sprintHeld = true }
	check("crouch wins over sprint", Movement.resolve("Walk", crouched, true, 100, t) == "Crouch")
	local sprinting = { crouched = false, sprintHeld = true }
	check("sprint starts with enough stamina", Movement.resolve("Walk", sprinting, true, 100, t) == "Sprint")
	check("no sprint while standing still", Movement.resolve("Walk", sprinting, false, 100, t) == "Walk")
	check(
		"sprint cannot start below the minimum",
		Movement.resolve("Walk", sprinting, true, t.SprintStartMinimum - 1, t) == "Walk"
	)
	check("sprint continues below the minimum", Movement.resolve("Sprint", sprinting, true, 1, t) == "Sprint")
	check("sprint stops at zero stamina", Movement.resolve("Sprint", sprinting, true, 0, t) == "Walk")

	check("walk speed", Movement.speed("Walk", t) == t.WalkSpeed)
	check("sprint speed is fastest", Movement.speed("Sprint", t) > Movement.speed("Walk", t))
	check("crouch speed is slowest", Movement.speed("Crouch", t) < Movement.speed("Walk", t))

	check("stamina drains while sprinting", Movement.stamina(50, "Sprint", 1, t) == 50 - t.StaminaDrainPerSecond)
	check("stamina never drops below zero", Movement.stamina(5, "Sprint", 10, t) == 0)
	check("stamina regenerates while walking", Movement.stamina(50, "Walk", 1, t) == 50 + t.StaminaRegenPerSecond)
	check("stamina never exceeds the maximum", Movement.stamina(t.StaminaMax, "Crouch", 10, t) == t.StaminaMax)
end

-- Camera math (M3)
do
	local t = Config.Camera
	local rx, ry = CameraMath.offset(1, false, t)
	local lx = CameraMath.offset(-1, false, t)
	local _, cy = CameraMath.offset(1, true, t)
	check("right shoulder offset is positive", rx == t.ShoulderOffsetX)
	check("left shoulder offset mirrors right", lx == -rx)
	check("crouch lowers the camera", cy < ry)
	check("aiming narrows field of view", CameraMath.fov(true, t) < CameraMath.fov(false, t))
	check("approach with zero dt does not move", CameraMath.approach(1, 5, 12, 0) == 1)
	local v = CameraMath.approach(0, 10, 12, 1 / 60)
	check("approach moves toward target without overshoot", v > 0 and v < 10)
	local far = 0
	for _ = 1, 600 do
		far = CameraMath.approach(far, 10, 12, 1 / 60)
	end
	check("approach converges on target", math.abs(far - 10) < 1e-3)
	check("facing -Z gives zero yaw", math.abs(CameraMath.yawFromLook(0, -1)) < 1e-9)
	check("facing -X gives +90 degrees", math.abs(CameraMath.yawFromLook(-1, 0) - math.pi / 2) < 1e-9)
end

print(`\n{passed} passed, {failed} failed`)
-- selene: allow(undefined_variable) -- `process` is a Lune global, not in Selene's luau std.
if failed > 0 then
	process.exit(1)
end
