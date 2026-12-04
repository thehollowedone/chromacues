--!strict
local AssetService = game:GetService("AssetService")
local Selection = game:GetService("Selection")
local CollectionService = game:GetService("CollectionService")
local StarterPlayer = game:GetService("StarterPlayer")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ChangeHistoryService = game:GetService("ChangeHistoryService")

local ChromaCues = require(script:WaitForChild("ChromaCues"))
local toolbar = plugin:CreateToolbar("ChromaCues")
local toggle = toolbar:CreateButton("ChromaCues", "Preview and configure accessible colors for your Roblox experience", "", "ChromaCues")
local info = DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 460, 550, 330, 390)
local widget = plugin:CreateDockWidgetPluginGuiAsync("ChromaCuesTexturePicker", info)
widget.Title = "ChromaCues"

local ink = Color3.fromRGB(234, 239, 247)
local muted = Color3.fromRGB(170, 184, 203)
local scroll = Instance.new("ScrollingFrame")
scroll.Name = "PickerScroll"
scroll.Size = UDim2.new(1, 0, 1, -50)
scroll.BackgroundColor3 = Color3.fromRGB(23, 28, 38)
scroll.BorderSizePixel = 0
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.ScrollBarThickness = 5
scroll.Parent = widget

local root = Instance.new("Frame")
root.BackgroundTransparency = 1
root.Parent = scroll

local minimumPanelHeight = 340
local function resizePanel()
	local height = math.max(minimumPanelHeight, scroll.AbsoluteSize.Y)
	root.Size = UDim2.new(1, -5, 0, height)
	scroll.CanvasSize = UDim2.fromOffset(0, height)
end
scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(resizePanel)
resizePanel()

local function label(parent: Instance, name: string, size: UDim2, position: UDim2): TextLabel
	local item = Instance.new("TextLabel")
	item.Text = name
	item.Size = size
	item.Position = position
	item.BackgroundTransparency = 1
	item.TextColor3 = ink
	item.Font = Enum.Font.GothamMedium
	item.TextSize = 13
	item.Parent = parent
	return item
end

local status = label(root, "", UDim2.new(1, -24, 0, 42), UDim2.fromOffset(12, 5))
status.Name = "Status"
status.TextColor3 = muted
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextWrapped = true

local switch = Instance.new("TextButton")
switch.Name = "SwitchCueType"
switch.Visible = false
switch.Size = UDim2.fromOffset(90, 28)
switch.Position = UDim2.new(1, -102, 0, 12)
switch.TextColor3 = ink
switch.Font = Enum.Font.GothamMedium
switch.TextSize = 12
switch.BackgroundColor3 = Color3.fromRGB(49, 57, 71)
switch.BorderSizePixel = 0
switch.Parent = root

local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, 0, 0, 50)
footer.Position = UDim2.new(0, 0, 1, -50)
footer.BackgroundColor3 = scroll.BackgroundColor3
footer.BorderSizePixel = 0
footer.Parent = widget

local apply = Instance.new("TextButton")
apply.Name = "Apply"
apply.Size = UDim2.new(0.6, -16, 0, 34)
apply.Position = UDim2.fromOffset(12, 8)
apply.Font = Enum.Font.GothamBold
apply.TextSize = 14
apply.Text = "Apply cue"
apply.TextColor3 = ink
apply.BorderSizePixel = 0
apply.Parent = footer

local install = Instance.new("TextButton")
install.Name = "InstallRuntime"
install.Size = UDim2.new(0.4, -16, 0, 34)
install.Position = UDim2.new(0.6, 4, 0, 8)
install.Font = Enum.Font.GothamMedium
install.TextSize = 13
install.Text = "Install runtime"
install.TextColor3 = ink
install.BackgroundColor3 = Color3.fromRGB(49, 57, 71)
install.BorderSizePixel = 0
install.Parent = footer

local starterScripts = StarterPlayer:WaitForChild("StarterPlayerScripts")

local function updateRuntimeAction()
	local module = ReplicatedStorage:FindFirstChild("ChromaCues")
	local client = starterScripts:FindFirstChild("ChromaCuesClient")
	local installed = module ~= nil and module:IsA("ModuleScript")
		and client ~= nil and client:IsA("LocalScript")
	install.Visible = not installed
	apply.Size = if installed then UDim2.new(1, -24, 0, 34) else UDim2.new(0.6, -16, 0, 34)
end

for _, container in { ReplicatedStorage, starterScripts } do
	container.ChildAdded:Connect(updateRuntimeAction)
	container.ChildRemoved:Connect(updateRuntimeAction)
