--!strict
-- Install in StarterPlayerScripts.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local ChromaCues = require(ReplicatedStorage:WaitForChild("ChromaCues"))
local tag = "ChromaCue"

type Binding = { repaint: () -> (), disconnect: () -> () }
local bindings: { [Instance]: Binding } = {}

local function recipeColor(target: Instance, mode: string): Color3?
	local id = target:GetAttribute("CueRecipe")
	local role = target:GetAttribute("CueRole")
	local value = target:GetAttribute("CueBackground")
	local background = if typeof(value) == "Color3" then value else nil
	if typeof(id) ~= "string" or typeof(role) ~= "string" then
		return nil
	end
	local recipe = ChromaCues.recipes[id]
	if not recipe or not recipe.states[role] then
		return nil
	end

	local overrides = {}
	local originals = {}
	for stateRole in recipe.states do
		local suffix = stateRole:gsub("-", "_")
		local original = target:GetAttribute("CueColor_" .. suffix)
		if typeof(original) == "Color3" then
			originals[stateRole] = original
		end
		local key = ("ChromaColor_" .. mode .. "_" .. id .. "_" .. stateRole):gsub("-", "_")
		local color = player:GetAttribute(key)
		if typeof(color) == "Color3" then
			overrides[stateRole] = color
		end
	end
	local colors = ChromaCues.matchPalette(recipe, background, { mode = mode, overrides = overrides, originals = originals })
	if colors then
		return colors[role]
	end
	return if background then ChromaCues.chooseColor({ Color3.new(), Color3.new(1, 1, 1) }, background) else nil
end

local function bind(target: Instance)
	local property = ChromaCues.colorProperty(target)
	if not property or bindings[target] then
		return
	end
	local object = target :: any
	local authored = object[property]
	local displayed = authored
	local writing = false

	local function write(value)
		if object[property] == value then
			displayed = value
			return
		end
		writing = true
		object[property] = value
		displayed = object[property]
		writing = false
	end

	local function readAuthored()
		local current = object[property]
		if current ~= displayed then
			authored = current
			displayed = current
		end
	end

	local imageProperty = ChromaCues.imageProperty(target)
	local originalImage = if imageProperty then object[imageProperty] else nil
	local shownImage = originalImage
	local generated: EditableImage? = nil
	local pending = false
	local revision = 0
	local wantedSource: Color3? = nil
	local wantedColor: Color3? = nil
	local wantedSeed: Vector2? = nil

	local function updateImage(source: Color3?, replacement: Color3?, seed: Vector2?)
		if not imageProperty then
			return
		end
		local current = object[imageProperty]
		local changedImage = current ~= shownImage
		if changedImage then
			originalImage = current
			shownImage = current
		end
		if not changedImage and source == wantedSource and replacement == wantedColor and seed == wantedSeed then
			return
		end
		wantedSource, wantedColor, wantedSeed = source, replacement, seed
		revision += 1

		-- Release our old copy only after removing it from the renderer.
		if object[imageProperty] ~= originalImage then
			shownImage = originalImage
			object[imageProperty] = originalImage
		end
		if generated then
			generated:Destroy()
			generated = nil
		end
		if pending or not source or not replacement or originalImage == Content.none then
			return
		end

		pending = true
		task.defer(function ()
			while wantedSource and wantedColor and originalImage ~= Content.none do
				local request = revision
				local variant = ChromaCues.recolorImage(originalImage, wantedSource, wantedColor, wantedSeed)
				if request == revision and object[imageProperty] == originalImage then
					if variant then
						local content = Content.fromObject(variant)
						local applied = pcall(function ()
							shownImage = content
							object[imageProperty] = content
						end)
						if applied then
							generated = variant
						else
							shownImage = object[imageProperty]
							variant:Destroy()
						end
					end
					break
				end
				if variant then
					variant:Destroy()
				end
				if request == revision then
					break
				end
			end
			pending = false
		end)
	end

	local function repaint()
		readAuthored()
		local mode = ChromaCues.resolveMode(player:GetAttribute("ChromaMode"))
		if mode == "original" then
			updateImage(nil, nil, nil)
			write(authored)
			return
		end
		local pin = target:GetAttribute("CueOverride_" .. mode)
		local fixed = if typeof(pin) == "Color3" then pin else recipeColor(target, mode)
		local backing = target:GetAttribute("CueBackground")
		local background = if typeof(backing) == "Color3" then backing else nil
		local swatch = target:GetAttribute("CueSwatch")
		if imageProperty and typeof(swatch) == "Color3" then
			write(authored)
			local seed = target:GetAttribute("CueSwatchSeed")
			if seed ~= nil and typeof(seed) ~= "Vector2" then
				updateImage(nil, nil, nil)
				return
			end
			updateImage(swatch, fixed or ChromaCues.adaptColor(swatch, mode, background), seed)
			return
		end
		updateImage(nil, nil, nil)
		write(ChromaCues.mapAppearance(authored, function (color)
			return fixed or ChromaCues.adaptColor(color, mode, background)
		end))
	end

	local changed = target:GetPropertyChangedSignal(property):Connect(function ()
		if not writing and object[property] ~= displayed then
			repaint()
		end
	end)
	local imageChanged = if imageProperty then target:GetPropertyChangedSignal(imageProperty):Connect(function ()
		if object[imageProperty] ~= shownImage then
			repaint()
		end
	end) else nil
	local attributes = target.AttributeChanged:Connect(function (name)
		if name:sub(1, 3) == "Cue" then
			repaint()
		end
	end)
	bindings[target] = {
		repaint = repaint,
		disconnect = function ()
			attributes:Disconnect()
			changed:Disconnect()
			if imageChanged then
				imageChanged:Disconnect()
			end
			updateImage(nil, nil, nil)
			readAuthored()
			write(authored)
		end,
	}
	repaint()
end

CollectionService:GetInstanceRemovedSignal(tag):Connect(function (target)
	local binding = bindings[target]
	if binding then
		bindings[target] = nil
		binding.disconnect()
	end
end)
CollectionService:GetInstanceAddedSignal(tag):Connect(bind)
player.AttributeChanged:Connect(function (name)
	if name == "ChromaMode" or name:sub(1, 12) == "ChromaColor_" then
		for _, binding in bindings do
			binding.repaint()
		end
	end
end)
for _, target in CollectionService:GetTagged(tag) do
	bind(target)
end
