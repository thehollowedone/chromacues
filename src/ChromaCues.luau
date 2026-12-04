--!strict

export type State = { colors: { Color3 }, cue: string }
export type Recipe = { surface: string, task: string, states: { [string]: State } }

local palette = table.freeze({
	black = Color3.fromHex("#000000"),
	orange = Color3.fromHex("#E69F00"),
	skyBlue = Color3.fromHex("#56B4E9"),
	bluishGreen = Color3.fromHex("#009E73"),
	yellow = Color3.fromHex("#F0E442"),
	blue = Color3.fromHex("#0072B2"),
	vermilion = Color3.fromHex("#D55E00"),
	reddishPurple = Color3.fromHex("#CC79A7"),
})

local recipes: { [string]: Recipe } = {
	["form-status"] = {
		surface = "Form or settings panel",
		task = "Find the field that needs attention and explain how to fix it.",
		states = {
			["accepted"] = {
				colors = { palette.blue, palette.skyBlue, palette.bluishGreen, Color3.fromHex("#003B64") },
				cue = "Check mark and visible Accepted label",
			},
			["needs-attention"] = {
				colors = { palette.vermilion, palette.orange, palette.yellow, Color3.fromHex("#873A00") },
				cue = "Exclamation mark and a message naming the required fix",
			},
		},
	},
	["team-markers"] = {
		surface = "Game HUD or map",
		task = "Identify both teams while markers move over the brightest and darkest playable scenes.",
		states = {
			["ally"] = {
				colors = { palette.blue, palette.skyBlue, palette.bluishGreen, Color3.fromHex("#003B64") },
				cue = "Round marker with a localized Ally label",
			},
			["opponent"] = {
				colors = { palette.vermilion, palette.orange, palette.yellow, Color3.fromHex("#873A00") },
				cue = "Triangular marker with a localized Opponent label",
			},
		},
	},
	["chart-series"] = {
		surface = "Two unordered series",
		task = "Trace each series across an intersection at the smallest supported size.",
		states = {
			["series-a"] = {
				colors = { palette.blue, palette.skyBlue, palette.bluishGreen, Color3.fromHex("#003B64") },
				cue = "Solid line, circle points and direct series name",
			},
			["series-b"] = {
				colors = { palette.vermilion, palette.orange, palette.yellow, Color3.fromHex("#873A00") },
				cue = "Dashed line, square points and direct series name",
			},
		},
	},
	["device-status"] = {
		surface = "Two-indicator physical panel",
		task = "Identify the active state on the assembled panel at its intended distance in daylight and dim light.",
		states = {
			["ready"] = {
				colors = { palette.blue, palette.skyBlue, palette.bluishGreen, Color3.fromHex("#003B64") },
				cue = "Left indicator next to an engraved Ready label and circle",
			},
			["fault"] = {
				colors = { palette.vermilion, palette.orange, palette.yellow, Color3.fromHex("#873A00") },
				cue = "Right indicator next to an engraved Fault label and triangle",
			},
		},
	},
}

for _, recipe in recipes do
	for _, state in recipe.states do
		table.freeze(state.colors)
		table.freeze(state)
	end

	table.freeze(recipe.states)
	table.freeze(recipe)
end

local ChromaCues = {
	palette = palette,
	recipes = table.freeze(recipes),
}

local function linearize(channel: number): number
	-- Roblox clamps HDR channels when measuring display contrast.
	channel = math.clamp(channel, 0, 1)
	if channel <= 0.04045 then
		return channel / 12.92
	end

	return ((channel + 0.055) / 1.055) ^ 2.4
end

local function luminance(color: Color3): number
	return 0.2126 * linearize(color.R) + 0.7152 * linearize(color.G) + 0.0722 * linearize(color.B)
end

-- Offline runners and older engine builds can still use the same WCAG calculation.
local nativeContrast = nil :: ((Color3, Color3) -> number)?
local ok, method = pcall(function ()
	return Color3.new().GetContrastRatio
end)
if ok then
	nativeContrast = method
end

function ChromaCues.contrastRatio(first: Color3, second: Color3): number
	if nativeContrast then
		return nativeContrast(first, second)
	end
	local a = luminance(first)
	local b = luminance(second)
	return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05)
end

function ChromaCues.chooseColor(candidates: { Color3 }, background: Color3, minimum: number?): Color3?
	local threshold = minimum or 4.5
	assert(threshold >= 1 and threshold <= 21, "Expected a contrast ratio from 1 through 21")

	for _, color in ipairs(candidates) do
		if ChromaCues.contrastRatio(color, background) >= threshold then
			return color
		end
	end

	return nil
end

type ResolvedMode = "original" | "protan" | "deutan" | "tritan"
export type VisionMode = "off" | ResolvedMode
export type MatchOptions = {
	mode: VisionMode?,
	minimum: number?,
	overrides: { [string]: Color3 }?,
	originals: { [string]: Color3 }?,
}

