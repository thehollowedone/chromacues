# Tint Roblox objects

## Tutorial · HUD cue and world marker

1. Create an ImageLabel with a white icon on a transparent source image. Set its `ImageColor3` to the authored warning color and put a visible label next to it.
2. For a plain part, text label, effect, or gradient, select the object and open **Plugins → ChromaCues**. Inspect the four color previews and click **Enable cue**. When artwork already has a colored tint, ChromaCues opens the tint preview. This includes a textured file mesh with a colored `VertexColor`. If you select an empty ImageLabel and then assign its image in Properties, the picker refreshes automatically. A saved pixel cue opens in the texture picker. Untinted artwork opens in the picker, where **Use tint** switches to the tint preview. Selecting a PBR MeshPart opens its SurfaceAppearance. **Pick pixels** returns to the texture picker. Applying tint in place of a saved pixel cue clears its swatch and seed. Select the cue itself to keep other parts of the model separate.
3. Play the place and choose a mode from your UI. The client reads the tagged object's current color. Setting `CueOverride_deutan` as a Color3 pins the replacement for Deutan. Clear it to resume matching.
4. Switch to Off to check restoration. If the object is part of an animation, pass the adapted color to your renderer. [Luau integration](integration.md)

The tag client maps each keypoint of a color sequence and preserves its timing. A forced solid override uses one color for the sequence. A model can contain several independently tagged cues.

## Coloring Roblox objects

Use `ChromaCues.applyColor(instance, color)` on each visual object carrying a role. It returns true for a handled target or false for an unsupported one, including Models and Folders. For per-player preferences, call it in a LocalScript. Select individual objects inside a model to keep separate roles distinct.

| Target | Property set |
| --- | --- |
| ImageLabel, ImageButton, ViewportFrame | ImageColor3 |
| TextLabel, TextButton, TextBox | TextColor3 |
| Frame, VideoFrame | BackgroundColor3 (the background behind video) |
| ScrollingFrame | ScrollBarImageColor3 |
| Part, MeshPart, UnionOperation and other BaseParts except Terrain | Color. A union displays its part color when UsePartColor is enabled. |
| SurfaceAppearance | Color on the PBR color map |
| SpecialMesh and other DataModelMesh instances | VertexColor, useful for textured file meshes |
| Decal, repeating Texture, 3D adornments | Color3 |
| Highlight, UIStroke | FillColor, Color respectively |
| PointLight, SpotLight, SurfaceLight, Smoke, Fire, Sparkles | Color or SparkleColor |
| Beam, Trail, ParticleEmitter, UIGradient | Color as a solid ColorSequence |

Applying a solid color to a sequence replaces its color gradient. Save the original sequence to restore it when preferences change. For a multivalue gradient, author a replacement with the same distinctions.

```luau
-- hudIcon is an ImageLabel, teamMarking is a Texture, armor is a MeshPart.
local color = ChromaCues.palette.skyBlue
ChromaCues.applyColor(hudIcon, color)
ChromaCues.applyColor(teamMarking, color)
ChromaCues.applyColor(armor:FindFirstChildOfClass("SurfaceAppearance") or armor, color)
```

Tint multiplies the artwork's existing colors. A white icon takes the tint directly. A dark detail stays dark. On multicolor armor, author a PBR tint mask to keep the painted team marking separate from the metal. Check the result with its label or silhouette in game lighting. [Textures and decals](https://create.roblox.com/docs/parts/textures-decals) · [PBR tint masks](https://create.roblox.com/docs/art/modeling/surface-appearance)

[Documentation index](index.md)
