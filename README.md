<p align="center">
  <a href="docs/index.md"><img src="docs/assets/chromacues.svg" alt="ChromaCues. Protan circle, Deutan triangle, and Tritan square." width="640"></a>
</p>

<p align="center"><strong>Help colorblind players tell important colors apart in Roblox experiences.</strong></p>

<p align="center">
  <a href="https://luau.org/"><img src="https://img.shields.io/badge/language-Luau-356782" alt="Language Luau"></a>
  <a href="docs/install.md"><img src="https://img.shields.io/badge/platform-Roblox_Studio-303B4E" alt="Roblox Studio"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-303B4E" alt="MIT license"></a>
</p>

<p align="center">
  <strong><a href="https://github.com/thehollowedone/chromacues/releases/latest">Downloads</a></strong> ·
  <a href="docs/install.md">Install</a> ·
  <a href="docs/index.md">Documentation</a> ·
  <a href="docs/demo.md">Studio demo</a> ·
  <a href="docs/integration.md">Luau integration</a> ·
  <a href="AGENTS.md">Agent guide</a>
</p>

ChromaCues is a Studio plugin and Luau library that helps you adjust colors in the interface and world of your Roblox experience for players with color vision deficiencies. A player can read an on-screen warning, tell allies from opponents, or spot an objective against the terrain with less guesswork.

Use ChromaCues to adjust an object’s color, recolor a region of a texture, or get replacement colors for your own code. Your experience handles the settings and saves the player’s choice. Players start with the original colors and can choose **Protan**, **Deutan**, or **Tritan**.

## Choose how to use ChromaCues

| I want to… | Where to start |
| --- | --- |
| Set up existing objects visually | Open the **Studio plugin**, select a part or artwork, preview all three modes, and apply. The bundled client adapts tagged objects for each player. [Plugin setup](docs/install.md) |
| Integrate the source into my experience | Copy the **Luau module** into your project. Call it from your HUD, world renderer, or settings code. Add the tag client if you want it to update objects for you. [Module source](src/ChromaCues.luau) · [Client source](src/ChromaCuesClient.client.luau) |
| Design my own palette or simulator | Use the module on its own. Preview a modeled color with `simulateColor`, get replacements with `suggestColors`, or choose two team colors together with `matchColors`. You can bake the results into your art or use them at runtime. [Worked example](docs/integration.md#simulate-a-color-or-choose-a-replacement) |

You can use, modify, and redistribute ChromaCues in free or commercial Roblox experiences. Include the copyright and license notice when you distribute the software or a substantial portion of it. [MIT license](LICENSE)

With tagged objects and the bundled client, your settings menu only needs to set the player’s choice. Pass `off` (the default), `protan`, `deutan`, or `tritan` from your menu. The client updates every supported tagged object for that player.

```luau
player:SetAttribute("ChromaMode", selectedMode)
```

For a custom renderer, pass that same setting into the library.

```luau
warning.TextColor3 = ChromaCues.adaptColor(authoredColor, player:GetAttribute("ChromaMode"))
```

Call it when the setting changes. If you know the opaque background, pass it as the third argument. Protan, Deutan, and Tritan then select automatic colors with at least 4.5:1 contrast against that flat color. To distinguish two teams, [choose their colors together](docs/integration.md#match-two-related-cues). For a per-mode override without a known background, use `adaptColor(authoredColor, selectedMode, nil, { tritan = customOrange })` on the ChromaCues module. [Luau example](docs/integration.md#simulate-a-color-or-choose-a-replacement)

## Get started with the plugin

1. Install the [ChromaCues Studio plugin](https://github.com/thehollowedone/chromacues/releases/latest/download/ChromaCuesPlugin.rbxm) and open **Plugins → ChromaCues**.
2. Select an object to preview its tint or pick a region inside its texture. For automatic changes to tagged objects during play, click **Install runtime** in that place. [Do I need the runtime?](docs/install.md#do-i-need-the-runtime)
3. Connect your own player settings to `ChromaMode` and test in Play mode. [Installation guide](docs/install.md)

![Studio texture picker showing one selected region in the original artwork and the Protan, Deutan, and Tritan replacements.](docs/assets/studio-picker.png)

Select **All** to compare the four previews, or select one mode to see its replacement beside the original artwork. For a designer’s simulation preview, see the [color comparison tables](docs/integration.md#simulate-a-color-or-choose-a-replacement).

| What you want to adapt | Start here |
| --- | --- |
| HUD icon, status text, world marker, trail, or particle | [Tint existing Roblox objects](docs/tinting.md) |
| Shaded artwork, decal, tiled texture, or a UV-mapped mesh | [Select a region inside artwork](docs/artwork.md) |
| Team indicators, warnings, or another pair players must tell apart | [Choose two colors players can tell apart](docs/integration.md#match-two-related-cues) |
| Three or more team, map, or rarity colors that appear together | [Match a whole legend in one call](docs/integration.md#keep-a-map-legend-distinct) |
| Custom HUD, animation, or settings system | [Use the Luau module directly](docs/integration.md) |
| Reuse your own palette for two roles across multiple screens | [Write a custom recipe](docs/integration.md#when-to-use-a-recipe) |
| Evaluate the result and understand the color model | [Try the Studio demo](docs/demo.md) · [Design and testing](docs/design.md) |

Treat each mode as a starting palette. When colors identify roles in the same legend, pass them to `matchGroup` together and let players override individual roles. Two colors with different hex values can still look alike during play. Give allies and opponents distinct shapes or labels, then ask players to identify them at normal marker size against actual scenery. [Player preferences and testing](docs/design.md#play-test-the-decision)

## Inspect what you install

The **runtime** is the code your experience uses during play. **Install runtime** adds the color library to ReplicatedStorage and a LocalScript to StarterPlayerScripts that applies it to tagged objects for each player. Use just the library for a custom renderer. Studio previews and palettes copied into your own theme require no ChromaCues scripts in the published experience. The plugin loads its bundled module, and the client loads the copy in your experience. For texture edits, Roblox’s AssetService opens the artwork you selected. You can read the installer, use the Luau files directly, or build the downloadable models yourself. The local verification command checks the scripts inside the packages against the source files. [Plugin source](src/ChromaCues.plugin.luau) · [Build and verify](docs/development.md)

## Project files

| File | Use |
| --- | --- |
| [ChromaCuesPlugin.rbxm](ChromaCuesPlugin.rbxm) | Studio authoring plugin with the runtime bundled |
| [ChromaCues.rbxm](ChromaCues.rbxm) | Standalone ModuleScript for custom integrations |
| [ChromaCuesClient.client.luau](src/ChromaCuesClient.client.luau) | Optional client for tag-driven adaptation |
| [ChromaCuesDemo.rbxlx](ChromaCuesDemo.rbxlx) | Playable local comparison place |

[MIT license](LICENSE). [Build and verification](docs/development.md) · [Contributing](CONTRIBUTING.md).
