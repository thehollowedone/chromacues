# Make game colors easier to tell apart

Start with something a player has to recognize. In the interface, it might be which item is selected or whether an action failed. In the world, it might be an objective marker that blends into the terrain. Choose colors that stay distinct in those situations and try them in motion under the game’s lighting.

## Give players a second way to tell things apart

Give the player a way to recognize each role by shape, label, position, pattern, or sound. For example, use a circle with an Ally label and a triangle with an Opponent label. Color adds a second way to read the signal. [W3C guidance on use of color](https://www.w3.org/WAI/WCAG22/Understanding/use-of-color.html)

## Hue replacement reference

These sRGB values come from Masataka Okabe and Kei Ito's categorical palette. The authors suggest shifting familiar hues in the directions below. Use them when assigning colors to named categories. A fixed rotation of every pixel can move an unrelated pair of colors closer together. Pick replacements for the colors people must tell apart, then examine them together in context. [Okabe and Ito, Color Universal Design](https://jfly.uni-koeln.de/color/)

| Starting hue | Candidate | Hex | Example use |
| --- | --- | --- | --- |
| Red | Vermilion | `#D55E00` | An attention marker containing an exclamation mark |
| Green | Bluish green | `#009E73` | A completed step with a check mark |
| Violet | Reddish purple | `#CC79A7` | A named series with diamond-shaped points |
| Red and green used as opposites | Blue and orange | `#0072B2` and `#E69F00` | Two teams with circle and triangle markers |

The last row is a ChromaCues pairing drawn from the same palette. If a product already has an established color meaning, keep the convention where needed and add a visible label, position, pattern or shape. Let players assign team colors independently when that distinction matters in play.

## What preference studies tell us

In a swatch-rating study, Protan and Deutan dichromat groups both gave saturated yellow their highest average liking score. The participants rated isolated colors. That result tells us little about finding a yellow objective beside a white teammate. In an image-recoloring study with four Protan and ten Deutan observers, preferred correction strength varied by person. Neither study established a preferred palette for Tritan players. Let players keep a familiar team color and adjust the surrounding roles. [Swatch preference experiment](https://pubmed.ncbi.nlm.nih.gov/26170287/) · [Personalized image recoloring](https://doi.org/10.1109/TMM.2021.3070108)

ChromaCues scores all three modes using the Machado model in linear sRGB. The Protan and Deutan previews use severe red-green endpoints. The Tritan endpoint approximates tritanomaly. The authors describe the limits of modeling S-cone deficiencies in section 3.5. In every mode, modeled separation estimates how different the swatches look. Players can tell you which colors they prefer and whether the differences help them play. [Machado, Oliveira and Fernandes, corrected paper](https://profs.ic.uff.br/~laffernandes/content/publications/journal/2009_tvcg_15%286%29/machado_oliveira_fernandes-tvcg-15%286%29-2009-corrected.pdf#page=5)

## Check the closest pair in a legend

For the [eight-color overview](integration.md#simulate-a-color-or-choose-a-replacement) on `#182232`, the table shows the smallest Oklab distance among all 28 role pairs. The Tritan group pins blue to `#6487E1` and lets the matcher choose the other colors. Larger numbers mean more modeled separation for the closest pair. The second check used the same display colors with the two-plane Brettel simulation, independently of how the library chose its suggestions. Values are rounded.

| Mode | Machado authored | Independent suggestions | Group suggestions | Brettel authored | Independent suggestions | Group suggestions |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Protan | 0.033 | 0.027 | 0.125 | 0.033 | 0.028 | 0.124 |
| Deutan | 0.040 | 0.054 | 0.125 | 0.035 | 0.053 | 0.121 |
| Tritan | 0.113 | 0.054 | 0.127 | 0.098 | 0.024 | 0.109 |

The group matcher uses the closest authored pair's distance in ordinary Oklab as its spacing goal under simulation. It keeps the authored colors if they meet that goal and the background contrast requirement. Otherwise it searches a finite set of swatches, then moves suggestions closer to the authored colors while keeping the spacing it found up to the goal. If the authored colors repeat, the search aims for as much separation as it can find. Once the swatches are chosen, the matcher minimizes the total Oklab change when assigning them to unpinned roles. A final search tries nearby RGB values for each role while preserving the closest-pair distance under Machado and the background contrast requirement. The matcher also tries changing two roles together when moving either swatch alone would put it too close to its neighbor. It accepts the pair when it reduces the total change from the authored colors and preserves the required contrast and modeled spacing. The spacing goal comes from the authored palette and serves as a design heuristic. [Kuhn, Oliveira and Fernandes on preserving original colors](https://doi.org/10.1109/TVCG.2008.112)

Group matching increased the smallest gap over independent suggestions in every mode under both models. For Tritan, the automatic group scored 0.121 under Machado and 0.090 under Brettel. Pinning blue kept more of its simulated saturation and increased the smallest gap under both models, with larger changes to some neighboring roles. All three group palettes met 4.5:1 against the specified background using the actual drawing colors. These measurements describe this palette and background. For another legend, test its roles on its own surfaces. [Brettel, Viénot and Mollon](https://doi.org/10.1364/JOSAA.14.002647) · [DaltonLens reference implementation](https://github.com/DaltonLens/libDaltonLens/blob/master/libDaltonLens.c)

## Play-test the decision

Try the smallest supported marker in motion, over representative bright and dark scenes, and at different graphics settings. Ask players to identify a role under time pressure. Record which roles they confuse, then repeat with the grouped palette and with their own overrides. Vary the order and positions across attempts. Ask separately which version they prefer. A visual-search comparison of recoloring methods found that accuracy distinguished methods better than response time in that experiment. [Visual-search study](https://doi.org/10.1016/j.jvcir.2015.12.014) Modeled separation estimates a potential distinction. The task measures whether players can use it.

For text on an opaque background, 4.5:1 is a common WCAG AA reference for ordinary text. Meaningful graphical details generally use 3:1 against adjacent colors. In Roblox, check what the player actually sees after lighting, texture and transparency change the rendered result. [W3C text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) · [W3C non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)

[Documentation index](index.md)
