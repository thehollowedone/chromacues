# Integrate with your own Luau

Your UI, settings, saved preferences, and render loop stay in your experience. Use the runtime module as a color resolver, or let the optional tag client write supported properties. For a property your own renderer animates, give that renderer the resolved color.

## Simulate a color or choose a replacement

This legend uses `matchGroup` to assign eight roles together. The Tritan example pins blue to keep the marker recognizable. The matcher picks the other seven colors, and Protan and Deutan use automatic matching. The role keys are the lowercase English color names on the left. Each mode heading names color pairs worth checking first. Read across from an authored color: **Before** previews it under that mode, **Suggested** is the RGB to draw on the example panel (`#182232`), and **After** previews the suggested color under the same model. Circles show the simulations. Draw the color in the bar. Repeated hex values in Authored and Suggested mean the matcher kept that role's color.

![Eight authored colors with common color confusions and simulated before, suggested RGB, and simulated after values for Protan, Deutan, and Tritan.](assets/group-color-overview.svg)

Read down each **After** column to compare roles. Protan keeps the authored orange, cyan and gray. In Deutan, blue and violet are easier to distinguish in the simulation after matching. In Tritan, the authored blue looks deep teal (`#007B92`). The automatic replacement looks pale blue-gray (`#B0C1CF`), so this example pins a more saturated blue (`#6487E1`) that simulates as brighter teal (`#149BA9`). The matcher also adjusts the surrounding colors. The closest pair is farther apart in both models for this legend. [Measurements for this legend](design.md#check-the-closest-pair-in-a-legend)

To reproduce the example, use the eight authored colors below as `authored` and pass the pin only in Tritan mode. In a live experience, use a player's saved color preference when they provide one.

```luau
local mode = ChromaCues.resolveMode(player:GetAttribute("ChromaMode"))
local pins = if mode == "tritan" then { blue = Color3.fromHex("#6487E1") } else nil
local colors = ChromaCues.matchGroup(authored, mode, Color3.fromHex("#182232"), pins)
```

<details>
<summary>Read the mode notes or copy the hex values</summary>

**Protan:** check red against green and red warnings against dark scenery. **Deutan:** check red against green, and compare blue with violet. **Tritan:** check blue against green; some players also have difficulty with yellow and pink or purple and red. The exact shades, brightness, and individual vision matter. [National Eye Institute guide](https://www.nei.nih.gov/eye-health-information/eye-conditions-and-diseases/color-blindness/types-color-vision-deficiency)

Among these eight inputs, blue and violet are closest in the Protan and Deutan simulations. Red and orange are closest in Tritan. Off uses the authored color.

| Authored | Mode | Simulated before | Suggested RGB | Simulated after |
| --- | --- | --- | --- | --- |
| Red `#FF0000` | Protan | `#6D5F00` | `#FF3947` | `#766D46` |
| Red `#FF0000` | Deutan | `#A39000` | `#FFBF96` | `#E0D296` |
| Red `#FF0000` | Tritan | `#FF000F` | `#FF3A37` | `#FF003C` |
| Green `#00A65A` | Protan | `#A69754` | `#00C969` | `#C9B761` |
| Green `#00A65A` | Deutan | `#968C5F` | `#66991F` | `#99892C` |
| Green `#00A65A` | Tritan | `#00A494` | `#00CA69` | `#00C7B3` |
| Orange `#F58220` | Protan | `#A49103` | `#F58220` | `#A49103` |
| Orange `#F58220` | Deutan | `#C0AB1E` | `#F98628` | `#C3AF26` |
| Orange `#F58220` | Tritan | `#FF6870` | `#F7A158` | `#FF8F90` |
| Yellow `#FFD447` | Protan | `#EBD131` | `#FBE259` | `#F7DC48` |
| Yellow `#FFD447` | Deutan | `#F6DD4F` | `#FFEF39` | `#FFEF48` |
| Yellow `#FFD447` | Tritan | `#FFC3B8` | `#FFD753` | `#FFC6BC` |
| Cyan `#25C9CE` | Protan | `#BABFCF` | `#25C9CE` | `#BABFCF` |
| Cyan `#25C9CE` | Deutan | `#A4AFCF` | `#69DADD` | `#BAC3DE` |
| Cyan `#25C9CE` | Tritan | `#00D0CA` | `#00EDED` | `#00F5ED` |
| Blue `#375BDB` | Protan | `#006EDF` | `#0098EE` | `#6E9CF2` |
| Blue `#375BDB` | Deutan | `#005FD9` | `#4E83F7` | `#1C81F5` |
| Blue `#375BDB` | Tritan | `#007B92` | `#6487E1` | `#149BA9` |
| Violet `#8847C9` | Protan | `#0067CD` | `#EB35CC` | `#3977D0` |
| Violet `#8847C9` | Deutan | `#1C68C6` | `#ED66FF` | `#7BA5FB` |
| Violet `#8847C9` | Tritan | `#7C6382` | `#CF51E1` | `#D26892` |
| Gray `#999999` | Protan | `#999999` | `#999999` | `#999999` |
| Gray `#999999` | Deutan | `#999999` | `#999999` | `#999999` |
| Gray `#999999` | Tritan | `#999999` | `#9F9F9F` | `#9F9F9F` |

</details>

**If the colors mean different things, choose them together.** A single call to `adaptColor` aims to approximate each authored color's appearance under the selected model and checks contrast against the supplied background. Two independently chosen replacements can end up closer together.

For example, consider the red and green in this chart as opposing team markers on the same dark panel. Here is their separation in the library's endpoint simulation, measured as Euclidean distance in Oklab. Larger numbers mean the two simulated colors are farther apart. These numbers measure the model's output; a player's ability to recognize the teams still needs a gameplay test.

| Mode | Authored red and green | Adapted separately with `adaptColor` | Chosen together with `matchColors` |
| --- | ---: | ---: | ---: |
| Protan | 0.191 | 0.045 | 0.365 |
| Deutan | 0.074 | 0.116 | 0.382 |
| Tritan | 0.365 | 0.365 | 0.386 |

Use [pair matching](#match-two-related-cues) for allies and opponents. Give each team its own shape or label as well.

```luau
local ChromaCues = require(game:GetService("ReplicatedStorage"):WaitForChild("ChromaCues"))
local authored = Color3.fromRGB(255, 0, 0)
local player = game:GetService("Players").LocalPlayer
local playerColor = ChromaCues.adaptColor(authored, player:GetAttribute("ChromaMode"))
```

Use that same line in your UI or world renderer whenever the player's setting changes. Pass the original authored color each time. An unset setting or Off returns that color. Protan, Deutan, and Tritan each select their own replacement automatically. The tag client already listens for changes if you use tagged objects.

The background is optional. When you know the opaque color behind the warning, pass it as the third argument to also check contrast. The illustrated comparison uses `panel = Color3.fromRGB(24, 34, 50)`. ChromaCues targets at least 4.5:1 for automatic replacements against that color. WCAG AA uses 4.5:1 for ordinary text and 3:1 for large text. Required visual details of controls and meaningful graphics generally use 3:1 against adjacent colors. For textured or changing backgrounds, check the rendered result in context. [W3C text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) · [W3C non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)

To customize a mode, pass a table containing just the colors you want to pin. Here the designer picked a particular orange for Tritan. The other two modes still use automatic matching. A pinned color is used exactly as supplied, so check it against your background.

```luau
local panel = Color3.fromRGB(24, 34, 50) -- Use nil when the background is unknown.
local overrides = { tritan = Color3.fromHex("#FFA64D") }
local playerColor = ChromaCues.adaptColor(authored, player:GetAttribute("ChromaMode"), panel, overrides)
```

For a developer simulation, use `ChromaCues.simulateColor(authored, player:GetAttribute("ChromaMode"))`. For all four variants of one color, use `ChromaCues.suggestColors(authored, panel, overrides)`. The simulation models a single opaque sRGB color at the Machado endpoint for the mode. The Tritan endpoint approximates tritanomaly. Individual vision and scene lighting vary. To preview an adapted design, pass the replacement color through `simulateColor` too. You can copy the suggested colors into your own theme and ship the theme alone. [Model and testing notes](design.md)

## Keep a map legend distinct

Pass the colors that appear together in one table, keyed by what they mean in your experience. Resolve the whole table when the mode, background, or player preferences change. The matcher keeps the authored colors when they already meet the modeled spacing goal, remain distinct, and pass any background contrast check. Otherwise it looks for nearby replacements that preserve the separation the search found. [How spacing is scored](design.md#check-the-closest-pair-in-a-legend)

```luau
local authored = {
    ally = Color3.fromHex("#00A65A"),
    enemy = Color3.fromHex("#FF0000"),
    objective = Color3.fromHex("#F58220"),
    inactive = Color3.fromHex("#999999"),
}
local mode = player:GetAttribute("ChromaMode")
local pins = { inactive = authored.inactive }
local colors, reason = ChromaCues.matchGroup(authored, mode, panel.BackgroundColor3, pins)
renderLegend(colors or authored)
```

Here `renderLegend` is your UI's drawing function. The background and pins are optional. Supply your player’s saved role preferences as the pins for the selected mode. Each role needs an icon, label, or pattern too: different RGB values can be too close to distinguish during play. [Preference research and palette measurements](design.md#what-preference-studies-tell-us) A successful adaptation gives each role a different 8-bit RGB value and a distinct 8-bit simulated appearance. Off returns the authored palette, including any duplicates. A pin that fails the supplied background's 4.5:1 contrast target returns `nil, "contrast"`. Conflicting pins or an exhausted candidate set return `nil, "indistinguishable"`. Keep role labels or icons in the fallback UI. Use this call in the renderer that owns your legend. Independently tagged objects need their normal tag setup and do not automatically form a group.

## Match two related cues

Leave `ChromaMode` unset or set it to `"off"` to use the game's art as authored. The client performs zero color writes on initial load in this mode. Changing back restores the latest observed authored property, including gradient keypoints. Existing saves that use `"original"` also select Off. For compatibility, `resolveMode("off")` returns the palette key `"original"`. A mode comes from the player's selection or a setting your experience previously saved.

If you already have two colors, pass them directly to `matchColors`. For example, a minimap can adapt its ally and opponent markers together. Capture the authored colors once, then run the match whenever the player changes their setting.

```luau
local originalAlly = Color3.fromRGB(38, 165, 92)
local originalOpponent = Color3.fromRGB(215, 61, 72)
local mode = game.Players.LocalPlayer:GetAttribute("ChromaMode")
local colors = ChromaCues.matchColors(originalAlly, originalOpponent, { mode = mode })
if colors then
    renderTeamMarkers(colors.first, colors.second)
end
```

A **background** is the surface immediately behind both markers. If they sit on an opaque minimap frame, pass its `BackgroundColor3` to check readability against it as well. If the markers move across changing terrain, omit the background and test against light and dark scenery. The matcher aims to preserve the distance between the two authored colors as measured in Oklab. A supplied background also limits candidates to colors that meet the contrast target. Among pairs that reach that distance under the selected model, it chooses the smallest total change from the originals. If the target is out of reach, it chooses the greatest modeled separation it finds among the candidates. A pair that lands on the same 8-bit simulated color is rejected. In Off, the matcher returns both authored colors.

```luau
local colors = ChromaCues.matchColors(originalAlly, originalOpponent, minimap.BackgroundColor3, {
    mode = mode,
    overrides = { first = preferredAllyColor },
})
```

Here `preferredAllyColor` is the optional Color3 from your player settings. You can pin just that role while ChromaCues searches for an opponent color to go with it. Use different marker shapes too, so the roles remain recognizable when the scene changes.

## When to use a recipe

A recipe is a reusable table for **two named roles**. It lets your art team choose which colors are acceptable for each role and record a second way to recognize it. Use one when several screens share the same roles, or when a replacement must come from your own palette. You can pass a custom recipe straight to the module.

```luau
local doors = {
    surface = "Door panel",
    task = "Tell whether the door can be opened",
    states = {
        locked = { colors = { Color3.fromHex("#FFC861"), Color3.fromHex("#FFFFFF") }, cue = "Closed padlock" },
        open = { colors = { Color3.fromHex("#59BFFF"), Color3.fromHex("#32BD97") }, cue = "Open padlock" },
    },
}
local colors = ChromaCues.matchPalette(doors, { mode = mode })
if colors then
    renderDoorIndicators(colors.locked, colors.open)
else
    renderDoorIndicators(authoredLocked, authoredOpen)
end
```

Here `authoredLocked` and `authoredOpen` are the colors your UI normally draws. Your UI supplies the padlock icons. The `cue` strings describe them for the developer. `CueRecipe` on a tagged object looks up a built-in ID such as `team-markers`. Call `matchPalette` from your own code for custom tables. When adaptation is off, draw the original artwork.

## How matching works

`matchPalette` checks every candidate pair in a two-role recipe. When a background is supplied, it filters each candidate against that color using unrounded sRGB contrast (default 4.5), then ranks the surviving pairs by their separation in Oklab. The pair with the greatest separation under the selected vision model wins. The selected colors are the original candidate colors.

| Mode | Matching target |
| --- | --- |
| `off` (default) | Keep authored colors |
| `protan`, `deutan`, `tritan` | Respective Machado endpoint in linear RGB |

Mode scoring is a design heuristic. The endpoints approximate color confusions, individual vision varies, and there is no validated separation cutoff here. Two different colors can still look alike. The contrast calculation assumes opaque flat colors. For 3D, textured, or transparent objects, test the final scene. [Machado, Oliveira and Fernandes](https://doi.org/10.1109/TVCG.2009.113) · [Model implementation and linear RGB](https://colorspace.r-forge.r-project.org/articles/color_vision_deficiency.html) · [Oklab](https://bottosson.github.io/posts/oklab/) · [WCAG text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)

```luau
local ChromaCues = require(game.ReplicatedStorage.ChromaCues)
local teams = ChromaCues.recipes["team-markers"]
local colors, reason = ChromaCues.matchPalette(teams, Color3.fromRGB(23, 27, 34), { mode = game.Players.LocalPlayer:GetAttribute("ChromaMode") })
if colors then
    ChromaCues.applyColor(allyIcon, colors.ally)
    ChromaCues.applyColor(opponentIcon, colors.opponent)
end
```

Options accept `mode`, `minimum` (1–21) and `overrides` keyed by role. Supply a background for the minimum contrast check. Leave `options.originals` unset to search only the recipe’s candidate colors; an authored color in that option generates alternatives for its role. With adaptation off, `matchPalette` returns `nil, "original"` because a recipe has no authored instance color. Override colors are pinned during adaptation. If a role has no eligible candidate, the function returns `nil, "contrast"`. If qualifying pairs all have zero modeled separation it returns `nil, "indistinguishable"`. The optional client then uses readable black or white for a known background and relies on your labels or shapes. Ties favor candidate order with role names sorted alphabetically. Resolve when preferences or visuals change and reuse the result across matching markers.

`chooseColor(candidates, background, minimum?)` still selects a single color in preference order. `contrastRatio(a, b)` measures two Color3 values.

## Get one set of colors for your own UI or world rendering

`suggestColors` returns Color3 values keyed by `original`, `protan`, `deutan`, and `tritan`. Supply a known opaque background when the cue must contrast with it. Resolve once for each color and background, then use the result in your existing color system.

```luau
local ChromaCues = require(game:GetService("ReplicatedStorage"):WaitForChild("ChromaCues"))
local cue = ChromaCues.suggestColors(Color3.fromHex("#E13D3A"), Color3.fromHex("#222222"))
local player = game:GetService("Players").LocalPlayer
local mode = ChromaCues.resolveMode(player:GetAttribute("ChromaMode"))
local color = cue[mode]
-- Use color in your existing HUD, world marker or effect.
```

Call [`matchColors`](#match-two-related-cues) when two signals must be distinguishable together.

## Attributes and precedence

| Scope | Attribute | Meaning |
| --- | --- | --- |
| Local player | `ChromaMode` | Off, Protan, Deutan, or Tritan as lowercase IDs |
| Target | `CueOverride_<mode>` | Color3 override for one mode. Takes precedence over recipe and automatic matching. |
| Target | `CueRecipe`, `CueRole`, `CueBackground` | Recipe ID, role ID, and an optional opaque background as a Color3. The background also works by itself for single colors. |
| Target | `CueColor_<role>` | Optional authored Color3 for paired matching. Replace hyphens with underscores. |
| Local player | `ChromaColor_<mode>_<recipe>_<role>` | Optional Color3 pin for a role in a recipe. Replace hyphens with underscores. |
| Target | `CueSwatch`, `CueSwatchSeed` | Authored pixel color and optional zero-based Vector2 seed. A missing seed selects all matching regions. A seed stored as the wrong type restores the authored texture. [Picker setup and repair](artwork.md#manual-setup-and-pbr-masks) |

Use `team-markers` with `ally` and `opponent` for the built-in team recipe. Put the same optional background and authored pair on both tagged markers. If a pair cannot meet the requested contrast on a known background, the tag client chooses a readable black or white against it. Use a circle and triangle or visible team names to identify the roles in that case.

## Background-aware colors

When you set `CueBackground`, the Studio plugin shows the contrast ratio against it for each solid tint or sampled texture color, including Original. Each preview says whether it reaches the 4.5:1 target. The model clamps channels to the displayable 0–1 range when evaluating colors. Check the final appearance of HDR colors, gradients, transparency, and shaded textures under the experience’s lighting.

Set `CueBackground` to the actual opaque color behind a cue, or pass that Color3 as the third argument to `adaptColor`. In an adaptation mode, the single-cue matcher uses a 4.5:1 contrast floor. It considers the authored color and palette candidates, generating lighter or darker candidates when needed. Roblox's native contrast measurement is used when available. The selected vision model still ranks candidates by modeled appearance. Use the paired matcher when two roles must remain distinct. [Roblox Color3](https://create.roblox.com/docs/reference/engine/datatypes/Color3)

## API at a glance

| Need | Luau call |
| --- | --- |
| Validate a loaded setting | `resolveMode(value)` |
| Get one authored color's four variants | `suggestColors(source, background?, overrides?)` |
| Preview a color under the selected vision model | `simulateColor(source, mode)` |
| Adapt one authored color | `adaptColor(source, mode, background?, overrides?)` |
| Assign a set of distinct role colors | `matchGroup(authored, mode, background?, roleOverrides?)` |
| Resolve two authored colors or a recipe | `matchColors(first, second, background?, options?)` or `matchPalette(recipe, background?, options?)` |
| Select an eligible candidate or measure flat contrast | `chooseColor(candidates, background, minimum?)` or `contrastRatio(a, b)` |
| Write a supported property or map gradient keypoints | `applyColor(instance, color)` or `mapAppearance(value, transform)` |
| Make a private image copy or work with RGBA | `recolorImage(content, source, replacement, seed?)`, `replaceShadedSwatch(...)`, or `replaceSwatch(...)` |

[Module source](../src/ChromaCues.luau) · [Documentation index](index.md)
