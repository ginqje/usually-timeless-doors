# Usually Timeless Doors art direction

## Owner-approved direction

**Oneiric Retro Surrealism** is the provisional internal descriptor. The world should feel like a mysterious dream where tranquility and unease coexist. Give the player room to pause and look, then let a familiar object, an empty horizon, or one wrong proportion unsettle their reading of the space. The player should have no immediate sense of threat and should occasionally question whether the space behaves as expected.

Dreamcore is the emotional reference for nostalgia, familiar details, alienation, and dream logic. Move between intimate spaces and monumental silhouettes, and between recognizable architecture and abstraction. Each environment has its own palette. Balance flat surfaces with selective pixel textures. Favor subtle tension and uncertainty over sustained darkness, jump scares, gore, or sensory overload.

### Conceptual references

- **POOLS** informs the use of recognizable empty architecture, isolation, and spatial ambiguity. Vary the emotional temperature with relief, warmth, and open space. [Tensori's POOLS](https://store.steampowered.com/app/2663530/POOLS/)
- **Backrooms aesthetics** inform the feeling that an everyday place is subtly wrong. Give each space a distinct construction, palette, and focal point. Avoid recognizable yellow office mazes and endless generic corridors.
- **Manifold Garden** informs monumental geometry, depth, and architectural wonder. Use asymmetry, unresolved silhouettes, and more variation in the balance of calm and unease. [William Chyr Studio's Manifold Garden](https://manifold.garden/)
- **Dreamcore** is the closest emotional reference. An ordinary chair, window, or sign can connect the player to a place while its placement makes that familiarity unreliable.

References are for observation and vocabulary. Author original geometry, textures, layouts, and objects. Record the author, canonical source, license, and modification history for outside assets in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Production standards

1. **Compose at player height.** Establish a readable foreground, focal silhouette, and depth cue. Keep sufficient negative space around the focal object. Follow the arrival view with a slower reveal from a second angle. Make the route distinguishable from decoration.
2. **Set a scale before breaking it.** Use recognizable elements as references. Change a small number of proportions or relationships purposefully. Give monumental features simple outlines that survive at 240p and across fog distances.
3. **Give each palette a job.** Assign a dominant field, supporting colors for depth and navigation, and one or two accents for attention. Review lights, shadows, fog, and sky together. Check the actual renderer as lighting and 32-level quantization will change displayed colors. Reserve the existing exact-four-color path for its approved purpose.
4. **Control lighting and fog.** Use one clear lighting direction or a legible set of practical fixtures. Give the way forward enough contrast at player height. Use fog to separate planes and manage the horizon. Keep the density authored per space and review with fog independently disabled.
5. **Choose where texture earns its place.** Use lit matte materials for large planes, unlit materials for authored luminous or graphic accents, and small original repeating textures where they imply scale or material identity. Check nearest sampling and mipmapped distance behavior during movement. Avoid grain and visual noise as a substitute for composition.
6. **Keep the UI readable.** Render type on the full-resolution canvas. Review title, prompt, and message scales at small and Retina window sizes. Pixel Operator and VT323 remain candidates. Use the same strings and comparable capital heights during evaluation. Allow the owner's choice to be informed by spacing, glyph consistency, and the emotion of each face.

### Geometry review checklist

- [ ] Adjacent visible faces meet at a clean edge. Inspect doorless openings, floor joins, trim, and ceiling joints from both sides and while moving across them.
- [ ] Shared planes have one visible face. Implement patterns in a material or dedicated face. Give projecting details a meaningful physical thickness.
- [ ] Intentional intersections have a visible purpose. Check grazing views and several distances for flicker, cracks, stray slivers, or seams.
- [ ] Walkable geometry matches its collider. Check corners, entries, jumping clearance, return paths, and near-wall camera views at the actual player scale.
- [ ] Keep the near plane as far out as ordinary close-up traversal permits and the far plane within what the scene needs. Use fog and silhouette placement to control distance. Check shadow aliasing and texture sampling separately when diagnosing flicker.
- [ ] Review a continuous walking and turning sequence at default settings, then cross-check on Native. A still image cannot establish that an intersection is stable.

Stage 1.4 was manually playtested and explicitly approved. The owner saw overlapping surfaces appear to flicker in the development scene while moving. Z-fighting is a suspected cause. The exact cause remains unconfirmed. The checklist carries this observation forward to new environments.

## Stage 2.1 studies

A small, warm comparison atrium joins four studies through ordinary walkable passages. The lamp in the atrium is the interaction sample. The atrium, study contents, and visual treatments below are experimental and await owner review.

| Study | Composition | Authored material colors | Light and air |
| --- | --- | --- | --- |
| Atrium | A brass-and-wood canopy frames four labeled openings. A small opal lamp establishes human scale. | Floor `#4B5352`, walls `#C3B38E`, wood `#795F4F`, recess `#303937`, brass `#A77A4E`, lamp `#FFD99D` or `#92EAD2` | Background `#343B3E`, ambient `#B9A993` at 0.49, key `#EDDED0` at 0.60, warm local bounce `#FFE4B5` at 1.40, lamp pool `#FFD5A1` or `#81E0CC` at 1.55, fog `#5E635F` at 0.014. |
| A · Familiar Unfamiliarity | An empty waiting annex with low tiled walls, three uneven seats, and a service counter with a raised hatch. | Moss `#657D65`, cream `#CFD3B4`, dark green `#354A47`, floor `#879B82`, seat `#977F56`, ceramic tile faces `#C0C7AA`, `#C8CDAE`, `#B8C0A6`, `#C6CAAE`, grout and edges `#A0A691`, `#D4D8BD`, `#A8B394`, opal `#FFD99D` | Background `#6E8075`, ambient `#DCE1BC` at 0.63, muted key `#F6E0A7` at 0.19, ceiling bounces `#FFDFAB` at 0.64 each, fog `#9AA792` at 0.010. |
| B · Impossible Monument | A continuous deck widens into an overlook beneath a suspended fin and misaligned crossbeams. Cool silhouettes sit beyond the structure and a pale disk fixes the depth. | Pier `#5977A0`, arch `#91A9BF`, silhouette `#353E61`, path `#7D92A9`, fin `#695F8D`, disk `#FFD99D` | Background `#374975`, ambient `#AEBBE5` at 0.64, raking key `#BBC8F4` at 0.83, fog `#6A83B0` at 0.021. |
| C · Quiet Dream | A large freestanding window frames an open field. A floating marker and distant islands are the small breaks in its stillness. | Field `#94AD9E`, frame `#E4DCC8`, shadows `#A99AB7`, stones `#CA8E85`, island `#B1A8BB`, marker `#92EAD2`, disk `#FFD99D` | Background `#E8BDAB`, ambient `#F7DFCE` at 0.51, warm side light `#FFE7D4` at 0.47, fog `#E8BDB4` at 0.013. |
| D · Broken Logic | Rotated frames contract toward a canted light panel. A woven floor draws a steady line through the unstable angles. | Terracotta `#A75A48`, charcoal `#433342`, ivory `#DFBD80`, clay `#BE7864`, plum `#765269`, weave `#453B48` and `#69505D` with `#8D6670` accents, panel `#FFD99D` | Background `#362C3C`, ambient `#E6B4A0` at 0.52, key `#E4AF9A` at 0.44, local bounces `#FFD6AE` at 0.90 and `#F4AD91` at 1.10, fog `#6E4D59` at 0.018. |

Palette entries are source colors. The viewport uses 360p, color quantization at 32 levels, distance fog, and dithering off by default. The comparison keys allow all four render resolutions and independent effect toggles. The 3D test camera uses the existing 0.05 m near plane and a study-specific 110 m far plane. The typography comparison remains on the outer canvas at every preset.

Key-light pitch and yaw in degrees are `(-41, -31)` for the atrium, `(-56, -21)` for A, `(-27, -43)` for B, `(-29, 148)` for C, and `(-48, 37)` for D. Shadows use a 58 m range here.

Pixel Operator's proportional spacing gives the lowercase samples an open rhythm. VT323's fixed-width letters and narrower shapes read more like a terminal. The specimen uses matched visual sizes over a quiet dark field. Review the small prompt and ending lines before choosing which character spacing suits the game.

### Artistic acceptance

Review whether each study has an identifiable silhouette and emotional tone, whether the differences feel like places within one game, and whether walking reveals new relationships in the composition. Confirm that each turn, threshold, and interaction is readable. Review title and small text in both fonts in the same window before choosing. Technical checks establish that the prototype can be reviewed. The project owner decides whether the artistic direction is ready to guide future environments.
