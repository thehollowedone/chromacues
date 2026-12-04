# Build and verify

To check the downloaded packages before rebuilding, run `lune run tests/roblox` first. Run this from a checkout of the same revision as the downloads. The suite compares bundled scripts with the Luau source, flags extra scripts in the packages, and checks all 80 swatches and 24 copyable rows in the [color overview](integration.md#simulate-a-color-or-choose-a-replacement) against the packaged module.

Run from the project root with [Lune 0.10.5](https://github.com/lune-org/lune/releases/tag/v0.10.5).

```text
lune run scripts/build
lune run scripts/build-demo
lune run tests/roblox
```

| Source | Responsibility |
| --- | --- |
| [ChromaCues.luau](../src/ChromaCues.luau) | Palette matching, visual properties, and pixel edits |
| [Client](../src/ChromaCuesClient.client.luau) | Tags, per-player changes, and restoration |
| [Plugin](../src/ChromaCues.plugin.luau) | Studio previews, cue authoring, and runtime installation |
| [Demo builder](../scripts/build-demo.luau) | Reproducible Studio place and examples |
| [Luau tests](../tests/roblox.luau) | Packaged source parity, contrast, matching, and pixel regressions |

After a plugin change, install the rebuilt model in a local Studio instance. Check runtime installation in a place without ChromaCues, repeat the installation, and undo it. For the picker, assign an image to a selected empty ImageLabel and check that the controls refresh. Select a textured file mesh with a colored vertex tint and check that its tint preview opens. Pick a pixel, compare modes, apply, reselect, and undo. For runtime changes, check all four modes in the demo. [Studio demo](demo.md)

[Contributing](../CONTRIBUTING.md) · [Preparing a release](release.md)
