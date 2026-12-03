# Experiment Log & Hard-Won Lessons

## Fight 4 full-size background plates · 2026-12-03

**Question.** Fight 4 looks soft in windows larger than its 1376 × 768 design. Does keeping the paintings' own pixels fix it?

**Change.** Plates rebuilt without the 0.825 shrink and drawn at 0.825. A second set adds a light unsharp mask (1.1 px, 70%). P switches between the three sets. The build script reproduces the original plates pixel for pixel.

**Verified.** The Forward+ A/B was captured at 1280 × 720, 1706 × 960 and 1920 × 1080 full screen, at the forest start, the doorway and the cave. Full size is about 1.25× sharper (Laplacian variance), and Full size sharp about 2.6×. Crops show crisper leaves, bark and cave stonework with no halos or seams. The Fight 4 suite passes, including the new check that each set covers the original extent.

**AI upscale follow-up.** Upscayl's Remacri 2× is aligned within 0.03 px. Stored at 1.5 pixels per design pixel, the AI upscale sharp plates measure about 1.6× sharper than Full size sharp at all three window sizes. UltraSharp's crosshatch pattern and Digital Art's flattening ruled those models out.

**Lesson.** Under canvas_items stretch this Godot build returns a root viewport texture larger than the window (2116 × 1181 for a 1706 × 960 window), so window captures render at the window size and apply the stretch with camera zoom. Do not grab the desktop to check a window: it picks up other windows.

## RTS Mission 1 - Forest 3 Argon · 2026-11-30

Built `scenes/maps/rts_mission_1_forest_3_argon.tscn` (`RTS Mission 1 - Forest 3 Argon`) around `RTS Mission 1 – Desert`'s buildings (`BlueFieldHQ`, `OutpostPad`), central `OrichalcumOutcrop` and forces, keeping the best top-down woodland, river, ford/bridge, rock and road strip paintings from `assets/source_inputs/forest_kit/` and integrating 4 new ChatGPT sheets in `assets/source_inputs/rts_forest_3/` (`clearing_and_road_joins.png`, `grass_meadow_tile.png`, `gravel_base_and_quarry.png`, `meadow_bushes_and_shrubs.png`):