-- Machado et al. (2009), severity 1.0 endpoints, row-major linear sRGB.
local matrices: { [string]: { number } } = {
	protan = { 0.152286, 1.052583, -0.204868, 0.114503, 0.786281, 0.099216, -0.003882, -0.048116, 1.051998 },
	deutan = { 0.367322, 0.860646, -0.227968, 0.280085, 0.672501, 0.047413, -0.011820, 0.042940, 0.968881 },
	tritan = { 1.255528, -0.076749, -0.178779, -0.078411, 0.930809, 0.147602, 0.004733, 0.691367, 0.303900 },
}

function ChromaCues.resolveMode(value: unknown): ResolvedMode
	if value == "protan" or value == "deutan" or value == "tritan" then
		return value
	end
	return "original"
end

local function projectLinear(color: Color3, matrix: { number }?): (number, number, number)
	local r, g, b = linearize(color.R), linearize(color.G), linearize(color.B)
	if matrix then
		local m = matrix
		r, g, b = math.clamp(m[1] * r + m[2] * g + m[3] * b, 0, 1),
			math.clamp(m[4] * r + m[5] * g + m[6] * b, 0, 1),
			math.clamp(m[7] * r + m[8] * g + m[9] * b, 0, 1)
	end

	return r, g, b
end

local function encodeChannel(linear: number): number
	return if linear <= 0.0031308 then linear * 12.92 else 1.055 * linear ^ (1 / 2.4) - 0.055
end

function ChromaCues.simulateColor(color: Color3, mode: unknown): Color3
	local matrix = matrices[ChromaCues.resolveMode(mode)]
	if not matrix then
		return color
	end

	local r, g, b = projectLinear(color, matrix)
	return Color3.new(encodeChannel(r), encodeChannel(g), encodeChannel(b))
end

local function projectedLab(color: Color3, matrix: { number }?): Vector3
	local r, g, b = projectLinear(color, matrix)
	local l = (0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b) ^ (1 / 3)
	local m = (0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b) ^ (1 / 3)
	local s = (0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b) ^ (1 / 3)
	return Vector3.new(
		0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
		1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
		0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
	)
end

-- Rank the authored swatch first, then alternatives by distance from it.
local function alternatives(original: Color3): { Color3 }
	local reference = projectedLab(original, nil)
	local colors = { palette.blue, palette.orange, palette.skyBlue, palette.vermilion, palette.bluishGreen,
		palette.yellow, palette.reddishPurple, palette.black, Color3.new(1, 1, 1), Color3.fromHex("#873A00") }
	table.sort(colors, function (a, b)
		local da = (projectedLab(a, nil) - reference).Magnitude
		local db = (projectedLab(b, nil) - reference).Magnitude
		if da == db then
			return a:ToHex() < b:ToHex()
		end
		return da < db
	end)
	table.insert(colors, 1, original)
	return colors
end

local function pairSettings(backgroundOrOptions: (Color3 | MatchOptions)?, options: MatchOptions?): (Color3?, MatchOptions)
	if typeof(backgroundOrOptions) == "table" then
		return nil, backgroundOrOptions :: MatchOptions
	end
	return backgroundOrOptions :: Color3?, options or {}
end

-- Round the displayed channels the same way swatches are exported to an 8-bit image.
local function rgbKey(color: Color3): number
	local r = math.round(math.clamp(color.R, 0, 1) * 255)
	local g = math.round(math.clamp(color.G, 0, 1) * 255)
	local b = math.round(math.clamp(color.B, 0, 1) * 255)
	return (r * 256 + g) * 256 + b
end

-- Vector3 stores 32-bit components and the published mode matrices are rounded.
local gapTolerance = 1e-6

