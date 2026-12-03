# Roadmap

## Working on another computer

- [x] Verify Forest Mission 1, Desert Mission 1 and Painted Forest Fight 4 from a separate tracked-source copy without the existing Godot cache; all three headless suites pass (2026-11-27). Add complete-source travel packaging, source paintings, both kits and local evidence. [Setup and backup](CONTINUE_ON_ANOTHER_PC.md)

## Painted tropical forest study

- [x] Add Follow the Camera to the comparison chooser with an edge-in fade and the native RTS Commander on the woodland walk. [Five transitions](FOREST_TRANSITION_STUDY.md)
- [x] Share the straight wipe’s blend with the clock wipe and keep the cave at its regular zoom until the Commander emerges. [Transition comparison](FOREST_TRANSITION_STUDY.md)
- [x] Compare a wider blended wipe, slower dark clock wipe and centered walk through the woods west of Blue’s headquarters. [Revised transition study](FOREST_TRANSITION_STUDY.md)
- [x] Verify four playable transitions from Fight 4’s far cave passage into the original Forest mission, including replay and the Commander’s walk to formation. [Play and comparison](FOREST_TRANSITION_STUDY.md)
- [ ] Owner plays the five transitions and chooses how to connect the RPG to the RTS.
- [x] Keep the Commander’s boots on clear ground beside Fight 4’s fence, boulder, cliff and cave ledge. [Matched approaches](FOREST_FIGHT_4.md#checks-and-reproduction)
- [x] Build and export **2D Painted Forest Fight 4** with a fixed isometric camera, continuous two-way doorway and three-bat encounter. Verify full-circle fire in both settings. [Play and captures](FOREST_FIGHT_4.md)
- [ ] Owner plays Fight 4 and judges the feel of the continuous forest-to-cave view.

- [x] Walk the forest into a painted cave and clear three bats in the **2D Painted Forest Fight** Play card. Verify the mode change, rifle directions, depth lanes, replay and Esc. [Live sequence and framing](EXPERIMENT_LOG_AND_LESSONS.md#2d-painted-forest-fight--2026-11-25)
- [ ] Owner plays 2D Painted Forest Fight and reviews the doorway transition and combat framing.

- [x] Build the four-stretch Blue Commander walk, verify both directions and add it to Developers Page under **Forest builds**. [Playable study and evidence](../assets/scenes/forest_test/REPORT.md)
- [ ] Owner chooses one of the three paintings and judges how clearly the four stretches read with guides hidden. [Candidates and recording](../assets/scenes/forest_test/REPORT.md) · [Independent assessment](../output/pdf/painted-forest-walk-assessment.pdf)

## RPG canyon direction comparison

- [x] Build playable Approach 3 from the tested standing pose and verify the walk, rifle stance and painted bend through to the gate. [Matched captures and recording](CANYON_APPROACH_3_HANDOFF.md#implementation-and-verification)
- [ ] Owner reviews Approach 3’s walking poses and overall look beside both existing studies. [Illustrated comparison](../output/pdf/painted-canyon-approach-3-review.pdf)
- [x] Build and export **3D Canyon · Sculpted Bend**. Verify the round trip, both road heights, both vistas and all three landmark rocks. [Study and evidence](CANYON_SCULPTED_BEND.md)
- [x] Match Sculpted Bend's camera to 2D Parallel-Projection Canyon · Approach 1 vs 2 and verify the original view on C. [Matched camera evidence](CANYON_SCULPTED_BEND.md#parallel-projection-camera)
- [ ] Owner compares Sculpted Bend with Painted Bend and Approach 2 Modular and chooses the RPG direction.

What we are building, in order. The RTS comes first (`docs/GAME_DESIGN.md` §1). Balance Studio shows this file on its **Plan** page and can tick the boxes.

**For agents:** tick an item (`- [x]`) when it is verified, not when it is started. Add new items under the right heading when work turns up. Keep each item one line, written so the owner understands it.

## Now — RTS Mission 1, "The First Claim"

The first playable vertical slice: four troops plus a field commander per side fight over the Orichalcum rock in the centre of the map (`docs/GAME_DESIGN.md` §5).

### Next playable build from Carbon

- [x] Owner chose the original **RTS Reusable 2 Carbon** as the RTS model. [Assessment, opening results and plan](RTS_REUSABLE_2_CARBON.md#assessment--26-november-2026)
- [x] Build and export **RTS Reusable 3** with matched infantry comparisons, two editable oasis layouts and a driveable roadside passage. [Play and mapmaking](RTS_REUSABLE_3.md)
- [x] Build and export **RTS Reusable 4** from fresh ChatGPT front/rear unit paintings, flat-sand signed-delta dunes, two editable oasis groups, road fork/plaza joins, and a steeper-angle Blue Field Headquarters. [Play, kit and matched evidence](RTS_REUSABLE_4.md)
- [ ] Owner judges infantry count, faction colours in motion, and the Reusable 4 desert kit at Command zoom.
- [x] Consolidate into one canonical **RTS Mission 1** scene built only from a shared desert kit (one scene per piece), with brighter Blue uniforms, seam-free sand, the HQ joined to the road and a greener spring. Captured at 1920 × 1080. [Play, edit and evidence](RTS_MISSION_1_DESERT.md)
- [x] Owner generated the steeper-angle Blue HQ; installed with `make_desert_kit_hq.py` and checked in Mission 1. [HQ](RTS_MISSION_1_DESERT.md#what-changed-from-reusable-4)
- [ ] Owner builds a small second map from the desert kit without help, to prove the kit is reusable. [How to make maps](RTS_MISSION_1_DESERT.md#make-and-edit-maps)
- [x] Put Carbon's painted cliff oasis back in Mission 1, tag every kit piece, and add the **Kit Palette** editor dock (thumbnails, tag filters, drag to place). [Kit Palette](RTS_MISSION_1_DESERT.md#make-and-edit-maps)
- [ ] Owner drags a piece from the Kit Palette into Mission 1 in the editor and confirms it lands where dropped.
- [x] Owner generated five HUD mockups and picked **Holo** (B) and **Classic** (E); both are built as switchable HUDs in Mission 1 (U). [HUD styles](RTS_MISSION_1_DESERT.md#hud-styles-u)
- [x] Add **Mockup E**, the owner's HUD mockup itself with live values, as the default HUD (U cycles Mockup E, Classic, Holo, Carbon).
- [ ] Owner plays Mission 1 with the four HUDs and chooses the one to keep (or what to change).
- [x] Add sand hills, dune swells and a ripple field from Desert Crossing to the kit; units rise over hills and catch the light on sunward slopes. [Sand hills](RTS_MISSION_1_DESERT.md#sand-hills-units-go-up-and-down)
- [x] Rename to **RTS Mission 1 – Desert** (Red's mission) and plan **RTS Mission 1 – Forest** (Blue's). [Forest plan](RTS_MISSION_1_FOREST_PLAN.md)
- [ ] Make Red the player's side in RTS Mission 1 – Desert.
- [x] Build **RTS Mission 1 – Forest** (Blue's) from the plan with a forest kit: tree masses with canopy fade, a river that blocks along its course with a ford and a bridge, clearings, gravel pads, mossy rocks and logs, all in the Kit Palette. Lanes tested at 4 cells, tank routes at 3. Stand-in art. [Play, edit and evidence](RTS_MISSION_1_FOREST.md)
- [x] Owner generated the forest paintings (plus a red maple); `make_forest_kit.py` cut them into the kit, measured the woods' blocked ground from the paintings and widened the ford for the tank. Three red maples placed. [Paintings in the kit](RTS_MISSION_1_FOREST.md#your-paintings-in-the-kit)
- [x] Build **RTS Mission 1 – Forest 2 Astra** from the forest goal using Desert's armies and landmarks. Verify the two main approaches, both side clearings, hold, combat and retry. [Map and evidence](RTS_MISSION_1_FOREST.md#forest-2-astra)
- [x] Generate Astra’s terrain and radar paintings and strengthen Blue and Red field colours. [In-game view](RTS_MISSION_1_FOREST.md#forest-2-astra)
- [x] Build **RTS Mission 1 - Forest 3 Argon** keeping the best `forest_kit` paintings alongside Desert's buildings, Orichalcum rock and HQ-matched popped-colour units, adding the marker-stone dirt plaza, seamless periodic de-striped grass, sunlit meadow knolls, meadow bushes/flowering shrubs, flared road joins and ChatGPT prompts in `assets/source_inputs/rts_forest_3/PROMPTS.md`. [Map and evidence](RTS_MISSION_1_FOREST.md#forest-3-argon)
- [ ] Owner reviews Forest 3 Argon and Forest 2 Astra's river, tree density and popped army visibility at Command zoom.
- [x] Build a hi-res Detailed A/B on Forest 3 Argon: terrain paintings rebuilt at 3× from the ChatGPT sources, with and without sharpening, as planet skins on P. [Why and evidence](RTS_MISSION_1_FOREST.md#forest-3-argon)
- [x] Owner picks Forest 3 Argon, Argon 3x or Argon 3x Sharp in play: **Argon 3x Sharp** wins (2026-12-03).
- [x] Build **Desert 3x Sharp** for RTS Mission 1 – Desert from Carbon's and Reusable 4's pipelines at 3×. [Evidence](RTS_MISSION_1_DESERT.md#desert-3x-sharp-sharper-detailed-art)
- [ ] Owner judges Desert 3x Sharp in play, especially the sand grain against unit readability.
- [ ] Carry 3× Sharp Detailed art to the remaining forest maps, and repaint units and portraits at 3×.
- [x] Fight 4: build full-size and full-size sharp background plates on P for windows larger than 1376 × 768. [Evidence](FOREST_FIGHT_4.md#sharper-backgrounds-for-larger-windows-plate-ab)
- [x] Owner picks Fight 4's plate set in play: **Full size sharp** wins and is the default (2026-12-03).
- [x] Fight 4 full screen: AI upscale plates (Upscayl Remacri) on P. [Evidence](FOREST_FIGHT_4.md#sharper-backgrounds-for-larger-windows-plate-ab)
- [x] Owner compares AI upscale sharp with Full size sharp in Fight 4: **AI upscale sharp** wins and is the default (2026-12-03).
- [ ] Owner plays RTS Mission 1 – Forest and judges the room, the river crossings (ford, bridge or both) and the look.
- [ ] Owner names Blue's forest planet.
- [x] Make Miasaki a switchable planet skin for Mission 1 (P), with palette-matched art for kit pieces Miasaki never painted. [Planet skins](RTS_MISSION_1_DESERT.md#planet-skins-p)
- [ ] Give planet skins Pixel art (Miasaki currently falls back to the desert Pixel set).
- [ ] Tune the first fight. Compare one group move, a split approach and a retreat to Mend. Record who survives and who controls the rock.
- [ ] At Command zoom, have a new player identify the commander, a wounded squad and which side is holding the plaza.
- [ ] Play from briefing to result and retry. Verify hold and elimination for each side, a contested timer, and Mend from the sidebar.
- [ ] Play the same encounter as Red in the desert and Blue in the tropical forest. Check both tank routes and infantry visibility.

### Units and control
- [x] A Blue tank that drives on the desert map with obstacle collision
- [x] Choose the battlefield foundation: grid or navmesh, and the tile size (32 px grid, A*)
- [x] Click to select a unit, drag a box to select several (RTS test map)
- [x] Right-click to move; units path around rocks without overlapping
- [x] Attack: units fire at enemies in range and take damage
- [x] Four Blue troops and the Blue Commander on the map (placeholder discs)
- [x] Four Red troops and the Red Commander on the map (placeholder discs)
- [x] Play with painted squads, tanks and commanders in Carbon.
- [ ] Balance Carbon's rifle squads, tanks and commanders around the first contested approach.

### Mission rules
- [x] Hold the central Orichalcum rock for 30 seconds in Carbon.
- [x] Win as Blue by holding the rock or by eliminating Red in Carbon.
- [x] Lose as Blue when Red holds the rock in Carbon.
- [ ] Verify defeat when Blue is eliminated in the finished mission.
- [x] Heal a wounded squad with the Blue Commander's Mend in Carbon.

### Opponent and interface
- [x] Red's Active setting advances to the rock and engages Blue in Carbon.
- [ ] HUD top bar: logo, mission name, Orichalcum, squad count, objective timer, Menu
- [x] Show the minimap, selected-unit card and four command buttons in Carbon.
- [x] Show the objective, progress bar and hold state in Carbon.

### Painted forest study
- [x] Build and export both **RTS Isometric — Forest Claim** cards. Verify both tank routes, the minimap orders, camera picks and Play/Esc. [Playable layouts and route evidence](RTS_FOREST_CLAIM.md)
- [ ] Owner reviews Forest Claim beside Fight 4 at command zoom and checks the cliff joins and repeated crowns in play.

### Maps
- [x] Build the painted modular Desert Crossing proof and a matched pixel look. Verify a dune crossing, cliff shade and paired tread lanes at playing size. [Playable proof](RTS_DESERT_CROSSING.md)
- [ ] Owner reviews Desert Crossing and decides whether to extend the modular desert kit or test the whole-map painting in play. [Matched captures and route](RTS_DESERT_CROSSING.md)
- [x] Modular desert kitbash library and a playable mini-map
- [x] RTS art rules (scale, 48-colour palette, light) and style test 1 with every layer (`docs/RTS_ART_RULES.md`)
- [x] Style test 2: painted sand, dune, rock-top, cliff-wall and road textures (art rules §6b)
- [x] Style test 3: sand that rises and falls everywhere, soft rock edges, crystals2, kitbash scatter (art rules §6c)
- [x] Style test 4: orderly dunes in fields towards the edges, calm round road and plaza, sparser scatter, lighter rock tops (art rules §6d)
- [x] Style test 5: dunes2 ripples turned to the wind inside test 4's fields; cliff ledges (art rules §6e). Environment look settled
- [x] Units on the style-test map: shadows, ground light, tracks, footprints and dust, each switchable (art rules §8)
- [x] Build RTS Units Test — Units on the Map 3 (`scenes/maps/rts_units_test_v3.tscn`) alongside the original RTS Units Test with scene-local `F4` Pixel (1× integer) / HD Painted (2× smooth + NE oasis + crystal glow) switch, `1:1` tank frames (`sprite_scale = 1.0`), 4-faction team-colour mask shader, distance-driven walk/tread cadence and `F3` perf overlay (`tests/test_rts_units_test.gd`)
- [x] Units in Motion study has any-angle travel, gradual tank turns and curved tracks. Tight corner and single-lane traffic checks passed. [Playable study](RTS_UNITS_IN_MOTION.md)
- [x] Compare both factions’ eight-facing squads, commanders and tanks in Painted HD and Pixel art at the same playing size. [Matched captures and motion](RTS_UNITS_IN_MOTION.md#matched-captures)
- [x] Build playable **RTS Reusable 2 Carbon** (`scenes/maps/rts_reusable_2_carbon.tscn`) from reusable ChatGPT landmarks, dune clusters, limestone road, stone outposts, 4-soldier squads, commanders, 8-facing tanks, Mend healing, Orichalcum hold timer and Dune II HUD, with live `V` Detailed Painted / `960×540` Pixel and `Z` `21×14` / `15×10` zoom comparison ([Study](RTS_REUSABLE_2_CARBON.md))
- [x] Build and export **RTS Reusable 2 Carbon — Miasaki** as a separate Play card. Verify the northeast comparison, live Pixel, tank tracks and shade, and the squad route around Orichalcum. [Matched frames and recording](RTS_REUSABLE_2_CARBON_MIASAKI.md)
- [ ] Owner compares Miasaki with original Carbon and Forest Fight 4 at both zoom stops.
- [x] Build and export **RTS Isometric 2— Forest Claim Carbon** (`scenes/maps/rts_isometric_2_forest_claim_carbon.tscn`) in Fight 4's `35.264°` isometric view from a reusable painted forest/cliff/canopy kit across Layouts A and B, verifying 4-corner/cliff picking, canopy fade, tank rerouting, minimap cliff-side orders, Mend, hold timer and catalog loop. [Study, layouts and clip](RTS_ISOMETRIC_2_FOREST_CLAIM_CARBON.md)
- [ ] Owner reviews **RTS Isometric 2— Forest Claim Carbon** (Layouts A and B) alongside Codex's isometric study and judges the painted modular look at Command zoom.
- [x] Owner plays Units in Motion / Desert Crossing and chooses modular Painted HD 2D as the RTS art direction.
- [x] Bring Desert Crossing and Carbon into the main Developers Page. Paint the connected terraces, dune fields and Orichalcum plaza for the Desert Crossing reference pass. [Desert Crossing](RTS_DESERT_CROSSING.md)
- [ ] Compare mission-scale visibility and zoom with the modular painted terrain in play.
- [ ] Smooth unit movement: any-angle routes, vehicles turn gradually, curved tracks
- [ ] Real unit sprites: 8 facings and walk frames for squads, commanders and vehicles
- [ ] Big map pieces (whole cliff formations, dune fields, the Orichalcum rock) as placeable scenes with their blocked tiles, for laying out maps by hand
- [ ] Decide: is a troop a squad of four soldiers?
- [ ] Desert tileset with height drawn in: cliff walls, curving road edges, shaded dunes (light from the top-left)
- [ ] Mission 1 desert map (Red's version) built from tiles
- [ ] Mission 1 tropical forest map (Blue's version) from the same layout
- [ ] Fog of war

## Next — RPG canyon (secondary)

- [x] Parallel-projection 2D RPG canyon A/B study comparing Approach 1 (Continuous Uncut 2D Artwork) and Approach 2 (Modular Stitched 2D Kit) with locked follow camera, constant hero scale, 192 colours, Laigter normals, and 960×540 / 640×360 toggle (`scenes/rpg_2d/canyon_orthographic_study.tscn`)
- [x] Two-room 2D Pixel Canyon art study with matched 1080p reference, walk and foreground crossing, horizontal shot, and two-way room transition. [Study and recording](PIXEL_CANYON_STUDY.md)
- [x] Compare the first room with the original scale, calibrated depth and a small uphill camera follow. [Playable comparison and captures](PIXEL_CANYON_CAMERA_STUDY.md)
- [x] Verify the two-way walk, scout fight and follow camera on one road. The moving cutout scenery failed visual review. [Through the Bend findings](PIXEL_CANYON_FOLLOW_STUDY.md)
- [x] Verify Session B's connected 2D bend, near-wall overlap, fixed-size arch reveal and return past the same step. [Recorded comparison](PIXEL_CANYON_SESSION_B.md)
- [x] Compare three ChatGPT paintings on Session B and verify a fitted, playable art pass. [Painted Bend](PIXEL_CANYON_SESSION_B_PAINTED.md)
- [ ] Review the Painted Bend overlook beside the original painting before choosing a visual master for future canyon maps.
- [ ] Choose how to build one connected bend and overlook that hold together while the camera travels both ways. [Methods to compare](PIXEL_CANYON_FOLLOW_STUDY.md#options-for-the-next-comparison)
- [ ] Choose the first room's scale and framing after reviewing the camera and depth study.
- [ ] Review the 2D study's motion and adjoining view before choosing an RPG art workflow.

Plan agreed 2026-11-20: Phase 0 lock the look → 1 build `scenes/rpg/canyon_01.tscn` → 2 make it playable (walk, landmark, optional fight, briefing, hand-off to Mission 1) → 3 atmosphere and sound → 4 ship as a Play build.

- [x] Phase 0: why B64 looked best (painted source + shared palette) and `pixel_snap.py --painted`
- [x] Phase 0: owner prefers B64 and art_gpt, without raised stones (2026-11-21)
- [x] 3D kit step 1: real curb blocks along the road (`canyon_v3_kit.tscn`, key K, §17)
- [x] 3D kit step 2: new road and sand tiles, darker sand by the curbs (key N, §20)
- [x] Goal colours: five colour ramps from the goal image repaint every kit piece (key M, §21)
- [ ] Owner verdict on the goal-colour look; exit dunes and sky in the same colours
- [x] 3D kit step 3: pixel bushes and grass on the sand strip, wall foot and ledges (key B, §19)
- [x] 3D kit step 4, first pass: stepped sandstone cliffs from ChatGPT block outlines (key W, §18)
- [x] 3D kit step 4, second pass: darker, purple shade, fewer larger blocks, strata faces, rubble (§18b)
- [x] Cliffs moved out to 2.7 m: an open sand strip between curbs and cliffs (§18c)
- [ ] Cliffs: owner verdict; possible third pass (taller faces, sand terraces)
- [x] Audit and catalog all 61 downloaded 3D canyon assets with visual contact sheets, ratings and cleanup guide ([CANYON_ASSET_CATALOG.md](CANYON_ASSET_CATALOG.md))
- [x] Build and verify **3D Canyon · Way 1B Free 3D Modules** (`scenes/maps/canyon_way1b_free_3d.tscn`, §22) combining Namaqualand cliffs, Rock Face 01/02, Rock 07 & Boulder 03 curbs, Namaqualand Stones 01 & Moon Rock 04 3D cobbles, Cheiridopsis Succulents, Sand Rocks Small 01, Mountain 009 Arch and Canyon River Terrain with the kept Trellis boulders and white Grand Canyon rock ([Study](CANYON_WAY1B_FREE_3D.md))
- [x] Build and verify **3D Kit Canyon · v2** (`scenes/maps/canyon_v3_kit_v2.tscn`, §23): clean option-free playable study with `img1` cobbles, `art_gemini` sand, `art_road_goal` organic cliffs, `<= 32` colours per object, uniform `64 texels/m` unscaled seamless tiling, flush non-intersecting rocks, and `4× MSAA` + sharp-pixel anti-aliasing
- [ ] Compare the 3D canyon studies (Way 1B Free 3D Modules, Sculpted Bend, 3D Kit Canyon · v2) with the 2D canyons and decide the RPG direction

The HD-2D walking sequence. If it fails, the RTS alone is the game.

- [x] Flat, route-driven canyon v2 with collision corridor and navmesh
- [x] Pixel A/B scene to compare surface styles (keys 1–5)
- [ ] Review and accept canyon v2 as the RPG baseline
- [x] Compare ChatGPT and Perchance sets through both procedures (ChatGPT ahead, §14c)
- [x] Test raised 3D cobbles along the whole road (A/B key R; reads as raised, about 0.7 ms GPU, §14d)
- [x] Try free packs in the canyon (craftpix mountains fit with our rock material; photo scans clash, §14d)
- [ ] Decide the surface style (flat vs raised cobbles, pixel vs smooth)
- [ ] If raised stones are kept: strip only where the camera sees, coarser far away, commander follows the stones
- [ ] Dedicated right-wall modules instead of turned left courses
- [ ] Fix the slate cap material, bush scale and exit vista
- [ ] Atmosphere: a local FogVolume with light shafts at a wall opening, measured for GPU cost
- [x] RPG fight test in the Streets of Rage 4 style (free depth, face left or right): verified in **2D Painted Forest Fight** (`scenes/rpg_2d/forest_fight.tscn`) and **2D Painted Forest Fight 2** (`scenes/forest_fight_2/forest_fight_2.tscn`, §25)
- [x] Strictly-isometric unified single-mode forest-to-cavern exploration and 360° shooting study: verified in **2D Painted Forest Fight 3** (`scenes/forest_fight_3/forest_fight_3.tscn`, §27) and **2D Painted Forest Fight 4** (`scenes/forest_fight_4/forest_fight_4.tscn`, §26)

## Story and presentation

- [x] Feature the newest build on the opening screen and add date sorting, drag order and text editing to the Developers Page
- [x] Game design document: world, characters, factions, Mission 1 (`docs/GAME_DESIGN.md`)
- [ ] Name the main characters, planets and factions
- [ ] Decide who the Red Commander is
- [ ] First storyboard briefing before Mission 1
- [ ] Decide how RPG sequences and briefings connect to campaign missions

## Later

- [ ] Base building, refinery and production
- [ ] Harvester that drives, transforms and mines
- [ ] Orichalcum economy tuning (rate, renewal, deposit size)
- [ ] Wandering creatures as hazards
- [ ] Green and Palatinate mini-campaigns
- [ ] Music and sound
