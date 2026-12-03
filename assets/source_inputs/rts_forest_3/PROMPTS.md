# RTS Mission 1 – Forest 3 Argon — Audit of `forest_kit` & ChatGPT Images Prompts

Save any new paintings you generate with ChatGPT Images **using the exact file names below** into:

`/Users/spyros/Games/Balance5/assets/source_inputs/rts_forest_3/` (or `D:\Games\Balance5\assets\source_inputs\rts_forest_3\` on Windows)

Then run:

```bash
python3 tools/python/make_rts_forest_3.py
```

The script automatically builds **`RTS Mission 1 - Forest 3 Argon`** (`scenes/maps/rts_mission_1_forest_3_argon.tscn`) using the best pieces kept from `assets/source_inputs/forest_kit/`, the buildings, Orichalcum rock and popped-colour units from `RTS Mission 1 – Desert`, and automatically swaps in any new sheets you drop into `assets/source_inputs/rts_forest_3/`.

---

## 1. What we KEEP from `assets/source_inputs/forest_kit/`

After inspecting every painting in `assets/source_inputs/forest_kit/` against the Forest reference goal (`docs/references/rts_mission1_forest_blue.webp`) and `RTS Mission 1 – Desert`:

| File in `forest_kit` | Verdict | How `Forest 3 Argon` uses and enhances it |
| --- | --- | --- |
| `tree_clusters.png` | **KEEP** | Great near-overhead Carbon camera angle and mix of pointed dark-teal conifers and sunlit yellow-green broadleaf crowns. In `Forest 2 Astra`, a cyan `self_modulate` washed out the yellow-green crowns; in `Forest 1`, they lacked dark forest-floor understory shadow and read as floating ovals. `Forest 3 Argon` keeps their true painted colours, deepens the pine-shadow contrast to match the reference, and bakes a soft dark forest-floor understory shadow under the trunk cores so clusters fuse into deep woodland masses. |
| `trees_single_and_verge.png` | **KEEP** | Clean top-down `conifer_tree`, `broadleaf_tree`, `broadleaf_tree_tall`, and `forest_verge` strip. Used to feather woodland edges and dot the open meadow. |
| `trees_single_and_verge_and_maple_red.png` | **KEEP** | Kept for `maple_tree_red` (placed as warm crimson-orange accents in the north, east and south woods) plus its denser fern-and-flower verge. |
| `river_strip.png` | **KEEP** | Good top-down water ripples and ochre-muddy grassy banks. Enhanced with richer sapphire-teal water depth and golden bank contrast to match the NW river in the reference goal. |
| `river_crossings.png` | **KEEP** | Kept for both the 4-cell tank-wide stepping-stone gravel ford (`river_ford`) and the wooden plank footbridge (`river_bridge`). |
| `rocks_logs_details.png` | **KEEP** | Crisp top-down `mossy_boulder`, `mossy_boulder_pair`, `mossy_slab`, `fallen_log`, `tree_stump`, `grass_flowers`, `grass_stones`, and `fern_patch`. |
| `dirt_road_strip.png` | **KEEP** | Good warm ochre wheel-rutted packed earth with grass-tuft edges. (`Forest 2 Astra` replaced this with a blurred clearing shader that erased the ruts and grass verges; `Forest 3 Argon` restores the crisp painted road strip and adds proper flared road-join patches.) |
| `dirt_clearings.png` & `gravel_pads.png` | **KEEP (upgraded by tool, optional ChatGPT upgrade below)** | Upgraded by `make_rts_forest_3.py` to add the reference goal's **dotted ring of pale marker stones** around the central Orichalcum plaza, flared bell-mouth road junctions (`road_join_dirt`, `road_end_dirt`), and boulder-rimmed gravel edges. |
| `grass_tile.png` | **KEEP (de-striped by tool, optional ChatGPT upgrade below)** | The original `grass_tile.png` had diagonal yellow bands that repeated on a grid. `make_rts_forest_3.py` removes the diagonal striping with multi-scale macro-variation and adds gentle sunlit meadow knolls (`meadow_knoll`) so units rise and catch sunward slope lighting as in `RTS Mission 1 – Desert`. |

---

## 2. Shared camera, light and scale rules for ChatGPT

Attach the named reference images from `assets/source_inputs/rts_forest_3/refs/` with each prompt. Every prompt follows **Carbon's camera** (the same as `RTS Mission 1 – Desert`):

- **Near-overhead (top-down ~70°–80°).** You see the tops of crowns, bushes, stones and paths, with only a thin sliver of the south (front) face. No horizon, no vanishing point, no low isometric diamond grid.
- **Warm sunlight from the upper-left.** Highlights on upper-left surfaces; shadows fall **down and to the right**.
- **Detailed digital painting, NOT pixel art.** Fine brushwork and natural grain in every pixel, no cartoon black outlines, no text, no frame.

---

## 3. ChatGPT Prompts for `assets/source_inputs/rts_forest_3/`

### Prompt 1 · Central marker-stone dirt plaza & flared road joins — `clearing_and_road_joins.png`
*(Why: In the reference goal `rts_mission1_forest_blue.webp`, the central Orichalcum clearing is a warm trampled ochre dirt circle surrounded by a dotted ring of small pale marker stones, with wide bell-mouth road junctions where the SW and East roads flare smoothly into the plaza.)*

**Attach:** `refs/ref_forest_goal_clearing.png`, `refs/ref_camera_scale_desert_mission.png`

> On a **fully transparent background**, seen from straight above for a top-down 2D strategy game, with clear empty space between the three pieces:
> 1. (left, largest, taking up the left two-thirds of the image) A large circular/oval clearing of packed warm ochre and amber earth, like the clearing in image 1 **without the central rock** (leave the centre plain packed earth with subtle wheel tracks and small pebbles so the Orichalcum rock can be placed on top). Around the outer rim of the dirt circle, paint a **ring of small pale grey-white marker stones** spaced evenly in the grass fringe, with ragged grass tufts blending the dirt edge into transparency.
> 2. (top right) A flared **bell-mouth dirt road junction patch** that widens from a narrow road on one end into a broad curved fan on the other end, with faint wheel ruts and ragged grass-tuft edges, used to blend a dirt road into the circular plaza.
> 3. (bottom right) A tapering **dirt road end / driveway apron** that fades out into scattered earth clods and grass tufts.
>
> Warm afternoon light from the upper left, same earth palette and painted detail as image 1 and image 2. No trees, no units, no central rock, not pixel art. 1536 × 1024.

---

### Prompt 2 · Meadow bushes, flowering shrubs & undergrowth — `meadow_bushes_and_shrubs.png`
*(Why: Look at the open green meadow in `rts_mission1_forest_blue.webp` — between the tall forest edge and the central clearing there are standalone rounded green bushes, white-flowering shrubs, low berry brambles and clumped scrub with crisp shadows that dress the meadow without blocking tank lanes. `forest_kit` only had giant tree clusters and tiny flat flower decals.)*

**Attach:** `refs/ref_forest_goal_full.png`, `refs/ref_carbon_tree_scale.png`

> Six separate **standalone meadow bushes and shrubs** seen from almost straight above (near-overhead top-down strategy game camera), arranged in two rows of three on a **fully transparent background** with generous empty space between every piece:
> - **Top row (left to right):**
>   1. A rounded lush **emerald and yellow-green meadow bush** (about half the diameter of a single tree crown), dense leafy clusters lit from the upper left with deep shade on the lower right.
>   2. A **white-flowering woodland shrub** covered in clusters of small creamy-white blossoms over dark green leaves (like the flowering bushes in the left and right meadows of image 1).
>   3. A **low pair of overlapping scrub bushes** (one sunny yellow-green, one deeper teal-green) with a few small field stones tucked at their base.
> - **Bottom row (left to right):**
>   4. A smaller **compact round green bush** for roadside and clearing edges.
>   5. A **yellow-flowering gorse / wildflower bush** with bright golden-yellow blooms on dark green foliage.
>   6. A **lush fern and bramble clump** with broad radiating fern fronds and mossy earth at the centre.
>
> Same near-overhead camera, upper-left sunlight, and rich fantasy painting style as image 1 and image 2. No ground rectangle underneath, no cast shadows on the background (the game draws shadows), not pixel art. 1536 × 1024.

---

### Prompt 3 · SW Blue base gravel compound & SE rocky quarry field — `gravel_base_and_quarry.png`
*(Why: In `rts_mission1_forest_blue.webp`, the SW base pad and the SE rocky gravel basin have rich crushed slate-grey stone texture with embedded boulders, small rock piles and ragged grassy rims.)*

**Attach:** `refs/ref_forest_goal_blue_base.png`, `refs/ref_forest_goal_gravel_se.png`

> Two separate large areas of crushed grey stone and rocky gravel seen from straight above for a top-down strategy game, on a **fully transparent background** with clear space between them:
> 1. (left) An organic rounded-rectangular **crushed grey stone base compound pad** (like the grey gravel area under the Blue building in image 1, **but completely empty of buildings and units**). Fine slate-grey gravel in the middle where buildings will sit, bordered along its ragged outer rim by scattered fist-sized stones, a few larger mossy rocks, and tufts of green meadow grass poking through the edge.
> 2. (right) An irregular oval **rocky quarry gravel basin** (like the grey rocky field in image 2), textured with crushed grey stone, uneven rock plates, scattered angular cobbles and small boulder clusters inside and along the rim, blending softly into grass tufts at the outer edge.
>
> Upper-left sunlight casting short down-right shadows on the small stones. Detailed digital painting, no buildings, no vehicles, not pixel art. 1536 × 1024.

---

### Prompt 4 · Riverbank reeds, sandy bend & wide tank ford — `riverbank_reeds_and_ford.png`
*(Why: Gives the NW river bend in `rts_mission1_forest_blue.webp` natural water-edge reed clumps, golden-ochre sandy bank bars, and a purpose-painted 4-cell-wide shallow stone ford so it doesn't need to be triple-tiled in code.)*

**Attach:** `refs/ref_forest_goal_river_nw.png`, `refs/ref_camera_scale_desert_mission.png`

> Four separate top-down river pieces on a **fully transparent background**, seen from straight above for a top-down 2D strategy game, with clear space between them:
> 1. (left, largest) A **wide shallow river ford** across a horizontal stretch of clear sapphire-blue river: a broad submerged gravel and flat-cobblestone crossing bar (wide enough for two tanks side by side) running top-to-bottom across the water, with white foamy water ripples sparkling around the wet stones and worn ochre dirt tracks leading onto the grassy banks at top and bottom.
> 2. (top right) A clump of **riverbank reeds, rushes and water-edge grass tufts** with a sliver of wet golden mud at the base.
> 3. (middle right) A curved **golden-ochre sandy riverbank bar** with small smooth river pebbles and grass tufts for dressing river bends.
> 4. (bottom right) A cluster of **wet river boulders with white water-ripple foam** around their base, to place in the shallows near the bank.
>
> Upper-left sunlight, colours matching the river in image 1. Detailed painting, not pixel art. 1536 × 1024.

---

### Prompt 5 · Seamless rich meadow grass (no diagonal stripes) — `grass_meadow_tile.png` *(Optional)*
*(Why: `forest_kit/grass_tile.png` has diagonal yellow stripes when tiled. `make_rts_forest_3.py` already de-stripes it, but if you want a fresh native painting without diagonal bands, generate this one.)*

**Attach:** `refs/ref_forest_goal_full.png`

> A **seamless, tileable** square ground texture of lush fantasy meadow grass seen from straight above, for a top-down strategy game. Must tile seamlessly on all four sides with **no diagonal stripes or repeating grid patterns**. Rich emerald and warm sunny clover-green grass with fine pinhead-sized blades, gentle organic cloud-like variation between deeper lush green and sunlit yellow-green, a few tiny clover patches and minute earth specks. Even top-down lighting, warm afternoon palette matching the open meadow in image 1. Detailed digital painting, not pixel art. 1024 × 1024.