-- Resolve two roles together. Inputs can be a shipped recipe or a game's own recipe.
local function matchPair(recipe: Recipe, background: Color3?, settings: MatchOptions, authored: { [string]: Color3 }?): ({ [string]: Color3 }?, string?)
	local mode = ChromaCues.resolveMode(settings.mode)
	if mode == "original" then
		return nil, "original"
	end
	local minimum = settings.minimum or 4.5
	assert(minimum >= 1 and minimum <= 21, "Expected a contrast ratio from 1 through 21")
	local matrix = matrices[mode]

	local roles: { string } = {}
	for role in recipe.states do
		table.insert(roles, role)
	end
	assert(#roles == 2, "Expected two roles in this recipe")
	table.sort(roles)

	local overrides = settings.overrides or {}
	for role in overrides do
		assert(recipe.states[role], "Unknown role override: " .. role)
	end
	local function eligible(role: string)
		local choices = {}
		local reference = if authored then projectedLab(authored[role], nil) else nil
		local pinned = overrides[role]
		local original = if settings.originals then settings.originals[role] else nil
		local candidates = if pinned then { pinned } elseif original then alternatives(original) else recipe.states[role].colors
		for _, color in ipairs(candidates) do
			if not background or ChromaCues.contrastRatio(color, background) >= minimum then
				local shift = if reference then projectedLab(color, nil) - reference else Vector3.zero
				local simulated = if authored then rgbKey(ChromaCues.simulateColor(color, mode)) else nil
				table.insert(choices, { color = color, lab = projectedLab(color, matrix), cost = shift.Magnitude, simulated = simulated })
			end
		end
		return choices
	end

	local first, second = eligible(roles[1]), eligible(roles[2])
	if #first == 0 or #second == 0 then
		return nil, "contrast"
	end

	local goal = math.huge
	if authored then
		local intended = (projectedLab(authored.first, nil) - projectedLab(authored.second, nil)).Magnitude
		if intended > 0 then
			goal = intended
		end
	end
	local best, leastChange = 0, math.huge
	local result: { [string]: Color3 }? = nil
	for _, a in ipairs(first) do
		for _, b in ipairs(second) do
			local distance = (a.lab - b.lab).Magnitude
			local score = if distance + gapTolerance >= goal then goal else distance
			local change = a.cost + b.cost
			if authored and a.simulated == b.simulated then
				continue
			end
			if distance > 0 and (score > best or (score == best and change < leastChange)) then
				best, leastChange = score, change
				result = { [roles[1]] = a.color, [roles[2]] = b.color }
			end
		end
	end
	if not result then
		return nil, "indistinguishable"
	end
	return result, nil
end

function ChromaCues.matchPalette(recipe: Recipe, backgroundOrOptions: (Color3 | MatchOptions)?, options: MatchOptions?): ({ [string]: Color3 }?, string?)
	local background, settings = pairSettings(backgroundOrOptions, options)
	return matchPair(recipe, background, settings, nil)
end

function ChromaCues.matchColors(first: Color3, second: Color3, backgroundOrOptions: (Color3 | MatchOptions)?, options: MatchOptions?): ({ [string]: Color3 }?, string?)
	local background, settings = pairSettings(backgroundOrOptions, options)
	if ChromaCues.resolveMode(settings.mode) == "original" then
		return { first = first, second = second }, nil
	end
	local authored = { first = first, second = second }
	return matchPair({
		surface = "Authored pair",
		task = "Distinguish the two roles",
		states = {
			first = { colors = alternatives(first), cue = "" },
			second = { colors = alternatives(second), cue = "" },
		},
	}, background, settings, authored)
end

export type ModeOverrides = { [string]: Color3 }

-- Rank candidate colors by modeled appearance after checking the known backing.
function ChromaCues.adaptColor(source: Color3, mode: unknown, background: Color3?, overrides: ModeOverrides?): Color3
	local selected = ChromaCues.resolveMode(mode)
	if selected == "original" then
		return source
	end
	local pin = if overrides then overrides[selected] else nil
	if pin then
		return pin
	end
	local matrix = matrices[selected]
	local neutral = source.R == source.G and source.G == source.B
	if neutral and not background then
		return source
	end

	local intended = projectedLab(source, nil)
	local best = source
	local distance = math.huge
	local function consider(candidate: Color3)
		local score = (projectedLab(candidate, matrix) - intended).Magnitude
		if score < distance or (score == distance and best ~= source and candidate:ToHex() < best:ToHex()) then
			best, distance = candidate, score
		end
	end

	local function addCandidate(candidate: Color3)
		if not background or ChromaCues.contrastRatio(candidate, background) >= 4.5 then
			consider(candidate)
			return
		end
		for _, endpoint in { palette.black, Color3.new(1, 1, 1) } do
			if ChromaCues.contrastRatio(endpoint, background) < 4.5 then
				continue
			end
			local low, high = 0, 1
			local qualifying = endpoint
			for _ = 1, 10 do
				local amount = (low + high) / 2
				local tone = Color3.fromHex(candidate:Lerp(endpoint, amount):ToHex())
				if ChromaCues.contrastRatio(tone, background) >= 4.5 then
					high, qualifying = amount, tone
				else
					low = amount
				end
			end
			consider(qualifying)
		end
	end

	addCandidate(source)
	if not neutral then
		for _, candidate in palette do
			addCandidate(candidate)
		end
	end
	return best
end

-- Match the final swatches to roles with minimum total authored-color change.
-- The Hungarian algorithm augments the assignment by one role each pass.
local function assignSwatches(costs: { { number } }): { number }
	local count = #costs
	local rolePrice = table.create(count, 0)
	local swatchPrice = table.create(count, 0)
	local owner = table.create(count, 0)
	local previous = table.create(count, 0)

	for role = 1, count do
		-- Swatch zero starts the search with the role awaiting assignment.
		owner[0] = role
		local current = 0
		local visited = {}
		local slack = table.create(count, math.huge)
		repeat
			visited[current] = true
			local row = owner[current]
			local step, nextSwatch = math.huge, 0
			for swatch = 1, count do
				if visited[swatch] then
					continue
				end
				local remaining = costs[row][swatch] - rolePrice[row] - swatchPrice[swatch]
				if remaining < slack[swatch] then
					slack[swatch] = remaining
					previous[swatch] = current
				end
				if slack[swatch] < step then
					step, nextSwatch = slack[swatch], swatch
				end
			end

			rolePrice[role] += step
			for swatch = 1, count do
				if visited[swatch] then
					rolePrice[owner[swatch]] += step
					swatchPrice[swatch] -= step
				else
					slack[swatch] -= step
				end
			end
			current = nextSwatch
		until owner[current] == 0

		repeat
			local prior = previous[current]
			owner[current] = owner[prior]
			current = prior
		until current == 0
	end

	owner[0] = nil
	return owner
end

-- Select a category palette once when its inputs change. Compare every candidate to
-- the colors already reserved by the group, including the player's fixed choices.
function ChromaCues.matchGroup(authored: { [string]: Color3 }, mode: unknown, background: Color3?, roleOverrides: { [string]: Color3 }?): ({ [string]: Color3 }?, string?)
	local selected = ChromaCues.resolveMode(mode)
	if selected == "original" then
		return table.clone(authored), nil
	end
	local pins = roleOverrides or {}
	for role in pins do
		assert(authored[role], "Unknown group role: " .. role)
	end

	local roles: { string } = {}
	for role in authored do
		table.insert(roles, role)
	end
	table.sort(roles)

	local matrix = matrices[selected]
	local function swatch(color: Color3)
		return {
			color = color,
			rgb = rgbKey(color),
			simulated = rgbKey(ChromaCues.simulateColor(color, selected)),
			lab = projectedLab(color, matrix),
			authoredLab = projectedLab(color, nil),
			nearest = math.huge,
		}
	end

	local result: { [string]: Color3 } = {}
	local usedRGB: { [number]: boolean } = {}
	local usedSimulated: { [number]: boolean } = {}
	local fixed = {}
	local free: { string } = {}
	for _, role in roles do
		local pin = pins[role]
		if not pin then
			table.insert(free, role)
			continue
		end
		if background and ChromaCues.contrastRatio(pin, background) < 4.5 then
			return nil, "contrast"
		end
		local item = swatch(pin)
		if usedRGB[item.rgb] or usedSimulated[item.simulated] then
			return nil, "indistinguishable"
		end
		usedRGB[item.rgb], usedSimulated[item.simulated] = true, true
		table.insert(fixed, item)
		result[role] = pin
	end
	if #free == 0 then
		return result, nil
	end

	if #roles == 1 then
		local role = free[1]
		return { [role] = ChromaCues.adaptColor(authored[role], selected, background) }, nil
	end

	-- Preserve the authored spacing when the model supports it. Repeated authored
	-- colors have no spacing to preserve, so seek the full candidate spacing.
	local intent = {}
	local baseline = table.clone(result)
	local baselineSwatches = table.clone(fixed)
	local baselineRGB = table.clone(usedRGB)
	local baselineSimulated = table.clone(usedSimulated)
	local baselineValid = true
	local baselineGap = math.huge
	local targetGap = math.huge
	for index, role in roles do
		local color = authored[role]
		intent[role] = projectedLab(color, nil)
		for prior = 1, index - 1 do
			targetGap = math.min(targetGap, (intent[role] - intent[roles[prior]]).Magnitude)
		end
		if pins[role] or not baselineValid then
			continue
		end

		local item = swatch(color)
		if baselineRGB[item.rgb] or baselineSimulated[item.simulated]
			or (background and ChromaCues.contrastRatio(color, background) < 4.5) then
			baselineValid = false
			continue
		end
		for _, other in baselineSwatches do
			baselineGap = math.min(baselineGap, (item.lab - other.lab).Magnitude)
		end
		table.insert(baselineSwatches, item)
		baselineRGB[item.rgb], baselineSimulated[item.simulated] = true, true
		baseline[role] = color
	end
	if targetGap == 0 then
		targetGap = math.huge
	end
	if baselineValid and baselineGap + gapTolerance >= targetGap then
		return baseline, nil
	end

	local pool = {}
	local added: { [number]: boolean } = {}
	local function add(color: Color3)
		local key = rgbKey(color)
		if added[key] or usedRGB[key] or (background and ChromaCues.contrastRatio(color, background) < 4.5) then
			return
		end
		local item = swatch(color)
		if usedSimulated[item.simulated] then
			return
		end
		added[key] = true
		for _, other in fixed do
			item.nearest = math.min(item.nearest, (item.lab - other.lab).Magnitude)
		end
		table.insert(pool, item)
	end

	for _, role in free do
		add(authored[role])
		add(ChromaCues.adaptColor(authored[role], selected, background))
	end
	-- A shared RGB grid includes dark options for light surfaces and light options
	-- for dark surfaces, even when all of the authored colors are identical.
	local levels = { 0, 12, 31, 51, 102, 153, 204, 237, 255 }
	for _, r in levels do
		for _, g in levels do
			for _, b in levels do
				add(Color3.fromRGB(r, g, b))
			end
		end
	end

	local chosen = {}
	local firstRole = free[1]
	for _, role in free do
		local color = authored[role]
		if color.R == color.G and color.G == color.B and (not background or ChromaCues.contrastRatio(color, background) >= 4.5) then
			firstRole = role
			break
		end
	end
	local firstIntent = projectedLab(authored[firstRole], nil)
	local groupGap = math.huge
	for _ = 1, #free do
		local best = nil
		local largestGap, smallestShift = -1, math.huge
		for _, candidate in pool do
			if usedRGB[candidate.rgb] or usedSimulated[candidate.simulated] then
				continue
			end
			local gap = candidate.nearest
			-- Start near the first role when there are no fixed colors.
			local shift = if gap == math.huge then (candidate.lab - firstIntent).Magnitude else 0
			if gap > largestGap or (gap == largestGap and shift < smallestShift) then
				best, largestGap, smallestShift = candidate, gap, shift
			end
		end
		if not best then
			return nil, "indistinguishable"
		end
		groupGap = math.min(groupGap, best.nearest)
		table.insert(chosen, best)
		usedRGB[best.rgb], usedSimulated[best.simulated] = true, true
		for _, candidate in pool do
			candidate.nearest = math.min(candidate.nearest, (candidate.lab - best.lab).Magnitude)
		end
	end

	-- The farthest-point search can miss a feasible authored layout.
	groupGap = math.min(groupGap, targetGap)
	if baselineValid and baselineGap + gapTolerance >= groupGap then
		return baseline, nil
	end

	-- Restore familiar colors while keeping every adjustable pair at the chosen gap.
	local assigned = {}
	for _, role in free do
		for index, candidate in chosen do
			if candidate.rgb == rgbKey(authored[role]) then
				assigned[role] = candidate
				table.remove(chosen, index)
				break
			end
		end
	end
	for _, role in free do
		if not assigned[role] then
			local nearestIndex, leastChange = 1, math.huge
			for index, candidate in chosen do
				local change = (candidate.authoredLab - intent[role]).Magnitude
				if change < leastChange then
					nearestIndex, leastChange = index, change
				end
			end
			assigned[role] = table.remove(chosen, nearestIndex)
		end
	end
	for _, role in free do
		local best = assigned[role]
		usedRGB[best.rgb], usedSimulated[best.simulated] = nil, nil
		local leastChange = (best.authoredLab - intent[role]).Magnitude
		for _, candidate in pool do
			local change = (candidate.authoredLab - intent[role]).Magnitude
			if change >= leastChange or usedRGB[candidate.rgb] or usedSimulated[candidate.simulated] then
				continue
			end
			local gap = math.huge
			for _, pin in fixed do
				gap = math.min(gap, (candidate.lab - pin.lab).Magnitude)
			end
			for other, item in assigned do
				if other ~= role then
					gap = math.min(gap, (candidate.lab - item.lab).Magnitude)
				end
			end
			if gap + gapTolerance >= groupGap then
				best, leastChange = candidate, change
			end
		end
		usedRGB[best.rgb], usedSimulated[best.simulated] = true, true
		assigned[role] = best
	end

	-- Assign the current swatch set to its closest authored roles before searching
	-- their neighborhoods, then repeat the assignment if any swatches improved.
	local function matchSelected()
		local costs = {}
		for index, role in free do
			local row = {}
			for swatch, originalRole in free do
				row[swatch] = (assigned[originalRole].authoredLab - intent[role]).Magnitude
			end
			costs[index] = row
		end
		local matched = {}
		for swatch, index in assignSwatches(costs) do
			matched[free[index]] = assigned[free[swatch]]
		end
		return matched
	end
	assigned = matchSelected()

	-- Use the actual spacing obtained above as the floor for every local move.
	local floor = math.huge
	for index, role in free do
		local item = assigned[role]
		for _, pin in fixed do
			floor = math.min(floor, (item.lab - pin.lab).Magnitude)
		end
		for prior = 1, index - 1 do
			floor = math.min(floor, (item.lab - assigned[free[prior]].lab).Magnitude)
		end
	end

	local changed = false
	for _, role in free do
		local best = assigned[role]
		local reference = intent[role]
		local bestChange = (best.authoredLab - reference).Magnitude
		if bestChange == 0 then
			continue
		end
		local modeledLimit = (best.lab - reference).Magnitude
		usedRGB[best.rgb], usedSimulated[best.simulated] = nil, nil
		local function consider(color: Color3)
			local change = (projectedLab(color, nil) - reference).Magnitude
			if change >= bestChange or usedRGB[rgbKey(color)]
				or (background and ChromaCues.contrastRatio(color, background) < 4.5) then
				return
			end
			local item = swatch(color)
			if usedSimulated[item.simulated] or (item.lab - reference).Magnitude > modeledLimit then
				return
			end
			for _, pin in fixed do
				if (item.lab - pin.lab).Magnitude < floor then
					return
				end
			end
			for other, neighbor in assigned do
				if other ~= role and (item.lab - neighbor.lab).Magnitude < floor then
					return
				end
			end
			best, bestChange = item, change
		end

		consider(authored[role])
		for _, step in { 16, 8, 4, 2, 1 } do
			local key = best.rgb
			local red = bit32.extract(key, 16, 8)
			local green = bit32.extract(key, 8, 8)
			local blue = bit32.extract(key, 0, 8)
			for dr = -step, step, step do
				for dg = -step, step, step do
					for db = -step, step, step do
						consider(Color3.fromRGB(math.clamp(red + dr, 0, 255), math.clamp(green + dg, 0, 255), math.clamp(blue + db, 0, 255)))
					end
				end
			end
		end

		changed = changed or best ~= assigned[role]
		assigned[role] = best
		usedRGB[best.rgb], usedSimulated[best.simulated] = true, true
	end
	if changed then
		assigned = matchSelected()
	end
	-- A pair can improve together even if moving either swatch alone closes a gap.
	local movable = {}
	local count = math.min(#free, 16)
	for index = 0, count - 1 do
		table.insert(movable, free[math.floor(index * #free / count) + 1])
	end
	local trialPool = table.clone(pool)
	local known = table.clone(added)
	local function addTrial(color: Color3)
		local key = rgbKey(color)
		color = Color3.fromRGB(bit32.extract(key, 16, 8), bit32.extract(key, 8, 8), bit32.extract(key, 0, 8))
		if known[key] or (background and ChromaCues.contrastRatio(color, background) < 4.5) then
			return
		end
		known[key] = true
		table.insert(trialPool, swatch(color))
	end
	for _, role in movable do
		local color = authored[role]
		addTrial(assigned[role].color)
		for step = 1, 15 do
			local fraction = step / 16
			addTrial(color:Lerp(Color3.new(1, 1, 1), fraction))
			addTrial(color:Lerp(Color3.new(0, 0, 0), fraction))
			addTrial(color:Lerp(assigned[role].color, fraction))
		end
	end

	local measuredFloor = math.huge
	for index, role in free do
		local item = assigned[role]
		for _, pin in fixed do
			measuredFloor = math.min(measuredFloor, (item.lab - pin.lab).Magnitude)
		end
		for prior = 1, index - 1 do
			measuredFloor = math.min(measuredFloor, (item.lab - assigned[free[prior]].lab).Magnitude)
		end
	end
	local function conflicts(a, b)
		return a.rgb == b.rgb or a.simulated == b.simulated or (a.lab - b.lab).Magnitude < measuredFloor
	end

	local ranked = {}
	for _, role in movable do
		local order = {}
		for index, item in trialPool do
			table.insert(order, { index = index, cost = (item.authoredLab - intent[role]).Magnitude })
		end
		table.sort(order, function(a, b)
			return if a.cost == b.cost then a.index < b.index else a.cost < b.cost
		end)
		ranked[role] = order
	end

	for _ = 1, 2 do
		-- At most two roles may move this pass. A third collision rules a color out.
		local blockers = {}
		for index, item in trialPool do
			local blocked = false
			for _, pin in fixed do
				if conflicts(item, pin) then
					blocked = true
					break
				end
			end
			if blocked then
				continue
			end
			local owners = {}
			for _, role in free do
				if conflicts(item, assigned[role]) then
					table.insert(owners, role)
					if #owners == 3 then
						break
					end
				end
			end
			if #owners <= 2 then
				blockers[index] = owners
			end
		end
		local function choices(role: string, partner: string)
			local matches = {}
			for _, choice in ranked[role] do
				local owners = blockers[choice.index]
				if owners and (not owners[1] or owners[1] == role or owners[1] == partner)
					and (not owners[2] or owners[2] == role or owners[2] == partner) then
					table.insert(matches, choice)
					if #matches == 16 then
						break
					end
				end
			end
			return matches
		end

		local gain = 0
		local changes = nil
		for index, role in movable do
			for prior = 1, index - 1 do
				local other = movable[prior]
				local current = (assigned[role].authoredLab - intent[role]).Magnitude
					+ (assigned[other].authoredLab - intent[other]).Magnitude
				local first, second = choices(role, other), choices(other, role)
				for _, a in first do
					for _, b in second do
						local saving = current - a.cost - b.cost
						if saving <= gain then
							break
						end
						if not conflicts(trialPool[a.index], trialPool[b.index]) then
							gain = saving
							changes = { [role] = trialPool[a.index], [other] = trialPool[b.index] }
							break
						end
					end
				end
			end
		end
		if not changes then
			break
		end
		for role, item in changes do
			assigned[role] = item
		end
		assigned = matchSelected()
	end
	for role, item in assigned do
		result[role] = item.color
	end
	return result, nil
end

export type ModeColors = { original: Color3, protan: Color3, deutan: Color3, tritan: Color3 }

function ChromaCues.suggestColors(authored: Color3, background: Color3?, overrides: ModeOverrides?): ModeColors
	return {
		original = authored,
		protan = ChromaCues.adaptColor(authored, "protan", background, overrides),
		deutan = ChromaCues.adaptColor(authored, "deutan", background, overrides),
		tritan = ChromaCues.adaptColor(authored, "tritan", background, overrides),
	}
end

-- Apply a transform to an authored property while retaining its native representation.
function ChromaCues.mapAppearance(value: Color3 | ColorSequence | Vector3, transform: (Color3) -> Color3): Color3 | ColorSequence | Vector3
	if typeof(value) == "ColorSequence" then
		local points = {}
		for _, point in value.Keypoints do
			table.insert(points, ColorSequenceKeypoint.new(point.Time, transform(point.Value)))
		end
		return ColorSequence.new(points)
	elseif typeof(value) == "Vector3" then
		local source = Color3.new(math.clamp(value.X, 0, 1), math.clamp(value.Y, 0, 1), math.clamp(value.Z, 0, 1))
		local color = transform(source)
		return if color == source then value else Vector3.new(color.R, color.G, color.B)
	end
	return transform(value)
end

function ChromaCues.colorProperty(target: Instance): string?
	if target:IsA("ImageLabel") or target:IsA("ImageButton") or target:IsA("ViewportFrame") then
		return "ImageColor3"
	elseif target:IsA("TextLabel") or target:IsA("TextButton") or target:IsA("TextBox") then
		return "TextColor3"
	elseif target:IsA("ScrollingFrame") then
		return "ScrollBarImageColor3"
	elseif target:IsA("VideoFrame") or target:IsA("Frame") then
		return "BackgroundColor3"
	elseif target:IsA("Decal") or target:IsA("GuiBase3d") then
		return "Color3"
	elseif target:IsA("SurfaceAppearance") or target:IsA("UIStroke") or target:IsA("Light") or target:IsA("Smoke") or target:IsA("Fire") then
		return "Color"
	elseif target:IsA("DataModelMesh") then
		return "VertexColor"
	elseif target:IsA("Highlight") then
		return "FillColor"
	elseif target:IsA("Sparkles") then
		return "SparkleColor"
	elseif target:IsA("UIGradient") or target:IsA("ParticleEmitter") or target:IsA("Trail") or target:IsA("Beam") then
		return "Color"
	elseif target:IsA("BasePart") and not target:IsA("Terrain") then
		return "Color"
	end
	return nil
end

function ChromaCues.captureColor(target: Instance): (() -> ())?
	local property = ChromaCues.colorProperty(target)
	if not property then
		return nil
	end
	local object = target :: any
	local original = object[property]
	return function ()
		object[property] = original
	end
end

function ChromaCues.applyColor(target: Instance, color: Color3): boolean
	local property = ChromaCues.colorProperty(target)
	if not property then
		return false
	end
	local object = target :: any
	if property == "VertexColor" then
		object[property] = Vector3.new(color.R, color.G, color.B)
	elseif target:IsA("UIGradient") or target:IsA("ParticleEmitter") or target:IsA("Trail") or target:IsA("Beam") then
		object[property] = ColorSequence.new(color)
	else
		object[property] = color
	end
	return true
end

-- Return an actual visible texel so a connected-region seed always lies on the sampled color.
function ChromaCues.sampleSwatch(image: EditableImage, pixel: Vector2, width: number): (Color3?, Vector2?)
	assert(width == 1 or width == 3 or width == 5 or width == 9, "Expected sample width 1, 3, 5 or 9")
	local size = image.Size
	local x, y = math.floor(pixel.X), math.floor(pixel.Y)
	if x < 0 or y < 0 or x >= size.X or y >= size.Y then
		return nil, nil
	end
	local radius = math.floor(width / 2)
	local left, top = math.max(0, x - radius), math.max(0, y - radius)
	local columns = math.min(size.X - 1, x + radius) - left + 1
	local rows = math.min(size.Y - 1, y + radius) - top + 1
	local bytes = image:ReadPixelsBuffer(Vector2.new(left, top), Vector2.new(columns, rows))
	local sums = Vector3.zero
	local weight = 0
	for offset = 0, buffer.len(bytes) - 4, 4 do
		local alpha = buffer.readu8(bytes, offset + 3)
		local rgb = Vector3.new(buffer.readu8(bytes, offset), buffer.readu8(bytes, offset + 1), buffer.readu8(bytes, offset + 2))
		sums += rgb * alpha
		weight += alpha
	end
	if weight == 0 then
		return nil, nil
	end
	local mean = sums / weight
	local bestColor: Color3? = nil
	local bestPixel: Vector2? = nil
	local bestError, bestDistance = math.huge, math.huge
	for offset = 0, buffer.len(bytes) - 4, 4 do
		if buffer.readu8(bytes, offset + 3) == 0 then
			continue
		end
		local rgb = Vector3.new(buffer.readu8(bytes, offset), buffer.readu8(bytes, offset + 1), buffer.readu8(bytes, offset + 2))
		local errorVector = rgb - mean
		local errorSquared = errorVector:Dot(errorVector)
		local index = offset / 4
		local point = Vector2.new(left + index % columns, top + math.floor(index / columns))
		local distance = (point - pixel).Magnitude
		if errorSquared < bestError or (errorSquared == bestError and distance < bestDistance) then
			bestColor = Color3.fromRGB(rgb.X, rgb.Y, rgb.Z)
			bestPixel = point
			bestError, bestDistance = errorSquared, distance
		end
	end
	return bestColor, bestPixel
end

-- Replace an exact 8-bit RGB swatch in an EditableImage RGBA buffer.
function ChromaCues.replaceSwatch(pixels: buffer, source: Color3, replacement: Color3): number
	local size = buffer.len(pixels)
	assert(size % 4 == 0, "Expected four RGBA bytes per pixel")

	local function rgb24(color: Color3): number
		local r = math.round(math.clamp(color.R, 0, 1) * 255)
		local g = math.round(math.clamp(color.G, 0, 1) * 255)
		local b = math.round(math.clamp(color.B, 0, 1) * 255)
		return r + g * 256 + b * 65536
	end

	local from = rgb24(source)
	local to = rgb24(replacement)
	if from == to then
		return 0
	end

	local changed = 0
	for offset = 0, size - 4, 4 do
		local rgba = buffer.readu32(pixels, offset)
		local alpha = bit32.band(rgba, 0xFF000000)
		if alpha ~= 0 and bit32.band(rgba, 0xFFFFFF) == from then
			buffer.writeu32(pixels, offset, alpha + to)
			changed += 1
		end
	end

	return changed
end

-- Match connected shades of a swatch using its RGB differences, which cancel a neutral offset.
function ChromaCues.replaceShadedSwatch(
	pixels: buffer,
	width: number,
	height: number,
	source: Color3,
	replacement: Color3,
	seed: Vector2?
): number
	local count = width * height
	assert(width > 0 and height > 0 and width % 1 == 0 and height % 1 == 0 and count * 4 == buffer.len(pixels))
	if source == replacement then
		return 0
	end

	local r = math.round(source.R * 255)
	local g = math.round(source.G * 255)
	local b = math.round(source.B * 255)
	local dr = math.round(replacement.R * 255) - r
	local dg = math.round(replacement.G * 255) - g
	local db = math.round(replacement.B * 255) - b
	local rg, gb, br = r - g, g - b, b - r
	local length = rg * rg + gb * gb + br * br
	local visited = buffer.create(count)
	local queue = buffer.create(count * 4)
	local head, tail = 0, 0
	local changed = 0

	local function visit(index: number, anchor: boolean)
		if buffer.readu8(visited, index) ~= 0 then
			return
		end
		if not anchor then
			buffer.writeu8(visited, index, 1)
		end

		local offset = index * 4
		if buffer.readu8(pixels, offset + 3) == 0 then
			return
		end
		local red = buffer.readu8(pixels, offset)
		local green = buffer.readu8(pixels, offset + 1)
		local blue = buffer.readu8(pixels, offset + 2)
		local coverage = 1
		if red ~= r or green ~= g or blue ~= b then
			if length < 24 * 24 then
				return
			end
			if anchor and not seed and math.max(math.abs(red - r), math.abs(green - g), math.abs(blue - b)) > 8 then
				return
			end
			local a, c, d = red - green, green - blue, blue - red
			local projection = (a * rg + c * gb + d * br) / length
			local error = math.max(math.abs(a - projection * rg), math.abs(c - projection * gb), math.abs(d - projection * br))
			if projection < 0.12 or projection > 1.35 or error > 3 + projection * 8 then
				return
			end
			coverage = math.min(1, projection)
		end

		buffer.writeu8(visited, index, 1)
		buffer.writeu32(queue, tail * 4, index)
		tail += 1

		local newRed = math.round(math.clamp(red + dr * coverage, 0, 255))
		local newGreen = math.round(math.clamp(green + dg * coverage, 0, 255))
		local newBlue = math.round(math.clamp(blue + db * coverage, 0, 255))
		if newRed ~= red or newGreen ~= green or newBlue ~= blue then
			buffer.writeu8(pixels, offset, newRed)
			buffer.writeu8(pixels, offset + 1, newGreen)
			buffer.writeu8(pixels, offset + 2, newBlue)
			changed += 1
		end
	end

	if seed then
		local x, y = math.floor(seed.X), math.floor(seed.Y)
		if not (x >= 0 and x < width and y >= 0 and y < height) then
			return 0
		end
		visit(y * width + x, true)
	else
		for index = 0, count - 1 do
			visit(index, true)
		end
	end

	while head < tail do
		local index = buffer.readu32(queue, head * 4)
		head += 1
		local x = index % width
		if x > 0 then
			visit(index - 1, false)
		end
		if x < width - 1 then
			visit(index + 1, false)
		end
		if index >= width then
			visit(index - width, false)
		end
		if index + width < count then
			visit(index + width, false)
		end
	end
	return changed
end

function ChromaCues.imageProperty(target: Instance): string?
	if target:IsA("ImageLabel") or target:IsA("ImageButton") then
		return "ImageContent"
	elseif target:IsA("Decal") then
		return "ColorMapContent"
	elseif target:IsA("MeshPart") or target:IsA("FileMesh") then
		return "TextureContent"
	end
	return nil
end

-- Build a private copy so shared textures keep their authored pixels.
function ChromaCues.recolorImage(content: Content, source: Color3, replacement: Color3, seed: Vector2?): EditableImage?
	if source == replacement then
		return nil
	end
	local assets = game:GetService("AssetService")
	local image: EditableImage? = nil
	local ok, changed = pcall(function ()
		local original = content.Object
		local pixels
		if typeof(original) == "Instance" and original:IsA("EditableImage") then
			local size = original.Size
			image = assets:CreateEditableImage({ Size = size })
			pixels = original:ReadPixelsBuffer(Vector2.zero, size)
		else
			image = assets:CreateEditableImageAsync(content)
		end
		local variant = image
		if not variant then
			return false
		end
		pixels = pixels or variant:ReadPixelsBuffer(Vector2.zero, variant.Size)
		if ChromaCues.replaceShadedSwatch(pixels, variant.Size.X, variant.Size.Y, source, replacement, seed) == 0 then
			return false
		end
		variant:WritePixelsBuffer(Vector2.zero, variant.Size, pixels)
		return true
	end)
	if ok and changed then
		return image
	end
	if image then
		image:Destroy()
	end
	return nil
end

return table.freeze(ChromaCues)
