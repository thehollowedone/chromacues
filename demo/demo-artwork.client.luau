--!strict
local AssetService = game:GetService("AssetService")
local board = workspace:WaitForChild("SelectiveArtwork")
local swatch = Color3.fromRGB(225, 61, 58)
local size = Vector2.new(64, 64)
local image = AssetService:CreateEditableImage({ Size = size })
if not image then
	warn("The selective artwork demo needs an available EditableImage allocation")
	return
end

local function rectangle(x: number, y: number, width: number, height: number, color: Color3)
	image:DrawRectangle(Vector2.new(x, y), Vector2.new(width, height), color, 0, Enum.ImageCombineType.Overwrite)
end

rectangle(0, 0, 64, 64, Color3.fromRGB(23, 37, 59))
rectangle(5, 5, 54, 54, Color3.fromRGB(44, 161, 190))
rectangle(9, 9, 46, 46, Color3.fromRGB(23, 37, 59))
-- A stepped highlight and shadow, with baked edge blends against a neutral backing.
local backing = Color3.fromRGB(32, 32, 32)
rectangle(12, 12, 40, 20, backing)
rectangle(13, 13, 38, 18, backing:Lerp(swatch, 0.25))
rectangle(14, 14, 36, 16, backing:Lerp(swatch, 0.55))
rectangle(15, 15, 34, 14, swatch)
rectangle(16, 16, 32, 3, swatch:Lerp(Color3.new(1, 1, 1), 0.25))
rectangle(16, 25, 32, 3, swatch:Lerp(Color3.new(), 0.4))
-- The separate red square is deliberately excluded by the seed.
rectangle(43, 43, 7, 7, swatch)
rectangle(15, 36, 34, 3, Color3.fromRGB(249, 205, 104))
rectangle(15, 44, 23, 3, Color3.fromRGB(249, 205, 104))

local content = Content.fromObject(image)
local function mark(target: Instance)
	target:SetAttribute("CueSwatch", swatch)
	target:SetAttribute("CueSwatchSeed", Vector2.new(20, 21))
	target:AddTag("ChromaCue")
end

local imageLabel = Instance.new("ImageLabel")
imageLabel.Name = "SelectiveImage"
imageLabel.Size = UDim2.fromScale(0.9, 0.9)
imageLabel.Position = UDim2.fromScale(0.05, 0.05)
imageLabel.BackgroundTransparency = 1
imageLabel.ImageContent = content
imageLabel.Parent = board.ImageCard.SurfaceGui
mark(imageLabel)

local decal = Instance.new("Decal")
decal.Name = "SelectiveDecal"
decal.Face = Enum.NormalId.Back
decal.ColorMapContent = content
decal.Parent = board.DecalCard
mark(decal)

local texture = Instance.new("Texture")
texture.Name = "SelectiveTexture"
texture.Face = Enum.NormalId.Back
texture.StudsPerTileU = 0.8
texture.StudsPerTileV = 0.8
texture.ColorMapContent = content
texture.Parent = board.TextureCard
mark(texture)

local function createMesh()
	local geometry = AssetService:CreateEditableMesh()
	assert(geometry, "EditableMesh allocation unavailable")
	local points = { Vector3.new(-1, 1, 0), Vector3.new(-1, -1, 0), Vector3.new(1, -1, 0.15), Vector3.new(1, 1, 0.15) }
	local uvs = { Vector2.new(0, 0), Vector2.new(0, 1), Vector2.new(1, 1), Vector2.new(1, 0) }
	local vertices, uvIds = {}, {}
	for index, point in points do
		vertices[index] = geometry:AddVertex(point)
		uvIds[index] = geometry:AddUV(uvs[index])
	end
	local lower = geometry:AddTriangle(vertices[1], vertices[2], vertices[3])
	local upper = geometry:AddTriangle(vertices[1], vertices[3], vertices[4])
	geometry:SetFaceUVs(lower, { uvIds[1], uvIds[2], uvIds[3] })
	geometry:SetFaceUVs(upper, { uvIds[1], uvIds[3], uvIds[4] })
	local mesh = AssetService:CreateMeshPartAsync(Content.fromObject(geometry))
	mesh.Name = "SelectiveMesh"
	mesh.CFrame = board.MeshCard.CFrame * CFrame.new(0, 0, 0.22)
	mesh.Size = Vector3.new(1.65, 1.65, 0.15)
	mesh.Anchored = true
	mesh.CanCollide = false
	mesh.TextureContent = content
	mesh.Parent = board
	mark(mesh)
end

local ok, message = pcall(createMesh)
if not ok then
	warn("The demo mesh could not load: " .. tostring(message))
end