1. **HQ-matched popped unit colours (`assets/textures/rts/forest_3_argon/`):** Shifted Blue soldier, Commander and Tank armour to the vivid royal sapphire blue of Blue's Field Headquarters banner (`saturation 0.66 -> 0.89`, `value 0.71 -> 0.79`, with a brightened ivory scarf on the Commander) and lifted Red soldier, Commander and Tank armour from dark maroon to vivid scarlet-crimson (`saturation 0.72 -> 0.92`, `value 0.42 -> 0.73`), verified at Command zoom against green meadow grass, orange dirt roads and grey gravel.
2. **True opposite-edge periodic grass tile & `tile_world`-aware `meadow_knoll` relief:** The earlier `(0.5 * orig + 0.5 * roll(orig, N/2))` tile pass left half the edge discontinuity at `x = 0` and rolled the other half to `x = 512`. Opposite-edge periodic cross-fading (`out[0] == out[N-1] = 0.5 * (orig[0] + orig[N-1])`) + 3×3 tiled periodic low-pass macro balancing on `grass_meadow_tile.png` removed all 512 px repeat seams. Updating `assets/shaders/rts_carbon_dune.gdshader` to sample `sand_tex` at `sample_pos / tile_world` instead of hardcoded `256.0` removed the square bounding box around `meadow_knoll.tscn` on 512 px forest ground.
3. **Clean sheet separation and feathered road connectors (`clearing_and_road_joins.png`, `gravel_base_and_quarry.png`, `meadow_bushes_and_shrubs.png`):** Separated `dirt_clearing_plaza`, `dirt_road_join` and `dirt_road_end` along their exact empty gutter (`x = 63.2%` above `y = 68.5%`, `x = 60.2%` below) so the circular marker-stone plaza stays 100% pure without neighbor bleed or radial streaks. Replaced the green grass arc on the flared right mouth of `dirt_road_join` with a wrapped 2D patch of inner road dirt (`sx = 78 + posmod(x - 78, 52), sy = 72 + posmod(y - 72, 24)`) and feathered both ends so `PlazaJoinSW`, `PlazaJoinEast` and `BaseRoadJoin` blend seamlessly between `Line2D` roads and the `400×288` plaza rim. Added 9 reusable pieces to `scenes/rts/forest_kit/pieces/` (33 pieces total).
4. **Verification:** `tests/test_rts_mission_1_forest_3_argon.gd` (headless and fullscreen Forward+ `-- --capture`), `test_rts_mission_1_forest.gd`, `test_rts_mission_1_forest_2_astra.gd`, `test_rts_mission_1_desert.gd` and `test_rts_test_map.gd` all passed with 0 failures. [Guide and captures](RTS_MISSION_1_FOREST.md#forest-3-argon)

## Forest to The First Claim · 2026-11-30

Found the owner’s rear cave opening beyond the encounter and set the walk-through threshold inside its shadow. The first recording exposed the dark padding at the far edge of the cave painting. Framing the whole chamber at the threshold kept its walls visible and gave the wipes a consistent departing shot.

The follow route initially caught on the squad in the next road cell. Walking through the driveway junction and around the squad’s east side kept the real RTS Commander moving until she reached her usual position. At the shadow cut, her boots match on screen and the camera then opens out to reveal the troops, road and Orichalcum. The wipe and briefing variants use the same starting forces and Command camera.

The 1920 × 1080 Forward+ run verified the two wipe directions, briefing, complete approach from the RPG spawn, four quick replays, held input, camera handoff and the first order and minimap pan. The Fight 4, Desert and Forest suites all passed. [Play and comparison](FOREST_TRANSITION_STUDY.md)

**Follow-up.** Widened the straight edge, mixed the two live views through blur, and let the clock edge read as black at 2.30 seconds. Centered the RPG camera before a shaded dissolve to a small outdoor set attached to the west edge of the live mission. The camera then stays with the real Commander through the fern gap and around the base. The first path north of the headquarters let the outpost roof cover her, so the final route turns farther north before heading to the formation. [Revised fullscreen comparison](FOREST_TRANSITION_STUDY.md#evidence)

**Second follow-up.** Applied the same blurred colour blend across the straight and clock boundaries. The cave camera now pans at its original zoom and the pullback to Command begins after emergence. Checked the cave zoom and the Commander’s centered position before the outdoors reveal. [Current fullscreen comparison](FOREST_TRANSITION_STUDY.md#evidence)

**Follow the Camera, 2026-12-01.** Added a fifth variant using the same forest route. The iris holds at full black for the scene swap, then fades up while the camera pulls back. The normal RTS Commander walks from the first forest frame through the ferns to her authored position. The test checks that her RPG costume is absent throughout that walk and that the camera reaches the same Command framing before the first order. [Five-transition fullscreen comparison](FOREST_TRANSITION_STUDY.md#evidence)

## Astra forest repaint · 2026-11-29

Generated four paintings for woodland silhouettes, ground surfaces, the river and field props including faction radar dishes. The first grass and gravel pass revealed a mirror pattern at Command zoom. Blending just the tile margins kept the interior brushwork asymmetric. A first colour pass flattened the brightest red armour, so the final treatment mixes the faction colour with the original shading and applies it separately to each army.

The repainted map retains the tested approaches and hold area. Both tanks contested the rock, Red reached the gravel, infantry entered the glade, and Blue and Red each won the hold in the scripted encounters. [Original Astra](../render_captures/rts_mission_1_forest_2_astra/prior_paint_field.png) · [Repaint](../render_captures/rts_mission_1_forest_2_astra/02_battlefield.png) · [Faction colours at playing size](../render_captures/rts_mission_1_forest_2_astra/unit_colour_comparison.png)

## Forest 2 Astra · 2026-11-28

Overlapping the existing forest paintings produced the continuous woodland in the reference. The first fullscreen pass exposed two cuts that were too narrow for a tank, one into the northeast glade and one into the southeast gravel. Moving the offending tree groups opened both. Red's tank initially caught on a friendly squad despite adequate terrain width. Moving the infantry up the shoulder and the tank below them let it drive directly to the rock.

Both main approaches passed the four-cell width check and both side entrances passed at three cells. Both tanks reached the claim area from their starting formations. Red drove on to the gravel, a squad reached the glade, Blue won the hold, and Red captured the field when Blue held fire. Retry restored ten units. Inspect the [map, matched opening and play captures](RTS_MISSION_1_FOREST.md#forest-2-astra).

The Astra, Desert and first Forest suites passed against the Windows export. The executable's opening Play button also launched Astra directly. The older test map capture had been sending clicks in unscaled window coordinates at fullscreen 1080p. Including the viewport stretch selected all five Blue units and produced a recorded attack.

## Travel source portability · 2026-11-27

Copied every tracked project file to `tmp/travel_portability_check`, excluding this PC's Godot cache, then imported using Godot 4.7.2 headless. Import completed. `test_rts_mission_1_forest.gd`, `test_rts_mission_1_desert.gd` and `test_forest_fight_4.gd` all passed from that copy. Seven unresolved saved-resource IDs came from the unrelated canyon-kit GLB import configuration; none appeared in the requested gameplay checks. No geometry, art or layout changed, so there is no new visual comparison. This establishes source availability and gameplay portability on this machine, not performance on the travel PC. [Setup and complete-source backup](CONTINUE_ON_ANOTHER_PC.md)

## RTS Mission 1 and the desert kit · 2026-11-27

Rebuilt Reusable 4's map as `scenes/maps/rts_mission_1_desert.tscn` from 33 kit piece scenes and 4 groups (`scenes/rts/desert_kit/`) using the one-time `tools/godot/bootstrap_desert_kit.gd`. [Guide and evidence](RTS_MISSION_1_DESERT.md)

1. **Instances only store differences if instantiated with edit state.** The first bootstrap saved every property on every placed piece, so it would not have been linked to the kit at all. `instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE)` made Godot save only position and real overrides.
2. **The sand seams were value-noise grid lines.** The non-painted sand branch of `rts_carbon_ground/dune.gdshader` used value noise in rotated wind coordinates; its cell borders showed as long diagonals at Command zoom. Gradient noise with a quintic blend (`smooth_wind`) removed them at the same swell scale. Contrast-boosted before/after confirmed it.
3. **1080p changes the readability verdict.** At 1920 × 1080 even Reusable 4's soldiers read better than the 1376 × 768 captures suggested, because the art is shown at its painted size. The brighter cobalt (value ×1.22 plus a 0.09 lift on cobalt pixels only) still separates Blue from both sand and road more clearly.
4. **`Balance.exe` ignores `--script`.** A release export opens the game normally, so earlier "windowed Balance.exe" checks did not run the test script. Run export checks with the Godot runner and `--main-pack builds/Balance.exe` (headless and windowed).
5. **Verification:** `test_rts_mission_1_desert.gd` passed headless, in Forward+ fullscreen (all PNGs and the 360-frame clip at 1920 × 1080), and against the exported data headless and windowed. Carbon, Miasaki, Reusable 3, Reusable 4 and the test map checks still pass. The HQ is still at the low camera angle until the owner generates the new painting.

## RTS Reusable 4 · 2026-11-26

Built `scenes/maps/rts_reusable_4.tscn` (`RTS Reusable 4`) and `scenes/rts/reusable_4/kit_preview.tscn` (`RTS Reusable 4 — Desert Kit`) from original Carbon plus six new ChatGPT paintings (`assets/source_inputs/rts_reusable_4/`):

1. **Front-and-rear unit paintings + `1.20×` visual squad spacing:** Painting dedicated front-SE and rear-NE poses in `01_units_readability.png` kept a continuous cobalt upper back on Blue soldiers (with no competing scarf), a broad ivory scarf on the Blue Commander from both front and rear, and a deep ruby-crimson torso with a brighter scarlet upper rim on Red soldiers across all eight facings (`all_eight_facings.png`). Replacing `np.roll` leg shifts with premultiplied `cv2.remap` removed the 1 px horizontal wrap line on capes and boots. At `1.0×` spacing (`reusable_4_color_only_command.png`), colour alone separated both factions from pale stone and orange sand; widening drawn offsets by `20%` (`visual_squad_spacing = 1.20`) opened clear daylight between figures so 4-of-4 vs wounded 3-of-4 squads read without selection brackets while keeping single-tile movement and blocking unchanged.
2. **Flat `#E48728` sand background for signed-delta dunes:** Generating `02_dune_kit.png` (`dune_fork`, `dune_end`, `dune_shoulder`, `dune_ripples`) on flat `#E48728` grainy sand rather than transparency matched Carbon's `rts_carbon_dune.gdshader` delta pipeline (`128 + delta`) with zero dark border fringes and preserved twin live compressed tank tracks across the Y-forked crest (`150+` disturbed tread pixels in `test_rts_reusable_4.gd`). Setting `art_directory_has_painted_sand = false` preserved original Carbon's sand grain and calm-centre mask.
3. **Modular oasis layering, passage test, HQ, and road joins:** Placing `GroundFloor` through `SurfaceMarks` at `z_index = -10 .. -5` allowed instanced `YSortWorld` groups (`sheltered_spring.tscn`, `roadside_pool.tscn`) to keep `Water` (`z_index = -2`) and `SandyBank` (`z_index = -1`) above the ground/road and below `z_index = 0` cliffs, rocks, trees, and units. Sliding `RoadsidePool/PassCliff` `64` units inward closed `cx = 31..32`; the published position (`(-212, 8)`) left a 2-cell lane that `RedTank` drove straight through along the fading road spur. Sampling `road_join_patch` and `road_end_cap` from Carbon's `05_road_and_outpost.png` limestone eliminated pebble seams at the Y-fork and both plaza entrances.
4. **Verification & measurements:** Requested `1376 × 768` Forward+ window saved native `1365 × 768` PNGs and a `360`-frame (`12.0 s`, `30 fps`, `1366 × 768`) H.264 clip (`render_captures/rts_reusable_4/reusable_4_in_motion.mp4`). `test_rts_test_map.gd`, `test_rts_reusable_2_carbon.gd`, and `test_rts_reusable_4.gd` passed with 0 failures in source, embedded `--main-pack builds/Balance.exe`, and windowed `Balance.exe` Play/View/`Esc` catalog checks. Subjective art approval remains with the owner. [Guide and evidence](RTS_REUSABLE_4.md)

## Original Carbon opening · 2026-11-26

Both Carbon checks passed and all ten frames were inspected. One Blue group move to the west edge of the plaza won by hold against Guard in 31.6 seconds and by elimination against Active in 20.3. With Blue idle, Guard left the plaza empty for 90 seconds and Active won by hold in 31.6. Use the same opening orders to judge whether the next encounter rewards a tactical choice. [Setup, findings and frames](RTS_REUSABLE_2_CARBON.md#what-happened-in-play)

## RTS Reusable 2 Carbon — Miasaki · 2026-11-25

The first matched northeast frames showed that warm limestone, soft reflected turquoise and cool ledge shade could tie the desert to Forest Fight 4. The new field also exposed diagonal steps in the original sand lighting. A continuous wind-light pattern removed those steps in Detailed, and deeper shade under the painted ledges kept the cliff grounded. Four Red soldiers remained countable on the quieter sand at Command. The blocked tiles follow Carbon's stepped grid, with a little walkable rubble and shallow water at the rim.

The full repaint followed that check. The tank crossed the dune, left two visible flattened lanes and darkened at the cliff foot. A Blue squad went around Orichalcum with all four soldiers. Both versions reached the same battlefield and minimap click destinations, and the matched Pixel captures were identical. Verified Play and Esc from the Windows export. [Matched frames and 20-second route](RTS_REUSABLE_2_CARBON_MIASAKI.md)

## RTS Desert Crossing · cliff contact · 2026-11-25

The owner saw the northeast terrace as hovering above its broad shadow. At the same camera, a shadow shaped by the cliff outline and a scatter of loose stones make the rock meet the sand. The corner mesas use the same approach. The squad still slows on the dune and reaches the edge of the shorter shadow. The tank still leaves paired lanes and the right-click attack works. [Matched cliff comparison](RTS_DESERT_CROSSING.md#cliff-contact-pass)

## RTS Desert Crossing · painted terrain reference pass · 2026-11-25

At the same opening camera, the stepped northeast cliff reads as one formation, the pool sits at its foot and the amber deposit sits in a continuous paved approach. Broad dune bands leave a quiet centre for the units. The old three-crest stamp had a conspicuous repeated outline at the opening. The new ripples and swells give the upper and lower fields different shapes. The remaining visual gap is richer variation within the broad sand and at the scale of the units. The squad still crosses and slows on the dune, and the tank still makes two distinct lanes. Desert Crossing and the Carbon build are on the main Developers Page. [Matched stills and source pieces](RTS_DESERT_CROSSING.md)

## RTS Desert Crossing · 2026-11-25

Proved a 15 × 10½-cell RTS view with a HUD, a reusable cliff shelf and dune cluster, the amber resource and teal water. The paired painted and pixel treatments share a field. Both render the same squad slowing uphill and darkening in shadow, and the same tank cutting two lanes into the dune art. The corridor and lens keep the route legible. The cliff shadow uses a soft authored shape, and the tread change is visual. The painted composition and tile pieces are ready for owner review. [Stills, clip, art and verification](RTS_DESERT_CROSSING.md)

## 2D Painted Forest Fight · 2026-11-25

The windowed blockout proved the stop and reversal at the cave mouth, the boots-first threshold crossing, the cut to daylight behind the Commander and a same-lane shot on one diving bat. The finished Play card starts at the original forest entrance. A painted cave lip covers the last of her outline as she walks into shadow. The reverse view lasts just under one second before the side-on chamber appears and she raises the rifle. Holding forward through the change plays all three beats, then moves her towards the far wall. The first contact takes just over two seconds from the start of player control at the default position.

In the 1376 × 768 Forward+ capture, her standing pose measured 277 pixels from crown to boots (36.1%, equivalent to 260 pixels at 720p). The far edge of the floor is at about 58.5% down the picture, just like the street edge in the supplied first image. The cave uses a straighter far edge and an open foreground so the feet and bat shadows stay visible. The rock and backlit doorway read between views. The change in angle and the raised rifle do most of the work of signalling combat. [Middle-depth capture](../render_captures/forest_fight/cave-middle-depth.png) · [Live sequence through Cave clear](../render_captures/forest_fight/forest-fight-sequence.mp4)

The first bat sweeps from the left at the starting depth. One curls around the right into the near lane and the third drops from the back into the far lane. The chest and its floor shadow keep their registration during the wing cycle. A bat passes through the Commander with a blue spark once per pass. Holding fire at the starting depth cleared one bat. Moving into the other two lanes cleared both with one shot each and let the Commander keep moving after the clear message. Verified both walls, nearest valid shot impact, misses by depth, firing during diagonal movement, direct keyboard and mouse controls, Esc in both modes and a fresh Play. The original forest and Approach 3 checks also passed. The same Forest Fight test passed against the game files embedded in the refreshed Windows export.

[Original art prompts](../assets/source_inputs/rpg_2d/forest_fight/IMAGEGEN_PROMPTS.md) · [Build and verification commands](PIPELINES.md#build-and-verify-a-painted-forest-fight)

## RTS Units Test 3 — Scene-Local Pixel (1x) vs HD Painted (2x) Profile & Team-Colour Shader · 2026-11-24

Built `scenes/maps/rts_units_test_v3.tscn` ("RTS Units Test — Units on the Map 3") as a standalone build alongside the preserved original `scenes/maps/rts_units_test.tscn` without modifying `project.godot`:

1. **Root cause of earlier tank shimmer (`0.85` scale + `1.3333` camera zoom):** `tank_blue.png` (`288×108`, `36×36` per cell) was drawn at `sprite_scale = 0.85` (`30.6×30.6` fractional pixels) under `TEXTURE_FILTER_NEAREST` inside a `1280×720` viewport with `Camera2D.zoom = Vector2(1.3333, 1.3333)`. Resampling the tank into exact `32×32` 1× frames (`256×96` sheet) and `64×64` 2× frames (`512×192` sheet) at `sprite_scale = 1.0` with integer window stretch (`Window.CONTENT_SCALE_STRETCH_INTEGER` at `960×540` logical view, `zoom = 1.0`) eliminated sub-pixel nearest-neighbour wobble completely (`2.00×` integer at `1920×1080`, centered `1.00×` integer letterbox with `(160, 90)` margins at `1280×720`).
2. **4-Faction Team-Colour Mask Shader (`assets/shaders/rts/rts_team_color.gdshader`):** One neutral sprite + RGBA mask (`R` = primary armour weight, `G` = local top-left shading ramp `0..1`, `B` = scarf/trim at `0.45` and commander emblem at `1.0`) renders Blue, Red, Green and Palatinate (`UnitStats.FACTION_PALETTES`) while protecting the `#221814` outline and passing primitive `draw_circle`/`draw_line`/`draw_rect` calls (`TEXTURE_PIXEL_SIZE.x > 0.5`) through untouched.
3. **Distance-Driven Cadence:** Tying `_distance_moved`, walk frame rows (`4` rows on squads and commanders), tank treads (`3` rows), walk bob, footprints and vehicle dust strictly to distance traveled prevents units from moonwalking when paused behind an occupied intermediate tile (`0.0 px` advance while blocked, verified in `tests/test_rts_units_test.gd`).
4. **2× Painterly Layers & Forward+ GPU Benchmarks (`NVIDIA GeForce RTX 4060 Ti`):** `tools/python/make_rts_hd_layers.py` exports `1920×1080` un-quantized smooth layers (`assets/textures/rts/style_test/t5_hd/*.png`, mipmaps enabled) from `assets/source_inputs/rts/*.png` at half the 1× shrink factor and adds the NE cliff oasis pool and shrub clumps inside the blocked cliff terrace.
   - `pixel @ 1080p (8 units)`: `2349.8 FPS`, `GPU 0.08 ms`, `CPU 0.08 ms` (`Scale 2.00× INTEGER`)
   - `hd_painted @ 1080p (8 units)`: `233.6 FPS`, `GPU 0.27 ms`, `CPU 0.51 ms` (`Scale 1.00× INTEGER`, `Art px 2.00×`)
   - `pixel @ 720p (8 units)`: `2444.5 FPS`, `GPU 0.03 ms`, `CPU 0.08 ms` (`Scale 1.00× INTEGER`, letterboxed)
   - `hd_painted @ 720p (8 units)`: `322.6 FPS`, `GPU 0.24 ms`, `CPU 0.46 ms` (`Scale 0.67× FRACTIONAL`)
   - `100-unit stress @ 1080p (4 factions patrolling, 0 overlaps)`: `pixel` `1291.9 FPS` (`GPU 0.11 ms`, `CPU 0.22 ms`), `hd_painted` `213.5 FPS` (`GPU 0.36 ms`, `CPU 0.81 ms`).
   - Developers Page Play -> Esc round-trip restores all `Window` properties cleanly (`render_captures/rts_units/developers_page_after_esc.png`).

## RTS Units in Motion · 2026-11-24

Repeated the original route at matched camera framing, then switched between Painted HD and 960 × 540 Pixel art on the same running map. The 640 × 360 proof kept green brackets, health and the tank outline. Some rifles and the commander’s scarf lost their separation. The Blue playing-size proof exposed dark armour and weak rifle tips before the Red pass. Distance-driven feet and treads improved the moving silhouette. Facing changes can still shift a sole. The tight elbow, occupied lane, manual passing bay, route to the rock, cursor after resize, and both exported Play cards and Esc passed. [Stills, clip and measurements](RTS_UNITS_IN_MOTION.md)

## 2D painted forest · four stretches · 2026-11-24

Proved the route with repeated markers before generating three paintings from the same guide. In the 1376 × 768 Forward+ run, the Commander’s rendered height changed from 154 to 133 pixels at the entrance, stayed near 131 in the fern grove, fell to 115 on the rise and settled at 114 in the clearing. Reversals retraced the size curve. Buttress Light kept the four landmarks distinct, and tracing its wider grove and leftward clearing kept the boots on the painted trail. The existing four poses retain some sole travel. The guide-free recording and the other two candidates are ready for owner review. [Study and evidence](../assets/scenes/forest_test/REPORT.md)

### Independent comparison with Painted Canyon · Approach 3

At the same clearing position and camera angle, holding the commander at her opening height made her fill more of the trail beside the boulder. The playable scale of 73% put her farther into the clearing. The guide-free run measured 154 pixels at the entrance and 112 at the end. Painted and plain-route checks passed, including reversals. The painted run also passed the Developers Page Play and Esc check.

The first rear drawing now sits four source pixels higher than in the canyon, bringing its lowest sole into line. The third and fourth drawings still lift the same heel. During one held drawing the boots travelled 19.6 painting pixels near the entrance and 14.8 in the clearing. The canyon gate still reads as a stronger destination. [Illustrated assessment and same-camera comparison](../output/pdf/painted-forest-walk-assessment.pdf)

## 2D canyon · commander detail and the north barrier · 2026-11-22

Captured both menu entries at four matched stops and drove each route out and back. The continuous painting joins the road and terraces most convincingly. The modular arch and curb read clearly, but the same arch appears three times. Both cameras crop the commander's head at the north barrier. On the modular entrance, four flat-light renders paired the current and reference-derived idle with the existing and higher resolution. Changing the art gave the larger visible improvement. The 149-pixel reference-derived idle drawn one-to-one kept the face, scarf, blue armour and rifle clearest at the original apparent height. Animation and the final lighting are open. [Comparison, measurements and four-way proof](CANYON_APPROACH_3_HANDOFF.md)

## Sculpted Bend · parallel-projection camera · 2026-11-22

Compared both modes of the live 2D Approach 1 vs 2 study with both Sculpted Bend cameras at the entrance, middle and upper pass. Measured 105 art pixels of 540 for the 2D commander and approximately 150 of 768 in the new shot. The camera stays at a fixed 42° downward angle and heading with 17 m to the boots at rest. The upper view makes the joint spacing and verge layout easier to judge. Its down angle crops the distant arch, which is still composed for the original camera on C. The 1376 × 768 round trip, C switch and exported Esc return passed. [Camera comparison and walk](CANYON_SCULPTED_BEND.md#parallel-projection-camera)

## 3D Canyon · Sculpted Bend · 2026-11-22

Captured the existing 3D Kit Canyon, then tested the bend before and after dressing a single foreground stretch. The first camera crossed into the thin rear of the inside cliff. A solid stepped footing and a camera that follows the curve at its own depth let the wall slide out of the frame as the arch emerges. The five raised stones added readable lips and shadow in direct light, with a much smaller difference in shade. Four art passes and the final walk make the trade-off visible. Painted Bend's wall and terrace connect more convincingly, and Approach 2 Modular gives the curbs and verges more visual weight. The painted distance has a stronger arch and more layers of depth than the first modeled valley. V keeps both available from the same camera.

The 1376 × 768 Forward+ round trip is 15.57 seconds with a stop, a sideways step and a reversal near the wall. Both end caps and the obstacle-aware navigation query passed. The exit signal entered once and cleared on return. All three landmark rocks appeared in the editor and in the exported Play card. [Study and verification](CANYON_SCULPTED_BEND.md)

## Pixel Canyon · Painted Bend · 2026-11-21

Tried a full ChatGPT painting on Session B's existing map. Compared three candidates at the live camera stops and chose the warm-and-cool light pass. Its pale arch and stair edges read clearly against the violet canyon. The raw candidates moved the near wall away from its place over the road. Fitting the ground and near wall as separate Krita layers restored the original foreground overlap. The 19.2-second Forward+ round trip matched Session B's boot positions, camera centres and wall coverage at the marked stops. The overlook is the strongest view. The near wall at the bend still dominates the frame, and fitting the rock softened its finer marks. Keep the original painting as the quality target. [Paintings, walk and verdict](PIXEL_CANYON_SESSION_B_PAINTED.md)

At the same bend stop, a separate live camera comparison placed the commander's boots at the centre and then toward the lower left. The lower-left framing brought both arch openings into view earlier. The same rock still covered her boots in all three frames. This gives us a way to tune the reveal by scrolling the painting. The viewing angle is already drawn into the stair treads, arch faces and cliff tops. [Three framings at one ground point](../render_captures/painted_bend_review/framing_comparison.jpg) · [Independent round trip](../render_captures/painted_bend_review/round_trip.mp4)

## Pixel Canyon · Session B · 2026-11-21

The elevated 2D map kept the curb, cliff, stair and railing in one drawing as the camera followed the commander. A pixel crop around the marked step matched on both passes. Her sprite was 63% covered by the near wall on the way up and 61% on the way back at the matched stop, and fully visible at the overlook. The first arch span entered the frame during the wall approach. Both spans appeared without a scale change. The matched capture shows the trade-off clearly. An elevated view shows more of the terrace plan and less distance into the valley. Broad cliff tops and quieter colours give the draft a simpler look than the reference. [Session B frames and measurements](PIXEL_CANYON_SESSION_B.md)

An independent 576-frame Forward+ run reproduced the round trip and matching stair crop. Tracking wall coverage every physics tick found a peak of 95.9% along the scripted path. During the 116-pixel sideways crossing at the overlook, the camera stayed at its right map limit. An additional walk from the road up the drawn staircase hit the road boundary before reaching the terrace deck. For visual review, watch the commander between the marked stops and try walking to the landmark. [Fresh round trip](../render_captures/session_b_owner_review/round_trip.mp4)

## Pixel Canyon III · Through the Bend · 2026-11-21

Recorded the rough route in Forward+ with exact follow and 8 art pixels of leeway. The 8-pixel band held the view still on the first steps of a reversal and kept the standing commander within 121–129 art pixels. At the original (511, 325) boot point she is 125 pixels tall. Used leeway as the draft default and kept both modes playable.

The 48.2-second round trip passed the route, shot, reversal and exported catalog checks. The painted environment failed owner review. The fore- and midground cutouts scale as flat images from a single anchor. Their bases break away from the road verge, the right ruin reads as one sliding surface, and the left overlook terrace looks suspended over the valley. Moving the ruin improved character visibility and left the continuity problem intact. The result repeats the limits seen in C1/C2, even with sharp source art. Keep the playable control and its camera measurements. A new method must show one connected wall, shelf and overlook in both directions before full-route art. [Visual findings and options](PIXEL_CANYON_FOLLOW_STUDY.md#why-the-environment-failed)

## Pixel Canyon camera and depth · 2026-11-21

A uses the current stepped sprite sizes. B uses four cobble-calibrated marks with smooth changes between them and a fixed view. C adds a whole-pixel uphill follow from boot Y 300, capped at 24 art pixels. The upper-road and gate silhouettes fit the paving and curb better in B. The boots and rifle stayed distinct at 1080p. C brings the figure lower in the frame and shows more sky, with the bend still visible.

The three Forward+ runs reuse the same route, with stops and a reversal added for review. Each crossed both sides of the shrub, registered a miss and hit, and passed the bend in both directions. Camera offset was 0 on the first overlook frame and 19 on the first frame back at the bend. B and C match across their overlapping pictures when the offset is removed. At the 24-pixel limit the extension covers every new row. Switching away to F2 and back restores pixel-identical views. [Four matched views, 1080p recordings and working art](PIXEL_CANYON_CAMERA_STUDY.md)

## Standalone 2D Pixel Canyon · 2026-11-21

This study starts with the supplied 960×540 reference and uses a dedicated 2D canvas. The untouched capture and 1080p preview have zero differing RGB pixels. The repair changes 7,785 pixels around the figure and cast shadow. Matching the outlines of the borrowed stones to the road joints took the most manual work.

Verified the reference stance at (511, 325), the shrub crossing at y377 and y425, a clear miss from y384 and a hit from y354. The return from Arch Overlook leaves the encounter cleared. Tested in the actual Forward+ window and recorded 27.2 seconds of gameplay. The second room's pale twin arch and upper-right light carry through, with a wider vista and brighter foreground cobbles. [Art, review and playback](PIXEL_CANYON_STUDY.md)

> Always check **Section 1 (Proven Dead Ends)** before proposing a rendering technique, shader trick, or mesh generator.

## Integrated canyon review

Reviewed the playable scene history through `3363886`. The newest published level is **ChatGPT AI Boulders** at `246e989`. It inherits the 3.2 m image-authored road, with the original 30° FOV, −13° pitch and Session 2 native depth of field. The two boulders appear beside the commander at spawn. The nine-stone study remains a separate local comparison.

| Revision | Playable result or handoff | What to carry forward |
| --- | --- | --- |
| `93da996` | Road Crispness Test and Four-Crown Relief Test | The textured patch gained legible edges. The four rounded crowns produced no measurable cast-shadow change in the original comparison. The later nine-stone study isolated two lips that did cast small shadows. Reserve mesh relief for exposed edges that read at walking distance. |
| `88f25da` | 2048px Cobble Road, 4 m repeat | The joints survive the grazing angle, but their regular dark outlines compete with the commander. Keep this as the high-contrast control. |
| `1c23695` | ChatGPT Cobble Road, 1024px over 3.2 m | Best full-road candidate in the matched spawn views. Broken edges and sand interrupt the outline. It is still bright and repetitive toward the horizon. The tile, scale and shading all changed across the road studies. Resolution alone cannot explain the result. |
| `e4e0c7e` | Editable Krita and Aseprite sources plus Tiled sandbox | Authoring handoff for the same road. There is one Godot road build for these two commits. |
| `b2f0f26` | Trellis Boulders — Native Materials | The HF mesh has the more legible layered silhouette. The native Trellis3D.net material reads darker in the comparison. The exported meshes contain 16,969 and 11,258 triangles respectively, before any import LOD. |
| `246e989` | ChatGPT AI Boulders, shared 1.65 m sandstone and box blockers | Both boulders pick up clear horizontal bedding. The right boulder benefits most. Both are quite pink against the dark slate wall at spawn. Their positions mainly affect the foreground. |
| `3363886` | Developers Page update | Added menu references. The standalone level and its materials come from earlier commits. |

Independent checks on the exported albedo pixels gave X/Y wrap-to-neighbor ratios of 1.32/1.06 for the procedural road, 1.12/1.10 for the image-authored road, and 1.02/1.32 for the boulder sandstone. The camera trials at −17.5° and −21° change framing. Anti's harness forces 16× anisotropy. Its 3.2 m split-patch comparison also samples the Session 3 control at 3.2 m. Use the standalone 4 m Session 3 scene and a matched camera for a production comparison. [Road detail captures](../render_captures/chatgpt_road_test/comparison_chatgpt_road_detail.png)

The integrated control passed a fresh 1376 × 768 Forward+ walk. The commander was grounded at Z +6.000, −3.525 and −14.025 m. The ray to the fixed crater glint hit the buttress at spawn and cleared by midway. The exit signal fired at the final stop. The broad yellow opening and straight visible road remain at spawn. Replacing the right gateway card with one asymmetric outcrop is the next composition test. Grade the reveal at the same camera before adding shafts or switching to the tactical camera. [Three stops](../render_captures/catalog_review/integrated_walk.jpg) · [Walk log](../render_captures/catalog_review/integrated.log)

The launcher checks covered main Play, all 13 playable cards, both static previews, commander movement and the return controls. A UTC milestone on a listed Play entry makes it eligible for main Play. Cards for available local studies remain accessible. The Windows Desktop export target is `builds/Balance.exe`. [Catalog smoke log](../render_captures/catalog_review/menu.log)

---

## 1. Proven Dead Ends (Never Repeat & Why)

1. **Unprojecting / Mapping Img 1 (`desert_approach_rpg_albedo.png`) Onto Ground or 3D Frustum (`build_test_a_ground.py`, `canyon_projected.gdshader`) — FAILED (`Test A`):**
   - **Why it never works:** Concept art has **baked bokeh blur** in the upper and lower frame and **baked perspective foreshortening**. Once the Hero walks forward (`Z = +6.0` → `Z = -3.52`), the camera looks straight down at stretched, blurry, painted decals of rocks and bushes glued flat to `Y = 0.0`.
2. **Flat 90° Top-Down Ground Strips (`build_test_b_ground.py`) — FAILED (`Test B`):**
   - **Why it failed:** Solved stretching/blur at `pos2_midway`, but roadside ledges had zero 3D height (`Y = 0`), repeated every `6.25m`, left a bare sand gap to the outer cliffs, and carried dark comic-book ink outlines absent from *Octopath* / Img 1.
3. **Blurry 2.5D Diorama Cutout Wings (`build_diorama_wings.py`, `DioramaWings`) — FAILED (`Test C1`):**
   - **Why it failed:** Slicing boulders/ledges/walls out of Img 1 and standing them upright preserved Img 1's baked out-of-focus blur as floating dark silhouettes ("cave mouth" blobs on `LeftWing_*` / `RightWing_*`), with `ground_fade` creating a hazy mist band along the road verge.
4. **Repeating Deep-Focus 2.5D Ledge Cards (`build_test_c2_ledges.py`) — PARTIAL DEAD END (`Test C2`):**
   - **Why it capped out:** Deep-focus (`f/22`) cutout cards removed baked blur and comic outlines, proving that sharp foreground props matter—but repeating 2 cards per side every `3.2m` produced obvious clone stamps, flat card silhouettes when moving in Z, and could not cast real 3D sun shadows.
5. **"De-Cubing" Stepped Terraces Into Cones or Random Rubble (`blender_build_test_d_kit.py` `D2` & `D3`) — WRONG DIRECTION:**
   - **Why it hurt:** Looking closely at Img 1 (`desert_approach_rpg_albedo.png`) and *Octopath Traveler*, the canyon **IS** blocky stepped sedimentary masonry—flat horizontal tops, near-vertical faces, continuous horizontal tiers. Swapping D1's cubes for radial cones (`D2`) created barrel/stump lumps; heavily bisecting and spreading loose prisms (`D3`) created low disconnected rubble mounds well below camera eye height (`3.8m`).
6. **Storing Fractional Material Masks (`0.5`) in Blender `BYTE_COLOR` Vertex Color (`D1`) — TECHNICAL BUG:**
   - **Why it broke:** Blender exports `Col` as sRGB `BYTE_COLOR` (`COLOR_0`), and Godot converts it to linear space on sample (`0.5` → `~0.214`). Shader checks near `0.5` failed, causing `is_basalt` to leak black slate onto boulder tops.
   - **Permanent Fix:** Encode orthogonal/binary flags strictly as `0.0` or `1.0` (both invariant across sRGB ↔ linear). Boulders use `COLOR.b = 1.0`, terraces/curbs keep `COLOR.b <= 0.40`.
7. **Shader Auto-Basalt Based on `world_nrm.y > 0.58` (`D1`–`D2`) — TECHNICAL BUG:**
   - **Why it broke:** Any angled cleavage slope or tilted rock flank above ~35° turned jet-black charcoal even on vertical terracotta sandstone cliffs.
   - **Permanent Fix:** Drive `is_basalt` strictly from Blender `COLOR.r` (`smoothstep(0.45, 0.85, COLOR.r) * (1.0 - is_boulder)`), and set `face_mat = 1.0` in Blender **only** on flat horizontal shelf tops (`n.z > 0.82`) where `cap_basalt_on_top = True`.

---

## 2. Proven Winners (Keep & Build Upon)

- **True 3D Blender → `.glb` → Godot Triplanar Spatial Pipeline (`hd2d_octopath_rock.gdshader`):** Gives real depth parallax, correct Z-occlusion behind rocks as the Hero walks, and crisp real shadows from `DesertSun` (`Vector3(-42, 38, 0)`).
- **D1 Blocky Stepped Terrace Principle + Binary Vertex Color Masking:** Stacked flat-topped rectangular sedimentary courses with subtle (`0.025–0.035m`) bevels + `COLOR.r` (cap vs strata), `COLOR.g` (ambient occlusion), `COLOR.b == 1.0` (boulder isolate).
- **Hybrid 3D Terrain + 2.5D Alpha-Cut Sprites (`Sprite3D`) + Camera-Only `TiltShiftDof`:** Crisp un-haloed desert bushes and Hero sprite sit cleanly inside real 3D rock coves and stepped shelves while `PostProcessing/TiltShiftDof` handles all screen blur dynamically.

---

## 3. Untested / Open Ideas for Upcoming Pieces

- **Right wall.** The single asymmetric module passed Session 1 at the bend. Its placement and evidence are recorded below for the road and lens passes. The rest of the right wall still uses D4b cards and low terraces.
- **Road texture and depth-based focus.** Session 2 validated a metre-scaled top-down tile and selected light native camera DOF. The original cobble audit, lens controls and final playtest are recorded below.

---

## 4. Chronological Test Summary

| Test | Date | Hypothesis / Change | Outcome & Verdict |
| :--- | :--- | :--- | :--- |
| **Test A** | 2026-11-17 | Extract Img 1 ground strip onto `GroundFloorMesh` | Worked only at `pos1_start`; smeared/blurred at `pos2_midway`. **Rejected.** |
| **Test B** | 2026-11-17 | Generate sharp 90° top-down seamless ground strip | Sharp at both stops, but flat `Y=0`, cartoon ink outlines, visible repeat. **Rejected.** |
| **Test C1** | 2026-11-17 | Stand 2.5DImg 1 ledge cutouts upright beside path | True painterly colors, but carried Img 1 blur + soft mist band at base. **Superseded.** |
| **Test C2** | 2026-11-17 | Slice deep-focus (`f/22`) `image-generator` ledge cutouts | Crisp rocks/bushes, but flat-card feel & 3.2m clone repetition. **Led to 3D.** |
| **Test D1** | 2026-11-17 | First Blender 3D modular terraces + boulders + curbs | **Proved pipeline.** Real 3D sun shadows, right blocky terrace concept; too low (`2.35m`), boulder bleed bug (`0.5` sRGB), big swirled texture. |
| **Test D2** | 2026-11-17 | Cones (`sides=6..9`), `COLOR.b=1.0` boulder fix, larger bushes | Fixed boulder bleed & bush visibility cleanly, **regressed** terrace structure into drum/cone lumps + diagonal black cliff stripes. |
| **Test D3** | 2026-11-17 | Sheared prisms, remove shader `nrm.y` basalt override, clustered curbs | Fixed black stripes & barrel look & curbs, **still** read as low scattered rubble (`2.38m`) instead of high continuous canyon walls (`5.8m`). |
| **Test D4 (Strata Wall Left)** | 2026-11-18 | Left side only: continuous blocky stepped courses to `5.95m`, fine horizontal strata, warm grey-brown caps, left `DioramaWings` removed | **PROVEN BREAKTHROUGH on Left.** High continuous blocky stepped cliff frames left viewport cleanly with zero blurry wing blobs and world-Y horizontal strata; exposed 3 polish items (vertical diamond cracks, uniform stripes, top-left sky corner). |
| **Test D4b (Left Polish)** | 2026-11-18 | Left only: softer horizontal dry-stone masonry on Course 0-1, organic broken sandstone strata, `Course 7` (`7.55m`) + `GatewayBluffLeft` (`8.15m`), linear-space dark slate calibration, deepened left coves | **PASSED (`[x]` on Left).** Sealed top-left sky corner, cured chalky linear-space side colors (note: hardcoded shader vec3 `ALBEDO` is **linear**, not sRGB!), broke ruler stripes, kept Hero/Camera locked (`on_floor=true`). |
| **Bend Session 1 (One Right Buttress)** | 2026-11-18 | Place one reimportable 6.47 m right buttress into a playable D4b derivative | **PASSED.** Blender notch survived reimport, the buttress shaded a full cobblestone, and the crater glint revealed by midway on a grounded walk with a confirmed exit signal. |
| **Bend Session 2 (Ground and focus)** | 2026-11-18 | Validate a top-down cobble tile and choose focus on the same playable bend | **PASSED.** Both wrap ratios meet the 2× target, native DOF preserves the playing band and the finished walk repeats the landmark, floor, exit signal and cast-shadow checks. |
| **Ultra-Crisp Code Road & Pitch Test** | 2026-11-18 | `2048²` (`512 tex/m`) non-bicubic cobbles + `1.8-texel` hard edges + `ORM` cavity AO/roughness in `hd2d_canyon_ground_crisp.gdshader`, across `-13°`, `-17.5°`, `-21°` | **SOLVED BLUR.** Split-patch at locked `-13°` cured soft paving blur (`X=1.32×`, `Z=1.06×`). `-17.5°` (`Y=4.85m, Z=12.2m`) boosted cobble clarity while keeping mountains in frame; procedural stones still looked slightly graphic/drawn. |
| **ChatGPT Image Cobble + ORM Test** | 2026-11-18 | Process user's ChatGPT `1024²` albedo + aligned height (`r=0.8145`) into seamless `3.2 m` tile (`X=1.12×`, `Z=1.10×`) + ORM + normal + Krita/Aseprite/Tiled packs | **BEST ROAD LOOK.** Kept natural chipped weathering, ochre/salmon/olive tones & sand grains while matching boot crispness at `-13°` and reading clearly at `-17.5°`. |
| **AI Boulder Trial (`TRELLIS.2` vs `trellis3d.net`)** | 2026-11-18 | Import user's two free GLBs via Blender cleanup (`remove_doubles` + `holes_fill` before `Decimate`), foot pivot `Y=0`, `Col.b=1.0`, test native AI textures vs `right_buttress_rock.tres` in `desert_canyon_ai_boulder_test.tscn` | **HF `TRELLIS.2` WINNER.** Merging split glTF UV-seam verts (`80,172 -> 56` boundary edges) prevented overhang tears during `282k -> 16.9k` decimation. `hf_trellis2` (`2048²` PBR + sharp strata silhouette) blended naturally into the canyon; `trellis3d.net` carried baked shadow blobs (`1024²`, `metallic=1.0` default bug) cured only by shader override. Grounded walk & exit signal passed. |
| **ChatGPT Sandstone PBR on AI Boulders** | 2026-11-18 | Process ChatGPT `1024²` rock strata albedo + aligned height (`r=0.8738`) into seamless PBR/ORM (`X=1.02×`, `Y=1.32×`), apply via UDN triplanar shader (`hd2d_chatgpt_boulder.gdshader`) with palette balance (`desaturate=0.28`) on BOTH `hf_trellis2` and `trellis3d.net` in `desert_canyon_chatgpt_boulder_test.tscn` | **PROVEN UPGRADE.** Rescued the weak `trellis3d.net` mesh from a blurry dark-mud blob into crisp fractured sandstone, and upgraded both boulders with true directional micro-cracks & cavity AO matching the canyon walls. Grounded walk (`on_floor=true`) and `exit_fired=true` passed. |

## 5. Bend Session 1 — One right-hand buttress

**Play `res://scenes/maps/desert_canyon_buttress_test.tscn`.** It inherits `res://scenes/maps/desert_canyon_buttress_control.tscn`, the matched diagnostic control derived from the D4b launch scene at `6576387`. The test hides `RightWing_6`, `RightWing_7` and `RightWing_8` to put one stepped buttress across that section. The diagnostics disable `TiltShiftDof`, `GodRaysOverlay`, dust motes and the painted right road shadow in both scenes. Both use the D4b road, sun, exposure, left wall, commander, floor and path bounds. The camera ran at 30° FOV and −13° pitch with follow offset `(0, 3.8, 12.6)` m. The launch scene file matched the D4b Git blob `aedeab65135633deb2326a10761ae03cf34a3d9c` and passed a separate launch walk.

- Blender master `assets/models/source/right_buttress.blend` and author/export script `tools/blender/blender_author_right_buttress.py`. The `ButtressMesh` object uses metre units, a foot-level origin, a matte preview material at 0.88 roughness and the `Trailward notch` vertex group. The master is saved with the 0.78 m recess. Red marks slate, green carries AO and blue is zero because this module has no ochre boulders.
- GLB `assets/models/right_buttress.glb`, instanced by `scenes/maps/right_buttress.tscn`. The wrapper owns `assets/models/right_buttress_rock.tres` and an enabled static box blocker. The test level places the wrapper at `(1.2, 0, -9.3)` m. The blocker center is `(2.92, 1.2, -9.48)` m in world space and its dimensions are `(1.8, 2.4, 5.0)` m.
- Captures and raw logs are under `D:/Games/Balance5/render_captures/session1_buttress/`. The renderer was Godot 4.7.2 Forward+ on Vulkan. All full-size Session 1 images are 1376×768. The harness now applies that exact viewport ratio, checks PNG saves and floor contact, and fails on a missed stop or exit signal. Its default scene and filename pattern still target the launch walk.

### 1. Blender notch and reimport — PASS

Captured the placed module with a 0.10 m notch, moved the eight vertices in the Blender group's two rings another 0.68 m on X and saved the same `.blend`. Exported the same GLB path and ran Godot's asset importer. Both the test scene and the wrapper had identical SHA-256 hashes before and after. The imported mesh's vertex count changed from 1,572 to 1,592 and vertex hash from `775732972` to `761024751`. The placement basis and origin, material override and enabled blocker matched in both runtime logs. The level assembler was never run.

The recess opens a visible gap above the exposed shelf in the matched exit views. At original pixel `(925, 238)`, RGB changes from `(116, 77, 53)` on the sandstone face to `(255, 205, 123)` on the exposed vista. [Before](../render_captures/session1_buttress/notch_shallow_pos3_exit.png) · [After](../render_captures/session1_buttress/notch_deep_pos3_exit.png) · [Matched crop comparison](../render_captures/session1_buttress/notch_comparison.png)

The matching data are in `notch_shallow.log`, `notch_deep.log`, `hashes_shallow.txt`, `hashes_deep.txt`, `export_shallow.log`, `export_deep.log`, `import_shallow.log` and `import_deep.log`.

### 2. Real shadow across the road — PASS

At the exit the harness froze the camera and commander pose and toggled only shadow casting on `RightButtress/Rock/ButtressMesh`. Both frames used camera origin `(0.175001, 3.8, -1.417919)` m and the same exposure. The shadow extends from the right wall over the central cobbles and recedes when the caster is disabled. The outlined stone is fully covered in the on frame. Across its 467 marked pixels, mean RGB is `(146.33, 127.32, 102.86)` with the shadow and `(226.59, 179.49, 128.33)` without it on a 0–255 scale. The mean brightness difference averaged across channels is 52.63 levels. The crops use the same pixel rectangle with top left `(500, 467)` and exclusive bottom right `(821, 645)`. [Shadow on full frame](../render_captures/session1_buttress/notch_deep_shadow_on.png) · [Shadow off full frame](../render_captures/session1_buttress/notch_deep_shadow_off.png) · [On crop](../render_captures/session1_buttress/shadow_on_crop.png) · [Off crop](../render_captures/session1_buttress/shadow_off_crop.png) · [Marked stone](../render_captures/session1_buttress/shadow_comparison.png)

### 3. Fixed landmark and grounded walk — PASS

Before placing the buttress, selected the glint on the crater's right-hand lobe on `OrichalcumCraterGround` at world `(1.73465, 0.03, -22.23546)` m. It is centered on texel `(149, 71)` of `orichalcum_crater.png`. The glint was visible in the D4b control at spawn. In the test at spawn, the camera-to-glint segment intersects an actual buttress mesh triangle at `(1.311536, 1.083407, -10.82528)` m. The line clears the module at midway, with the glint at the wall's edge, and by exit it sits well inside the vista. The crater and glint stay fixed in world space. [Matched landmark crops](../render_captures/session1_buttress/landmark_comparison.png) · [Control walk](../render_captures/session1_buttress/control_contact_sheet.png) · [Buttress walk](../render_captures/session1_buttress/walk_contact_sheet.png)

| Stop | Commander XYZ in metres | Camera XYZ in metres | On floor | Exit signal received | Landmark pixel and visibility |
| --- | --- | --- | --- | --- | --- |
| [Spawn](../render_captures/session1_buttress/notch_deep_pos1_start.png) | `(0.629665, 0.000137, 6.000000)` | `(0.220383, 3.8, 18.600000)` | Yes | No | `(741.40, 189.59)` occluded |
| [Midway](../render_captures/session1_buttress/notch_deep_pos2_midway.png) | `(0.629665, 0.000137, -3.524998)` | `(0.220383, 3.8, 9.078979)` | Yes | No | `(757.20, 229.96)` revealed |
| [Exit](../render_captures/session1_buttress/notch_deep_pos3_exit.png) | `(0.500004, 0.000137, -14.024970)` | `(0.175001, 3.8, -1.417919)` | Yes | Yes | `(793.77, 315.54)` revealed |

The matched control used the same three poses, with full-size files `d4b_control_pos1_start.png`, `d4b_control_pos2_midway.png` and `d4b_control_pos3_exit.png`. The control and test logs have the measured positions and projection. The test scene also opened directly with Godot outside the harness.

### Reproduce from `D:/Games/Balance5`

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
$blender = 'C:/Blender/blender.exe'
$control = 'res://scenes/maps/desert_canyon_buttress_control.tscn'
$test = 'res://scenes/maps/desert_canyon_buttress_test.tscn'
$out = 'res://render_captures/session1_buttress'
$landmark = '1.73465,0.03,-22.23546'
$master = 'assets/models/source/right_buttress.blend'
$author = 'tools/blender/blender_author_right_buttress.py'
$walk = @('--path', '.', '--rendering-method', 'forward_plus', '--fixed-fps', '60', '--max-fps', '60', '--script', 'res://tests/test_true_3d_walk.gd', '--')

New-Item -ItemType Directory -Force render_captures/session1_buttress | Out-Null
New-Item -ItemType File -Force render_captures/session1_buttress/.gdignore | Out-Null
& $godot @walk --scene $control --capture-dir $out --prefix d4b_control --landmark $landmark

# Optional A/B reproduction. End with the deep source and GLB for Session 2.
& $blender -b $master --python-exit-code 1 -P $author -- --notch shallow
& $godot --path . --headless --editor --import
& $godot @walk --scene $test --capture-dir $out --prefix notch_shallow --landmark $landmark

& $blender -b $master --python-exit-code 1 -P $author -- --notch deep
& $godot --path . --headless --editor --import
& $godot @walk --scene $test --capture-dir $out --prefix notch_deep --landmark $landmark --shadow-pair

# Open the test for manual play.
& $godot --path . $test
```

For a repeat walk in the delivered deep state, run the final `@walk` command alone. For a new Blender edit, use the `Trailward notch` group or edit the mesh directly, save the `.blend`, then invoke the same Blender command with no arguments after `-P $author` to export the saved mesh as-is. Keep exit crops tied to identical camera coordinates.

### Remaining visual work

The retained foreground and gateway cards still show soft painted silhouettes, and some overlap the new rock in projection. The original road has obvious tile seams and variable stone scale, especially at the exit. The deep-focus diagnostic makes both defects easy to see. The reveal is local to the crater's right-hand glint at spawn, while much of the crater is visible in the distance. Session 2 can start from the deep module and this exact placement to compare the road and focus passes.

## 6. Bend Session 2 — Ground and focus

### Pass A — Ground — PASS

The new playable derivative `res://scenes/maps/desert_canyon_bend.tscn` instances the exact Session 1 test, including the deep-notch buttress and D4b commander, sun, terrain and camera. The Session 1 scene and GLB matched their recorded hashes. The road control is Session 1 with the same effects-off setup and the original cobble. The new tile is a warm sandstone sett pattern with packed sand joints. Periodic stone and grain layers were composed in Krita 5.3.4.1. The editable `assets/textures/source/bend_cobble.kra` contains the joint bed, stone faces, two mineral layers and the hidden height source. `assets/textures/canyon_pbr/bend_cobble_albedo.png` is the Krita merged image, and `bend_cobble_normal.png` is a linear tangent-space normal derived using wrapped height differences. Both maps are 1024×1024 and Godot loaded 10 mip levels beyond the base on each. [Original 3×3](../render_captures/session2_bend/tile_original_repeat_3x3.png) · [New 3×3](../render_captures/session2_bend/tile_candidate_repeat_3x3.png)

Mean absolute RGB differences on a 0–255 scale use opposing edge pixels and the ordinary one-pixel differences on the same axis. The terrain uses the texture's vertical axis along world Z.

| Map | X adjacent | X wrap | X ratio | Z adjacent | Z wrap | Z ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Original 512² D4b | 1.1019 | 33.4453 | 30.3518× | 4.3068 | 19.4355 | 4.5127× |
| New 1024² bend | 2.6586 | 2.4935 | **0.9379×** | 2.6181 | 3.9889 | **1.5236×** |

One repeat spans 4.0 × 4.0 m using the same X and Z scale. The reference stone chord is 83.71 texels or **0.327 m** at 256 texels per metre. At spawn the 1 m reference projects to `(598.04, 540.19)`–`(722.92, 540.19)` and the stone chord near the commander's boots projects to `(719.64, 512.51)`–`(758.19, 513.24)`. Curb footprints and the capsule's radius at the actual curb height leave at least 0.419 m, 0.068 m and 2.024 m clearance at the three stops. The repeat preview and the three lit views show continuous joints across tile boundaries. The D4b road ran with two anisotropically stretched samples, which showed conspicuous vertical wrap lines. [Matched spawn before](../render_captures/session2_bend/ground_before_pos1_start.png) · [Matched spawn after](../render_captures/session2_bend/ground_after_pos1_start.png)

[Ground A/B crop](../render_captures/session2_bend/ground_comparison.png) · [Metre reference beside the commander](../render_captures/session2_bend/ground_scale_reference.png) · [Geometry audit log](../render_captures/session2_bend/geometry_audit.log)

### Pass B — Focus — PASS

Compared three modes on the same 4 m road at identical poses, 30° FOV, −13° pitch and offset `(0, 3.8, 12.6)` m. Sun, world exposure and all ground settings matched. Effects-off has both blur methods disabled. Screen-height uses the D4b shader's `0.60` focus Y, `0.28` width and `1.25` amount with a neutral tint and zero vignette for the comparison. Native uses only `CameraAttributesPractical` on `CameraRig`, fixed exposure multiplier 1 and auto exposure off. Session 1's ray, dust and painted-shadow controls carry through. [Matched spawn crops](../render_captures/session2_bend/focus_spawn_comparison.png) · [Matched exit crops](../render_captures/session2_bend/focus_exit_comparison.png)

**Selected native settings.** Near blur starts at 10.0 m with a 4.0 m transition. Far blur starts at 16.5 m with a 5.0 m transition. Amount is `0.014`. Measured camera-space depth of the sprite center is 12.987–12.996 m at the three stops and 13.658–13.661 m in the sampled motion frames. The feet are 13.132–13.139 m at the stops. Paving 1 m on either side along the walk ranges from 12.158–14.113 m at rest and 12.832–14.781 m in motion.

The spawn distant ledge (`TerraceLeft_2`) intersects the camera ray around `(576, 346)` at **18.59 m**, sharing screen row 346 with the commander's face. In the table, edge strength is the average of horizontal and vertical mean absolute adjacent-pixel RGB differences in the same registered crop. The selected native setting reduced the ledge metric by 19% and the face metric by 2%. Both boot and nearby paving crops were pixel-identical across all three modes. Hair, scarf and weapon edges kept their silhouette in two frames at 4.5 m/s, four frames apart. [Motion sample](../render_captures/session2_bend/focus_motion_comparison.png) · [Motion follow-up](../render_captures/session2_bend/focus_motion_followup_comparison.png)

| Crop | Effects off | Screen height | Selected native |
| --- | ---: | ---: | ---: |
| Distant ledge at face height | 6.430 | 5.981 | 5.182 |
| Face at the same height | 18.975 | 16.184 | 18.562 |
| Boots | 9.561 | 9.561 | 9.561 |
| Paving near boots | 4.105 | 4.105 | 4.105 |
| Moving silhouette | 14.166 | 13.727 | 13.941 |

The first native run kept the boots readable at `0.10` amount with near/far thresholds of 10/17 m, but blurred the selected glint into the crater. A second run at `0.025` and 10/16.5 m still left the glint only about 9 luma levels brighter than its 7×7-pixel neighborhood at exit. The selected `0.014` run kept that local contrast at about 27 levels at exit, with a visible glint by midway. Trial captures use prefixes `focus_scene`, `focus_native` and `focus_native_low`. [First native trial](../render_captures/session2_bend/focus_scene_walk.png) · [Tuning comparison](../render_captures/session2_bend/native_tuning_comparison.png) · [Godot camera attributes](https://docs.godotengine.org/en/stable/classes/class_cameraattributespractical.html)

### Final walk and milestone — PASS

**Play `res://scenes/maps/desert_canyon_bend.tscn`.** Tested its built-in native focus at 1376×768 in Godot 4.7.2 Forward+ and opened the scene directly. The buttress transform, GLB, wrapper material and blocker match Session 1. The ray to the crater glint at world `(1.73465, 0.03, -22.23546)` intersects the buttress at spawn and clears by midway. At the exit, a frozen on/off pair isolates the same buttress caster. The outlined stone near pixel `(672.4, 532.1)` changes by **44.52 RGB levels on average** across its 354 pixels. The two raw shadow crops use the same source rectangle `(500, 467, 821, 645)`. [Landmark](../render_captures/session2_bend/milestone_landmark_comparison.png) · [Shadow A/B](../render_captures/session2_bend/milestone_shadow_comparison.png) · [Final walk](../render_captures/session2_bend/milestone_walk.png)

| Stop | Commander XYZ in metres | Camera XYZ in metres | Floor contact | Landmark | Exit signal |
| --- | --- | --- | --- | --- | --- |
| [Spawn](../render_captures/session2_bend/milestone_pos1_start.png) | `(0.629665, 0.000137, 6.0)` | `(0.220383, 3.8, 18.6)` | Yes | Occluded | No |
| [Midway](../render_captures/session2_bend/milestone_pos2_midway.png) | `(0.629665, 0.000137, -3.524998)` | `(0.220383, 3.8, 9.078979)` | Yes | Revealed | No |
| [Exit](../render_captures/session2_bend/milestone_pos3_exit.png) | `(0.500004, 0.000137, -14.02497)` | `(0.175001, 3.8, -1.417919)` | Yes | Revealed | Yes |

Against D4b, the pavers read at a consistent scale and the real shadow crosses the rebuilt road. The warm pavers, shaded bend and softness of the distant terrain track the concept. The concept has a tighter S-curve, a more continuous right wall and stronger light shafts. The retained cards still overlap some of the right rock from spawn and midway, and the new stone shapes have a more regular rhythm than the weathered concept pavers. The selected lens softens the crater while retaining the reveal. These are the remaining visual differences for the one-bend milestone.

### Reproduce from `D:/Games/Balance5`

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
$bend = 'res://scenes/maps/desert_canyon_bend.tscn'
$session1 = 'res://scenes/maps/desert_canyon_buttress_test.tscn'
$out = 'res://render_captures/session2_bend'
$walk = @('--path', '.', '--rendering-method', 'forward_plus', '--fixed-fps', '60', '--max-fps', '60', '--script', 'res://tests/test_true_3d_walk.gd', '--', '--capture-dir', $out, '--landmark', '1.73465,0.03,-22.23546')

New-Item -ItemType Directory -Force render_captures/session2_bend | Out-Null
New-Item -ItemType File -Force render_captures/session2_bend/.gdignore | Out-Null
& $godot --path . --headless --editor --import
& $godot @walk --scene $session1 --prefix ground_before
& $godot @walk --scene $bend --prefix ground_after --focus off --bend-probes
& $godot @walk --scene $bend --prefix focus_off --focus off --bend-probes
& $godot @walk --scene $bend --prefix focus_screen --focus screen --bend-probes
& $godot @walk --scene $bend --prefix milestone --bend-probes --shadow-pair
& $godot --path . $bend
```

The capture directory contains the full-size PNGs, comparisons, and `ground_before.log`, `ground_after.log`, `focus_off.log`, `focus_screen.log` and `milestone.log`. The local geometry audit can be rerun with `--headless --script res://render_captures/session2_bend/audit_geometry.gd`. The authored maps and level are in the project tree. Evidence and this log are local to the primary workspace.

## 7. Bend Session 3 — Hand-laid sandstone

Verified 18 Nov 2026 at 15:29 EET by OpenAI Codex. Open **Developers Page → Session 3** to play `res://scenes/maps/desert_canyon_handlaid_sandstone.tscn`. At the time of Session 3, Session 2 was featured as the comparison. The new scene inherits it and overrides the ground material with `assets/materials/handlaid_sandstone_road.tres`. The control and candidate use the same sun, exposure, camera (30°, −13°, offset `(0, 3.8, 12.6)` m), terrain geometry, atmosphere and native DOF (10/16.5 m, amount `0.014`). The isolated ground variant uses the original road mask with localized pockets of sand in the outer verge, starting at 0.76 m off center.

- **Source.** `assets/textures/source/handlaid_sandstone.kra` is the Krita master, with separate packed joint sand, stone faces, mineral flecks and a hidden linear height layer spanning 0–40 mm. `tools/python/build_handlaid_sandstone.py` generates the periodic OpenRaster layers and derives the tangent-space normal using wrapped differences of the editable height values. The two imported maps are `assets/textures/canyon_pbr/handlaid_sandstone_albedo.png` (the Krita composite) and `handlaid_sandstone_normal.png`.
- **Engineering — PASS.** Both maps are 1024² at 4 × 4 m in world X/Z (256 texels/m), and Godot loaded all 10 mip levels beyond the base. One stone measured across the diffuse footprint is 98 texels or 0.383 m. Its endpoints are projected beside the commander and a marked 1 m reference. Ground geometry and curb positions carry through from Session 2. [Metre reference](../render_captures/session3_sandstone/metre_reference.png)
- **Visual — PASS for this road pass.** Eighteen short transverse courses and warm, recessed joints read at walking height. The setts have rounded ends and chipped shoulders, with 19 strongly tapered wedges among 207 stones. Individual wedges are easiest to see near the boots. Sand covers occasional outer stones and breaks the road boundary while leaving the center legible. At the frozen spawn pose, substituting a flat tangent normal reduced the directional highlights. A slightly deeper second crown pass brought the mean absolute RGB difference in the sunlit crop `(570, 470, 804, 575)` from 3.34 to 3.81 levels. Relief remains gentler and the courses more regular than in the concept, especially in shade and at the far end of the road. [Concept and spawn boot crop](../render_captures/session3_sandstone/pos1_start_Boots_and_verge.png) · [Midway crop](../render_captures/session3_sandstone/pos2_midway_Boots_and_verge.png) · [Exit crop](../render_captures/session3_sandstone/pos3_exit_Boots_and_verge.png) · [Frozen normal toggle](../render_captures/session3_sandstone/relief_normal_toggle.png)

Measured absolute RGB differences in the 0–255 source maps. Compare opposing edge pixels with ordinary adjacent pixels on that axis. Neither candidate map exceeds 2×, and the raw 3×3 repeat and lit walk show no straight tile joints. [Albedo repeat](../render_captures/session3_sandstone/handlaid_sandstone_albedo_repeat_3x3.png) · [Seam metrics](../render_captures/session3_sandstone/seam_metrics.log)

| Source map | X adjacent | X wrap | X ratio | Z adjacent | Z wrap | Z ratio |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Session 2 albedo | 2.659 | 2.494 | 0.94× | 2.618 | 3.989 | 1.52× |
| Session 3 albedo | 3.980 | 4.150 | 1.04× | 4.208 | 4.382 | 1.04× |
| Session 3 normal | 2.854 | 2.217 | 0.78× | 3.610 | 4.002 | 1.11× |

The 1376×768 Forward+ walks matched at all stops. The commander stayed grounded. The fixed crater sightline intersected the buttress at spawn and cleared midway. The glint is faint under the current shared texture imports. Its sampled patch matched the freshly rendered control at each stop. The frozen exit shadow toggle covered the marked stone and changed its 183 pixels by 53.10 RGB levels on average. The exit signal fired on both runs. Session 3 launched from its menu card and returned with Esc. [Two full walks](../render_captures/session3_sandstone/full_frame_comparison.png) · [Landmark comparison](../render_captures/session3_sandstone/landmark_comparison.png) · [Shadow comparison](../render_captures/session3_sandstone/shadow_comparison.png) · [Menu smoke log](../render_captures/session3_sandstone/launcher.log)

| Stop | Commander XYZ in metres | Camera XYZ in metres | Floor | Glint | Exit signal |
| --- | --- | --- | --- | --- | --- |
| Spawn [control](../render_captures/session3_sandstone/control_pos1_start.png) / [candidate](../render_captures/session3_sandstone/candidate_pos1_start.png) | `(0.629665, 0.000137, 6)` | `(0.220383, 3.8, 18.6)` | Yes | Occluded | No |
| Midway [control](../render_captures/session3_sandstone/control_pos2_midway.png) / [candidate](../render_captures/session3_sandstone/candidate_pos2_midway.png) | `(0.629665, 0.000137, -3.524998)` | `(0.220383, 3.8, 9.078979)` | Yes | Revealed | No |
| Exit [control](../render_captures/session3_sandstone/control_pos3_exit.png) / [candidate](../render_captures/session3_sandstone/candidate_pos3_exit.png) | `(0.500004, 0.000137, -14.02497)` | `(0.175001, 3.8, -1.417919)` | Yes | Revealed | Yes |

### Reproduce from `D:/Games/Balance5`

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
$out = 'res://render_captures/session3_sandstone'
$walk = @('--path', '.', '--rendering-method', 'forward_plus', '--fixed-fps', '60', '--max-fps', '60', '--script', 'res://tests/test_true_3d_walk.gd', '--', '--capture-dir', $out, '--landmark', '1.73465,0.03,-22.23546', '--bend-probes')
New-Item -ItemType Directory -Force render_captures/session3_sandstone | Out-Null
New-Item -ItemType File -Force render_captures/session3_sandstone/.gdignore | Out-Null
& $godot --path . --headless --editor --import
& $godot @walk --scene res://scenes/maps/desert_canyon_bend.tscn --prefix control
& $godot @walk --scene res://scenes/maps/desert_canyon_handlaid_sandstone.tscn --prefix candidate --normal-pair --shadow-pair
```

### Follow-on passes

Session 3 served as the control for the subsequent road comparisons. First test the right gateway silhouette with a standalone reimportable outcrop and matched views. Once the gateway is verified, test localized atmosphere through that opening with its own control and GPU frame-time measurements. Keep the glint reveal and native lens as comparison points for each pass.

## 8. Road crispness — One patch at spawn

Verified 18 Nov 2026 at 16:05 EET by OpenAI Codex. Play **Developers Page → Road Crispness Test**, `res://scenes/maps/desert_canyon_crisp_road_patch.tscn`. The 1.0 × 1.5 m patch is centered at world `(0.28, 0, 6.91)` m with a 0.14 m inward feather. Session 3 is the control. The patch inherits its geometry, exposure, lights, fog, 4 m mapping and native DOF. Regular filtering remains outside the patch. The render uses 1376×768 Forward+, 30° FOV, −13° pitch, and the `(0, 3.8, 12.6)` m follow offset.

**Filtering verdict — PASS.** With the existing Session 3 maps bound to both paths, 4× anisotropic sampling gave cleaner stone edges and revealed some cracks previously averaged away. Mean absolute RGB steps in the spawn interior crop `(649, 489, 741, 530)` rose from 2.420 to 3.635 on screen X and from 9.546 to 11.387 on Y. These are image-contrast measures at fixed resolution. The 8× and 16× crops were identical to one another and averaged only 0.133 RGB levels from 4× at spawn. Across 24 moving crops that difference averaged 0.006 levels. Kept 4×. [Filter comparison](../render_captures/road_crispness/filter_levels.png) · [Godot viewport filter settings](https://docs.godotengine.org/en/4.7/classes/class_viewport.html)

**Material verdict — PASS for the isolated patch.** Retained the stone layout and added paler broad sandstone faces, tighter joints, patchy warm sand fill and larger angular spalls on a separate paint layer. The normal-map toggle gives a 5.23-level mean difference in the test crop, and the shaded shoulders and a few chips read at gameplay size during the sampled walk. The refined crop measures 4.459/13.700 RGB steps on X/Y. A slightly lighter patch is visible in the full spawn frame. The concept still has stronger small-scale relief and occlusion. Two 1024² maps retain 10 mip levels each. The albedo wrap-to-neighbor ratios are 0.99× X and 0.93× Z. The normal's are 0.77× X and 0.98× Z. [Native-pixel comparison](../render_captures/road_crispness/boots_comparison_native_pixels.png) · [Enlarged comparison](../render_captures/road_crispness/boots_comparison.png) · [Normal toggle](../render_captures/road_crispness/normal_toggle.png) · [Walking comparison](../render_captures/road_crispness/walking_comparison.mp4)

**Shallow geometry trial — Rejected for this patch.** Four approximately 4 cm tall crowns followed the underlying stone footprints in `res://scenes/maps/desert_canyon_crisp_road_relief_test.tscn`. The rounded sidewalls looked more raised than the reference. The identical camera crops were pixel-identical with the four casters on and off under the locked sun and shadow settings. The exposed sides changed the shading, but the trial showed no improvement from real joint shadows. The refined material and four-crown control now have separate comparison cards. [Geometry comparison](../render_captures/road_crispness/geometry_comparison.png)

The matched run grounded the commander at Z = `6.000000`, `-3.524998`, and `-14.024970` m with the exit signal at the final stop. The original buttress still cast across the exit road, and the glint crops match the control exactly at all three stops. The menu launch and Esc return passed. [Full spawn](../render_captures/road_crispness/refined_pos1_start.png) · [Full walk comparison](../render_captures/road_crispness/walk_full_framing.png) · [Diagnostics](../render_captures/road_crispness/refined_verified.log)

The edited master is `assets/textures/source/crisp_sandstone_patch.kra`, with `crisp_sandstone_patch_albedo.png` and `crisp_sandstone_patch_normal.png` under `assets/textures/canyon_pbr/`. Use `tools/python/build_handlaid_sandstone.py --crisp-patch` for the OpenRaster layers and wrapped tangent normal. The optional relief source is `assets/models/source/crisp_patch_crowns.blend` and its GLB is `assets/models/crisp_patch_crowns.glb`. The walk harness supports `--road-clip` and `--anisotropy 4|8|16`. Use `--road-patch-original-art` on the patch scene to reproduce the filtering-only runs and `--normal-pair` to capture the refined normals versus a flat normal. Use distinct capture prefixes.

## 9. Ultra-Crisp Code Road (`2048²` + ORM Cavity Shader + Camera Pitch Comparison)

Verified 18 Nov 2026 at 16:31 EET in isolated scene `res://scenes/maps/desert_canyon_ultra_crisp_test.tscn` via `tests/test_ultra_crisp_road.gd`. Root cause of Session 2/3 blurriness diagnosed: `-13°` pitch squashes 1 vertical screen pixel to `~20.6 texels` at `512 tex/m`, so `6–12 texel` soft stone shoulders + `INTER_CUBIC` blobs + uniform matte `ROUGHNESS=0.86` + low joint/crown contrast washed stone boundaries together.

- **Implementation:** `tools/python/build_ultra_crisp_cobble.py` builds `2048×2048` (`4.0 m × 4.0 m`, wrap `X=1.32×`, `Z=1.06×`) with `1.8-texel` hard edges, piecewise-linear crystal facets, angular corner chamfers, bright upper-right crown bevels against deep crevices, and `ultra_crisp_cobble_orm.png` (`R=cavity AO 0.16..1.0`, `G=roughness 0.48..0.96`). Applied in `assets/shaders/hd2d_canyon_ground_crisp.gdshader` with `mipmaps/generate=true` and `ANISOTROPY_16X`.
- **Result:** Split-patch proof at the locked `-13.0°` camera (`1_locked_cam_split_patch_pos1_start.png`) immediately eliminated the out-of-focus look right beside Session 3's soft road. Testing steeper diorama camera angles at matched `13.1 m` hero focus depth showed **`-17.5°` (`Y=4.85 m, Z=12.2 m`)** adds crisp vertical definition to both cobbles and Left Strata Wall steps while keeping distant mountains visible (`-21.0°` clips horizon mountains). Procedural stone borders still read slightly uniform/graphic compared to the concept. Captures in `render_captures/ultra_crisp_test/`.

## 10. ChatGPT Image Road (`3.2 m` Seamless + Aligned Height + Krita/Aseprite/Tiled Pack)

Verified 18 Nov 2026 at 17:21 EET in isolated scene `res://scenes/maps/desert_canyon_chatgpt_road_test.tscn` via `tests/test_chatgpt_road.gd`.

- **Source Processing (`tools/python/build_chatgpt_cobble.py`):** Processed user-generated `1024×1024` top-down ChatGPT albedo + aligned height map (`0.8145` low-frequency correlation) with `36 px` cosine edge-healing (`X wrap = 1.12×`, `Z wrap = 1.10×`, height `X = 1.10×`, `Z = 1.06×`) at **`3.2 m` tile scale**. Combined `32 mm` macro height + `8.5 mm` micro-grain albedo into `chatgpt_cobble_normal.png` and derived `chatgpt_cobble_orm.png` (`0.22` cavity AO, `0.52` crown roughness vs `0.95` joint roughness, mipmaps enabled).
- **Result — Clear Road Winner:** Eliminated the uniform graphic borders of procedural generation while preserving crisp micro-chips, ochre/salmon/olive stone diversity, and wind-blown sand grains at both `-13.0°` (`1_chatgpt_split_patch_pos1_start.png`, `2_chatgpt_full_pos1_start.png`) and `-17.5°` (`3_chatgpt_cam17_5_pos1_start.png`). Captures in `render_captures/chatgpt_road_test/`.
- **Editable Authoring Sources (`tools/python/export_chatgpt_authoring.py`):** Exported native layered Krita master (`assets/textures/source/chatgpt_cobble.kra`), layered Aseprite sources (`chatgpt_cobble_1024.aseprite`, `chatgpt_cobble_pixel_256.aseprite` 48-color `32×32` grid), and a playable Tiled winding-road tileset & map (`assets/textures/source/tiled/chatgpt_road_tileset.tsx`, `canyon_road_sandbox.tmx`).

## Nine-stone road study at spawn

18 November 2026, 20:03 EET. Launch **Nine-stone road study** from the Developers Page. Keys **1**, **2** and **3** select the Session 3 control, a flat painted sample with crown normals, and the same paint over shallow geometry with grain normals. Esc returns to the page. The study opens on 3.

The 1.2 × 1.0 m insert is centred at world (0.52, 0, 6.95). Nine individual footprints form three short courses. The flat and raised variants share the same 768 × 640 paint, sun, lens and floor collider. Two chipped lips in the raised mesh project over the sand. The layered Krita composite matches the game albedo pixel for pixel. [Playable scene](../scenes/maps/desert_canyon_sett_study.tscn) · [Blender source](../assets/models/source/sett_study.blend) · [Krita source](../assets/textures/source/sett_study.kra)

At 1376 × 768, 30° FOV, −13° pitch and the original follow offset, the patch occupies approximately 147 × 37 screen pixels at spawn. The table gives mean absolute channel differences between adjacent pixels in 134 × 31 native crops on a 0–255 scale. The concept crop is a separate image of different stones. These values describe visible edge contrast in each direction, without establishing a perceptual match.

| Crop | Horizontal | Vertical | Shadow-toggle pixels darkened by >3 |
| --- | ---: | ---: | ---: |
| Concept | 9.03 | 19.10 | n/a |
| 1 · Session 3 | 2.46 | 9.34 | 0 |
| 2 · Flat paint and normals | 4.80 | 14.28 | 0 |
| 3 · Shallow geometry | 7.64 | 13.20 | 26 |

Individual chips and broken shoulders read most clearly on 3. Its strongest cast-shadow difference was 31 levels. The concept still has darker sand pockets and better separation between successive rows. The raised sample looks lumpier and its bright faces draw attention at the boundary with the surrounding Session 3 material. This comparison supports selective local relief. A continuous road and its performance cost were outside this test.

All three runs kept floor contact at Z +6.000, −3.525 and −14.025 and fired the exit signal at the last stop. The buttress occluded the glint at spawn and cleared it by midway. The separate short crossing stayed grounded over the insert. Catalog launch, all three keys and Esc return passed in Forward+. [Native crops](../render_captures/stone_study/native_comparison.png) · [Matched walk](../render_captures/stone_study/patch_walk.mp4) · [Measurements](../render_captures/stone_study/measurements.json)

## 11. Composition test — route, right wall, camera, sun and air

19 November 2026, Claude Code. Play **Developers Page → Composition test** (local study, no milestone). `res://scenes/maps/desert_canyon_composition_test.tscn` inherits the integrated ChatGPT AI Boulders scene. `scripts/canyon/canyon_composition_test.gd` changes the composition at runtime so every value stays switchable. In game, **C** restores the original camera, **V** cycles atmosphere (off → volumetric → overlay) and **B** restores the D4b sun. [Control vs test](../render_captures/composition_test/compare_final.jpg) · [All variants](../render_captures/composition_test/compare_v4.jpg) · [Haze diagnosis](../render_captures/composition_test/compare_diag.jpg)

| Change | Value | Why |
| --- | --- | --- |
| Route | `2.0 · sin(0.22 z)` from a shared `scripts/canyon/canyon_route.gd` resource (D4b 0.65) | The D4b route reads as straight. All `Roadside3DKits`, props, buttress and Trellis boulders are re-laid by Δcx(z) and re-aligned to the new heading. The ground shader and commander clamp use the same route. |
| Right wall | `RightWing_*`, `GatewayWingRight` and low `TerraceRight_*` hidden. Four left terrace meshes turned 180° at z 11.7, 5.5, −0.7, −6.4, plus `GatewayBluffLeft` turned 180° at z −15.6 | Removes the painted card blob and gives a continuous stepped right wall in shade. |
| Camera | 30° FOV, −21° pitch, offset (0, 5.5, 11.9) m, 60% route-centre follow, 45% yaw toward the road 9 m ahead | Hides the horizon at spawn and midway. The commander stays at about 13.1 m, inside the native DOF band. |
| Sun | Same 42° elevation, yaw 145°: from ahead-right instead of behind-right | The right wall casts img1's diagonal shadow across the road. |
| Air | Exponential fog off, rock `haze_strength` 0.24 → 0.10, painted road shadow 0 | See the haze diagnosis below. |

**Haze diagnosis.** The steeper camera sees more wall beyond 16 m, and the D4b exponential fog (0.0075) washed it to flat beige. Turning off glow or DOF changed little. Turning off exponential fog brought back the dark umber right wall and readable strata. Global volumetric fog at 0.008–0.018 only hazed the walls, with no visible shafts even with the backlit sun. Default atmosphere is off. Shafts need a localized `FogVolume` at a wall opening in the atmosphere pass.

**Walk (1376×768 Forward+, `tests/test_composition_walk.gd`).** Grounded at all stops. Exit signal at the final stop. Spawn hero (1.937, 0, 6.0), camera (1.162, 5.5, 17.9) at yaw 2.9°. Midway hero (−0.250, 0, −3.525), camera (−0.437, 5.5, 8.379). Exit hero (−0.850, 0, −14.025), camera (−0.326, 5.5, −2.118). The harness only holds forward, so the commander rides the right clamp edge at midway. The crater glint is now occluded by `ButtressMesh` at spawn **and midway** and is clear at the exit. The reveal moved later, which matches the concealed far road. Re-time it if the midway reveal remains a requirement.

**Regression check.** The ground shader gained `route_amplitude/frequency/phase` with D4b defaults. The player clamp calls an overridable `_route_center_x`. The control walk is pixel-identical to the earlier integrated capture (max channel difference 1), so existing builds are unchanged. Main Play still opens ChatGPT AI Boulders. Card launch, C/V/B, a grounded walk and Esc return passed.

**Findings to carry forward.**
- The D4b assembler stores module yaw as `-atan(slope)`, so its walls turn against the curve. This was invisible at 0.65 m and matters at 2 m. The composition script corrects it.
- Rigid 6.5 m slices on a 2 m curve leave chord errors up to about 0.4 m at slice ends. No gaps show at the three stops, but curbs drift off the shader's road edge on the outside of bends. Path-driven placement (Path3D) should replace runtime re-laying before this becomes the baseline.
- The right wall reuses the left module, so both sides share a silhouette. Author dedicated right modules once the composition is accepted.
- Still open: slate caps read as flat grey, sage bushes are small, the exit vista is a flat orange plane.

Reproduce: `COMPOSITION_CAMERA=original|composition`, `COMPOSITION_ATMOSPHERE=off|volumetric|overlay`, `COMPOSITION_SUN=backlit|d4b`, plus diagnostics `COMPOSITION_FOG/GLOW/DOF=off`, with the usual walk arguments, `--script res://tests/test_composition_walk.gd` and `--landmark 1.73465,0.03,-22.23546`.

## 12. Foundations — flat canyon v2, route node, module wrappers, repo layout

19 November 2026, Claude Code. Play **Developers Page → Canyon v2** (local study). `res://scenes/maps/canyon_v2.tscn` replaces the six-level inheritance chain (D4b → buttress control → buttress test → bend → road → boulders → composition) with one 5 KB scene. The D4b chain stays untouched as the comparison set.

| Piece | File | Role |
| --- | --- | --- |
| Route | `scripts/canyon/canyon_route_path.gd` on a `Path3D` | Authored Bezier curve. `center_x(z)`, `heading(z)`, `half_width`. Writes a 64-sample lookup into the road shader (`route_mode = 1`; mode 0 keeps the D4b sine). |
| Layout | `scripts/canyon/canyon_layout.gd` + `scenes/canyon/canyon_v2_layout.tres` | 42 route-relative placements (z, lateral, yaw offset, scale, sprite tint and flip). Unsaved children rebuild on route or data edits, in the editor too. |
| Modules | `scenes/canyon/modules/*.tscn` | Seven rock wrappers on `assets/materials/canyon_rock.tres` and two bush sprites. Kit meshes come from `canyon_kit_test_d.glb` import `save_to_file` (`assets/models/canyon_kit/*.res`), so a Blender re-export updates them. |
| Actors | `scenes/actors/blue_commander_3d.tscn`, `canyon_camera.tscn` | The commander script takes an optional `route` and exports Z limits and exit threshold (D4b defaults). The camera is the former composition camera. |
| Shared look | `assets/materials/canyon_road_chatgpt.tres`, `assets/environments/canyon_clear_air.tres`, `canyon_lens.tres` | Extracted from the D4b chain with the composition-test values. |

`tools/godot/build_canyon_v2.gd` bootstrapped these files from the composition test. Assembler modules kept their offset from the D4b `-heading` yaw and are re-aligned with the correct sign.

**Verification (1376×768 Forward+).** Canyon v2 against the composition test with atmosphere off: mean absolute difference 0.4–1.2 RGB levels per channel. The residual comes from the Bezier route versus the sine. Positions match to 3 mm, and the glint is occluded by `ButtressMesh` at spawn and midway and clear at the exit. Commander grounded at all stops and exit signal fired. After the edits, the integrated control and the composition test both matched their earlier captures (max channel difference 1). The scene opens in the editor without errors. The card launch, grounded walk and Esc return passed. [v2 vs composition](../render_captures/canyon_v2/compare_v2.jpg)

**Repository layout.** Runtime scripts stay in `scripts/` (canyon systems in `scripts/canyon/`). Harnesses moved to `tests/`, Godot tools to `tools/godot/`, Blender scripts to `tools/blender/` (project root now `parents[2]`), image tools to `tools/python/`, and superseded map-cleaning and debug one-offs to `tools/legacy/`. References in scenes, scripts and docs were rewritten, and no stale paths remain. The walks ran unchanged from the new locations. `AGENTS.md` is now the single source of truth. `GEMINI.md` and `CLAUDE.md` point to it.

## 13. Architecture follow-up — collision corridor, navigation, guards and paths

19 November 2026, Claude Code. This closes the open items from the architecture review.

- **Physics instead of a position clamp.** `scripts/canyon/canyon_corridor.gd` on the `Corridor` node of canyon v2 builds one continuous double-sided `ConcavePolygonShape3D` ribbon per route edge (inner face at half width + 0.28 m capsule radius), plus box end caps. Separate rotated wall boxes left seams on the curve that trapped the capsule at Z −1.18. The ribbon slides cleanly. `clamp_to_route` is off in v2 and stays on for the D4b chain.
- **Navigation.** The corridor bakes a `NavigationMesh` at 0.1 m cells from the floor, walls and Layout blockers (group `canyon_navigation_source`), then drops polygons above 0.5 m so blocker tops are not walkable islands. `tests/test_canyon_corridor.gd` (headless) passes. Walls stop the commander at ±1.148 m with the clamp off, end caps hold at Z −14.5 and +7.5, and the exit signal fires. Navigation finds a 20.4 m, 17-point spawn-to-exit path clear of all three module blockers, and snaps an off-corridor target back inside.
- **Walk.** The forward-only harness stays grounded through all three stops on canyon v2 with the exit signal. Midway and exit now stop 2–5 cm from the clamp version (−0.264/−3.524 and −0.848/−13.973), so the framing matches with a tiny camera shift. [Comparison](../render_captures/canyon_v2/compare_corridor.jpg)
- **Shared route contract.** `hd2d_canyon_ground.gdshader` gained the same `route_*` uniforms and `route_center()` as the crisp shader. The Session 2 bend rendered pixel-identical with and without the change (max channel difference 1). The integrated control and composition test also stay identical.
- **Generator guard.** `tools/godot/tool_guard.gd` makes the D4b assembler, the seven older scene generators and `build_canyon_v2.gd` refuse to overwrite committed outputs without `-- --force`. Verified: the assembler exits 1 and leaves `desert_canyon_true_3d.tscn` untouched.
- **Repository-relative paths.** All `D:/Games/Balance5` paths in scripts, tests and tools now resolve from the repository root. GDScript uses `res://`. Python and Blender use `PROJECT_ROOT` / `Path(__file__).parents[2]`. The 12 AI-generated inputs (19.9 MB) that lived only in the Antigravity brain folder were copied to `assets/source_inputs/` (with `.gdignore` and a README), and every tool now points there.
- **Stale worktree.** `D:/Games/Balance5-road-detail-study` (detached at `3093d36`) was removed with `git worktree remove`. Its one unique source, `assets/textures/source/sett_study_v2.kra`, is now committed. Its 218 evidence files that were missing from or differed in the primary checkout were copied to `render_captures/_archive/road_detail_study_worktree/` first.

Still deliberate: the D4b inheritance chain keeps its index-based overrides and the assembler keeps its −heading yaw, because both are frozen baselines behind the guard. Rigid 6.5 m modules still show small chord errors on the 2 m curve.

## 14. HD-2D pixel A/B — surface treatment on canyon v2

19 November 2026, Claude Code. Play **Developers Page → HD-2D Pixel A/B** (`scenes/maps/canyon_v2_pixel_ab.tscn`, local study). Keys **1/2/3** switch live between:

- **A** — the current realistic materials.
- **B32** — pixel-art surfaces at 32 texels per metre.
- **B64** — pixel-art surfaces at 64 texels per metre.

Geometry, route, camera, sun, lens and commander are identical in all three. The test asks whether Octopath-style pixel surfaces, rather than higher-fidelity realistic assets, are the way to close the gap to the RPG goal.

**How B is made.** `tools/python/build_pixel_textures.py` area-downsamples every canyon texture to the chosen texels per metre, using each shader's metres-per-repeat. It quantizes colour maps, without dithering, to one shared 48-colour palette sampled from the canyon goal and the source art. It gives the bushes hard alpha. Output goes to `assets/textures/pixel_ab/d32|d64/`, imported lossless with mipmaps. `tools/python/make_pixel_shader_variants.py` generates `assets/shaders/pixel/*_pixel.gdshader`, which are the rock, ground and AI-boulder shaders with nearest-mipmap samplers. `scripts/canyon/canyon_pixel_ab.gd` swaps all 44 material and sprite slots at runtime, matching any texture by filename. The commander keeps her art but switches to nearest filtering in B.

**Captures** (1376×768 Forward+, `PIXEL_AB_MODE=A|B32|B64`). All three walks stayed grounded with the exit signal; positions match section 13. [Full frames](../render_captures/pixel_ab/compare_ab.jpg) · [Spawn crops](../render_captures/pixel_ab/crop_spawn.png) · [Midway crops](../render_captures/pixel_ab/crop_midway.png)

**Reading.**
- Road: B reads as pixel cobbles and sits better with the pixel-art commander than A. B64 is closest to her pixel scale, while B32 is chunkier.
- Walls: strata change little between A and B. The slate tops stay flat grey in every mode, which is a material problem, not a filtering one.
- Bushes: B32 is too coarse next to the commander; B64 holds up.
- Overall: converting existing art mechanically makes the frame crunchier and more coherent, but it does not make it look like Octopath. Octopath's surfaces are designed pixel art: deliberate highlight edges, dark joint lines, clustered shapes and short colour ramps. A palette-reduced photo texture has none of that.

**Conclusion.** The mechanics work and cost nothing: filtering, density, palette and the per-file swap. Filtering and density alone are not the lever. The deciding test is one **hand-authored** pixel set (wall strata, slate top, cobble) at about 48–64 texels per metre, made in Aseprite or with a pixel-art generator. Drop the files into `assets/textures/pixel_ab/d64/` under the same names, then press 3.

### 14a. Authored pixel set tooling (mode 4)

Same day. The A/B scene gained mode **4 = authored set**. It reads `assets/textures/pixel_ab/art/` and its `manifest.json`, and falls back to B64 for roles not authored yet. The pixel shader variants now expose their repeat scales as uniforms whose defaults equal the source shaders. That lets authored art of any size map at its exact density. B64 re-renders identically (spawn and exit max channel difference 0, midway 3).

- `tools/python/pixel_snap.py` turns AI "fake pixel art" into a true grid. It scores each candidate grid by how much excess edge energy its lines capture, assumes square pixels when one axis has long flat runs, and samples the median at each cell centre. It then applies k-means-refined colour reduction or a supplied palette, keys sprite backgrounds, derives normal and ORM maps, writes lossless import stubs and records the size in metres.
- `tests/test_pixel_snap.py` passes. From synthetic art at 7.37 px per cell (blurred, JPEG, noise) it recovered 64 × 32 cells with 100% of colours within 24 levels. A 9.1 px sprite on green recovered all 293 of 293 opaque cells.
- End to end: a disguised B64 strata (5× upscale, blur) came back as exactly 188 × 89 cells (2.94 × 1.39 m). Godot accepted the stub import (lossless, mipmaps), and mode 4 rendered within 3–4 levels of B64; the remaining difference is the luminance-derived normal map. The test art was then removed.
- `docs/PIXEL_TEXTURE_PROMPTS.md` has the workflow, sizes per role at 64 texels per metre, palette ramps, prompts for each role, an acceptance check and troubleshooting.

### 14b. Gemini authored set, and the two procedures side by side (mode 5)

**Gemini round.** The owner generated strata, slate, cobble, sand, dune and boulder with Gemini, and the sage bush with ChatGPT, then snapped them (`art_gemini`). Verdict: **mode 4 looked awful, except the bush.**

- **Correction to the first diagnosis.** Gemini's images were *not* painted: they sit on clean grids of 100 or 200 cells per image (5.12, 5.74 or 10.24 source pixels per cell). A new grid-fit measure shows 99–100% flat cell interiors, against 56% for Antigravity's painted ChatGPT cobble. The snap was faithful.
- **Real causes.**
  - *Content:* the strata prompt ("a lit edge on top of each bed and a dark joint underneath") was drawn as bricks and mortar, so the cliffs read as brick buildings, and the cobbles came out as a regular brick-row pavement.
  - *Scale:* Gemini picks its own grid, so one repeat covered 3.75 m of strata and 3.1 m of slate at 64/m, against the intended 2 m and 1 m.
  - *Style:* the images are flat cartoon fills.
- **The bush worked.** It was real pixel art on a 15 px grid with a sprite silhouette, the case pixel art suits best.
- **Gemini's height maps** line up with their albedos (edge correlation +0.90 to +0.96), except one slate height from another generation (+0.06).

**Changes.**
- `pixel_snap.py`:
  - reports the grid fit and warns below 85% ("not pixel art, only a resample");
  - reports the area one repeat covers against each role's intended area, and warns when the two differ by more than 1.6×;
  - takes `--height` (snapped on the same grid, with an alignment check) to drive the normal and ORM maps;
  - accepts named sets (`--set art_*`).
- New `tools/python/smooth_texture.py` generalises Antigravity's ChatGPT cobble and boulder processing (`build_chatgpt_cobble.py`, `build_chatgpt_sandstone.py`) to every texture role: 1024 px Lanczos, 36 px cosine wrap on both axes, normal map from height (30 mm) plus high-passed luminance (8 mm), and ORM for cobble and boulder. It writes `hr_*` sets and by default reuses the metres of the pixel version of the same source.
- `make_pixel_shader_variants.py` now also writes `*_smooth.gdshader`, with source filtering and the same scale uniforms.
- The A/B scene lists every `art*` folder (key 4, press again to cycle) and every `hr*` folder (key 5). `PIXEL_AB_MODE` accepts `ART`, `HR` or a folder name.
- The prompt pack's strata and cobble prompts now forbid bricks, blocks and mortar. It adds a ChatGPT height-map prompt and Perchance prompts with anti-descriptions. Gemini is retired as a generator.

**Captures** (1376×768, `V2_*`). All walks were grounded and the exit signal fired. B64 is unchanged at spawn (mean channel difference 0.06; midway and exit differ only by the harness's run-to-run camera drift). [A / art_gemini / hr_gemini](../render_captures/pixel_ab/compare_procedures_gemini.jpg) · [Spawn road crop, pixel vs smooth](../render_captures/pixel_ab/crop_procedures_gemini.png). On Gemini's pixel-art cobbles, the smooth procedure keeps the staircase edges (the source is pixel art) but loses the crisp pixel colours to linear filtering. It is a pipeline check, not a verdict: the real comparison is on ChatGPT and Perchance images.

`tests/test_pixel_snap.py` now also checks that a painted image is flagged and that a height ramp drives the normal map. It passes.

## 14c. ChatGPT vs Perchance strata and cobble, both procedures (2026-11-20)

**Sources.** ChatGPT: strata 1536×1024 and cobble 1254² with height edits. Perchance: strata 768×512 and cobble 768², no height. Same prompts as `docs/PIXEL_TEXTURE_PROMPTS.md`.

**Tool readings.**
- ChatGPT: grid fit 95% (strata) and 96% (cobble), so it is real pixel art. One repeat covers 3.72 × 2.55 m (strata) and 2.44 m (cobble). Height alignment is +0.64 (strata) and +0.48 (cobble); the cobble height is a re-drawn layout, not a true edit, so its relief only roughly matches the stones.
- Perchance: grid fit 41% (strata) and 63% (cobble), so it is not on a clean grid. Its detected cells (17 × 26 px and 18 × 8 px) are wrong, so both sets map far too small (0.69 × 0.31 m strata, 0.67 × 1.47 m cobble). The pixel version breaks the cobble into stretched blocks, and the smooth version, which inherits the same metres, tiles the strata as a fine repeating pattern.

**Captures** (1376×768, `V2_A`, `V2_art_gpt`, `V2_hr_gpt`, `V2_art_perchance`, `V2_hr_perchance`; all grounded, exit signal fired). [Sheet](../render_captures/pixel_ab/compare_gpt_perchance.jpg) · [Spawn crops](../render_captures/pixel_ab/crop_gpt_perchance.png).

**Result.** ChatGPT's strata is the first authored wall that reads as wavy layered rock with no bricks, and its cobble reads as a road. At play distance the pixel and smooth procedures differ only slightly: pixel_snap keeps crisp texels and flatter colour; smooth is softer and gets a little more relief from the height map. Perchance is not usable as is. It needs `--metres` set by hand (role size) to be judged fairly, and pixel_snap should not trust a grid below 85% fit.

**Fix and re-run (same day).** When the grid fit is below 85%, `pixel_snap.py` now ignores the detected cell (it is noise) for texture roles and uses square cells that make one repeat cover the role's intended width. This is a plain downsample to 64/m. Perchance now maps at 2 × 1.33 m (strata) and 3 × 3 m (cobble), and `smooth_texture.py` inherits those metres. Recaptured `V2_art_perchance` and `V2_hr_perchance` (grounded, exit signal fired; sheet and crops above updated). At a fair scale, Perchance's cobble works as a road, with darker, heavier gaps than ChatGPT's. Its strata reads as broken lumpy rock rather than horizontal beds and is darker and more purple. ChatGPT stays the better source for both roles; pixel_snap vs smooth is still a small difference at play distance. The self-test still passes.

## 14d. Raised stones along the whole road, and two free packs (2026-11-20)

**Why.** The owner found every cobble version fake and flat. The nine-stone study (raised stones cast real shadows, 26 px) and the four-crown test (4 cm crowns, no visible shadow) both tested geometry on a patch. This test raises every stone of the road.

**Method.** `tools/python/relief_height.py` makes `chatgpt_cobble_height.png` for a set. It starts from ChatGPT's height image, cuts the stones apart at the painted dark joints (so raised edges sit on painted edges even though the ChatGPT height was redrawn slightly, alignment +0.48), then gives each stone 7 px shoulders and a gentle dome. The A/B scene (key **R**, `PIXEL_AB_RELIEF=1`, depth `PIXEL_AB_RELIEF_DEPTH`) adds a dense strip along the route (1.5 cm vertex spacing, 2.9 m wide, Z +10 to -16; 195 x 1735 vertices, 673k triangles). Its material is the floor's own material for the current set, with `relief_depth` set. The vertex stage lifts each vertex by the height, masked like the painted road (path edge, verge wear, dune fade), and recomputes the normal. Shadows come free because the shadow pass runs the same vertex stage. The generated ground shader variants gain `relief_depth` (default 0 = unchanged) and `relief_side_shade` (darkens steep stone sides, 0.55). The first captures were wrong: the strip's triangles faced down, so only the flat floor and a few folds showed. The fix is clockwise winding; those captures were deleted.

**Result** (`V2R35_*`, `V2R6_*`, grounded, exit signal fired). [Crops: flat / 3.5 cm / 6 cm](../render_captures/pixel_ab/crop_relief_depths.png) · [Full frames, flat vs 6 cm](../render_captures/pixel_ab/compare_relief.jpg). This is the first road where the stones look raised at play distance. Each stone has a shaded front, a lit back shoulder, and it overlaps the stone behind it. Mean change at spawn is about 4 RGB levels at 3.5 cm and 6 at 6 cm, with 75-86k pixels darker by more than 8 levels (the nine-stone patch: 26). 6 cm reads most clearly, but the owner judged it too high: stones a person would hop between, not walk on. The default is now 2 cm (real cobbles sit 1-3 cm proud); Phase 0 tunes it. The painted dark joints mostly disappear behind the stones at -21 degrees, because a 6 cm stone hides about 13 cm of ground behind it; the shaded fronts take their place. The commander's feet stand on the flat floor between stones (collision is unchanged). Small slabs lying on the road are partly buried.

**Cost** (`tests/test_relief_cost.gd`, RTX 4060 Ti, 1376x768, spawn): GPU 0.96 -> 1.77 ms (hr_gpt) and 0.94 -> 1.49 ms (art_gpt); CPU unchanged. Affordable. The strip should cover only what the camera can see, and get coarser farther away, before it becomes the baseline.

**Free packs** (`scenes/maps/canyon_v2_packs.tscn`, key **P**, `PIXEL_AB_PACKS`). `tools/blender/convert_pack_model.py` turns FBX/OBJ into GLB at a set height in metres, with a foot pivot and the rock vertex channels (red 1 on flat tops = slate caps, green = height-based occlusion). Tried:
- craftpix low-poly desert mountains (licence `craftpix.net/file-licenses`, link kept in `assets/models/packs/craftpix_desert/`): a 14 m mesa and a bluff beyond the exit and a pinnacle group behind the right wall, all wearing `canyon_rock.tres`. They take the strata and slate caps naturally and add a distant mesa silhouette at the exit, but the canyon walls hide most of them at walking height. Better uses: the RTS map and RPG horizons.
- Grand Canyon rock photo scan (1,000 triangles, no licence found; kept in the git-ignored `assets/models/packs_local/`): with its own photo texture it is grey-white and realistic, and it clashes with the painted canyon. With the canyon rock material it fits. Photo textures from packs need repainting or our material.
[Packs off / on](../render_captures/packs/compare_packs.jpg) · [Scan at spawn](../render_captures/packs/crop_scans.png)

## 15. RPG canyon Phase 0: lock the look (2026-11-20)

**Why B64 beat the authored sets.** B64 (`tools/python/build_pixel_textures.py`) starts from detailed painted art (Anti's ChatGPT road: many small stones, varied colours, chips, sand grains), area-averages it to 64 texels per metre, and maps every surface onto one 48-colour palette taken from the RPG goal image. The authored `art_gpt` set starts from an image the AI drew as cartoon pixel art (outlines, flat fills) with its own 24 colours. The detail and the shared palette are what make B64 read as real; the cartoon source is what reads as fake. **Rule from now on: ask the generator for a detailed painted texture, and make the pixels ourselves.**

**Tool.** `pixel_snap.py --painted` is that recipe for any image: area-average to `--density` at the role's size (or `--metres`), optional cosine wrap (`--wrap`), goal palette (`palette_preview.png`) by default, normal and ORM from `--height`. `relief_height.py` now drops dark specks smaller than 80 px (pits inside a stone are not joints). Self-test passes.

**Candidates** (`scenes/maps/canyon_v2_packs.tscn`, packs on, captures `render_captures/phase0/P0_*`, all grounded with the exit signal):
- `P0_B64`: B64 as it was, flat road.
- `P0_A15`, `P0_A25`: look A = set `art_look_a` (Anti's road through `--painted`, 3.2 m, with its height) raised 1.5 and 2.5 cm; every other surface falls back to B64.
- `P0_B20`: look B = set `art_look_b`, the same road raised 2 cm plus the ChatGPT strata (`art_gpt`'s) on the walls.

[All looks](../render_captures/phase0/phase0_looks.jpg) · [Road crops at spawn](../render_captures/phase0/phase0_road_crops.png)

**Reading.** At 1.5 to 2.5 cm the small stones get real edges and look walkable, not stepping stones. The road turns darker and browner than flat B64, because the side shading (`relief_side_shade` 0.55) covers a large share of these small stones; this is tunable. The ChatGPT strata gives warmer, livelier walls than B64's grainy derived strata. The photo-textured scan still stands out grey-white in every look. The owner chooses.

## 16. 2D Parallel-Projection RPG Canyon — Approach 1 (Uncut) vs Approach 2 (Modular Stitched) (2026-11-21)

**Why the first procedural tile attempt failed (~20–25% match) and how parallel-projection ChatGPT art solved it (~95–98% match).**
- The initial procedural Python brick/tile generator (`ImageDraw.rectangle` + repeated `184×120` rectangular terrace stamps on a `32×32` grid) looked like boxy 1990s programmer art, and Image 9's 1-point vanishing point could not scroll under a locked camera without scaling the hero or distorting cutouts.
- Pairing a *Sea of Stars* parallel-projection reference (`Ref1_Camera_Projection_SeaOfStars.jpg`) with a horizon-cropped Image 9 style reference (`Ref2_Style_Palette_Image9_NoHorizon.png`) eliminated ChatGPT's vanishing-point habit while preserving 100% of Image 9's terracotta sandstone, stepped dry-stone masonry, rounded cobblestone road with rectangular curbs, olive sagebushes, and upper-right golden sunbeams.

**Two 100% 2D parallel-projection workflows built & compared (`tools/python/build_rpg_2d_canyon_assets.py`, `tools/godot/build_rpg_2d_canyon_scene.gd`):**
1. **Approach 1 — Continuous Uncut 2D Artwork (`scenes/rpg_2d/canyon_approach1_uncut.tscn`, mode 1 in `canyon_orthographic_study.tscn`):**
   - Stitched `approach1_plate_top.jpg` (`682×1024`) and `approach1_plate_bottom.jpg` (`682×1024`) across their exact 81-pixel vertical overlap (`row 943`, `dx = 0`, mean absolute difference `6.45 / 255`) into a seamless `682×1967` uncut canyon painting (`5.1×` the height of a 384p frame), and extended the outer `139 px` left/right cliff rims to full `960×1967` widescreen using dynamic-programming minimum-error graph cuts (`approach1_uncut_canvas.png` + Laigter normal map `approach1_uncut_canvas_n.png`).
   - Extracted 8 in-place road-side boulder and olive-bush cutouts (`a1_cutout_00`..`07` + Laigter normals) anchored at their ground-contact bases inside `YSortWorld` so the commander's boots pass naturally behind road-edge boulders and bushes.
2. **Approach 2 — Modular Stitched & Y-Sorted 2D Kit (`scenes/rpg_2d/canyon_approach2_modular.tscn`, mode 2 in `canyon_orthographic_study.tscn`):**
   - Quilted a seamless `960×1967` desert floor from interior sub-crops of `approach2_ground_road_sheet.jpg` Band 1 (sand) and stitched a `1967`-pixel-tall winding constant-width S-curve cobblestone road from Band 3 across its exact `337 px` period (`dx = 1 px`) at `0.72×` scale (`140 px` road width, matching Approach 1 and the cliff masonry courses) using dynamic-programming graph cuts (`approach2_ground_road_canvas.png` + Laigter normal map).
   - Extracted all **6 modular stepped dry-stone & terracotta cliff formations** from `approach2_cliffs_sheet.jpg` (`cliff_left_large`, `cliff_corner_mid`, `cliff_right_large`, `cliff_stair_ruin`, `cliff_outcrop_wide`, `cliff_buttress_right`) and **12 modular props** from `approach2_props_sheet.jpg` (4 olive sagebushes, 3 grass tufts, 4 faceted terracotta boulders, and the 3/4 dry-stone `ruined_archway`) via exterior-perimeter flood-fill keying, premultiplied Lanczos scaling, dark-umber silhouette outliners, directional drop shadows, and batch Laigter normal maps (`--no-gui --normal -d`).
   - Placed 22 modular cliff/staircase formations, 3 weathered dry-stone ruined archways, and 40 boulders/bushes/grass tufts as individual Y-sorted `Sprite2D` nodes in Godot (`YSortWorld`).
3. **8-Directional Blue Commander & Shared 192-Colour Palette:**
   - Quantized all diffuse canvases, modular cliffs, props, and the `104×120`-cell Blue Commander sheet (`assets/textures/rpg_2d/sprites/blue_commander_sheet.png`, built from `assets/textures/pixel_canyon/blue_commander.png` with organic back-hair clusters on Row 1) to the shared **192-colour master palette** (`palette_192.png`).

**Verification (`1376×768` Forward+ & Headless Logic):**
- `tests/test_rpg_2d_canyon_logic.gd` (headless): PASS — verified all 3 scenes load, `960×540 ↔ 640×360` resolution toggle (`1/2/V`), framing zoom (`Z`), all 8 Explore facings (`N, NE, E, SE, S, SW, W, NW`), locked pixel-snapped camera follow across vertical travel with constant `1:1` hero scale, curved left/right terrace wall collision stops in both approaches, live `Tab`/`M` toggle between Approach 1 and Approach 2 preserving road offset, and Developers Page catalog availability.
- Windowed Forward+ captures (`tests/capture_rpg_2d_canyon.gd`):
  - Approach 1: [Start 960×540 HUD](../render_captures/rpg_2d/a1_01_start_960x540_hud.png) · [Start 960×540 Clean](../render_captures/rpg_2d/a1_02_start_960x540_clean.png) · [Mid-Canyon North](../render_captures/rpg_2d/a1_03_mid_canyon_north.png) · [Upper Canyon Sunbeams](../render_captures/rpg_2d/a1_04_upper_canyon_sunbeams.png) · [Start 640×360 Toggle](../render_captures/rpg_2d/a1_05_start_640x360_toggle.png)
  - Approach 2: [Start 960×540 HUD](../render_captures/rpg_2d/a2_01_start_960x540_hud.png) · [Start 960×540 Clean](../render_captures/rpg_2d/a2_02_start_960x540_clean.png) · [Mid-Canyon Arch & Stairs](../render_captures/rpg_2d/a2_03_mid_canyon_arch_stairs.png) · [Upper Canyon Y-Sort Behind Boulder](../render_captures/rpg_2d/a2_04_upper_canyon_ysort_behind_boulder.png)

## 17. 3D kit study, step 1: real curb blocks (2026-11-21)

**Direction.** The owner chose Option 2 for the 3D canyon: real modelled pieces with pixel textures (B64 or art_gpt colours), sprites only for plants. The two Trellis boulders and the white scan rock stay; the commander is out of scope for now. Scene: `scenes/maps/canyon_v3_kit.tscn` (built on the free-packs scene, all A/B keys work; **K** toggles the curbs, `KIT_CURBS=0` starts without them).

**Pipeline.**
1. ChatGPT drew one sheet of six curb stones, top views and side views, in the style of the Approach 2 road (`assets/source_inputs/curb_faces_gpt.webp`).
2. `tools/python/build_curb_atlas.py` keys the background, refills the rounded corners from the stone (the 3D bevel rounds them), resamples each top to 25 x 46 texels, each side to 46 x 14 and an end slice to 25 x 14 (block 0.72 x 0.39 x 0.22 m at 64 texels per metre), and packs everything into one atlas with 2-texel edge padding. Two colour versions: `gpt` (the sheet's own 24 colours) and `goal` (the sheet's colours mapped one-to-one onto the goal palette, so no speckling), each with a normal map. The side faces are squashed vertically to 0.63 of the drawing to fit a low curb.
3. `tools/blender/build_curb_blocks.py` builds six blocks from the atlas layout: foot pivot, 3 cm buried, a slightly narrower and tilted top per block, a 2-segment 2.2 cm bevel on the visible edges, UVs on that stone's faces. Export `assets/models/curbs/curb_blocks.glb`.
4. `scripts/canyon/canyon_curbs.gd` walks both road edges (1.25 m from the route centre, where the paint ends) by arc length and lays a random block every 0.74-0.78 m: random end facing, up to 3 degrees of yaw and 2.5 degrees of lean, up to 3 cm sink, 5% missing. One box collider per block. 61 blocks from Z +10 to -12.4. The atlas follows the surface set (art* -> gpt, otherwise goal).

**Result** (`render_captures/kit/K1_*`, all grounded, exit signal fired). [Four looks x three stops](../render_captures/kit/kit_curbs.jpg) · [Spawn and midway crops](../render_captures/kit/kit_curbs_crops.png). The real curbs are the biggest single improvement so far. The road now has a raised, hand-laid border that follows the S-curve, casts shadows on the sand and reads at every stop, like the goal image's curb rows. Both colour versions work; on the art_gpt road the curbs match the cobble colours more closely, while on B64 they read paler than the road. The commander's forward-only harness walk now meets the curbs at midway and slides along them (hero X -0.63 against -0.26 without curbs); she stays on the floor and reaches the exit. Open points: the curbs are a little bright in full sun; a few blocks touch the right-hand boulder and the left kitbash slate pieces; the side faces are squashed from the drawing.

## 18. 3D kit study, step 4 (first pass): stepped sandstone cliffs (2026-11-21)

**Inputs.** Two ChatGPT sheets made with the Approach 2 cliffs image as the style reference: six rounded sandstone blocks (tops above, fronts below; `assets/source_inputs/cliff_blocks_gpt.webp`) and two tiles, a dry-stone wall face and a paved terrace top (`cliff_masonry_gpt.webp`).

**Pipeline.**
1. `tools/python/build_cliff_atlas.py` cuts each block, takes its **3D footprint from the outline of its drawn top** (40-point polygon; 1 sheet pixel = 5 mm, so the blocks are 0.9-1.7 m across and 0.7-0.95 m tall), resamples tops and fronts to 64 texels per metre into one atlas, and the two tiles to 2 m repeats. `gpt` and `goal` colour versions plus normal maps, as for the curbs. The wall tile repeats cleanly along its length (seam 0.81) but not vertically (2.33), so it is only used on risers lower than one repeat.
2. `tools/blender/build_cliff_blocks.py` extrudes each outline: a buried base, a 3.5% bulge at mid-height, a shoulder and a pulled-in top ring for a rounded rim, a gently domed top cap. The sides wear the drawn front (front half left to right, back half mirrored), the top wears the drawn top. `assets/models/cliffs/cliff_blocks.glb`.
3. `scripts/canyon/canyon_cliffs.gd` builds each side from the road outward: a 0.55 m dry-stone retaining wall at 1.58 m from the route centre, a 0.5 m paved terrace, then 3-5 rows of blocks (row count varies along the canyon and drops toward the exit vista), each row 0.62 m further back and 0.7 m higher, over a stepped dry-stone core with a paved plateau on top. Blocks vary in size (0.8-1.3, larger higher up), height (0.7-1.3), spacing, yaw (+-25 degrees) and depth; 30% get a smaller fallen piece or a cap. 276 blocks. Core faces take their tile projection from the way they face, so cross faces are not stretched.
4. In `canyon_v3_kit.tscn`, **W** swaps the new cliffs and the old kitbash walls (Terrace, Gateway and RightButtress modules); `KIT_CLIFFS=0` starts with the old walls. The collision corridor still holds the commander, unchanged.

**Result** (`render_captures/kit/K2_*` against `K1_*_curbs`, all grounded, exit signal fired). [Old walls vs new cliffs, both looks, three stops](../render_captures/kit/kit_cliffs.jpg). The cliffs now read as stacked rounded sandstone, as in the 2D kit and the goal image, with real overlaps and shadows between blocks; the low dry-stone wall and terrace give the road a built edge. Against the goal image they are too bright and evenly orange: the shade sides and dark slate courses that gave the old walls contrast are missing, and the rows of similar blocks look lumpy ("loaves") rather than like cliff faces. The two colour versions differ little here (mean 6.6 levels), because both sheets are orange. Next: darker shade and a cooler shadow tone, fewer and larger blocks with some flat vertical faces between rows, and rubble at the wall foot.

### 18b. Second pass: darker, fewer and larger blocks, strata faces, rubble (2026-11-21)

**Changes** (one deliberate group; first-pass captures `K2_*` are the control).
- New shader `assets/shaders/canyon_kit_rock.gdshader` for the cliff kit: nearest-filtered pixel textures at 0.74 brightness, a violet fill (0.34, 0.22, 0.42) on faces the sun does not reach, and darker block bases (each block's own height, an instance uniform), so rows read as separate stones.
- `canyon_cliffs.gd`: 2-4 rows (was 3-5), 0.85 m rise and 0.8 m setback, blocks 1.1-1.55 x and flatter (height 0.55-0.8), spaced 0.75-1.15 of their width so the faces behind show; 15% capped. The faces between rows now wear the look's strata texture (`art_gpt` ChatGPT strata or the B64 strata); the retaining wall keeps the dry-stone tile, treads the paving. 148 rubble pieces lie at the wall foot and on each tread. 112 blocks.

**Result** (`render_captures/kit/K3_*`, all grounded, exit signal fired). [First vs second pass, both looks, three stops](../render_captures/kit/kit_cliffs_pass2.jpg). Calmer and darker: the walls now read as stepped terraces with sandstone boulders on the ledges and layered rock faces between them, closer to the 2D kit's cliff pieces. The violet shade is subtle with the sun behind the camera's right. The trade-off is height: with fewer rows the walls are lower and the canyon reads more open, like a stepped valley, and the paved terraces take a large share of the frame. Options for a third pass: taller strata faces (fewer, higher steps) for a true canyon wall, paving only on the lowest terrace with sand above, and bushes on the ledges (step 3).

### 18c. More room between road and cliffs (2026-11-21)

The owner found the second pass claustrophobic around the commander. The retaining wall moved from 1.58 m to 2.7 m from the route centre (`wall_front`), leaving about 1.25 m of open sand between the curbs' outer edge (1.45 m) and the cliffs, for sand and bushes later. Captures `render_captures/kit/K4_*` (all grounded, exit signal fired): [1.6 m vs 2.7 m, both looks, three stops](../render_captures/kit/kit_cliffs_wider.jpg). The road now sits in an open sandy floor with the boulders, scan rock and existing bushes beside it, and the cliffs frame the edges of the screen instead of closing in at the curbs. The painted ledge shading in the floor shader (`cliff_ao`, strongest from 1.35 to 2.65 m) now darkens this sand strip slightly toward the walls.

## 19. 3D kit study, step 3: pixel bushes and grass (2026-11-21)

**Source.** The 2D kit props sheet (`assets/source_inputs/props_kit_gpt.webp`): two large and two medium olive sagebushes and three grass tufts (the archway and rocks are not used yet).

**Pipeline.** `tools/python/build_kit_sprites.py` keys each plant off the background, scales it to a real size (large bushes 1.0-1.05 m wide, medium 0.7 m, grass 0.3-0.55 m) at 64 texels per metre, the same density as the road, curbs and cliffs, gives it a hard 1-bit edge and the sheet's own 24 colours. Mapped onto the goal palette every bush turned brown (it has no living greens), so plants keep their own colours in both looks. `assets/shaders/canyon_kit_sprite.gdshader` draws each plant as a card that turns to face the camera around its vertical axis, with its foot on the ground, a one-texel sway at the top, the cliff kit's violet shade fill, a normal leaning toward the sky so plants are lit from above, and a slightly darker base. `scripts/canyon/canyon_bushes.gd` scatters 191 plants: clumps of one bush with grass around it on the sand strip between curbs and cliffs, grass and small bushes along the foot of the retaining wall, and plants on the terrace and each ledge. It skips spots within 0.85 m of a boulder or pack rock. Key **B** swaps them with the old bush cards (`KIT_BUSHES=0`).

**Result** (`render_captures/kit/K5_*` against `K4_*`, all grounded, exit signal fired). [Old cards vs new bushes, both looks, three stops](../render_captures/kit/kit_bushes.jpg) · [Spawn crop](../render_captures/kit/kit_bushes_crop.png). The canyon now has life: the sand strip reads as a desert verge with sage clumps, and the ledges carry plants up the walls, close to the goal image and the 2D kit. The pixel plants sit at the same texel size as the stones, so the scene reads as one picture. The first capture had them washed out (brightness 0.95, normal leaning 60% up); 0.78 and 35% keep the olive green. The cards turn with the camera, which is invisible at walking angles.

## 20. 3D kit study, step 2: new road and sand tiles, darker sand by the curbs (2026-11-22)

**Sources.** A new ChatGPT cobble texture in the style of the 2D kit road (`assets/source_inputs/road_cobble_gpt.webp`, 1254 px square) and the left (sand) panel of the 2D kit road sheet (`road_sheet_gpt.webp`).

**Pipeline.** `tools/python/build_road_tiles.py` makes each image tile with a minimum-error cut on both axes (the band at the end is joined to the start along the path of least difference, with no blending, so pixel edges stay hard): seam ratio 2.08/1.95 -> 1.10/1.09 for the cobble and 2.59/2.49 -> 1.14/1.08 for the sand. It then area-averages to 64 texels per metre (cobble 2 x 2 m = 128 texels, stones about 15-22 cm; sand 2 x 3.6 m) and writes two A/B sets with own colours (`art_road_gpt`, which also carries art_gpt's strata) and goal-palette colours (`art_road_goal`), plus normal and ORM maps. The ground shader variants gain `cliff_ao_range` (painted wall shading, moved out to 2.3-3.4 m for the new cliffs) and `curb_dust` (sand darkened from the curbs' outer edge at 1.45 m to nothing by 2.1 m; 0.3 in the kit scene, 0 elsewhere). Key **N** swaps the new road with the previous road of the same look.

**Result** (`render_captures/kit/K6_*`, all grounded, exit signal fired). [Old vs new road, both looks, three stops](../render_captures/kit/kit_road.jpg) · [Spawn crops](../render_captures/kit/kit_road_crops.png). The new road and sand share the canyon's warm orange, the stones are smaller and rounder like the 2D kit, and the tiles repeat without visible seams. The trade-off is contrast: road, sand and cliffs are now all orange, so the road separates less from its surroundings than the pale B64 and art_gpt roads did; at midway the small stones read as a busy texture. The two colour versions are close. The darker sand by the curbs is visible as a soft band on both roads. Possible next steps: a paler, cooler stone colour on the new road (keeping its shapes), the old beige sand with the new road, or fewer, larger stones.

## 21. Goal colours: five colour ramps for the 3D kit (2026-11-22)

**Why.** With the new road everything had drifted to one orange. The owner read the goal image as four colour families: two on the cliffs, one for the sand, one for curbs and cobbles. Looking again, there are four plus an accent: terracotta sandstone, near-black umber layers, pale beige sand, cool grey stone (the only cool thing in the frame, which is why the road pops), and dusty sage plants.

**Method.** `tools/python/recolor_kit.py` samples each family from regions of `docs/references/rpg_canyon_goal.jpg` (the ramps and regions are saved in `assets/textures/kit_ramps.json`). The goal's colours include its own light and shadow, but our textures are surface colour that the scene lights again. So each ramp comes from the lit part of its samples (brightness percentiles), with 6 anchors expanded to 11 shades. The stone is desaturated 65% and nudged cool (it only looks warm in the golden light), and the plants are sampled from their greenish pixels only. Every kit texture is then repainted by brightness with a [gradient map](GLOSSARY.md): each texel keeps how light it is within its texture and takes that shade of its material's ramp, so shapes and pixel detail stay as drawn. Assignments: curbs and cobbles -> stone (road at 0.78, curbs at 0.70 brightness, so they are not near-white in full sun), cliff blocks -> sandstone, faces between rows, retaining wall and terrace paving -> dark umber, sand -> sand, plants -> sage. Normal and ORM maps are reused. The result is a third look, `ramp` (set `art_road_ramp`); key **M** switches to it and back.

**Result** (`render_captures/kit/K7_ramp_*`, all grounded, exit signal fired). [Before (B64, art_gpt + new road) vs goal colours, three stops](../render_captures/kit/kit_ramps.jpg) · [Goal image vs goal colours at spawn](../render_captures/kit/kit_ramps_vs_goal.jpg). The frame now separates into the goal's families: a grey road and curbs that stand out from the ochre sand, terracotta blocks on dark umber ledges, and sage bushes. It is the closest the 3D canyon has come to the goal image's colour structure. Remaining differences: the goal is darker and hazier overall, with light shafts and a soft focus; our sand is more saturated than the goal's pale tan, the road reads slightly cooler than the goal's warm grey, and the dunes and sky at the exit are still the old orange. Next candidates: the atmosphere pass (shafts, haze, focus), and the dune and exit colours.

## 22. 3D Canyon · Way 1B Free 3D Modules (`scenes/maps/canyon_way1b_free_3d.tscn`) (2026-11-22)

**Hypothesis & Direction.** After cataloguing all 61 distinct downloaded 3D assets ([CANYON_ASSET_CATALOG.md](CANYON_ASSET_CATALOG.md)), we built a standalone 3D canyon study (**3D Canyon · Way 1B Free 3D Modules**, `scenes/maps/canyon_way1b_free_3d.tscn`) assembling every surrounding canyon role from real 3D photogrammetry scans and kit modules while preserving the Blue Commander, the two ChatGPT Trellis boulders (`ChatGPTBoulder_HF_Trellis2` and `ChatGPTBoulder_Trellis3DNet`), and the pale photo-textured Grand Canyon rock (`grand_canyon_rock.glb`):
1. **3D cobblestone path:** `Namaqualand Stones 01` (5 distinct stone shapes `a..e`, `LOD3`) + `Moon Rock 04` (`LOD3`, broad worn crown), packed via `MultiMeshInstance3D` across the S-curve (`1.5–2.2 cm` walkable crown relief, `3–5 cm` dark mortar joints, tapering into the exit dunes from `Z = -12.4` to `-15.2`).
2. **Stone curb blocks:** `Rock 07` (`LOD2`, long straight sides, chipped corner) + `Namaqualand Boulder 03` (`LOD3`, broad flat-topped broken end block) + `Namaqualand Boulder 05`, laid along both road edges (`±1.24 m`) and cleared around the three kept boulders.
3. **Cliffs left and right:** Two-tier photogrammetry cliff walls—two overlapping lower courses of watertight `Namaqualand Boulder 02` and `Namaqualand Boulder 03` blocks (`lateral = 2.72–3.85 m`, graded to darker weathered slate-sandstone) topped by towering `5–8.5 m` warm terracotta cliff scans (`Namaqualand Cliff 02` with its projecting bend nose, `Rock Face 01` with horizontal shelves, `Namaqualand Cliff 01`, and `Rock Face 02`).
4. **Plants and sandy verge:** Curated clusters of 3D `Cheiridopsis Succulent` plants (6 variations `a, c, d, f, h, i`, `LOD2`) with analytic radial soft contact-shadow discs, `Namaqualand Rocks 01` (`a..d`), and `Sand Rocks Small 01` settled sand-and-pebble banks where the curb breaks.
5. **Exit view:** `Mountain Desert 009` (natural sandstone arch rotated `-72°` at `z = -34.0, y = -4.1` so its upper arch window aligns with the `-21°` camera frustum) + `Canyon River Terrain 2K` (`z = -66.0`) + `Plateau Desert 002`.

**Pipeline & Iteration (`Pass 1 → Pass 3 → Final`).**
- `tools/blender/build_way1b_free_3d.py` extracts each chosen LOD mesh, aligns cliff scans so their long axis runs along `Z` and their front face normal points toward `+X` with a foot pivot at `(0, 0, 0)`, and exports 16 `.glb` files to `assets/models/way1b_free_3d/`. `tools/python/build_way1b_textures.py` converts the 4K `.exr` normal and roughness maps linearly into `2048²`/`1024²` `.png`/`.jpg` maps and derives multi-scale normal curvature for `*_orm.png` (`R = cavity crevice AO`, `G = roughness`, `B = convex ridge rim / translucency`).
- **Pass 1 diagnosis (`W1B_Pass1`):** (a) An automatic boundary-extruded cliff back-skirt had zero UV width, creating striped bands on `cliff_scan_ledge`; (b) `CanyonRiverTerrainVista` (`68 m` deep) placed at `z = -52` extended forward to `Z = -9.5` and covered the exit road; (c) world-Y basal AO darkened the `2 cm` 3D cobblestones into charcoal pebbles; (d) `GradientTexture2D` shadow quads clamped into visible grey squares under the succulents.
- **Fixes verified in `W1B_Final`:** Removed boundary skirt extrusions (`add_skirt=False`) and replaced open-topped lower scan strips with watertight `Namaqualand Boulder 02/03` courses; moved `CanyonRiverTerrainVista` to `z = -66.0, y = -6.5` and aimed `Mountain Desert 009`'s arch window into the exit frustum; switched `way1b_scan_rock.gdshader` to local-Y basal AO (`8 mm` dark rim on cobbles) with `0.54` palette harmonization so stones keep their natural mineral hue variety while reading as sun-bleached sandstone; replaced the plant shadow quad with an analytic radial shader. Also fixed the missing white Grand Canyon boulder in `builds/Balance.exe`: `export_presets.cfg` previously listed `assets/models/packs_local/*` in `exclude_filter`, which stripped `packs_local/grand_canyon_rock/grand_canyon_rock.glb` from exported `.exe` builds even though it rendered in the Godot editor. Removing `assets/models/packs_local/*` from `exclude_filter` and tracking `assets/models/way1b_free_3d/grand_canyon_rock.glb` (under Austin Beaulier's Sketchfab Free Standard licence) ensures the white boulder renders in both `builds/Balance.exe` and the editor across all scenes.

**Verification (`1376×768` Forward+ & Headless Corridor Check).**
- `tests/test_canyon_way1b_free_3d.gd` (headless): `PASS` — verified all 5 Way 1B groups, kept anchors, interactive keys (`G, R, K, B, W, V`), physics corridor containment (`±1.15 m`), end caps, exit signal, and obstacle-aware `NavigationServer3D` pathing.
- Windowed Forward+ walk (`tests/test_composition_walk.gd`, [Study & metrics](CANYON_WAY1B_FREE_3D.md)):
  - Start (`Z = +6.0`): `Hero=(1.937, 0.0001, 6.0)`, `on_floor=true`, `ExitSignal=false`, `LandmarkScene | Occluder=InnerBendButtress at 25.94m`. [W1B_Final_pos1_start.png](../render_captures/way1b_free_3d/W1B_Final_pos1_start.png)
  - Midway (`Z = -3.52`): `Hero=(-0.264, 0.0009, -3.524)`, `on_floor=true`, `ExitSignal=false`, `LandmarkScene | Occluder=clear`. [W1B_Final_pos2_midway.png](../render_captures/way1b_free_3d/W1B_Final_pos2_midway.png)
  - Exit (`Z = -13.97`): `Hero=(-0.848, 0.0008, -13.973)`, `on_floor=true`, `ExitSignal=true`, `LandmarkScene | Occluder=clear`. [W1B_Final_pos3_exit.png](../render_captures/way1b_free_3d/W1B_Final_pos3_exit.png)
  - [Progression & Raw vs Harmonized Comparison Sheet](../render_captures/way1b_free_3d/way1b_comparison_sheet.jpg)

## 23. 3D Kit Canyon · v2 (`scenes/maps/canyon_v3_kit_v2.tscn`) (2026-11-22)

**Direction.** Standalone playable study based on `3D Kit Canyon` (`canyon_v3_kit.tscn`) with all debug HUD labels and switching hotkeys removed (`WASD`/Arrows walk, `Esc` returns). Built to enforce one uniform pixel size (`64.0 texels/m`) across every surface, rock, plant, crater and character without node scaling, `<= 32` colours per object, seamless X/Y tiling, organic cliff bedrock with flush non-intersecting rock seating, and anti-aliasing.

**Textures (`tools/python/build_kit_v2_assets.py` -> `assets/textures/kit_v2/`).**
- **Cobblestones:** Uploaded `img1` (`assets/source_inputs/kit_v2_cobble_img1.jpg`), cyclic minimum-error seam cut on both axes, box-averaged to `160×160 px` (`2.5000×2.5000 m`), quantized to `28` colours, seam `(1.02, 1.08)`, with morphological crevice height driving normal + ORM maps.
- **Sand & Exit Dunes:** `art_gemini` (`hd2d_sand_albedo.png` -> `200×172 px` `3.1250×2.6875 m`, `24` colours, seam `(1.12, 0.85)`; `pure_dune_sand_albedo.png` -> `100×92 px` `1.5625×1.4375 m`, `24` colours, seam `(0.99, 0.96)`), sampled once in `canyon_kit_v2_ground.gdshader` without a scaled second sand octave.
- **Cliffs (`art_road_goal` look):** Horizontal world-Y `d64/d_sandstone_strata_albedo.png` (`188×89 px`, `21` colours, seam `(0.89, 1.20)`), organic weathered sandstone shelf surface `cliff_ledge_albedo.png` (`128×128 px`, `8` colours, seam `(1.02, 0.69)`, replacing concrete-like paving tiles), `cliff_rock_side` (`128×128 px`, `8` colours, seam `(1.03, 0.46)`), `cliff_rock_top` (`110×118 px`, `10` colours, seam `(0.90, 0.53)`).
- **Curbs, Boulders, Plants, Commander & Crater:** `curb_stone` (`118×118 px`, `13` colours, seam `(1.00, 0.30)`), `road_boulder` (`106×106 px`, `15` colours, seam `(1.09, 1.02)`), 7 `kit_sprites/*_goal.png` plants (`13–24` colours with 2-px RGB edge bleed), `blue_commander_v2.png` (`40×82 px`, `0.6250×1.2812 m`, `29` colours, `pixel_size = 1/64`), and `orichalcum_crater_v2.png` (`384×256 px`, `6.0000×4.0000 m`, `23` colours).

**Organic Cliffs, Unscaled 1:1 Meshes & Anti-Aliasing.**
- `tools/blender/build_kit_v2_meshes.py` exports 19 unscaled `1:1` metric meshes (`cliff_rock_0..5` asymmetric stepped sandstone outcrops, `rubble_0..3`, `road_boulder_0..2` craggy ridged boulders, `curb_0..5`), all with flat bases at `min_y = 0.0000` and exact metric UVs (`1 UV unit = tile_m`).
- `scripts/canyon/canyon_kit_v2_cliffs.gd` builds 4 smoothstep-tapered organic tiers (`CoreLeft`/`CoreRight`) with meandering cliff toes, 5-point battered rock risers using world-Y horizontal strata UVs, and undulating shelves whose seating pads level locally to exact `seat_y` under each rock with guaranteed clearance from back risers, front lips, and neighbours.
- `scripts/canyon/canyon_kit_v2.gd` enables `Viewport.MSAA_4X` and `Viewport.ANISOTROPY_8X` (restored in `_exit_tree()`), paired with derivative-clamped sharp-pixel texel-edge AA (`pixel_aa_uv` + `textureGrad`) across all 4 v2 shaders and `ALPHA_ANTIALIASING_EDGE = 0.35` + RGB edge bleed on sprites.

**Verification (`1376×768` Forward+ & Headless Audit).**
- `tests/test_canyon_v3_kit_v2.gd` (headless): `PASS` — `54` curbs, `111` cliff rocks, `42` rubble, `7` roadside boulders, `74` plants (`0` overlaps or interpenetrations), unscaled `1:1` transforms, zero debug HUD/hotkeys, `MSAA_4X`, `Anisotropy=8X`, camera (`FOV=22.0°`, `rot=(-42.0, 0.0, 0.0)`), physics corridor walls, exit signal, 12-point navmesh path, and Developers Page entry verified.
- **2D Parallel-Projection Camera & Exit-Mouth Update (2026-11-22):** Matched camera angle and distance from the hero to `2D Parallel-Projection · Approach 1 vs 2` (`fov = 22.0°`, `composition_pitch_deg = -42.0°`, `composition_offset = (0.0, 11.83, 12.13)`, `~17.0 m` hero distance, `yaw_follow = 0.0`, `route_follow = 0.7`, `x_follow_factor = 0.3`), shifted DOF near/far focus (`13.0–24.5 m`, `amount = 0.008`) and distance haze (`26.0–64.0 m`), tilted `canyon_kit_v2_commander.gdshader` by `42.0°` around boot anchor `-0.640625` (plus `12.0°` gentle sprite billboard tilt) so silhouettes match without sinking into the ground, flared the cliff exit jaws out to `Z_END = -24.0` (`get_cliff_foot_lat` smoothstep flare, skipping `y < 0.03` flat ledge quads), and moved `OrichalcumCraterGround` / `CraterOrichalcumGlow` to `(0.1, 0.015, -18.0)` so the full crater frames cleanly at the canyon exit (`tmp/kit_v2_vs_2d_parallel_cam.png`).
- Windowed Forward+ walk (`tests/test_composition_walk.gd`, `--landmark 0.10,0.35,-18.0`):
  - Start: `Hero=(1.93743, 0.000137, 6.0)`, `Cam=(1.356201, 11.83, 18.13)`, `on_floor=true`, `ExitSignal=false`. [KV2_pos1_start.png](../render_captures/kit_v2/KV2_pos1_start.png)
  - Midway: `Hero=(-0.264434, 0.000942, -3.523834)`, `Cam=(-0.541609, 11.83, 9.005719)`, `on_floor=true`, `ExitSignal=false`. [KV2_pos2_midway.png](../render_captures/kit_v2/KV2_pos2_midway.png)
  - Exit: `Hero=(-0.8483, 0.000941, -13.97291)`, `Cam=(-0.388871, 11.83, -1.369018)`, `on_floor=true`, `ExitSignal=true`, `Landmark=(0.1, 0.35, -18.0)` at `Pixel=(736.19, 128.00)`, `InFrustum=true`, `Occluder=clear` (post-strafe `flip_h=true`, `on_floor=true`). [KV2_pos3_exit.png](../render_captures/kit_v2/KV2_pos3_exit.png)



## 24. 2D Painted Canyon · Approach 3 (2026-11-22)

The front idle recreated the bottom-right proof at 149 visible pixels. The rendered commander crop at the modular entrance matched the handoff proof pixel for pixel. The 1280 × 720 view uses a 140-pixel idle. New rear and profile artwork keeps the commander’s braid, pale scarf, blue armour and rifle readable in sun and shade. The first walk loop exposed seams at the knees. Separate drawings for the in-between poses corrected those edges. [Proof pair](../render_captures/approach3/proof-pair.png) · [Pose crops](../render_captures/approach3/commander-poses.png) · [Walk loop](../render_captures/approach3/commander-walk.gif)

Approach 3 keeps the continuous slope and broad, painted shade from Approach 1. Its lighter curbs and sandy verge retain Approach 2’s clearer road edges. The gate begins to read at the upper pass. The north barrier leaves the full figure and gateway in frame. Two foreground rock cuts share pixels with the painting and draw by their bases. The larger boulder covered the lower figure in both directions when the commander passed behind it. [Four matched stops](../render_captures/approach3/comparison.jpg) · [Boulder pass](../render_captures/approach3/boulder-pass.png) · [Round-trip recording](../render_captures/approach3/roundtrip.mp4)

In the Forward+ recording the boots reached (475.3, 88.076), fired left and right after stopping and strafing, and returned to (495.1, 1719.4). The [same-machine lighting run](CANYON_APPROACH_3_HANDOFF.md#implementation-and-verification) found median canyon-view GPU times of 0.036 ms with surface lighting and 0.019 ms with it off. The painted gate light remains and extra moving shafts start off. Both RPG logic suites passed. The Windows Play card was clicked in the re-exported executable and the Esc test passed against its packaged scenes. Walking style and overall look remain open for owner review.

### Independent review · 23 November 2026

Fresh Forward+ captures compared all three playable studies at four matched stops. Both logic suites passed. With the controls visible, the gate message remained on screen after the commander returned to the entrance. In a separate windowed check, C entered rifle stance and Space fired from the road centre at Y 1560 and Y 1010. All four shots across the lane travelled about 756 ground units before disappearing near their 760-unit range. A capture shows a bolt over the right cliff shelf. The rifle-origin checks and the character's wall checks both pass with this behaviour.

The review favours Approach 3 for a short painted walk. It recommends comparing the commander's footfalls and an earlier stopping point at the gate before extending the scene. The owner's choice remains open. [Illustrated assessment, measurements and reproduction details](../output/pdf/painted-canyon-approach-3-review.pdf)

## 25. 2D Painted Forest Fight 2 (2026-11-25)

**Goal.** Extend `2D Painted Forest Walk` into one continuous playable exploration-to-combat sequence (`scenes/forest_fight_2/forest_fight_2.tscn`): discover a vine-draped cave mouth at the end of the clearing, cross visibly under the stone lip through a three-beat doorway transition, and fight three diving alien-mutant bats in a *Streets of Rage 4*-framed chamber (~35–37% hero height, strictly left/right profile and horizontal shooting, zero Commander damage, one-shot bat deaths).

**Art & Pipeline (`tools/python/build_forest_fight_2_art.py` -> `assets/textures/forest_fight_2/`).**
- **Seamless Clearing Cave Composite + Foreground Lip:** Edited only a clean `3:2` character-free top crop (`1086×724`) of `a-buttress-light.png` and feathered the upper cave outcrop onto `forest_cave_trail.png` (`1086×1448`), preserving all 27 existing walk coordinates. Extracted the stone roof and hanging green vines into `forest_cave_lip.png` (`1536×420`, `z_index = 6`) so Beat 1 occludes the Commander's head and torso as she walks north (`Y: 312 -> 216`) into shadow.
- **Cave Chamber & Foreground Rim:** `cave_chamber_bg.png` (`1536×1024`) places the sunlit jungle cave archway on the left (`x = 0..280`), back wall base around `~54%` viewport height (`camera.y = 590`), flat uncluttered fighting floor across `depth_y ∈ [636, 906]`, and `cave_foreground_rim.png` (`z_index = 12`) along the bottom border.
- **Close-Up HD Combat Commander & Alien-Mutant Bats:** Flood-fill + RGB edge decontamination produced `commander_hd_combat.png` (`6` frames of `360×360`, boot anchor `(180, 342)` for zero-shift `flip_h`, measured barrel `(166, -242)` unscaled across all frames) and `alien_bat_hd.png` (`4` frames of `512×512`: upstroke, downstroke, tucked dive tell, recoil death).

**Verification (`1376×768` Vulkan Forward+ on RTX 4060 Ti).**
- `tests/test_forest_fight_2.gd -- --stills --catalog`: `PASS` — verified forest spawn (`bootsY = 537.6`), cave approach (`Y = 332`) and back-away (`Y = 396`) without premature entry, continuous held-`UP` entry firing `TRANSITION_BEAT_1 -> TRANSITION_BEAT_2 -> TRANSITION_BEAT_3 -> COMBAT_CAVE` once while preserving right-profile facing, middle-depth Commander height `274.5 px` (`35.74%`) / rasterized `275 px` (`35.81%`), pure depth movement preserving both facings, diagonal left/right horizontal bolts stopping on cave walls (`x = 56`, `x = 1480`), rear-lane bat surviving off-lane shots (`depth_y` delta `88 px > ±36 px`), harmless blue armour spark contacts (`1` per pass), three one-shot kills triggering `"Cave clear"`, `R` reset, and Developers Page Play + `Esc` round-trips from both modes.
- **Real-time capture (`--record-clip`):** `334` frames (`11.12 s` at `30 fps`, `0` duplicate frames) encoded to `render_captures/forest_fight_2/forest_fight_2_sequence.mp4`, plus stills `01_forest_cave_approach.png` through `06_cave_clear.png`. Forest Walk and RPG 2D Canyon regression suites both passed.

## 26. 2D Painted Forest Fight 4 (2026-11-25)

**Experiment.** Follow the owner's cliff-top reference into a cavern using a single strictly isometric camera and full-circle aim. The rough floor, mouth and chamber passed a real Forward+ doorway check before painting. The Commander crossed both ways with a diagonal input and a fixed aim point. Camera movement peaked at 3.87 pixels per physics tick in that blockout.

**Art pass.** The matched forest render kept the path, tree, fence and cliff drop readable at the reference's picture height. The generated cave painting joins the same walking surface behind the forest's stone lip. A panning check exposed the limits of both original paintings, so larger painted extensions carry the treetops and cavern rocks outside their original frames. Cutouts let the fence, lip and boulder cover the Commander at their bases. A separate turning rifle registers with the eight body poses and follows aim continuously.

**Verified.** 1376 × 768 Forward+ on RTX 4060 Ti. Standing figure height measures 130 px at the near forest point, far forest point and cave. The rendered fence, lip and boulder hide 54, 2,161 and 2,340 body pixels at their tested overlap points. Tests covered WASD and arrows across the doorway, fire through the join and in both directions, eight principal headings and two in-between angles, cliff and wall collision, rock stopping a bolt ahead of a bat, a diagonal miss, harmless contact and three one-shot kills. The 260-frame live clip shows the crossing and clear at 30 fps with no repeated capture slots. The source project and embedded Windows export both pass the Fight 4 gameplay and catalog checks. [Play, evidence and remaining mismatch](FOREST_FIGHT_4.md)

**Collision follow-up, 2026-11-29.** Reproduced the owner’s four screenshots with walks into the fence, tall boulder, southwest cliff and cave ledge. A wider foot shape and floor edges traced to the painted ground kept the boots clear of all four. Matched 1376 × 768 Forward+ captures show the stops. Held movement and retreat passed at each spot, along with two-way doorway travel and the full fight. [Comparison and commands](FOREST_FIGHT_4.md#checks-and-reproduction)

## 27. 2D Painted Forest Fight 3 — Unified Strictly-Isometric Trail & Miyazaki Cavern (2026-11-25)

**Goal.** Unify exploration and combat into a single strictly-isometric mode (`scenes/forest_fight_3/forest_fight_3.tscn`) loyal to the cliff-top reference image, pairing the sunlit forest ridge (including a sleeping bat hanging beneath the oak bough that startles awake when approached) with a dreamy Miyazaki pastel crystal cavern at the exact same isometric angle, zoom (`1.0`), constant hero scale (`144.6 px` / `18.8%` of `768 px`), and 360° all-around shooting.

**Art & Pipeline (`tools/python/build_forest_fight_3_art.py` -> `assets/textures/forest_fight_3/`).**
- **Isometric Plates & Dual Foreground Arch Lips:** Scaled native `1536×1024` `forest_trail.png` and `forest_cave.png` uniformly (`1.25×` -> `1920×1280`) and extracted both `iso_forest_cave_lip.png` (`NE` stone slab arch + hanging vines) and `iso_cavern_entry_lip.png` (`SW` sunlit moss archway) so the Commander passes underneath real foreground stone on both entry and emergence.
- **Normalized 8-Way Commander & 5-Frame Isometric Bat:** Combined `forest_commander_sheet1.png` (`SE`, `NE`) and `forest_commander_sheet2.png` (`E`, `S`, `N`) into `commander_iso_8way.png` (`960×1600`, `15` cells of `320×320` normalized to `256 px` idle height at boot anchor `(160, 296)`). Built `bat_iso_sheet.png` (`2100×420`, front-iso `SW`/`SE` flap & tucked dive, `NW`/`NE` dorsal flight, plus Frame 4 upside-down folded branch roost).

**Verification (`1376×768` Vulkan Forward+ on RTX 4060 Ti).**
- `tests/test_forest_fight_3.gd -- --stills --catalog`: `PASS` — verified locked `zoom = 1.0` and constant `144.6 px` height across forest and cavern, all 8 aiming octants firing live on the trail, sleeping branch bat (`(1015, 468)`, `altitude = 232`) waking inside `175 px` and dying in one aimed 360° shot, cave mouth stop/back-away, pastel-mist dissolve into the Miyazaki cavern, high-orbit bolt miss (`altitude = 205` vs `84`), harmless armour-spark contact, three 360° cavern kills triggering `"Cavern clear"`, `R` reset, and Developers Page Play + `Esc` round-trips from both stages.
- **Real-time capture (`--record-clip`):** Encoded `render_captures/forest_fight_3/forest_fight_3_sequence.mp4` (`30 fps`) and stills `01_iso_forest_start.png` through `06_cavern_clear.png`.

## 28. RTS Isometric — Forest Claim · 2026-11-26

**Direction.** Attach the actual Fight 4 game capture for the two ImageGen sheets. Place the trees, undergrowth and stones around warm paths, with the shared cliff paint drawn on the raised tile faces. Compare the whole playable shelf at command zoom with the HUD on.

**After reviewing Layout A.** Red's tank was hidden by the staging area's trees and the squad was hard to separate from the ground. Moving trees back and enlarging the units' visual scale brought both armies into view. Adding cool mist below the shelf softened the forest around it. The stepped front rim and repeated crowns remain visible.

**Verified.** At 1376 × 768 Forward+, the same minimap click lands in cell (11, 10) in both maps. The tank crossed the ridge's longitude in row 13 on A and row 10 on B, with full clearance. A squad also reached A's high pass. The suite checked four corner picks and cliff-side orders at both zooms. Both Play cards, Esc, Mend, contested hold and elimination passed in the source and in the embedded Windows build. The art verdict remains open. [Command and close captures, annotated routes and clip](RTS_FOREST_CLAIM.md)

## 31. RTS Mission 1 – Forest with the owner's paintings · 2026-11-27

**Change.** The nine forest paintings and a red maple replace the stand-ins. `make_forest_kit.py` cuts each sheet by transparency, keeps the clusters' painted proportions at one scale, measures blocked outlines from the clusters and rocks, scales the ford and bridge so their water matches the river, and softens the tile seams of the grass, road and river.

**What needed fixing.** The painted ford was a one-cell path of stepping stones, so the tank could not cross. Laying its stone band three times (middle copy mirrored) made a 4-cell ford that still reads as one painting. Small clusters shrunk by a fixed two thirds of a cell lost the centre of their blocked ground; the shrink now scales with the cluster. The bigger painted woods pushed the kit preview off screen; its first page now uses a wider camera.

**Verified.** Forest test headless, fullscreen 1920 × 1080 and against the export; desert and older RTS tests unchanged. Inspected the whole map, opening, F1 at the ford, lanes, plaza fight, Pixel, kit pages and the clip. Lesson: paint a crossing as wide as the widest unit that must use it, or plan to widen it in the tool. [Paintings in the kit](RTS_MISSION_1_FOREST.md#your-paintings-in-the-kit)

## 32. RTS Mission 1 - Forest 3 Argon · 2026-11-30

**Goal.** Build `RTS Mission 1 - Forest 3 Argon` (`scenes/maps/rts_mission_1_forest_3_argon.tscn`) as the Forest reference goal (`docs/references/rts_mission1_forest_blue.webp`) equivalent of `RTS Mission 1 – Desert`, reusing Desert's buildings (`BlueFieldHQ`, `OutpostPad`), central `OrichalcumOutcrop`, and forces with stronger popped unit colours (matching the royal sapphire blue on Blue's HQ banner and vivid scarlet-crimson for Red), auditing `assets/source_inputs/forest_kit/` to keep the best paintings, and staging ChatGPT prompts in `assets/source_inputs/rts_forest_3/PROMPTS.md`.

**What the visual inspection caught and fixed.**
1. **Unit colour pop on green grass:** `make_desert_kit_units.py` had only slightly lifted `blue_soldier` and `blue_commander` for orange sand and left `blue_tank` and all Red units untouched, so Red read as dark brownish-maroon blobs on green meadow grass. `tools/godot/build_rts_forest_3.gd` (and `tools/python/make_rts_forest_3.py`) shifts Blue armour and tank plates to the exact royal sapphire hue of the Blue Field HQ banner (`saturation 0.66 -> 0.89`, `value 0.71 -> 0.79`) while brightening the Blue Commander's ivory scarf, and lifts Red armour and tank plates from dark maroon to vivid scarlet-crimson (`saturation 0.72 -> 0.92`, `value 0.42 -> 0.73`) while preserving dark 1 px outlines.
2. **Grass 512 px tile seam and diagonal stripes:** `make_forest_kit.py`'s `seamless()` blended `0.5 * orig + 0.5 * roll(orig, N/2)` at the tile edge, which left half the original edge jump at `x = 0` and rolled the other half into `x = 512`. Rebuilding directly from raw `assets/source_inputs/forest_kit/grass_tile.png` with opposite-edge periodic cross-fading (`out[0] == out[N-1] = 0.5 * (orig[0] + orig[N-1])`) and periodic 3×3 macro de-striping eliminated both the 512 px grid seams and the diagonal yellow bands.
3. **Meadow knoll `tile_world` mismatch:** `rts_carbon_dune.gdshader` hardcoded `sample_pos / 256.0` instead of `tile_world` (`512.0` on forest maps), causing a visible square boundary on `layer_role = "dune"` hills over forest grass. Adding `uniform float tile_world = 256.0;` to `rts_carbon_dune.gdshader` made `meadow_knoll` swells blend seamlessly into the 512 px forest meadow while lifting and slope-lighting units across the rises.
4. **Central plaza marker stones & road joins:** Stamped a ring of 26 painted pale limestone marker stones around `dirt_clearing_plaza` (leaving openings at the SW and East road mouths) and added `dirt_road_join`, `meadow_bush_large`, `flowering_shrub` and `meadow_knoll` to `scenes/rts/forest_kit/pieces/`.

**Verified.** `tests/test_rts_mission_1_forest_3_argon.gd` passed headless and fullscreen Forward+ (`-- --capture`), alongside `test_rts_mission_1_forest.gd`, `test_rts_mission_1_forest_2_astra.gd`, `test_rts_mission_1_desert.gd` and `test_rts_test_map.gd`. Inspected `00_whole_map.png`, `01_opening_command_hd.png`, `01_opening_command_pixel.png`, `02_river_ford_hd.png`, `05_blue_base_hd.png`, `06_plaza_fight_hd.png`, `07_gravel_field_hd.png` and `08_red_road_hd.png` in `render_captures/rts_mission_1_forest_3_argon/`.

## 30. RTS Mission 1 – Forest · 2026-11-27

**Question.** Can the desert's kit method build Blue's forest map without forking the battlefield, with more room than the reference painting?

**Built.** A forest kit of 23 pieces and 3 groups (`scenes/rts/forest_kit/`) with stand-in art from `make_forest_kit.py`, and `rts_mission_1_forest.tscn` on `RtsMissionBattlefield` with the desert's forces. New behaviour is per-scene switches: per-piece minimap colour, canopy fade on any piece, a path-following river (`RtsKitRiver`), crossings that reopen water, and Pixel ground from the map's own folder.

**What the checks caught.** The first layout passed a plain pathfinding test but failed the corridor test in three places: cover rocks and a log placed next to the Orichalcum left only 1–3 cells round the rock, a log in the meadow pinched the ford's exit to 2 cells, and a ford and bridge placed close together reopened almost the whole river between them, so visible water was walkable. Moving cover away from the rock, widening the ford to match its gravel bar, and moving the bridge downstream fixed all three. **Lesson:** "a path exists" is not "there is room"; test width, and test that water you can see is water units cannot enter.

**Verified.** Headless, fullscreen 1920 × 1080 and against the exported build: all checks pass. Desert, Carbon (and Miasaki), Reusable 3/4 and the test map pass unchanged. Inspected the opening, F1, ford, lanes, base, plaza fight, Pixel, all HUDs, kit pages and the 12 s clip. The art verdict stays with the owner. [Play, edit and evidence](RTS_MISSION_1_FOREST.md)

## 29. RTS Reusable 3 · 2026-11-26

**Question.** Can a player tell Blue from Red and four soldiers from three at Carbon’s normal Command zoom while the desert gains reusable scenery? The first Forward+ comparison changed colour alone with the same camera, unit positions, scale and spacing on sand and road, and with selection clear. Cobalt and crimson survived the south and rear views. Some diagonal soldiers still touched visually, so the final variant widened only the drawn formation by 18%. The Blue commander kept the broad ivory scarf. [Matched units and eight directions](RTS_REUSABLE_3.md#captures-and-checks)

**Map.** The north field uses the original crests between a low shoulder, a fork and fading ends. The shorter western field leaves sand between groups and keeps the crystal plaza clear. The original tank visibly compresses two lanes across the new fork. Both oasis arrangements use the same separate paintings. Sliding the roadside cliff inward by 42 units blocks the straight tank lane. The published open layout clears it with 11 units of tested clearance on each side of the tank centre. The first roadside draft crowded the main paving. The pool moved south, the boulders moved north-east, and the side road extended through the passage. Reusable 3 adds a sandstone Blue headquarters by the original road and an editable roadside spur whose paving fades into sand. The original Orichalcum remains the only playable objective.

**Verification.** RTS test map, Desert Crossing, Carbon and Reusable 3 logic checks passed. The RTS test map and both Carbon and Reusable 3 ran in the Forward+ window. Requested 1376 × 768, saved 1365 × 768. Inspected the matched unit views, terrain stills and 361-frame sequence. The packaged Windows project passed the Play and View cards, Esc returns, movement, Pixel switching, tracks, combat, Mend and objective checks. [Play, edit and see the evidence](RTS_REUSABLE_3.md)
