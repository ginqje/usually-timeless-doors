# Usually Timeless Doors art direction

## Owner-approved direction

**Everything feels beautiful. Nothing feels right.**

Give each space a comforting rule the player can learn on arrival, then violate that rule within the same view. A receding clothesline grows larger, a measuring instrument offers three incompatible units, or a window contains a second sun. Make the contradiction visible from more than one position. Use mathematical and architectural illogicality to sustain isolation and uncertainty.

**Oneiric Retro Surrealism** is the provisional internal descriptor. The world should feel like a mysterious dream where tranquility and unease coexist. Give the player room to pause and look, then let a familiar object, an empty horizon, or one wrong proportion unsettle their reading of the space. The player should have no immediate sense of threat and should occasionally question whether the space behaves as expected.

Dreamcore is the emotional reference for nostalgia, familiar details, alienation, and dream logic. Move between intimate spaces and monumental silhouettes, and between recognizable architecture and abstraction. Each environment has its own palette. Balance flat surfaces with selective pixel textures. Favor subtle tension and uncertainty over sustained darkness, jump scares, gore, or sensory overload.

### Conceptual references

- **LSD: Dream Emulator** informs the use of bold color relationships, early 3D imagery, abrupt visual transitions and unexpected relationships within a dream. Create original objects and compositions.
- **POOLS** informs isolation and spatial ambiguity. Institutional rooms, fluorescent corridors and pools have little place in this visual vocabulary. Vary the emotional temperature with relief, warmth, and open space. [Tensori's POOLS](https://store.steampowered.com/app/2663530/POOLS/)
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
6. **Keep the UI readable.** Render type on the full-resolution canvas. Review title, prompt, and message scales at small and Retina window sizes. Use the approved Pixel Operator primary theme on interface roots. Keep VT323 confined to the development comparison.

### Geometry review checklist

- [ ] Adjacent visible faces meet at a clean edge. Inspect doorless openings, floor joins, trim, and ceiling joints from both sides and while moving across them.
- [ ] Shared planes have one visible face. Implement patterns in a material or dedicated face. Give projecting details a meaningful physical thickness.
- [ ] Intentional intersections have a visible purpose. Check grazing views and several distances for flicker, cracks, stray slivers, or seams.
- [ ] Walkable geometry matches its collider. Check corners, entries, jumping clearance, return paths, and near-wall camera views at the actual player scale.
- [ ] Keep the near plane as far out as ordinary close-up traversal permits and the far plane within what the scene needs. Use fog and silhouette placement to control distance. Check shadow aliasing and texture sampling separately when diagnosing flicker.
- [ ] Review a continuous walking and turning sequence at default settings, then cross-check on Native. A still image cannot establish that an intersection is stable.

Stage 1.4 was manually playtested and explicitly approved. The owner saw overlapping surfaces appear to flicker in the development scene while moving. Z-fighting is a suspected cause. The exact cause remains unconfirmed. The checklist carries this observation forward to new environments.

### Reproduced atrium defect

On the Stage 2.1 baseline, the cream screen and charcoal tunnel wall both supplied the vertical face at local x = ±2.3 m between z = −7.5 and −7.0 m. A moving camera revealed the two finishes trading visibility in this strip. End each screen where its tunnel side wall starts, and match the collision to that join. Check the same surface with nearest sampling in Native and 360p, then vary shadows, effects, and clipping independently. Preserve the approved settings for the acceptance pass. The original recording was deleted. Attribution of other reported flicker, including Stage 1.4, is open.

## Owner playtest and revised studies

The owner rated the waiting annex **3/10** for relying on conventional liminal imagery, and the monument **3/10** for its distant, peaceful fantasy atmosphere. Retain familiar objects and inexplicable scale. The field earned **7/10** for its tranquility, and the tilted frames **8/10** for their geometric illogicality. Preserve those two compositions. The overall atmosphere is close, and final artistic approval is pending.


A small, warm comparison atrium joins four studies through ordinary walkable passages. The lamp in the atrium is the interaction sample. The atrium, study contents, and visual treatments below are experimental and await owner review.

| Study | Composition | Authored material colors | Light and air |
| --- | --- | --- | --- |
| Atrium | A brass-and-wood canopy frames four labeled openings. A small opal lamp establishes human scale. | Floor `#4B5352`, walls `#C3B38E`, wood `#795F4F`, recess `#303937`, brass `#A77A4E`, lamp `#FFD99D` or `#92EAD2` | Background `#343B3E`, ambient `#B9A993` at 0.49, key `#EDDED0` at 0.60, warm local bounce `#FFE4B5` at 1.40, lamp pool `#FFD5A1` or `#81E0CC` at 1.55, fog `#5E635F` at 0.014. |
| A · Familiar Unfamiliarity | Four lines of pegged, folded linen grow across the lawn. Repetition supplies the sense of solitude. | Lawn `#3B966F`, cream `#FFE3B0`, pink `#EA557D`, violet `#703F83`, ochre pegs `#E9B546`. | Peach sky `#ECB59A`, ambient `#FFE7CD` at 0.67, key `#FFF1C6` at 0.56, fog `#EABBAC` at 0.014. |
| B · Impossible Monument | A hinged folding ruler repeats at 0.21×, 0.65× and 2.65× scale on and beyond the overlook. Near and far objects propose incompatible measures for the same space. | Deck `#60476A`, yellow `#E8DC54`, rose `#E8578D`, ink `#342740`, cyan pins `#46C6C5`. | Dusty rose sky `#B588A0`, ambient `#FFE5CE` at 0.63, key `#FFE4CF` at 0.60, fog `#CB9CB1` at 0.018. |
| C · Quiet Dream | A large freestanding window frames an open field. A second sun hangs close behind the window. Its motion relative to the distant disk betrays its scale. | Field `#89B79E`, frame `#E4DCC8`, shadows `#A99AB7`, stones `#E88580`, island `#B1A8BB`, marker `#92EAD2`, disk `#FFD99D` | Background `#E8BDAB`, ambient `#F7DFCE` at 0.51, warm side light `#FFE7D4` at 0.47, fog `#E8BDB4` at 0.013. |
| D · Broken Logic | Rotated frames contract toward a panel set at the equal and opposite angle to the first frame. A woven floor draws a steady line through the unstable angles. | Terracotta `#A75A48`, charcoal `#433342`, ivory `#DFBD80`, clay `#CE6865`, plum `#864880`, weave `#453B48` and `#69505D` with `#8D6670` accents, panel `#FFD99D` | Background `#362C3C`, ambient `#E6B4A0` at 0.52, key `#E4AF9A` at 0.44, local bounces `#FFD6AE` at 0.90 and `#F4AD91` at 1.10, fog `#6E4D59` at 0.018. |

Palette entries are source colors. The viewport uses 360p, color quantization at 32 levels, distance fog, and dithering off by default. The comparison keys allow all four render resolutions and independent effect toggles. The 3D test camera uses the existing 0.05 m near plane and a study-specific 110 m far plane. The typography comparison remains on the outer canvas at every preset.

Key-light pitch and yaw in degrees are `(-41, -31)` for the atrium, `(-56, -21)` for A, `(-27, -43)` for B, `(-29, 148)` for C, and `(-48, 37)` for D. Shadows use a 58 m range here.

Pixel Operator's proportional spacing gives the lowercase samples an open rhythm. VT323's fixed-width letters and narrower shapes read more like a terminal. The specimen uses matched visual sizes over a quiet dark field. Pixel Operator is the owner’s final primary selection.

### Artistic acceptance

Review whether each study has an identifiable silhouette and emotional tone, whether the differences feel like places within one game, and whether walking reveals new relationships in the composition. Confirm that each turn, threshold, and interaction is readable. Review the primary font at title and prompt sizes in compact and Retina windows. Technical checks establish that the prototype can be reviewed. The project owner decides whether the artistic direction is ready to guide future environments.
