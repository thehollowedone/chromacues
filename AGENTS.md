# Integrating ChromaCues

Use this file when adding ChromaCues to a Roblox experience or editing this repository.

## In a Roblox experience

1. Identify the object and what its color means. Keep or add a text label, shape, or pattern for player-facing cues.
2. Use `ChromaCue` for supported properties. For pixels baked into artwork, use a verified `CueSwatch` and zero-based `CueSwatchSeed`, or ask the creator to pick the region in the Studio plugin when the asset pixels are unavailable. Leave the seed unset only for an intentional all-region match. For two signals players must distinguish, use `matchColors` or a paired recipe. For a multi-role legend, use `matchGroup` with the player’s role overrides and the actual opaque background when known. Record simulated separation and observed player recognition separately.
3. Use the experience's existing client settings to call `Players.LocalPlayer:SetAttribute("ChromaMode", selectedMode)`. Default to Off. Keep player preferences out of gameplay authorization and authoritative state.
4. If the experience's code animates a property, use the Luau return value inside that rendering path. Keep a single writer for the property.
5. Verify all three adaptation modes, restoration of authored colors when switched off, and recognition by a second visible cue. Log which checks actually ran.

Use the [supported property table](docs/tinting.md), [artwork guide](docs/artwork.md), and [Luau reference](docs/integration.md) for exact names and precedence.

## In this repository

Use generic examples in documentation and release notes. Omit third-party game and franchise names.

`src/ChromaCues.luau` holds matching and image helpers. `src/ChromaCuesClient.client.luau` handles tags and per-player modes. `src/ChromaCues.plugin.luau` owns the Studio widget and edit-time actions. Change source files, then rebuild packaged models and the demo from Luau. [Build and verification](docs/development.md)
