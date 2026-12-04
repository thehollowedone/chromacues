# Install ChromaCues

## Do I need the runtime?

The runtime is the Luau code that runs inside your experience during play. **Install runtime** copies two scripts from the Studio plugin into your place. The `ChromaCues` ModuleScript in ReplicatedStorage calculates colors and recolors textures when called. The `ChromaCuesClient` LocalScript in StarterPlayerScripts watches tagged objects and applies those changes for each player using their `ChromaMode` setting. Your own settings menu chooses and saves the mode.

| What you want to do | What to install in the experience |
| --- | --- |
| Preview colors in Studio, or copy suggested colors into your own theme | Nothing. The plugin has its own copy of the library for previews. |
| Call ChromaCues from your own UI or rendering code during play | The ModuleScript alone. Your code calls it and applies its results. |
| Automatically adapt objects tagged `ChromaCue` when a player changes modes | Both scripts. Click **Install runtime** once in that place. |

## Studio plugin

1. Download [ChromaCuesPlugin.rbxm](https://github.com/thehollowedone/chromacues/releases/latest/download/ChromaCuesPlugin.rbxm) and copy it into the folder opened by Studio's **Plugins Folder** command.
2. Reopen Studio. Open **Plugins → ChromaCues** in Edit mode.
3. For automatic tag adaptation, click **Install runtime** if it appears. It adds `ChromaCues` to ReplicatedStorage and `ChromaCuesClient` to StarterPlayerScripts. The button appears when either runtime script is missing. It fills missing components and leaves installed scripts in place. Studio Undo reverts the installation.
4. To try automatic adaptation, tag one supported test object with `ChromaCue`, or [pick a texture region](artwork.md) in the plugin. [Roblox Studio plugins](https://create.roblox.com/docs/studio/plugins)

## Manual or source installation

Insert [ChromaCues.rbxm](../ChromaCues.rbxm) in ReplicatedStorage, or map [ChromaCues.luau](../src/ChromaCues.luau) to that ModuleScript in your source project. For tag-driven adaptation, install [ChromaCuesClient.client.luau](../src/ChromaCuesClient.client.luau) as a LocalScript in StarterPlayerScripts. For direct Luau use, require the ModuleScript from the experience's existing code.

## Connect your settings UI

Let players choose the color setting that makes your interface and world easier to read. Store their choice through your normal settings flow. Set `ChromaMode` from your client using `off`, `protan`, `deutan`, or `tritan`.

```luau
local Players = game:GetService("Players")

-- Call from your settings callback or when a saved choice loads.
local function setColorMode(selectedMode: string)
    Players.LocalPlayer:SetAttribute("ChromaMode", selectedMode)
end
```

An unset preference, an unrecognized value, or the older `original` setting all select Off. The client leaves authored visuals alone at startup with adaptation off and restores them when the player returns to that mode. Play-test an object with the mode unset, switch to each adaptation mode, then return to Off. For published-place texture pixel editing, enable Mesh / Image APIs and verify permissions for the source texture. [Roblox EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage)

The demo includes the runtime and a working settings UI. Open the place and press **Play** to try all four settings. [Studio demo](demo.md)

## Common setup issues

| Symptom | Check |
| --- | --- |
| ChromaCues is missing from Plugins | Check the local plugins folder and reopen Studio. |
| Tagged object stays the same | Check the client script placement, the local player's `ChromaMode`, and the object's supported property. Neutral colors can stay neutral. |
| Preview cannot load an image | Check asset permissions and the editable image memory budget. Use a tint layer when possible. |
| Repeated changes fight a tween | Resolve the color in the existing renderer and let that renderer own the property. |

[Documentation index](index.md)