end
updateRuntimeAction()

local function installRuntime()
	local runtime = script:FindFirstChild("ChromaCues")
	local client = script:FindFirstChild("ChromaCuesClient")

	if not runtime or not runtime:IsA("ModuleScript") or not client or not client:IsA("LocalScript") then
		status.Text = "Runtime package or StarterPlayerScripts is missing."
		return
	end
	local currentModule = ReplicatedStorage:FindFirstChild(runtime.Name)
	local currentClient = starterScripts:FindFirstChild(client.Name)
	if (currentModule and not currentModule:IsA("ModuleScript")) or (currentClient and not currentClient:IsA("LocalScript")) then
		status.Text = "Runtime names are already used by other objects."
		return
	end
	if currentModule and currentClient then
		status.Text = "ChromaCues runtime is already installed."
		return
	end
	local record = ChangeHistoryService:TryBeginRecording("ChromaCues.InstallRuntime", "Install ChromaCues runtime")
	if not record then
		status.Text = "Stop the playtest before installing the runtime."
		return
	end
	local ok = pcall(function ()
		if not currentModule then
			runtime:Clone().Parent = ReplicatedStorage
		end
		if not currentClient then
			local installedClient = client:Clone()
			installedClient.Disabled = false
			installedClient.Parent = starterScripts
		end
	end)
	ChangeHistoryService:FinishRecording(record, if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
	updateRuntimeAction()
	status.Text = if ok then "Runtime installed. Use Undo to revert." else "Studio could not install the runtime."
end

install.Activated:Connect(installRuntime)

local gallery = Instance.new("Frame")
gallery.Size = UDim2.new(1, -24, 1, -54)
gallery.Position = UDim2.fromOffset(12, 48)
gallery.BackgroundTransparency = 1
gallery.Parent = root

local originalTitle: TextLabel
local scope = Instance.new("TextButton")
scope.Name = "TextureScope"
scope.Position = UDim2.fromOffset(12, 48)
scope.Size = UDim2.new(1, -24, 0, 28)
scope.TextColor3 = ink
scope.Font = Enum.Font.GothamMedium
scope.TextSize = 13
scope.BackgroundColor3 = Color3.fromRGB(49, 57, 71)
scope.BorderSizePixel = 0
scope.Visible = false
scope.Parent = root

local toolsRow = Instance.new("Frame")
toolsRow.Position = UDim2.fromOffset(12, 81)
toolsRow.Size = UDim2.new(1, -24, 0, 30)
toolsRow.BackgroundTransparency = 1
toolsRow.Visible = false
toolsRow.Parent = root

local function pickerButton(name: string, text: string, x: number, width: number): TextButton
	local button = Instance.new("TextButton")
	button.Name = name
	button.Text = text
	button.Size = UDim2.new(width, -3, 1, 0)
	button.Position = UDim2.fromScale(x, 0)
	button.BackgroundColor3 = scope.BackgroundColor3
	button.TextColor3 = ink
	button.BorderSizePixel = 0
	button.Font = scope.Font
	button.TextSize = 13
	button.Parent = toolsRow
	return button
end

local zoomOut = pickerButton("ZoomOut", "−", 0, 0.14)
local fit = pickerButton("Fit", "1× · Fit", 0.14, 0.30)
local zoomIn = pickerButton("ZoomIn", "+", 0.44, 0.14)
local sampleSize = pickerButton("SampleSize", "Sample: 1×1", 0.58, 0.42)

local comparisonRow = Instance.new("Frame")
comparisonRow.Name = "ComparisonModes"
comparisonRow.BackgroundTransparency = 1
comparisonRow.Size = UDim2.new(1, -24, 0, 28)
comparisonRow.Visible = false
comparisonRow.Parent = root

local function showGallery(top: number)
	comparisonRow.Position = UDim2.fromOffset(12, top)
	comparisonRow.Visible = true
	gallery.Position = UDim2.fromOffset(12, top + 33)
	gallery.Size = UDim2.new(1, -24, 1, -top - 39)
	gallery.Visible = true
end

local modes = { "original", "protan", "deutan", "tritan" }
local cards: { [string]: Frame } = {}
local previews: { [string]: ImageButton } = {}
local gradients: { [string]: UIGradient } = {}
local constraints: { [string]: UIAspectRatioConstraint } = {}
local viewports: { [string]: Frame } = {}
local contrastLabels: { [string]: TextLabel } = {}
for index, mode in modes do
	local card = Instance.new("Frame")
	card.Name = mode .. "Card"
	cards[mode] = card
	card.BackgroundColor3 = Color3.fromRGB(31, 39, 52)
	card.BorderSizePixel = 0
	card.Parent = gallery

	local title = mode:sub(1, 1):upper() .. mode:sub(2)
	local heading = label(card, title, UDim2.new(1, 0, 0, 24), UDim2.new())
	if index == 1 then
		originalTitle = heading
	end
	local viewport = Instance.new("Frame")
	viewport.Position = UDim2.fromOffset(4, 24)
	viewport.Size = UDim2.new(1, -8, 1, -28)
	viewport.ClipsDescendants = true
	viewport.BackgroundTransparency = 1
	viewport.Parent = card
	viewports[mode] = viewport

	local contrast = label(card, "", UDim2.new(1, -8, 0, 20), UDim2.new(0, 4, 1, -22))
	contrast.Name = "Contrast_" .. mode
	contrast.TextSize = 12
	contrast.Visible = false
	contrastLabels[mode] = contrast

	local image = Instance.new("ImageButton")
	image.Name = mode
	image.Size = UDim2.fromScale(1, 1)
	image.AnchorPoint = Vector2.new(0.5, 0.5)
	image.Position = UDim2.fromScale(0.5, 0.5)
	image.AutoButtonColor = false
	image.Active = index == 1
	image.Selectable = false
	image.BackgroundColor3 = Color3.fromRGB(41, 48, 61)
	image.BorderSizePixel = 0
	image.Parent = viewport
	previews[mode] = image

	local gradient = Instance.new("UIGradient")
	gradient.Enabled = false
	gradient.Parent = image
	gradients[mode] = gradient

	local aspect = Instance.new("UIAspectRatioConstraint")
	aspect.Parent = image
	constraints[mode] = aspect
end

local compareMode = "all"
local tabs: { [string]: TextButton } = {}

local function layoutGallery()
	local size = gallery.AbsoluteSize
	local columns = 2
	local rows = 2
	if compareMode ~= "all" then
		local ratio = constraints.original.AspectRatio
		local captionHeight = if contrastLabels.original.Visible or contrastLabels[compareMode].Visible then 48 else 28
		local sideBySide = math.min((size.X - 4) / 2 - 8, (size.Y - captionHeight) * ratio)
		local stacked = math.min(size.X - 8, ((size.Y - 4) / 2 - captionHeight) * ratio)
		if sideBySide >= stacked then
			rows = 1
		else
			columns = 1
		end
	end

	local slot = 0
	for _, mode in modes do
		local card = cards[mode]
		card.Visible = compareMode == "all" or mode == "original" or mode == compareMode
		if card.Visible then
			local column = slot % columns
			local row = math.floor(slot / columns)
			card.Size = UDim2.new(1 / columns, if columns == 2 then -2 else 0, 1 / rows, if rows == 2 then -2 else 0)
			card.Position = UDim2.new(column / columns, 2 * column, row / rows, 2 * row)
			slot += 1
		end
	end
end

for index, mode in { "all", "protan", "deutan", "tritan" } do
	local name = mode:sub(1, 1):upper() .. mode:sub(2)
	local tab = pickerButton("Compare" .. name, name, (index - 1) / 4, 1 / 4)
	tab.Parent = comparisonRow
	tabs[mode] = tab
	local indicator = Instance.new("Frame")
	indicator.Name = "Selected"
	indicator.Size = UDim2.new(1, 0, 0, 3)
	indicator.Position = UDim2.new(0, 0, 1, -3)
	indicator.BackgroundColor3 = ink
	indicator.BorderSizePixel = 0
	indicator.Visible = mode == compareMode
	indicator.Parent = tab
	tab.Activated:Connect(function ()
		compareMode = mode
		for key, button in tabs do
			local selected = button:FindFirstChild("Selected") :: Frame
			selected.Visible = key == mode
		end
		layoutGallery()
	end)
end
gallery:GetPropertyChangedSignal("AbsoluteSize"):Connect(layoutGallery)
constraints.original:GetPropertyChangedSignal("AspectRatio"):Connect(layoutGallery)
for _, caption in contrastLabels do
	caption:GetPropertyChangedSignal("Visible"):Connect(layoutGallery)
end
layoutGallery()

local original = previews.original
local cursor = Instance.new("Frame")
cursor.Name = "PickedPixel"
cursor.Size = UDim2.fromOffset(10, 10)
cursor.AnchorPoint = Vector2.new(0.5, 0.5)
cursor.BackgroundTransparency = 1
cursor.Visible = false
cursor.Parent = original
local stroke = Instance.new("UIStroke")
stroke.Color = Color3.new(1, 1, 1)
stroke.Thickness = 2
stroke.Parent = cursor

local footprint = Instance.new("Frame")
footprint.Name = "SampleFootprint"
footprint.BackgroundTransparency = 1
footprint.BorderSizePixel = 0
footprint.Visible = false
footprint.Parent = original
local footprintStroke = Instance.new("UIStroke")
footprintStroke.Color = Color3.new(1, 1, 1)
footprintStroke.Thickness = 1
footprintStroke.Parent = footprint
local sizes = { 1, 3, 5, 9 }
local sizeIndex = 1
local lastClick: Vector2? = nil

local target: Instance? = nil
local property: string? = nil
local content: Content? = nil
local image: EditableImage? = nil
local owned = false
local source: Color3? = nil
local seed: Vector2? = nil
local allRegions = false
local variants: { [string]: EditableImage } = {}
local connections: { RBXScriptConnection } = {}
local revision = 0
local applying = false
local preferTint: boolean? = nil

local zoom = 1
local center = Vector2.new(0.5, 0.5)
local dragStart: Vector2? = nil
local dragCenter = center
local dragged = false

local function layoutZoom()
	for mode, preview in previews do
		local size = viewports[mode].AbsoluteSize
		local ratio = constraints[mode].AspectRatio
		local width = math.min(size.X, size.Y * ratio) * zoom
		local height = width / ratio
		local maxX = math.max(0, width - size.X) / 2
		local maxY = math.max(0, height - size.Y) / 2
		local x = math.clamp((0.5 - center.X) * width, -maxX, maxX)
		local y = math.clamp((0.5 - center.Y) * height, -maxY, maxY)
		preview.Size = UDim2.fromScale(zoom, zoom)
		preview.Position = UDim2.new(0.5, x, 0.5, y)
		preview.ResampleMode = if zoom > 1 then Enum.ResamplerMode.Pixelated else Enum.ResamplerMode.Default
	end
	fit.Text = tostring(zoom) .. "× · Fit"
	zoomIn.Active = zoom < 16
	zoomOut.Active = zoom > 1
	for _, button in { zoomIn, zoomOut } do
		button.AutoButtonColor = button.Active
		button.TextColor3 = if button.Active then ink else muted
	end
	originalTitle.Text = if zoom > 1 then "Original · drag to pan" else "Original · click a pixel"
end

local function setZoom(value: number)
	if not image then
		return
	end
	if zoom == 1 and seed then
		center = (seed + Vector2.new(0.5, 0.5)) / image.Size
	end
	zoom = math.clamp(value, 1, 16)
	if zoom == 1 then
		center = Vector2.new(0.5, 0.5)
	end
	layoutZoom()
end

zoomIn.Activated:Connect(function ()
	setZoom(zoom * 2)
end)
zoomOut.Activated:Connect(function ()
	setZoom(zoom / 2)
end)
fit.Activated:Connect(function ()
	setZoom(1)
end)
for _, viewport in viewports do
	viewport:GetPropertyChangedSignal("AbsoluteSize"):Connect(function ()
		if image then
			layoutZoom()
		end
	end)
end

original.MouseButton1Down:Connect(function ()
	dragged = false
	if zoom == 1 then
		return
	end
	dragStart = widget:GetRelativeMousePosition()
	local viewport = viewports.original
	dragCenter = (viewport.AbsolutePosition + viewport.AbsoluteSize / 2 - original.AbsolutePosition) / original.AbsoluteSize
end)
original.MouseButton1Up:Connect(function ()
	dragStart = nil
end)
original.MouseLeave:Connect(function ()
	dragStart = nil
end)
original.MouseMoved:Connect(function ()
	if not dragStart or not image then
		return
	end
	local delta = widget:GetRelativeMousePosition() - dragStart
	if not dragged and delta.Magnitude < 4 then
		return
	end
	dragged = true
	local position = dragCenter - delta / original.AbsoluteSize
	local half = viewports.original.AbsoluteSize / original.AbsoluteSize / 2
	local x = math.min(0.5, half.X)
	local y = math.min(0.5, half.Y)
	center = Vector2.new(math.clamp(position.X, x, 1 - x), math.clamp(position.Y, y, 1 - y))
	layoutZoom()
end)

local function canApply(enabled: boolean)
	apply.Active = enabled
	apply.AutoButtonColor = enabled
	apply.BackgroundColor3 = if enabled then Color3.fromRGB(39, 112, 170) else Color3.fromRGB(49, 57, 71)
end

local function showContrast(mode: string, color: Color3?, background: unknown)
	local caption = contrastLabels[mode]
	local viewport = viewports[mode]
	if color and typeof(background) == "Color3" then
		local ratio = ChromaCues.contrastRatio(color, background)
		local meetsTarget = ratio >= 4.5
		local displayRatio = if ratio >= 4.495 and not meetsTarget then "<4.50" else string.format("%.2f", ratio)
		caption.Text = displayRatio .. ":1 · " .. (if meetsTarget then "Meets 4.5" else "Below 4.5")
		caption.Visible = true
		viewport.Size = UDim2.new(1, -8, 1, -48)
	else
		caption.Text = ""
		caption.Visible = false
		viewport.Size = UDim2.new(1, -8, 1, -28)
	end
end

local function clear()
	lastClick = nil
	footprint.Visible = false
	revision += 1
	zoom = 1
	center = Vector2.new(0.5, 0.5)
	dragStart = nil
	dragged = false
	toolsRow.Visible = false
	minimumPanelHeight = 340
	resizePanel()
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
	for mode, preview in previews do
		preview.Size = UDim2.fromScale(1, 1)
		preview.Position = UDim2.fromScale(0.5, 0.5)
		preview.ResampleMode = Enum.ResamplerMode.Default
		preview.ImageContent = Content.none
		preview.BackgroundColor3 = Color3.fromRGB(41, 48, 61)
		gradients[mode].Enabled = false
		showContrast(mode, nil, nil)
	end
	for _, variant in variants do
		variant:Destroy()
	end
	table.clear(variants)
	if image and owned then
		image:Destroy()
	end
	target, property, content, image, source, seed = nil, nil, nil, nil, nil, nil
	owned = false
	allRegions = false
	scope.Visible = false
	comparisonRow.Visible = false
	gallery.Visible = false
	cursor.Visible = false
	originalTitle.Text = "Original"
	switch.Visible = false
	status.Size = UDim2.new(1, -24, 0, 42)
	apply.Text = "Apply cue"
	canApply(false)
end

local function replacementFor(object: Instance, mode: string, color: Color3): Color3
	local pin = object:GetAttribute("CueOverride_" .. mode)
	if typeof(pin) == "Color3" then
		return pin
	end
	local id = object:GetAttribute("CueRecipe")
	local role = object:GetAttribute("CueRole")
	local value = object:GetAttribute("CueBackground")
	local background = if typeof(value) == "Color3" then value else nil
	if typeof(id) == "string" and typeof(role) == "string" then
		local recipe = ChromaCues.recipes[id]
		if recipe and recipe.states[role] then
			local originals = {}
			for stateRole in recipe.states do
				local authored = object:GetAttribute("CueColor_" .. stateRole:gsub("-", "_"))
				if typeof(authored) == "Color3" then
					originals[stateRole] = authored
				end
			end
			local colors = ChromaCues.matchPalette(recipe, background, { mode = mode, originals = originals })
			if colors then
				return colors[role]
			elseif background then
				return ChromaCues.chooseColor({ Color3.new(), Color3.new(1, 1, 1) }, background) or color
			end
		end
	end
	return ChromaCues.adaptColor(color, mode, background)
end

local function showTint(object: Instance, field: string)
	local authored = (object :: any)[field] :: Color3 | ColorSequence | Vector3
	local background = object:GetAttribute("CueBackground")
	for _, mode in modes do
		local preview = previews[mode]
		local gradient = gradients[mode]
		local value = if mode == "original" then authored else ChromaCues.mapAppearance(authored, function (color)
			return replacementFor(object, mode, color)
		end)

		constraints[mode].AspectRatio = 1
		if typeof(value) == "ColorSequence" then
			preview.BackgroundColor3 = Color3.new(1, 1, 1)
			gradient.Color = value
			gradient.Enabled = true
		elseif typeof(value) == "Vector3" then
			preview.BackgroundColor3 = Color3.new(math.clamp(value.X, 0, 1), math.clamp(value.Y, 0, 1), math.clamp(value.Z, 0, 1))
		else
			preview.BackgroundColor3 = value
		end
		showContrast(mode, if typeof(value) == "ColorSequence" then nil else preview.BackgroundColor3, background)
	end
	local hasSwatch = object:GetAttribute("CueSwatch") ~= nil
	local alreadyTagged = object:HasTag("ChromaCue") and not hasSwatch
	status.Text = object.Name .. " · " .. field .. (if alreadyTagged then " · Cue enabled" else " · Ready to adapt")
	apply.Text = if hasSwatch then "Replace pixel cue with tint" elseif alreadyTagged then "Cue enabled" else "Enable cue"
	canApply(not alreadyTagged)
end

local function updateScope()
	scope.Text = if allRegions then "Scope: All matching regions" else "Scope: One connected region"
end

local function showSample(color: Color3, pixel: Vector2?)
	local object, asset = target, image
	if not object or not asset then
		return
	end
	canApply(false)
	seed, source = pixel, color
	local activeSeed = if allRegions then nil else pixel
	local hasScope = allRegions or activeSeed ~= nil
	local background = object:GetAttribute("CueBackground")
	showContrast("original", color, background)
	cursor.Visible = pixel ~= nil
	if pixel then
		cursor.Position = UDim2.fromScale((pixel.X + 0.5) / asset.Size.X, (pixel.Y + 0.5) / asset.Size.Y)
	end
	updateScope()
	local missing = false
	local originalContent = Content.fromObject(asset)
	for _, mode in modes do
		if mode == "original" then
			continue
		end
		local preview = previews[mode]
		preview.ImageContent = originalContent
		if variants[mode] then
			variants[mode]:Destroy()
			variants[mode] = nil
		end
		local replacement = replacementFor(object, mode, color)
		local displayedColor = if hasScope then replacement else nil
		if replacement ~= color and hasScope then
			local variant = ChromaCues.recolorImage(originalContent, color, replacement, activeSeed)
			if variant then
				preview.ImageContent = Content.fromObject(variant)
				variants[mode] = variant
			else
				missing = true
				displayedColor = nil
			end
		end
		showContrast(mode, displayedColor, background)
	end
	if not hasScope then
		status.Text = "Click a pixel in Original to select one connected region."
		return
	end
	local sampled = if pixel then string.format(" · pixel (%d, %d)", pixel.X, pixel.Y) else ""
	status.Text = "#" .. color:ToHex():upper() .. sampled .. (if missing then " · Some previews unavailable" else "")
	canApply(not missing)
end

local function showSavedSample(): boolean
	local object, asset = target, image
	if not object or not asset then
		return false
	end
	local savedColor = object:GetAttribute("CueSwatch")
	local savedSeed = object:GetAttribute("CueSwatchSeed")
	if typeof(savedColor) ~= "Color3" then
		return false
	end
	if savedSeed == nil then
		allRegions = true
		showSample(savedColor, nil)
		return true
	end
	if typeof(savedSeed) ~= "Vector2" then
		status.Text = "Saved pixel must be a Vector2. Click a new pixel in Original."
		return true
	end
	if savedSeed.X < 0 or savedSeed.X >= asset.Size.X or savedSeed.Y < 0 or savedSeed.Y >= asset.Size.Y then
		status.Text = "Saved pixel is outside this texture. Click a new cue in Original."
		return true
	end
	showSample(savedColor, Vector2.new(math.floor(savedSeed.X), math.floor(savedSeed.Y)))
	return true
end

local function cueProperty(object: Instance, imageField: string): string
	local tint = ChromaCues.colorProperty(object)
	if not tint then
		return imageField
	end
	if preferTint ~= nil then
		return if preferTint then tint else imageField
	end
	if typeof(object:GetAttribute("CueSwatch")) == "Color3" then
		return imageField
	end

	local color = (object :: any)[tint]
	local authoredTint = if typeof(color) == "Vector3" then color.X ~= color.Y or color.Y ~= color.Z
		else typeof(color) == "Color3" and (color.R ~= color.G or color.G ~= color.B)
	if authoredTint or object:HasTag("ChromaCue") then
		return tint
	end
	return imageField
end

local function resolveSelection(): (Instance?, string?, string?)
	local selected = Selection:Get()
	if #selected ~= 1 then
		return nil, nil, "Select one object in the viewport or Explorer."
	end

	local object = selected[1]
	if object:IsA("MeshPart") then
		local appearance = object:FindFirstChildOfClass("SurfaceAppearance")
		if appearance then
			return appearance, "Color", nil
		end
	end
	local field = ChromaCues.imageProperty(object)
	if field and not object:IsA("BasePart") and (object :: any)[field] ~= Content.none then
		return object, cueProperty(object, field), nil
	end

	local target, property
	local function consider(candidate: Instance): boolean
		local key = ChromaCues.imageProperty(candidate)
		if not key or (candidate :: any)[key] == Content.none then
			return true
		end
		if target then
			return false
		end
		target, property = candidate, key
		return true
	end
	consider(object)
	for _, child in object:GetChildren() do
		if not consider(child) then
			return nil, nil, "Several textures found. Select the intended image, decal, texture, or mesh in Explorer."
		end
	end
	if target and property then
		return target, cueProperty(target, property), nil
	end
	-- Prefer a concrete texture, then fall back to the selected object's exposed tint.
	local tint = ChromaCues.colorProperty(object)
	if tint then
		return object, tint, nil
	end
	return nil, nil, "Select a supported color, gradient, or textured object."
end

local function refresh()
	clear()
	if not widget.Enabled then
		return
	end
	local object, field, message = resolveSelection()
	if not object or not field then
		status.Text = message or "Select a supported object."
		return
	end
	target, property = object, field
	local tint = ChromaCues.colorProperty(object)
	local imageField = ChromaCues.imageProperty(object)
	if tint and imageField and (object :: any)[imageField] ~= Content.none then
		switch.Text = if field == tint then "Pick pixels" else "Use tint"
		switch.Visible = true
		status.Size = UDim2.new(1, -120, 0, 42)
	end
	if field == tint then
		if imageField then
			table.insert(connections, object:GetPropertyChangedSignal(imageField):Connect(refresh))
		end
		showGallery(48)
		table.insert(connections, object:GetPropertyChangedSignal(field):Connect(function ()
			showTint(object, field)
		end))
		table.insert(connections, object.AttributeChanged:Connect(function (name)
			if name == "CueSwatch" and preferTint == nil and imageField and (object :: any)[imageField] ~= Content.none then
				refresh()
			elseif name:sub(1, 3) == "Cue" then
				showTint(object, field)
			end
		end))
		showTint(object, field)
		return
	end
	originalTitle.Text = "Original · click a pixel"
	table.insert(connections, object:GetPropertyChangedSignal(field):Connect(refresh))
	table.insert(connections, object.AttributeChanged:Connect(function (name)
		if applying then
			return
		end
		if name == "CueSwatch" or name == "CueSwatchSeed" then
			if object:GetAttribute("CueSwatch") ~= source or object:GetAttribute("CueSwatchSeed") ~= (if allRegions then nil else seed) then
				refresh()
			end
		elseif name:sub(1, 3) == "Cue" then
			local picked, point = source, seed
			if picked then
				showSample(picked, point)
			end
		end
	end))
	local selected = (object :: any)[field] :: Content
	content = selected
	if selected == Content.none then
		status.Text = "The selected object has no source texture."
		return
	end
	status.Text = "Loading " .. object.Name .. "…"
	local request = revision
	task.defer(function ()
		local ok, loaded, owns = pcall(function ()
			local existing = selected.Object
			if typeof(existing) == "Instance" and existing:IsA("EditableImage") then
				return existing, false
			end
			return AssetService:CreateEditableImageAsync(selected), true
		end)
		if request ~= revision then
			if ok and loaded and owns then
				loaded:Destroy()
			end
			return
		end
		if not ok or not loaded then
			status.Text = "Texture unavailable. Check image permissions and Studio memory."
			return
		end
		image, owned = loaded, owns
		scope.Visible = true
		updateScope()
		toolsRow.Visible = true
		minimumPanelHeight = 333
		resizePanel()
		showGallery(116)
		for mode, preview in previews do
			constraints[mode].AspectRatio = loaded.Size.X / loaded.Size.Y
			preview.ImageContent = Content.fromObject(loaded)
		end
		layoutZoom()
		if not showSavedSample() then
			status.Text = object.Name .. " · click the cue in Original."
		end
	end)
end

local function pointerPixel(asset: EditableImage): Vector2?
	local mouse = widget:GetRelativeMousePosition()
	local viewport = viewports.original
	local localPoint = mouse - viewport.AbsolutePosition
	if localPoint.X < 0 or localPoint.Y < 0 or localPoint.X >= viewport.AbsoluteSize.X or localPoint.Y >= viewport.AbsoluteSize.Y then
		return nil
	end
	local point = mouse - original.AbsolutePosition
	local frame = original.AbsoluteSize
	if point.X < 0 or point.Y < 0 or point.X >= frame.X or point.Y >= frame.Y then
		return nil
	end
	return Vector2.new(math.floor(point.X * asset.Size.X / frame.X), math.floor(point.Y * asset.Size.Y / frame.Y))
end

local function updateFootprint()
	local asset = image
	local pixel = if asset then pointerPixel(asset) else nil
	footprint.Visible = asset ~= nil and pixel ~= nil
	if not asset or not pixel then
		return
	end
	local radius = math.floor(sizes[sizeIndex] / 2)
	local size = asset.Size
	local left, top = math.max(0, pixel.X - radius), math.max(0, pixel.Y - radius)
	footprint.Position = UDim2.fromScale(left / size.X, top / size.Y)
	footprint.Size = UDim2.fromScale((math.min(size.X, pixel.X + radius + 1) - left) / size.X,
		(math.min(size.Y, pixel.Y + radius + 1) - top) / size.Y)
end

local function sampleAt(asset: EditableImage, pixel: Vector2)
	lastClick = pixel
	local color, representative = ChromaCues.sampleSwatch(asset, pixel, sizes[sizeIndex])
	if color and representative then
		showSample(color, representative)
	else
		source, seed = nil, nil
		cursor.Visible = false
		for mode, preview in previews do
			preview.ImageContent = Content.fromObject(asset)
			showContrast(mode, nil, nil)
		end
		for _, variant in variants do
			variant:Destroy()
		end
		table.clear(variants)
		canApply(false)
		status.Text = "This sample is transparent. Click a visible area or increase the sample size."
	end
end

original.MouseMoved:Connect(updateFootprint)
original.MouseLeave:Connect(function ()
	footprint.Visible = false
end)
sampleSize.Activated:Connect(function ()
	sizeIndex = sizeIndex % #sizes + 1
	local width = sizes[sizeIndex]
	sampleSize.Text = string.format("Sample: %d×%d", width, width)
	updateFootprint()
	if image and lastClick then
		sampleAt(image, lastClick)
	end
end)

original.MouseButton1Click:Connect(function ()
	if dragged then
		return
	end
	local asset = image
	if not asset then
		return
	end
	local pixel = pointerPixel(asset)
	if pixel then
		sampleAt(asset, pixel)
	end
end)

scope.Activated:Connect(function ()
	if not image then
		return
	end
	allRegions = not allRegions
	updateScope()
	if source then
		showSample(source, seed)
	end
end)

apply.Activated:Connect(function ()
	local object, field, swatch, point = target, property, source, seed
	if not apply.Active or not object or not field then
		return
	end
	local tint = field == ChromaCues.colorProperty(object)
	if not tint and (not swatch or (not allRegions and not point)) then
		return
	end
	local selected, selectedProperty = resolveSelection()
	if selected ~= object or selectedProperty ~= field or (not tint and (object :: any)[field] ~= content) then
		refresh()
		return
	end
	local record = ChangeHistoryService:TryBeginRecording("ChromaCues.ApplyCue", "Apply ChromaCues cue")
	if not record then
		status.Text = "Studio cannot record an edit right now. Stop the playtest and try again."
		return
	end
	applying = true
	local ok = pcall(function ()
		object:SetAttribute("CueSwatch", swatch)
		object:SetAttribute("CueSwatchSeed", if allRegions then nil else point)
		object:AddTag("ChromaCue")
	end)
	ChangeHistoryService:FinishRecording(record, if ok then Enum.FinishRecordingOperation.Commit else Enum.FinishRecordingOperation.Cancel)
	applying = false
	if tint then
		showTint(object, field)
	end
	status.Text = if ok then "Applied to " .. object.Name .. ". Use Undo to revert." else "Studio could not apply the cue."
end)

toggle.Click:Connect(function ()
	widget.Enabled = not widget.Enabled
end)
widget:GetPropertyChangedSignal("Enabled"):Connect(function ()
	toggle:SetActive(widget.Enabled)
	refresh()
end)
switch.Activated:Connect(function ()
	local object = target
	preferTint = object ~= nil and property ~= ChromaCues.colorProperty(object)
	refresh()
end)
Selection.SelectionChanged:Connect(function ()
	preferTint = nil
	refresh()
end)
for _, signal in {
	CollectionService:GetInstanceAddedSignal("ChromaCue"),
	CollectionService:GetInstanceRemovedSignal("ChromaCue"),
} do
	signal:Connect(function (object)
		local field = property
		if object == target and field and field == ChromaCues.colorProperty(object) then
			showTint(object, field)
		end
	end)
end
plugin.Unloading:Connect(clear)
toggle:SetActive(widget.Enabled)
refresh()
