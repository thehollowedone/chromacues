# Studio comparison demo

Open [ChromaCuesDemo.rbxlx](../ChromaCuesDemo.rbxlx) and press **Play**. Start in **Off**, then choose **Protan**, **Deutan**, or **Tritan**. The buttons and keys **1–4** select the same modes.

- Play mode creates the artwork locally. The four cards show an image, decal, tiled texture, and UV-mapped mesh. Watch the selected red area and its soft edges adapt while the border and separate red square keep their authored colors.
- On the boards below, the top row adapts and the bottom row provides an untagged reference. The red and green board matches the opponent circle and ally square together against the panel color. The other boards show what a single tag does for each object. The circle and square keep the roles distinct even when the colors are close.
- Switch back to **Off**. On each board, compare the top circle with the bottom circle and the top square with the bottom square. Their colors should match again. The selected area on each artwork card should return to red.

Run `lune run scripts/build-demo` to rebuild the place. [Documentation index](index.md)
