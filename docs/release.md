# Preparing a GitHub release

Build and verify from the repository root using [Lune 0.10.5](https://github.com/lune-org/lune/releases/tag/v0.10.5). The commands and Studio checks are in [Build and verify](development.md).

Attach these files from the reviewed revision:

| Asset | Purpose |
| --- | --- |
| [ChromaCuesPlugin.rbxm](../ChromaCuesPlugin.rbxm) | Studio plugin with the runtime bundled |
| [ChromaCues.rbxm](../ChromaCues.rbxm) | Standalone ModuleScript |
| [ChromaCuesDemo.rbxlx](../ChromaCuesDemo.rbxlx) | Studio demo with all four modes |
| [ChromaCuesClient.client.luau](../src/ChromaCuesClient.client.luau) | Optional LocalScript for manual runtime installations |
| [LICENSE](../LICENSE) | MIT license for the distributed code and documentation |

In the release notes, link the [install guide](install.md), describe any setup changes, and list the Studio and Luau checks that actually ran. Check that the README download link resolves to the new release. Download the five published assets and compare their SHA-256 hashes with the files from the tagged revision.

Published Roblox experiences that use pixel recoloring need Mesh / Image APIs enabled and permission to load the source assets. The Studio plugin previews source textures, and the demo shows the result under its own lighting. Keep player feedback and gameplay testing part of evaluating a game's cues. [Artwork guide](artwork.md) · [Design and testing](design.md)
