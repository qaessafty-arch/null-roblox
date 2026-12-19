--!strict
-- Zagros Region 01: greybox layout as pure data and generators.
-- No Roblox services and no script-relative requires, so Lune can test it.
-- Units are studs. The region spans -BOUNDS..BOUNDS on X and Z; Y is up.

export type Zone = { name: string, kind: string, x: number, z: number, w: number, d: number }
export type Road = { a: string, b: string }
export type Box = { kind: string, x: number, y: number, z: number, w: number, h: number, d: number }
export type Point = { x: number, z: number }

local Layout = {}

Layout.BOUNDS = 200
Layout.ROAD_WIDTH = 8
Layout.TREE_COUNT = 24
Layout.TREE_MIN_SPACING = 8
Layout.TREE_SEED = 20260419

Layout.zones = {
	{ name = "Spawn", kind = "spawn", x = 0, z = -160, w = 24, d = 24 },
	{ name = "Crossroads", kind = "junction", x = 0, z = 0, w = 12, d = 12 },
	{ name = "Village", kind = "village", x = -90, z = 0, w = 70, d = 70 },
	{ name = "HQ", kind = "hq", x = 90, z = 0, w = 76, d = 56 },
	{ name = "Training", kind = "training", x = 90, z = 110, w = 70, d = 44 },
	{ name = "Outpost", kind = "outpost", x = 0, z = 130, w = 44, d = 44 },
	{ name = "Forest", kind = "forest", x = -120, z = 120, w = 90, d = 80 },
} :: { Zone }

Layout.roads = {
	{ a = "Spawn", b = "Crossroads" },
	{ a = "Crossroads", b = "Village" },
	{ a = "Crossroads", b = "HQ" },
	{ a = "Crossroads", b = "Outpost" },
	{ a = "HQ", b = "Training" },
	{ a = "Village", b = "Forest" },
} :: { Road }

function Layout.zone(name: string): Zone?
	for _, z in Layout.zones do
		if z.name == name then
			return z
		end
	end
	return nil
end

local function requireZone(name: string): Zone
	local z = Layout.zone(name)
	assert(z ~= nil, "missing zone " .. name)
	return z :: Zone
end

local function houses(): { Box }
	local v = requireZone("Village")
	local out: { Box } = {}
	for _, rz in { -15, 15 } do
		for _, cx in { -20, 0, 20 } do
			table.insert(out, { kind = "house", x = v.x + cx, y = 0, z = v.z + rz, w = 14, h = 9, d = 12 })
		end
	end
	return out
end

local function headquarters(): { Box }
	local hq = requireZone("HQ")
	return {
		{ kind = "hq_building", x = hq.x, y = 0, z = hq.z, w = 30, h = 12, d = 20 },
		{ kind = "hq_tower", x = hq.x - 30, y = 0, z = hq.z - 22, w = 6, h = 20, d = 6 },
		{ kind = "hq_tower", x = hq.x + 30, y = 0, z = hq.z + 22, w = 6, h = 20, d = 6 },
	}
end

local function training(): { Box }
	local t = requireZone("Training")
	local out: { Box } = {}
	for _, cx in { -20, 0, 20 } do
		table.insert(out, { kind = "target", x = t.x + cx, y = 0, z = t.z - 10, w = 4, h = 6, d = 2 })
	end
	return out
end

local function outpost(): { Box }
	local o = requireZone("Outpost")
	return {
		{ kind = "outpost_tower", x = o.x, y = 0, z = o.z, w = 8, h = 20, d = 8 },
		{ kind = "sandbag", x = o.x, y = 0, z = o.z - 18, w = 20, h = 3, d = 2 },
		{ kind = "sandbag", x = o.x, y = 0, z = o.z + 18, w = 20, h = 3, d = 2 },
		{ kind = "sandbag", x = o.x - 18, y = 0, z = o.z, w = 2, h = 3, d = 20 },
		{ kind = "sandbag", x = o.x + 18, y = 0, z = o.z, w = 2, h = 3, d = 20 },
	}
end

-- Deterministic Park-Miller generator. Products stay below 2^53, so results are exact.
local function nextRandom(state: number): (number, number)
	local s = (state * 16807) % 2147483647
	return s, s / 2147483647
end

function Layout.treePositions(): { Point }
	local f = requireZone("Forest")
	local out: { Point } = {}
	local s = Layout.TREE_SEED
	local attempts = 0
	while #out < Layout.TREE_COUNT and attempts < 2000 do
		attempts += 1
		local r1 = 0
		local r2 = 0
		s, r1 = nextRandom(s)
		s, r2 = nextRandom(s)
		local x = f.x + (r1 - 0.5) * (f.w - 10)
		local z = f.z + (r2 - 0.5) * (f.d - 10)
		local ok = true
		for _, p in out do
			if (p.x - x) ^ 2 + (p.z - z) ^ 2 < Layout.TREE_MIN_SPACING ^ 2 then
				ok = false
				break
			end
		end
		if ok then
			table.insert(out, { x = x, z = z })
		end
	end
	return out
end

local function trees(): { Box }
	local out: { Box } = {}
	for _, p in Layout.treePositions() do
		table.insert(out, { kind = "tree_trunk", x = p.x, y = 0, z = p.z, w = 2, h = 10, d = 2 })
		table.insert(out, { kind = "tree_canopy", x = p.x, y = 10, z = p.z, w = 8, h = 6, d = 8 })
	end
	return out
end

-- Every structure in the region, ready for the builder.
function Layout.boxes(): { Box }
	local all: { Box } = {}
	for _, group in { houses(), headquarters(), training(), outpost(), trees() } do
		for _, b in group do
			table.insert(all, b)
		end
	end
	return all
end

return Layout
