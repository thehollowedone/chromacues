local fs = require("@lune/fs")
local luau = require("@lune/luau")

local roblox = require("@lune/roblox")

local roots = roblox.deserializeModel(fs.readFile("ChromaCues.rbxm"))
local module = roots[1]
assert(#roots == 1 and module.ClassName == "ModuleScript" and module.Name == "ChromaCues")
assert(module.Source:gsub("\r\n", "\n") == fs.readFile("src/ChromaCues.luau"):gsub("\r\n", "\n"))

local Color3 = roblox.Color3
local api = luau.load(module.Source, { environment = { Vector2 = roblox.Vector2, Color3 = Color3, Vector3 = roblox.Vector3, ColorSequence = roblox.ColorSequence, ColorSequenceKeypoint = roblox.ColorSequenceKeypoint }, injectGlobals = true })()
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
local red = Color3.fromRGB(255, 0, 0)
assert(api.simulateColor(red, "original") == red)
for mode, expected in { protan = "6D5F00", deutan = "A39000", tritan = "FF000F" } do
	local actual = api.simulateColor(red, mode)
	local reference = Color3.fromHex(expected)
	assert(math.abs(actual.R - reference.R) <= 0.5 / 255 and math.abs(actual.G - reference.G) <= 0.5 / 255
		and math.abs(actual.B - reference.B) <= 0.5 / 255, mode)
end
assert(api.contrastRatio(black, white) == 21)
assert(api.contrastRatio(white, white) == 1)
local hdr = Color3.new(2, 0.4, -0.5)
local clipped = Color3.new(1, 0.4, 0)
assert(api.contrastRatio(hdr, black) == api.contrastRatio(clipped, black))
assert(api.simulateColor(hdr, "off") == hdr and api.adaptColor(hdr, "off", white) == hdr)
for _, mode in { "protan", "deutan", "tritan" } do
	assert(api.simulateColor(hdr, mode) == api.simulateColor(clipped, mode))
	assert(api.contrastRatio(api.adaptColor(hdr, mode, white), white) >= 4.5)
	local hdrPair = assert(api.matchColors(hdr, Color3.new(-1, 0, 0), white, { mode = mode }))
	assert(api.contrastRatio(hdrPair.first, white) >= 4.5 and api.contrastRatio(hdrPair.second, white) >= 4.5)
end
assert(api.chooseColor({ Color3.fromHex("#777777") }, white) == nil)
assert(api.chooseColor({ black, white }, white) == black)
assert(not pcall(api.chooseColor, {}, white, 22))
local opponent = api.recipes["team-markers"].states.opponent
assert(api.chooseColor(opponent.colors, Color3.fromRGB(23, 27, 34), 4.5) == api.palette.orange)
print("Roblox model, contrast and HUD example passed")

local pixels = buffer.create(3 * 4)
buffer.writeu32(pixels, 0, 0xFF0000FF)
buffer.writeu32(pixels, 4, 0xFF00FF00)
buffer.writeu32(pixels, 8, 0xFF0000FF)
local sampleImage = { Size = roblox.Vector2.new(3, 1) }
function sampleImage:ReadPixelsBuffer(origin, size)
	assert(origin.Y == 0 and size.Y == 1 and origin.X + size.X <= 3)
	local result = buffer.create(size.X * 4)
	buffer.copy(result, 0, pixels, origin.X * 4, size.X * 4)
	return result
end
local center = roblox.Vector2.new(1, 0)
assert(api.sampleSwatch(sampleImage, center, 1) == Color3.fromRGB(0, 255, 0))
local broad, point = api.sampleSwatch(sampleImage, center, 3)
assert(broad == red and point == roblox.Vector2.zero)
assert(api.sampleSwatch(sampleImage, roblox.Vector2.zero, 9) == red)
buffer.writeu8(pixels, 3, 1)
buffer.writeu8(pixels, 11, 1)
assert(api.sampleSwatch(sampleImage, center, 3) == Color3.fromRGB(0, 255, 0))
buffer.fill(pixels, 0, 0)
assert(api.sampleSwatch(sampleImage, center, 5) == nil)

local Instance = roblox.Instance
local Vector3 = roblox.Vector3
local color = Color3.fromRGB(17, 65, 121)
local function check(className, property, expected)
	local target = Instance.new(className)
	assert(api.applyColor(target, color), className)
	local actual = target[property]
	if property == "VertexColor" then
		assert((actual - expected).Magnitude < 0.00003, className)
	elseif property == "Color" and (className == "Beam" or className == "ParticleEmitter" or className == "Trail" or className == "UIGradient") then
		assert(#actual.Keypoints == 2 and actual.Keypoints[1].Value == color and actual.Keypoints[2].Value == color, className)
	else
		assert(actual == expected, className)
	end
	target:Destroy()
end
check("ImageLabel", "ImageColor3", color)
check("ImageButton", "ImageColor3", color)
check("ViewportFrame", "ImageColor3", color)
check("TextLabel", "TextColor3", color)
check("TextButton", "TextColor3", color)
check("TextBox", "TextColor3", color)
check("ScrollingFrame", "ScrollBarImageColor3", color)
check("VideoFrame", "BackgroundColor3", color)
check("Frame", "BackgroundColor3", color)
check("Decal", "Color3", color)
check("Texture", "Color3", color)
check("SelectionBox", "Color3", color)
check("BoxHandleAdornment", "Color3", color)
check("SurfaceAppearance", "Color", color)
check("UIStroke", "Color", color)
check("SpotLight", "Color", color)
check("PointLight", "Color", color)
check("SurfaceLight", "Color", color)
check("Smoke", "Color", color)
check("Fire", "Color", color)
check("SpecialMesh", "VertexColor", Vector3.new(color.R, color.G, color.B))
check("Highlight", "FillColor", color)
check("Sparkles", "SparkleColor", color)
check("UIGradient", "Color", color)
check("ParticleEmitter", "Color", color)
check("Trail", "Color", color)
check("Beam", "Color", color)
check("Part", "Color", color)
check("MeshPart", "Color", color)
check("UnionOperation", "Color", color)

local folder = Instance.new("Folder")
assert(not api.applyColor(folder, color))
folder:Destroy()

local pixels = buffer.fromstring(string.char(255, 0, 0, 93, 255, 0, 0, 0, 254, 0, 0, 255))
assert(api.replaceSwatch(pixels, Color3.fromRGB(255, 0, 0), color) == 1)
assert(buffer.tostring(pixels) == string.char(17, 65, 121, 93, 255, 0, 0, 0, 254, 0, 0, 255))
assert(api.replaceSwatch(pixels, color, color) == 0)
assert(not pcall(api.replaceSwatch, buffer.create(3), color, color))

print("Visual targets and RGBA swatch tests passed")

local modes = { "protan", "deutan", "tritan" }
local white = Color3.new(1, 1, 1)
local black = Color3.new(0, 0, 0)
for _, recipe in api.recipes do
	for _, mode in modes do
		for _, background in { white, black } do
			local colors = assert(api.matchPalette(recipe, background, { mode = mode }))
			local repeated = assert(api.matchPalette(recipe, background, { mode = mode }))
			local seen = {}
			for role, state in recipe.states do
				local color = colors[role]
				assert(color and color == repeated[role] and #state.cue > 0)
				assert(not seen[color:ToHex()] and api.contrastRatio(color, background) >= 4.5)
				seen[color:ToHex()] = true
			end
		end
	end
end

local teams = api.recipes["team-markers"]
local default = assert(api.matchPalette(teams, black, { mode = "protan" }))
assert(default.ally == assert(api.matchPalette(teams, black, { mode = "protan" })).ally)
local pinned = assert(api.matchPalette(teams, black, { mode = "protan", overrides = { ally = white } }))
assert(pinned.ally == white and assert(api.matchPalette(teams, black, { mode = "protan" })).ally == default.ally)
local none, reason = api.matchPalette(teams, black, { mode = "protan", overrides = { ally = Color3.fromHex("#777676") }, minimum = 7 })
assert(not none and reason == "contrast")
none, reason = api.matchPalette(teams, white, { mode = "protan", overrides = { ally = black, opponent = black } })
assert(not none and reason == "indistinguishable")
assert(not api.matchPalette(teams, white, { mode = "protan", minimum = 21 }))
for _, saved in { "auto", "grayscale", "standard", "unknown" } do
	assert(api.resolveMode(saved) == "original")
	assert(select(2, api.matchPalette(teams, white, { mode = saved })) == "original")
	local pair = assert(api.matchColors(white, black, white, { mode = saved }))
	assert(pair.first == white and pair.second == black)
end
assert(not pcall(api.matchPalette, teams, white, { mode = "protan", overrides = { enemy = white } }))
print("Automatic palettes, contrast, overrides and conflict handling passed")

for _, mode in modes do
	local options = { mode = mode, overrides = { first = black } }
	local pair = assert(api.matchColors(black, white, options))
	assert(pair.first == black and pair.second ~= black)
	assert(assert(api.matchColors(black, white, nil, options)).second == pair.second)
	local pins = { mode = mode, overrides = { ally = black, opponent = white } }
	assert(assert(api.matchPalette(teams, pins)).ally == black)
	assert(select(2, api.matchPalette(teams, black, pins)) == "contrast")
end
local ally = Color3.fromRGB(38, 165, 92)
local rival = Color3.fromRGB(215, 61, 72)
for _, mode in modes do
	local pair = assert(api.matchColors(ally, rival, { mode = mode }))
	assert(pair.first ~= pair.second)
	assert(pair.first ~= white or pair.second ~= black)
	if mode == "tritan" then
		assert(pair.first == ally and pair.second == rival)
	else
		assert(pair.first ~= ally or pair.second ~= rival)
	end
end
local untouched = assert(api.matchColors(white, black, white))
assert(untouched.first == white and untouched.second == black)
local explicit = assert(api.matchColors(white, black, white, { mode = "original", overrides = { first = black } }))
assert(explicit.first == white and explicit.second == black)
assert(select(2, api.matchPalette(teams, black)) == "original")
for _, mode in modes do
	local chosen = assert(api.matchColors(Color3.fromHex("#FF0000"), Color3.fromHex("#00FF00"), white, { mode = mode }))
	assert(chosen.first ~= chosen.second)
	assert(api.contrastRatio(chosen.first, white) >= 4.5 and api.contrastRatio(chosen.second, white) >= 4.5)
end
local trail = Instance.new("Trail")
trail.Color = roblox.ColorSequence.new(white, black)
local undo = assert(api.captureColor(trail))
api.applyColor(trail, color)
undo()
assert(trail.Color.Keypoints[1].Value == white and trail.Color.Keypoints[2].Value == black)
trail:Destroy()
print("Original pass-through, authored pair matching and gradient restoration passed")

local authored = Color3.fromRGB(220, 36, 28)
local changedModes = 0
for _, mode in modes do
	local adapted = api.adaptColor(authored, mode)
	assert(api.adaptColor(white, mode) == white)
	assert(adapted == api.adaptColor(authored, mode))
	if adapted ~= authored then
		changedModes += 1
	end
	local ramp = roblox.ColorSequence.new(authored, white)
	local mapped = api.mapAppearance(ramp, function (swatch)
		return api.adaptColor(swatch, mode)
	end)
	assert(mapped.Keypoints[1].Value == adapted and mapped.Keypoints[2].Value == white)
	assert(ramp.Keypoints[1].Value == authored)
end
assert(changedModes > 0 and api.adaptColor(authored, "original") == authored)
print("Tag-only color selection and authored gradient mapping passed")

for className, property in {
	ImageLabel = "ImageContent",
	ImageButton = "ImageContent",
	Decal = "ColorMapContent",
	Texture = "ColorMapContent",
	MeshPart = "TextureContent",
	SpecialMesh = "TextureContent",
} do
	local target = Instance.new(className)
	assert(api.imageProperty(target) == property, className)
	target:Destroy()
end
print("Selective artwork property routing passed")

local function shadeScan(seed)
	local row = buffer.fromstring(string.char(
		220, 60, 40, 255, 110, 30, 20, 187, 71, 31, 26, 94,
		25, 120, 160, 255, 220, 60, 40, 255, 220, 60, 40, 0
	))
	local changed = api.replaceShadedSwatch(row, 6, 1, Color3.fromRGB(220, 60, 40), Color3.fromRGB(20, 100, 180), seed)
	return row, changed
end
local row, changed = shadeScan(roblox.Vector2.new(0, 0))
assert(changed == 3)
assert(buffer.readstring(row, 0, 12) == string.char(20, 100, 180, 255, 10, 50, 90, 187, 21, 41, 61, 94))
assert(buffer.readstring(row, 12, 12) == string.char(25, 120, 160, 255, 220, 60, 40, 255, 220, 60, 40, 0))
local entireTexture, changedEverywhere = shadeScan(nil)
assert(changedEverywhere == 4)
assert(buffer.readstring(entireTexture, 12, 12) == string.char(25, 120, 160, 255, 20, 100, 180, 255, 220, 60, 40, 0))
assert(select(2, shadeScan(roblox.Vector2.new(3, 0))) == 0)
assert(select(2, shadeScan(roblox.Vector2.new(6, 0))) == 0)
print("Shaded swatch, blended edge, alpha and seed isolation passed")


local light = Color3.fromHex("#CCCCCC")
local dark = Color3.fromHex("#222222")
assert(api.adaptColor(light, "original", light) == light)
for _, mode in modes do
	for _, background in { light, dark } do
		local tint = api.adaptColor(background, mode, background)
		assert(tint.R == tint.G and tint.G == tint.B)
		assert(api.contrastRatio(tint, background) >= 4.5)
		assert(tint ~= black and tint ~= white)
		local cue = api.adaptColor(authored, mode, background)
		assert(api.contrastRatio(cue, background) >= 4.5)
	end
end
print("Contrast-aware tones on light and dark backings passed")

local suggested = api.suggestColors(authored, dark)
assert(suggested.original == authored)
for _, mode in modes do
	assert(suggested[mode] == api.adaptColor(authored, mode, dark))
	assert(api.contrastRatio(suggested[mode], dark) >= 4.5)
end
local overrides = { tritan = black, original = white }
local customized = api.suggestColors(authored, dark, overrides)
for _, mode in { "original", "protan", "deutan", "tritan" } do
	local expected = if mode == "tritan" then black else suggested[mode]
	assert(api.adaptColor(authored, mode, dark, overrides) == expected and customized[mode] == expected)
end
assert(api.resolveMode("off") == api.resolveMode("original"))
assert(api.adaptColor(authored, "off", dark, overrides) == authored)
assert(api.simulateColor(authored, "off") == authored)
assert(api.adaptColor(authored, nil, dark, overrides) == authored)
assert(api.adaptColor(authored, "unknown", dark, overrides) == authored)
print("Standalone color suggestions passed for every mode")

local groupExample = {
	red = Color3.fromHex("FF0000"), green = Color3.fromHex("00A65A"), orange = Color3.fromHex("F58220"), yellow = Color3.fromHex("FFD447"),
	cyan = Color3.fromHex("25C9CE"), blue = Color3.fromHex("375BDB"), violet = Color3.fromHex("8847C9"), gray = Color3.fromHex("999999"),
}
local function displayedHex(value)
	return string.format("%02X%02X%02X", math.round(value.R * 255), math.round(value.G * 255), math.round(value.B * 255))
end
local function checkGroup(colors, authored, mode, background)
	local used, simulated = {}, {}
	for role in authored do
		local color = assert(colors[role])
		local raw = displayedHex(color)
		local projected = displayedHex(api.simulateColor(color, mode))
		assert(not used[raw] and not simulated[projected], "Colliding group color for " .. role)
		assert(not background or api.contrastRatio(color, background) >= 4.5, "Group color below contrast target")
		used[raw], simulated[projected] = true, true
	end
end
for _, mode in modes do
	for _, panel in { Color3.fromHex("182232"), white, Color3.fromHex("777777") } do
		local colors = assert(api.matchGroup(groupExample, mode, panel))
		checkGroup(colors, groupExample, mode, panel)
		local repeated = assert(api.matchGroup(table.clone(groupExample), mode, panel))
		for role, color in colors do
			assert(repeated[role] == color)
		end
	end
	local shared = { a = red, b = red, c = red }
	local pinned = assert(api.matchGroup(shared, mode, nil, { c = white }))
	assert(pinned.c == white)
	checkGroup(pinned, shared, mode, nil)
	local off = assert(api.matchGroup(shared, "off", white, { c = white }))
	assert(off ~= shared and off.a == red and off.b == red and off.c == red)
	local rejected, reason = api.matchGroup(shared, mode, white, { c = white })
	assert(rejected == nil and reason == "contrast")
	assert(next(assert(api.matchGroup({}, mode))) == nil)
end
local middle = Color3.fromHex("999999")
local neutralGroup = { dark = black, middle = middle, light = white }
for _, mode in modes do
	local neutral = assert(api.matchGroup(neutralGroup, mode))
	assert(neutral.dark == black and neutral.middle == middle and neutral.light == white)
	local pinned = assert(api.matchGroup(neutralGroup, mode, nil, { middle = middle }))
	assert(pinned.dark == black and pinned.middle == middle and pinned.light == white)
	local pair = assert(api.matchColors(middle, white, black, { mode = mode }))
	assert(pair.first == middle and pair.second == white, "A compliant background should preserve the pair")
end

local warm = { danger = red, caution = Color3.fromHex("F58220"), neutral = white }
local separated = assert(api.matchGroup(warm, "protan"))
assert(separated.danger == red and separated.caution == warm.caution and separated.neutral == white)
local adjusted = assert(api.matchGroup(warm, "tritan"))
assert(adjusted.danger ~= red or adjusted.caution ~= warm.caution)
checkGroup(adjusted, warm, "tritan", nil)

local collapsed, collisionReason = api.matchGroup({ a = black, b = red }, "protan", nil, { a = black, b = Color3.fromRGB(1, 0, 0) })
assert(collapsed == nil and collisionReason == "indistinguishable", "Distinct raw RGB pins can coincide after simulation")
local pairCollision, pairReason = api.matchColors(black, red, { mode = "protan", overrides = { first = black, second = Color3.fromRGB(1, 0, 0) } })
assert(pairCollision == nil and pairReason == "indistinguishable")
print("Group contrast, uniqueness, pin conflicts, and Off preservation passed")

-- Keep the guide's visible swatches, printed labels, and copyable table in sync with the shipped module.
local chart = fs.readFile("docs/assets/group-color-overview.svg")
local guide = fs.readFile("docs/integration.md")
local chartFills = chart:gmatch('fill="(#[%x]+)" stroke="#E4EAF1"')
local chartLabels = chart:gmatch(">(#%x%x%x%x%x%x)</text>")
local panel = Color3.fromHex("#182232")
local function checkSwatch(value)
	local hex = string.format("#%02X%02X%02X", math.round(value.R * 255), math.round(value.G * 255), math.round(value.B * 255))
	assert(chartFills() == hex and chartLabels() == hex, "Unexpected chart swatch: " .. hex)
	return hex
end
local chartRoles = { "red", "green", "orange", "yellow", "cyan", "blue", "violet", "gray" }
local chartInputs = { "#FF0000", "#00A65A", "#F58220", "#FFD447", "#25C9CE", "#375BDB", "#8847C9", "#999999" }
-- Compare the shipped assignment with all 8! permutations of its selected swatches.
local function authoredLab(color)
	local function linear(channel)
		return if channel <= 0.04045 then channel / 12.92 else ((channel + 0.055) / 1.055) ^ 2.4
	end
	local r, g, b = linear(color.R), linear(color.G), linear(color.B)
	local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
	local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
	local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
	return roblox.Vector3.new(
		0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
	)
end

local function checkMinimumAssignment(roles, authored, replacements)
	local costs, used = {}, {}
	local assignedCost = 0
	for index, role in roles do
		local source = authoredLab(authored[role])
		local row = {}
		for swatch, other in roles do
			row[swatch] = (source - authoredLab(replacements[other])).Magnitude
		end
		costs[index] = row
		assignedCost += row[index]
	end

	local function visit(index, total)
		if index > #roles then
			assert(assignedCost <= total + 1e-6, "A different swatch assignment better preserves the authored colors")
			return
		end
		for swatch = 1, #roles do
			if not used[swatch] then
				used[swatch] = true
				visit(index + 1, total + costs[index][swatch])
				used[swatch] = nil
			end
		end
	end
	visit(1, 0)
end

local chartColors, chartGroups = {}, {}
for index, role in chartRoles do
	chartColors[role] = Color3.fromHex(chartInputs[index])
end
for _, mode in modes do
	chartGroups[mode] = assert(api.matchGroup(chartColors, mode, panel))
	checkMinimumAssignment(chartRoles, chartColors, chartGroups[mode])
end
-- The coarse search already established this spacing. Refinement can restore
-- authored color fidelity without trading away that modeled minimum distance.
local coarsePalette = {
	protan = { "FF3366", "00CC66", "F58220", "FFED66", "25C9CE", "0099ED", "ED33CC", "999999" },
	deutan = { "FFCC99", "66991F", "ED9933", "FFFF33", "33CCED", "6783E3", "FFCCFF", "999999" },
	tritan = { "FF3A3A", "00A65A", "FF99CC", "FFFFCC", "25C9CE", "CCCCFF", "CC66CC", "999999" },
}
local releasedPalette = {
	protan = { "FF3947", "00C969", "F58220", "FBE259", "25C9CE", "0098EE", "EB35CC", "999999" },
	deutan = { "FFBF96", "639C1C", "FC882C", "FFEF39", "35D0E9", "4E83F7", "FFCCFF", "999999" },
	tritan = { "FF3A37", "00A65A", "F0A0BD", "F2E4AD", "25C9CE", "BEB4FF", "C55BDD", "999999" },
}
local function metrics(colors, mode)
	local simulated = {}
	local gap, drift = math.huge, 0
	for _, role in chartRoles do
		local source = authoredLab(chartColors[role])
		local modeled = authoredLab(api.simulateColor(colors[role], mode))
		drift += (authoredLab(colors[role]) - source).Magnitude
		for _, other in simulated do
			gap = math.min(gap, (modeled - other).Magnitude)
		end
		table.insert(simulated, modeled)
	end
	return gap, drift
end
for _, mode in modes do
	local coarse = {}
	for index, role in chartRoles do
		coarse[role] = Color3.fromHex(coarsePalette[mode][index])
	end
	local refined = chartGroups[mode]
	local oldGap, oldDrift = metrics(coarse, mode)
	local gap, drift = metrics(refined, mode)
	assert(gap + 1e-6 >= oldGap and drift < oldDrift)
	local previous = {}
	for index, role in chartRoles do
		previous[role] = Color3.fromHex(releasedPalette[mode][index])
	end
	local previousGap, previousDrift = metrics(previous, mode)
	assert(gap + 1e-6 >= previousGap and drift <= previousDrift + 1e-6)
	if mode == "deutan" or mode == "tritan" then
		local role = if mode == "deutan" then "violet" else "orange"
		local reference = authoredLab(chartColors[role])
		assert((authoredLab(refined[role]) - reference).Magnitude < (authoredLab(previous[role]) - reference).Magnitude)
		assert(drift < previousDrift)
	end
	if mode == "tritan" then
		local authoredViolet = authoredLab(chartColors.violet)
		local before = authoredLab(api.simulateColor(coarse.violet, mode))
		local after = authoredLab(api.simulateColor(refined.violet, mode))
		assert((after - authoredViolet).Magnitude < (before - authoredViolet).Magnitude)
		assert((authoredLab(refined.violet) - authoredViolet).Magnitude < (authoredLab(coarse.violet) - authoredViolet).Magnitude)
	end
end
local tritanBlue = Color3.fromHex("#6487E1")
local pinnedTritan = assert(api.matchGroup(chartColors, "tritan", panel, { blue = tritanBlue }))
assert(pinnedTritan.blue == tritanBlue)
local automaticGap = metrics(chartGroups.tritan, "tritan")
local pinnedGap = metrics(pinnedTritan, "tritan")
assert(pinnedGap >= automaticGap, "The pinned example must preserve the automatic palette's minimum spacing")
for _, color in pinnedTritan do
	assert(api.contrastRatio(color, panel) >= 4.5)
end
chartGroups.tritan = pinnedTritan

for index, role in chartRoles do
	local source = chartColors[role]
	local input = chartInputs[index]
	checkSwatch(source)
	for _, mode in modes do
		local before = checkSwatch(api.simulateColor(source, mode))
		local replacement = chartGroups[mode][role]
		local suggested = checkSwatch(replacement)
		local after = checkSwatch(api.simulateColor(replacement, mode))
		local title = mode:sub(1, 1):upper() .. mode:sub(2)
		local row = string.format("`%s` | %s | `%s` | `%s` | `%s` |", input, title, before, suggested, after)
		assert(guide:find(row, 1, true), row)
	end
end
assert(not chartFills() and not chartLabels())
print("All 80 overview swatches and 24 reference rows match the runtime")

local checkedScripts = { [module] = true }
local function checkSource(instance, path)
	assert(instance.Source:gsub("\r\n", "\n") == fs.readFile(path):gsub("\r\n", "\n"), path)
	luau.compile(instance.Source)
	checkedScripts[instance] = true
end

local pluginRoots = roblox.deserializeModel(fs.readFile("ChromaCuesPlugin.rbxm"))
local plugin = pluginRoots[1]
assert(#pluginRoots == 1 and plugin.ClassName == "Script" and plugin.Name == "ChromaCuesPlugin")
checkSource(plugin, "src/ChromaCues.plugin.luau")
checkSource(plugin.ChromaCues, "src/ChromaCues.luau")
assert(plugin.ChromaCuesClient:IsA("LocalScript") and plugin.ChromaCuesClient.Disabled)
checkSource(plugin.ChromaCuesClient, "src/ChromaCuesClient.client.luau")

local place = roblox.deserializePlace(fs.readFile("ChromaCuesDemo.rbxlx"))
local starter = place:GetService("StarterPlayer"):FindFirstChildOfClass("StarterPlayerScripts")
checkSource(place:GetService("ReplicatedStorage").ChromaCues, "src/ChromaCues.luau")
checkSource(starter.ChromaCuesClient, "src/ChromaCuesClient.client.luau")
checkSource(starter.DemoArtwork, "demo/demo-artwork.client.luau")
checkSource(starter.DemoControls, "demo/demo.client.luau")
for _, root in { module, plugin, place } do
	for _, child in root:GetDescendants() do
		if child:IsA("LuaSourceContainer") then
			assert(checkedScripts[child], "Unexpected packaged script: " .. child:GetFullName())
		end
	end
end
print("Plugin and demo artifacts match and compile")
