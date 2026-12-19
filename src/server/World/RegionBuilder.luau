--!strict
-- Builds the Zagros Region 01 greybox into Workspace on the server.
-- All geometry comes from Shared/World/Layout, so the same data is tested under Lune.
-- Each server start rebuilds the region, so the result is never saved into the place file.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Layout = require(Shared.World.Layout)

local COLORS: { [string]: Color3 } = {
	house = Color3.fromRGB(176, 150, 122),
	hq_building = Color3.fromRGB(96, 106, 90),
	hq_tower = Color3.fromRGB(80, 84, 78),
	target = Color3.fromRGB(190, 70, 60),
	outpost_tower = Color3.fromRGB(110, 96, 80),
	sandbag = Color3.fromRGB(150, 138, 110),
	tree_trunk = Color3.fromRGB(94, 66, 44),
	tree_canopy = Color3.fromRGB(64, 100, 56),
}

local ROAD_COLOR = Color3.fromRGB(120, 110, 96)

local RegionBuilder = {}

local function makePart(
	parent: Instance,
	name: string,
	x: number,
	y: number,
	z: number,
	w: number,
	h: number,
	d: number,
	color: Color3,
	material: Enum.Material
): Part
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = Vector3.new(w, h, d)
	p.Position = Vector3.new(x, y + h / 2, z)
	p.Color = color
	p.Material = material
	p.Parent = parent
	return p
end

function RegionBuilder.build(): Model
	local old = Workspace:FindFirstChild("Zagros01")
	if old then
		old:Destroy()
	end

	local root = Instance.new("Model")
	root.Name = "Zagros01"
	root.Parent = Workspace

	local span = Layout.BOUNDS * 2
	makePart(root, "Ground", 0, -2, 0, span, 2, span, Color3.fromRGB(120, 130, 90), Enum.Material.Grass)

	for _, box in Layout.boxes() do
		local color = COLORS[box.kind] or Color3.fromRGB(200, 200, 200)
		local material = Enum.Material.Plastic
		if box.kind == "tree_canopy" then
			material = Enum.Material.Grass
		end
		makePart(root, box.kind, box.x, box.y, box.z, box.w, box.h, box.d, color, material)
	end

	for _, road in Layout.roads do
		local a = Layout.zone(road.a) :: Layout.Zone
		local b = Layout.zone(road.b) :: Layout.Zone
		local dx = b.x - a.x
		local dz = b.z - a.z
		local length = math.sqrt(dx * dx + dz * dz)
		local part = makePart(
			root,
			"Road_" .. road.a .. "_" .. road.b,
			0,
			0,
			0,
			Layout.ROAD_WIDTH,
			0.2,
			length,
			ROAD_COLOR,
			Enum.Material.Concrete
		)
		part.CFrame = CFrame.lookAt(Vector3.new((a.x + b.x) / 2, 0.1, (a.z + b.z) / 2), Vector3.new(b.x, 0.1, b.z))
	end

	local spawn = Layout.zone("Spawn") :: Layout.Zone
	local spawnLocation = Instance.new("SpawnLocation")
	spawnLocation.Name = "ZagrosSpawn"
	spawnLocation.Anchored = true
	spawnLocation.Neutral = true
	spawnLocation.Size = Vector3.new(12, 1, 12)
	spawnLocation.Position = Vector3.new(spawn.x, 0.5, spawn.z)
	spawnLocation.Parent = root

	return root
end

return RegionBuilder
