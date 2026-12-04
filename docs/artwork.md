# Adapt multicolor artwork

## Change a color inside artwork in Studio

Use this workflow when the color is part of the image itself, such as the red fill of a warning icon, a section of a map, or a marking painted onto a mesh.

1. Open **Plugins → ChromaCues** and select the object in Studio. If it has one supported texture on the object or a direct child, ChromaCues opens it. If it has several textures, select the one you want in Explorer. If the panel opens the object's tint, click **Pick pixels**.
2. In **Original**, click inside the color you want. Use **+** and **−** to zoom between 1× and 16× across all four previews. The first zoom centers on your picked pixel when possible. Drag Original to pan and click **Fit** to return to the whole texture. Start with a **1×1** sample for thin lines and small details. For grainy or shaded artwork, click **Sample** to cycle through **3×3**, **5×5**, and **9×9** source pixels. Hover over the image to see the sampling area. Changing the size after a click updates the previews at that spot. The picker chooses a visible pixel close to the area’s opacity-weighted average color. The marker shows the pixel it chose.
3. Use **Scope** to choose which matching regions change. A larger sample changes how the picker chooses a color. Scope controls how far the replacement spreads. Choose **All** to compare every mode, or choose **Protan**, **Deutan**, or **Tritan** to see a larger comparison with Original. You can switch views while inspecting the same pixel.

   | Scope | When to use it |
   | --- | --- |
   | **One connected region** (default) | Change the red warning icon and keep a separate red logo as it is. Nearby shades within the selected area can change, so highlights and shadows still read as part of it. |
   | **All matching regions** | Change the same warning red wherever it appears in this texture, even when the matching areas are separated. Check the previews for matching colors used as decoration. |

4. Click **Apply cue** to save the choice in one undoable edit. Reselect the asset to review it, then test it in Play mode against its actual background and lighting.

![Original texture and its Tritan replacement in the expanded Studio comparison view.](assets/studio-comparison.png)

If a texture has a separate tintable layer for the part you want to change, tag that layer with `ChromaCue`. Use a mask when two areas of the same color touch and only one should change. Studio needs permission to load the image for previews.

## Manual setup and PBR masks

For assets with a separate tintable cue, tag that layer with `ChromaCue`. On PBR meshes, author a `TintMask` in the color map's alpha channel and tag the `SurfaceAppearance`. Set its authored `Color` to the cue color. Paint the tintable region in near-white and keep the rest outside the mask. This preserves the other painted regions and PBR maps. A separate tag on each tintable mesh piece or image layer gives each cue its own color. [Roblox PBR tint masks](https://create.roblox.com/docs/art/modeling/surface-appearance)

To configure a color directly on the object, use these attributes.

1. Tag the `ImageLabel`, `ImageButton`, `Decal`, `Texture`, or textured `MeshPart` or file mesh with `ChromaCue`.
2. Give it one Color3 attribute called `CueSwatch`. Set it to a representative color near the center of the authored cue, such as `#E13D3A`. ChromaCues starts from exact or near-exact matches and follows connected pixels with similar chroma across highlights, shadows and soft edges. It preserves alpha and scales the color change by how much of the source hue is present.
3. For one connected region, add a Vector2 attribute called `CueSwatchSeed`. Enter the zero-based source image coordinates of one pixel inside the cue, measured from the top left. Only the matching region connected to that pixel is eligible. To recolor all matching regions, leave `CueSwatchSeed` unset. This includes disconnected patches and nearby shades within the matching tolerance. Use a tint mask or separate layer for two same-colored regions that touch, or for edges fully blended into a different strong hue. [Roblox Studio attributes](https://create.roblox.com/docs/studio/properties)
   If Studio reports an invalid saved pixel, click a visible pixel in **Original** and apply the selection again. A seed stored as the wrong attribute type leaves the authored artwork visible during play. Clearing the seed selects **All matching regions**, so use that option only when you want disconnected matches to change too.

4. Optionally set `CueOverride_protan`, `CueOverride_deutan`, or `CueOverride_tritan` to pin the replacement. Otherwise the client uses the selected mode's color matcher or your paired recipe.

The client recolors a private image copy. It preserves the other colors, alpha, mesh geometry and texture coordinates. Switching to Off or removing the tag restores the authored content. The original also remains available if a texture cannot be loaded or the client reaches its editable image memory budget. Published experiences must enable Roblox's Mesh / Image APIs and have permission to edit each source asset. A tint mask gives you precise control over which pixels can change. [Roblox EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage)

### Replacing a swatch from Luau

For flat-color sprites, `replaceSwatch` edits an RGBA buffer in place and returns the number of changed pixels. It matches exact 8-bit RGB values, preserves alpha, and skips fully transparent pixels. For painted shading, compressed colors or antialiased edges with different RGB values, a mask or an authored alternate image gives better control.

```luau
-- editable is an EditableImage owned by this UI. icon is an ImageLabel.
local pixels = editable:ReadPixelsBuffer(Vector2.zero, editable.Size)
local changed = ChromaCues.replaceSwatch(pixels, Color3.fromRGB(255, 0, 0), ChromaCues.palette.blue)
if changed > 0 then
    editable:WritePixelsBuffer(Vector2.zero, editable.Size, pixels)
end
icon.ImageContent = Content.fromObject(editable)
```

Build each variant from the original when loading the asset or changing preferences. Loading an existing asset as an EditableImage depends on Roblox asset permissions and available device memory. A preauthored alternate image can also supply a new symbol or pattern. [EditableImage](https://create.roblox.com/docs/reference/engine/classes/EditableImage)

[Documentation index](index.md)
