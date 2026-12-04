local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Instance = roblox.Instance
local Color3 = roblox.Color3
local Vector3 = roblox.Vector3
local Enum = roblox.Enum

local place = Instance.new("DataModel")
local world = place:GetService("Workspace")
local lighting = place:GetService("Lighting")
lighting.Ambient = Color3.fromRGB(170, 170, 170)
lighting.OutdoorAmbient = lighting.Ambient
lighting.ClockTime = 12
lighting.GlobalShadows = false
place:GetService("Players").CharacterAutoLoads = false
local starter = place:GetService("StarterPlayer")
starter.CameraMode = Enum.CameraMode.Classic
local scripts = Instance.new("StarterPlayerScripts")
scripts.Parent = starter

local function source(class, name, file, parent)
	local script = Instance.new(class)
	script.Name = name
	script.Source = fs.readFile(file)
	script.Parent = parent
end

source("ModuleScript", "ChromaCues", "src/ChromaCues.luau", place:GetService("ReplicatedStorage"))
source("LocalScript", "ChromaCuesClient", "src/ChromaCuesClient.client.luau", scripts)
source("LocalScript", "DemoControls", "demo/demo.client.luau", scripts)

source("LocalScript", "DemoArtwork", "demo/demo-artwork.client.luau", scripts)

local function part(name, color, position, size, parent)
	local item = Instance.new("Part")
	item.Name = name
	item.Color = color
	item.CFrame = roblox.CFrame.new(position)
	item.Size = size
	item.Anchored = true
	item.CanCollide = false
	item.Parent = parent
	return item
end

local function placard(parent, title, height, y)
	local surface = Instance.new("SurfaceGui")
	surface.Name = "Placard"
	surface.Face = Enum.NormalId.Back
	surface.CanvasSize = roblox.Vector2.new(640, 640)
	surface.Parent = parent
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.25
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Size = roblox.UDim2.fromScale(0.94, height)
	label.Position = roblox.UDim2.fromScale(0.03, y)
	label.Text = title
	label.Parent = surface
end

local bays = {
	{ title = "RED / GREEN", colors = { Color3.fromRGB(225, 61, 58), Color3.fromRGB(56, 176, 69) } },
	{ title = "BLUE / PURPLE", colors = { Color3.fromRGB(37, 104, 218), Color3.fromRGB(143, 75, 209) } },
	{ title = "BLUE / GREEN", colors = { Color3.fromRGB(30, 148, 214), Color3.fromRGB(38, 170, 111) } },
}

for index, bay in bays do
	local x = (index - 2) * 5.2
	local backing = part(bay.title, Color3.fromRGB(31, 39, 52), Vector3.new(x, 1.6, 0), Vector3.new(4.9, 7.2, 0.25), world)
	local legend = if index == 1 then "Team pair above · Original below" else "Tagged above · Original below"
	placard(backing, bay.title .. "\n" .. legend, 0.22, 0.05)
	for row = 1, 2 do
		for slot, color in bay.colors do
			local cue = part(if row == 1 then "Tagged" else "Reference", color,
				Vector3.new(x + (slot - 1.5) * 2.12, 3.1 - row * 2, 0.5), Vector3.new(1.42, 1.42, 0.42), backing)
			cue.Material = Enum.Material.SmoothPlastic
			if slot == 1 then
				cue.Shape = Enum.PartType.Ball
				cue.Size = Vector3.new(1.42, 1.42, 1.42)
			end
			if row == 1 then
				if index == 1 then
					cue:SetAttribute("CueRecipe", "team-markers")
					cue:SetAttribute("CueRole", if slot == 1 then "opponent" else "ally")
					cue:SetAttribute("CueColor_opponent", bay.colors[1])
					cue:SetAttribute("CueColor_ally", bay.colors[2])
					cue:SetAttribute("CueBackground", backing.Color)
				end
				cue:AddTag("ChromaCue")
			end
		end
	end
end

local artwork = Instance.new("Folder")
artwork.Name = "SelectiveArtwork"
artwork.Parent = world
for index, kind in { "Image", "Decal", "Texture", "Mesh" } do
	local x = (index - 2.5) * 3.75
	local card = part(kind .. "Card", Color3.fromRGB(31, 39, 52), Vector3.new(x, 6.6, 0), Vector3.new(1.8, 1.8, 0.2), artwork)
	local title = part(kind .. "Title", Color3.fromRGB(31, 39, 52), Vector3.new(x, 8, 0), Vector3.new(3.35, 0.6, 0.2), artwork)
	placard(title, kind, 0.85, 0.075)
	title.Placard.CanvasSize = roblox.Vector2.new(640, 115)
	if kind == "Image" then
		local surface = Instance.new("SurfaceGui")
		surface.Face = Enum.NormalId.Back
		surface.CanvasSize = roblox.Vector2.new(128, 128)
		surface.Parent = card
	end
end

local spawn = Instance.new("SpawnLocation")
spawn.CFrame = roblox.CFrame.new(0, -15, 0)
spawn.Duration = 0
spawn.Anchored = true
spawn.Transparency = 1
spawn.Parent = world

fs.writeFile("ChromaCuesDemo.rbxlx", roblox.serializePlace(place, true))
