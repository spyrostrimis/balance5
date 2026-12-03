# Pipelines

## Compare RPG-to-RTS transitions

1. Use one marked threshold and the original playable scenes. Hold the destination’s combat, objective and input while it is on screen during the transition.
2. Compare wipes with the same two frames and duration. For a follow pass, match the feet across the covered change of location and move the actual destination unit on its playable path.
3. Verify the normal mission opening against a direct launch. Test fresh selection, orders and minimap clicks after releasing the last RPG input. Record each variant from the same replay point at 1920 × 1080 fullscreen in Forward+. [Commands and evidence](FOREST_TRANSITION_STUDY.md)

To stage a woodland entrance, dress the edge of the real map with temporary scenery from the game’s paintings and kit. Track a fixed point on the character through the reveal and hold that framing until she arrives. Check the complete route for buildings that can cover the unit from the camera. [West woods example](FOREST_TRANSITION_STUDY.md)

When comparing wipe shapes, keep the blur and colour blend shared and change the path of the edge. For the cave-to-woods camera move, check the original RPG zoom through the last cave frame and begin easing to the RTS view on the woodland side.

For an iris-to-black handoff, let the edges close completely, swap the scene underneath, then bring up the RTS picture while the native unit walks. Check that the first visible forest frame shows its normal unit art. [Follow the Camera](FOREST_TRANSITION_STUDY.md)

## Prepare the Astra forest paintings

Keep the four original sheets in `assets/source_inputs/forest_astra/`. Run `tools/python/make_astra_paint.py` to cut the silhouettes, remove translucent background haze, blend the edges of the ground tiles and write Detailed and Pixel textures. The pieces in `scenes/rts/forest_kit/astra/` inherit the kit placement parameters and supply the fresh paintings. The unit material strengthens the paint on the original animation frames. Compare the opening and eastern force at the same zoom after importing.


## Lay out an RTS map around an existing army

1. Set the mission's art folder to the army kit and its ground art folder to the terrain kit. Check a soldier and its portrait in the running game. Desert and Carbon have identically named paintings in different folders.
2. Lay out the roads, resource clearing and staging areas before filling in the woods. Use separate kit instances for tree groups. Moving a group also moves the ground it blocks.
3. Measure the width of each intended passage, then drive units through it from their starting formation. A road can measure wide enough while another parked unit blocks the tank's first turn.
4. Capture the whole field and the playable Command view, run the Desert and Forest checks, then export and launch the new card. [Forest 2 Astra example](RTS_MISSION_1_FOREST.md#forest-2-astra)

## Package the project for another PC

Area: Project portability · Status: In use · Tools: Git, Python standard library, Godot 4.7.2

1. Commit all intended source and asset changes. Run `python tools/python/make_travel_backup.py` to package all tracked files and the three selected evidence folders into ignored `builds/`.
2. The tool checks ZIP integrity and writes a per-file manifest and an adjacent SHA-256 checksum. Transfer the ZIP and checksum together. Git history, Godot caches, binaries and installed software are excluded.
3. Verify a separate source copy by importing it without an existing `.godot` folder and running the Forest Mission 1, Desert Mission 1 and Fight 4 suites. All passed on 2026-11-27; the full-project import also reported unrelated canyon resource-ID errors. [Exact setup and commands](CONTINUE_ON_ANOTHER_PC.md)

## Add a planet skin

Area: RTS art · Status: In use · Tools: ChatGPT Images or an existing repaint, Python (Pillow, NumPy), Godot 4.7.2

1. Repaint some kit pieces in the new world's palette at the same size as the originals (`<piece>_hd.png`), or reuse a full repaint like `assets/textures/rts/carbon_miasaki/`.
2. For pieces left unpainted, copy `tools/python/make_planet_skin_miasaki.py`, point it at the new pairs and run it. It fits a smooth colour mapping from the matched pairs, restores their contrast, and writes the recoloured pieces into `assets/textures/rts/skins/<planet>/` plus a contact sheet.
3. Add the planet's name and folders (`;`-separated, first match wins) to `skin_names`, `skin_paths` and `skin_painted_sand` on the Mission scene root. Press P in play, and run `test_rts_mission_1_desert.gd` with `--capture` to inspect it.

## Make or change an RTS map from the desert kit

Area: RTS maps · Status: In use · Tools: Godot 4.7.2, ChatGPT Images, Python (Pillow, NumPy, OpenCV), FFmpeg

1. Work in `scenes/maps/rts_mission_1_desert.tscn` (or a duplicate of it for a new map). Use the **Kit Palette** dock (tags, search, drag to place), or drag scenes from `scenes/rts/desert_kit/pieces/` or `groups/` under `YSortWorld` (upright), `Dunes` or `GroundDecals` (flat). Bend roads by dragging the `Line2D` points under `RoadNetwork`. Set the 1–9 camera views with the `CameraViews` markers.
2. A new piece is a new painting plus a scene in `pieces/` named after its `piece_id`, holding its art, [blocked footprint](GLOSSARY.md#blocked-footprint), shadow and shade. Give its root a `tags` metadata list. It appears in the Kit Palette (after Reload) and on the kit preview's page 2 on its own. Put new art in `assets/textures/rts/desert_kit/` as `<piece_id>_hd.png` (2×) and `_pixel.png` (1×). Prompts and source paintings go in `assets/source_inputs/desert_kit/`.
3. Run `tests/test_rts_mission_1_desert.gd` headless, then in Forward+ with `--fullscreen -- --capture --compare --record` for 1920 × 1080 stills, before/after against Reusable 4 and the clip. Inspect every PNG.
4. Export, then run the test with `--main-pack builds/Balance.exe`, headless and in a fullscreen window. `Balance.exe` itself ignores `--script` and just opens the game, so window checks of the export go through the Godot runner. [Commands](RTS_MISSION_1_DESERT.md#reproduce)

## Rebuild Detailed art at a higher resolution

Area: RTS and RPG art · Status: Proven on Forest 3 Argon (3x Sharp) and Fight 4 (AI upscale sharp) · Tools: Python (Pillow, NumPy, OpenCV), Godot 4.7.2

1. Check the on-screen size first: screen pixels per world pixel = window stretch (1920 / 1280 = 1.5) × camera zoom. When it is above the art's texture pixels per world pixel, Godot enlarges the art and it looks soft.
2. Forest: run `C:/Python312/python.exe tools/python/make_rts_forest_3_hires.py`. Desert: run `C:/Python312/python.exe tools/python/make_rts_desert_hires.py`, which reruns Carbon's, Reusable 4's and the HQ's own scripts at 3× in memory and writes the sharpened set to `assets/textures/rts/desert_3x_sharp/`. The forest script works as follows. It cuts each piece again from its ChatGPT sheet at 3×, checks that the source's fine detail lines up with today's painting (0.90 or better), and transfers that detail onto today's painting, so colour edits stay. It writes a plain and a sharpened set into their own skin folders and prints how each piece was traced.
   *RPG plates (Fight 4):* `tools/python/build_forest_fight_4_art.py` also writes `forest_full*.webp` and `cave_full*.webp`. These keep the paintings' own pixels and are drawn at the 0.825 plate scale, so the game shrinks them instead of enlarging them. It also writes `*_ai*.webp` from Upscayl's Real-ESRGAN Remacri 2× (cached in `assets/source_inputs/forest_fight_4/upscaled/`), stored at 1.5 pixels per design pixel for full screen. Check alignment after any new model: shrink the result back and compare it with the source (phase correlation under 0.1 px). P switches them in game. Capture with `tests/capture_forest_fight_4_plates.gd`. [Fight 4](FOREST_FIGHT_4.md#sharper-backgrounds-for-larger-windows-plate-ab)
3. Import (`Godot --headless --path . --import`) with mipmaps off, add the folders as planet skins with the original folder after a `;`, and compare views with `tests/test_rts_mission_1_forest_3_argon.gd -- --capture` (`ab_*.png`). Inspect at 1:1, not as thumbnails: a shrunken screenshot hides the difference.

## Make or change an RTS map from the forest kit

Area: RTS maps · Status: In use · Tools: Godot 4.7.2, ChatGPT Images, Python (Pillow, NumPy, OpenCV), FFmpeg

1. Work in `scenes/maps/rts_mission_1_forest.tscn`. Place pieces from the Kit Palette (**forest** tag) or `scenes/rts/forest_kit/pieces/` under `YSortWorld` (trees, rocks, logs, buildings) or `GroundDecals` (clearings, gravel, details, fords, bridges). Bend the river by dragging `GroundDecals/River/Course` points; put a `river_ford` or `river_bridge` on the water, turned across it.
2. Paintings: generate them from `assets/source_inputs/forest_kit/PROMPTS.md` into that folder, then run `C:/Python312/python.exe tools/python/make_forest_kit.py`. It cuts each sheet into pieces by transparency, writes `<piece>_hd.png` and `_pixel.png` into `assets/textures/rts/forest_kit/`, keeps stand-ins for anything unpainted, and writes `kit_shapes.json` (cluster sizes and blocked outlines measured from the paintings, river and crossing widths, ground repeat). The piece scenes take those shapes from `tools/godot/bootstrap_forest_kit.gd` (`-- --force`, which also rewrites the map, so only before hand edits) or by copying them into the piece scenes.
3. Run `tests/test_rts_mission_1_forest.gd` headless (lane widths, river, routes), then fullscreen with `-- --capture --record`, and inspect every PNG. Check woods with F1 after new paintings.
4. Export and run the test with `--main-pack builds/Balance.exe`, headless and fullscreen. [Commands](RTS_MISSION_1_FOREST.md#reproduce)

## Extend Carbon with modular ChatGPT landmarks, dunes and unit sheets (RTS Reusable 4)

Area: RTS art · Status: Retired 2026-11-27. Painting and cutout steps still apply; new pieces go into the desert kit ([above](#make-or-change-an-rts-map-from-the-desert-kit)) · Tools: ChatGPT Images, Python (Pillow, NumPy, OpenCV), Godot 4.7.2 Forward+, FFmpeg

1. Stage Carbon's opening, oasis, dune, crystal and unit references in `assets/source_inputs/rts_reusable_4/refs/`. Generate transparent cutouts for front-and-rear units (`01_units_readability.png`), the 6-piece oasis kit (`03_oasis_kit.png`), freestanding tree (`04_oasis_tree.png`), steeper-angle Blue Field HQ (`05_blue_headquarters.png`), and crystal/gravel kit (`06_orichalcum_and_scatter.png`), while generating new dune shapes (`02_dune_kit.png`) on flat `#E48728` orange sand so Gaussian background subtraction feeds Carbon's [signed-delta dune](GLOSSARY.md#signed-delta-dune) shader seamlessly.
2. Run `C:/Python312/python.exe tools/python/make_rts_reusable_4.py` to slice each sheet along verified empty channels, decontaminate outer rims, synthesize 8 walking facings with non-wrapping `cv2.remap` leg strides, and derive matching road-fork, plaza-join, and sand-fade end pieces from `05_road_and_outpost.png`.
3. Assemble reusable arrangements (`sheltered_spring.tscn`, `roadside_pool.tscn`, `orichalcum_wide.tscn`, `orichalcum_tall.tscn`) as [editable groups](GLOSSARY.md#editable-group) in `scenes/rts/reusable_4/`, keeping ground layers at `z_index <= -5` so `Water` (`-2`) and `SandyBank` (`-1`) layer cleanly beneath `YSortWorld` cliffs and trees.
4. Run `capture_rts_reusable_4_units.gd` (`--original`, `--color-only`, `--facings`) and `test_rts_reusable_4.gd` (headless and `1376 × 768` Forward+ `--capture --record`), encode the 30 fps MP4 clip, export `builds/Balance.exe`, and verify Play, View, and `Esc` return in the exported build. [Commands and evidence](RTS_REUSABLE_4.md)

## Build and rearrange a painted Forest Claim map

Area: RTS art · Status: In use · Tools: built-in ImageGen, Python with Pillow and NumPy, Godot 4.7.2 Forward+, FFmpeg

1. Start with the actual Fight 4 forest capture attached. Ask for separate scenery cutouts and filled surface swatches. Keep broad yellow-green leaf groups, upper-left light, cool rock and narrow rock lips. Save the source sheets and prompts together.
2. Run `python tools/python/build_forest_claim_art.py` and let Godot import the textures with [mipmaps](GLOSSARY.md#mipmaps). Confirm the roots, boulders and outcrop meet the tile beneath them. Define each [blocked footprint](GLOSSARY.md#blocked-footprint) once in the kit.
3. Edit the terrain rows and scenery coordinates in a layout resource. The game blends the two ground textures at the tile edges and places the cliff faces wherever adjacent heights differ. Inspect the minimap and both approaches with the HUD on.
4. Move the same cliff run and trees in a second layout. Send the tank from the minimap in both maps. Inspect the squad under the canopy at close zoom and test the Play cards and Esc from the Windows export. [Commands and matched captures](RTS_FOREST_CLAIM.md)

## Repaint an existing Carbon battlefield

Area: RTS art · Status: In use · Tools: ImageGen, Python with Pillow, NumPy and OpenCV, Godot 4.7.2 Forward+, FFmpeg

1. Capture the original northeast framing at both zooms with the same tank and squad. Use the Carbon cutouts for angle, silhouette and posing and the forest image for paint and light.
2. Build the northeast set with `tools/python/make_rts_carbon_miasaki.py --proof`. Check both views in the live game, including the cliff's blocked tiles and the squad on bare sand.
3. Build the remaining modules with the same tool. It fits the generated paint to the original transparency, preserves the joints and feet in the unit sheets, and stores dune colour as the changes the ground shader can flatten under tracks. Give mirrored rocks separately painted upper-left light.
4. Run both Carbon checks and the Miasaki route. Capture and inspect the views and clip, then export the Windows Desktop preset and verify the available Play cards and Esc. [Commands and evidence](RTS_REUSABLE_2_CARBON_MIASAKI.md)

## Build a continuous isometric painted walk and fight

Area: RPG · Status: In use · Tools: Godot 4.7.2 Forward+, ImageGen, Python with Pillow and NumPy, FFmpeg

1. Draw a square grid with edges at ±30° and block out the floor, entrance and chamber. Test held diagonal walking and aim in both directions with one camera and Commander.
2. Paint the exterior from the owner's reference and frame it at playing size before extending the cavern. Register the art to one walking route. Match the lip, fence and stone cutouts to the same pixels in the paintings so they can cover the Commander in place.
3. Run `python tools/python/build_forest_fight_4_art.py` to pack the paintings, foreground cutouts, rifle and foot-aligned poses. Check the rotating barrel against the poses during a strafe and across a turn.
4. Run the Fight 4 suite headless and with `--stills`, then record the live Forward+ walk at the same 1376 × 768 size. Verify Play and Esc from the new Windows export. [Commands and evidence](FOREST_FIGHT_4.md)

When adjusting walking limits, use the painted floor beneath the full boot stance. Walk into each suspect edge, hold the direction briefly and walk back. Compare the stop before and after at the same camera position. [Fight 4 contact checks](FOREST_FIGHT_4.md#checks-and-reproduction)

## Fit painted RTS modules to a composition reference

For cliffs and mesas, run `tools/python/make_desert_cliff_footing.py` to build a close shadow and rubble layer from the cutout's outline. Place those layers beneath the rock using the same local rectangle. [Cliff contact pass](RTS_DESERT_CROSSING.md#cliff-contact-pass)

Keep a matched opening capture before moving the terrain. Use the composition image to brief reusable cutouts for the cliff shelf, broad dune fields, outcrop, springs and verge rocks. Extract the cutouts with `tools/python/make_rts_desert_reference_pass.py`. Layer the dunes under the paved road and draw the plaza around the outcrop. Keep the dune relief and the landmark footprints aligned with the placed art. Run the crossing and compare the opening, tread lanes and arrival in shade in Forward+. [Reference pass and captures](RTS_DESERT_CROSSING.md)

## Lay out a reusable painted RTS battlefield

Use a layout guide to generate one full-scene concept and a sheet of isolated pieces at a consistent overhead angle. Keep the original images and prompts. The Desert Crossing extraction tool makes the paired artwork for each module. Place the modules in the playfield scene and set footprints, dune relief and shade with the same placement. Check a live crossing and switch art with the camera and selection held in place. [Desert Crossing assets and tests](RTS_DESERT_CROSSING.md)

## Build and verify a painted forest fight
Area: RPG · Status: In use · Tools: Godot 4.7.2 Forward+, ChatGPT ImageGen, Python (Pillow, NumPy and OpenCV), FFmpeg

1. Instance the original forest scene and block out the mouth, reverse view and chamber. Test boot crossing, a reversal and one hittable dive with `--blockout`. Set the camera framing using the standing figure at middle depth.
2. Import the outside mouth with a transparent edge, the view out of the doorway, and the side-on chamber as separate paintings. Register the visible sill to the boot crossing. The lip uses the same pixels as the exterior art, and draws in front only during the crossing. Keep the original forest behind the new entrance. [ImageGen prompts](../assets/source_inputs/rpg_2d/forest_fight/IMAGEGEN_PROMPTS.md)
3. Run `python tools/python/build_approach3_assets.py --forest-fight` for the close-up Commander atlas. For the bat, run `C:/Python312/python.exe tools/python/pack_forest_fight_bat.py` to register the four painted poses around the chest. Spot-check muzzle and boots in a moving capture.
4. Run the Godot console with `--path . --headless --fixed-fps 60 --script res://tests/test_forest_fight.gd` for the Play, Esc and fight checks. Use `--path . --max-fps 60 --script res://tests/test_forest_fight.gd -- --record` for the 1376 × 768 still and live frames. Encode the fresh frames in `render_captures/forest_fight/frames/` at 30 fps with `ffmpeg -framerate 30 -i %05d.jpg -c:v libx264 -pix_fmt yuv420p forest-fight-sequence.mp4`. Export the Windows Desktop preset after the catalog update.

## Build and verify RTS Units Test 3 (1x Pixel / 2x HD Painted profiles)
Area: RTS · Status: In use · Tools: Python (Pillow, NumPy, OpenCV), Godot 4.7.2 Forward+

1. **Generate 1× and 2× map layers:** Run `C:/Python312/python.exe tools/python/make_rts_style_test.py` (for the 960×540 48-colour `t5` layers) and `C:/Python312/python.exe tools/python/make_rts_hd_layers.py` (for the 1920×1080 un-quantized `t5_hd` layers with mipmaps and the NE cliff oasis).
2. **Generate neutral unit sheets, team masks and v3 `.tres` stats:** Run `C:/Python312/python.exe tools/python/make_rts_units_test_v3.py` to build 1× and 2× neutral sheets (`tank_neutral_1x/2x.png`, `squad_neutral_1x/2x.png`, `commander_neutral_1x/2x.png`), RGBA masks (`*_mask_1x/2x.png`) with `sprite_scale = 1.0` in `scenes/rts/units/look_v3/*.tres`, and `scenes/maps/rts_units_test_v3.tscn` (keeping `scenes/maps/rts_units_test.tscn` and `scenes/rts/units/look/*.tres` untouched).
3. **Verify headless and in Forward+:** Run `C:/Godot/Godot_v4.7.2-stable_win64.exe --path . --headless --script res://tests/test_rts_units_test.gd` (grid parity, shader binding, 0.0 px blocked moonwalk check, 100-unit 4-faction stress test, Window state restore, and original scene check) and `C:/Godot/Godot_v4.7.2-stable_win64.exe --path . --script res://tests/capture_rts_units_test_v3.gd` (matched 1080p and 720p captures of `pixel` and `hd_painted` in `render_captures/rts_units/`).

## Compare RTS art and motion on the same map

Begin with an in-game crop at the playing size. Use it and the desert reference to brief the unit art, then save the prompt and source with the other RTS inputs. Check the Blue proof on the road and in the shadow before drawing Red. Run `tools/python/make_rts_units_motion.py` to rebuild both treatments. The terrain detail uses the original painted sources, and the pixel assets share the desert palette. Verify the same orders in Godot with the camera tied to the same world area. Capture a still at each landmark and record the live switch. Check input at the review window sizes and reopen both comparison cards from the Windows export. [Commands and captures](RTS_UNITS_IN_MOTION.md)

## Build a scrolling 2D painted walk

Prove the route first with plain ground and repeated markers. Test turns and stops in both directions with the camera following. Give each painting candidate the same full-height route guide and save the original image and prompt. Trace the chosen painting’s actual trail edges and keep the Commander’s boot anchor slightly inside that trace. Keep the painting, Commander and shadow as imported scene resources so the Windows build includes them. Run the matched stills in Forward+, watch the walk with guides hidden, and check Play and Esc from the Developers Page. [Forest study and test commands](../assets/scenes/forest_test/REPORT.md)

## Compare a 2D commander's art and display resolution

Measure the height of the visible figure, excluding transparent space. Capture a single idle pose against the same stone, with the same lighting and camera framing. Make four images by crossing the old and candidate art with the old and candidate resolutions. For the 1376 × 768 canyon review, 105 pixels at 540 picture height matched 149 at 765. Show the window crops at their original size. Repeat with the final lighting and in motion before adopting an animation sheet. [Worked example](CANYON_APPROACH_3_HANDOFF.md#one-pose-experiment)

## Assemble a short 3D bend from scanned rock

Use the CC0 downloads and `tools/blender/build_sculpted_bend.py` to make the compact mesh kit. The script takes a download directory and Blender executable. It keeps five cobble shapes, gathers three succulent clusters, resizes to foot-level origins and gives texture values a shared palette. In `scenes/maps/sculpted_bend.tscn`, place cliff and plant markers and edit the Route curve. Seat thin scanned surfaces in solid stepped bedrock and check the camera coming and going. Plants use cutout leaf edges so they cast shadows without transparent rectangles. The road shares meshes between many copies and the comparison changes only their height.

Keep a smooth physical floor for walking and give the navigation bake a narrow strip of the same floor so routes cannot start on islands outside the bend. Verify both sides, the end caps and a full route query. Inspect a matched, stationary pair before choosing road or distance art, then record the chosen scene in motion. When reusing the pale landmark, point to the tracked Way 1B GLB and texture so the existing export exclusions can stay in place. [Reproduction and credits](CANYON_SCULPTED_BEND.md)

To match a live 2D view, measure the opaque commander sprite as a share of the viewport height. Set the 3D orthographic view height to achieve that share at the chosen pitch, then check both cameras at the same stops. A 2D painting establishes the apparent angle and scale. The physical camera distance is a 3D staging choice. [Sculpted Bend camera comparison](CANYON_SCULPTED_BEND.md#parallel-projection-camera)

How each kind of thing gets made in Balance, step by step: what tool, who does it (you or an agent), and how you know it worked. Balance Studio shows this file on its **Pipelines** page, with a copy button for each agent brief.

**Status** is one of *In use* (proven, we use it now), *Planned* (agreed, not yet built) or *Retired* (kept for history). **For agents:** when you prove, change or retire a way of making something, update its entry here. Keep steps short, name real files, and explain new terms in [GLOSSARY.md](GLOSSARY.md).

## Run a work session with an agent
Area: Workflow · Status: In use · Tools: Balance Studio, Claude Code / Codex / Antigravity, Godot, Git
The loop every piece of work follows, whichever agent you use. The same rules apply to all agents because they all read `AGENTS.md`.

### Steps
1. **Pick the task** in Studio → Plan. RTS work comes first.
2. **Copy the brief** (the button on the task) and paste it into the agent. It tells the agent what to read and what to update afterwards.
3. **The agent works** in the Balance5 folder: reads `AGENTS.md` and `docs/GAME_DESIGN.md`, makes the change in its own test scene when it is an experiment, and captures or tests it.
4. **The agent records** results in `docs/EXPERIMENT_LOG_AND_LESSONS.md`, ticks `docs/ROADMAP.md`, adds decisions to `docs/DECISIONS.md` and new words to `docs/GLOSSARY.md`.
5. **You check it**: play it from the Developers Page (Esc returns), or look at the capture images in Studio → Builds.
6. **Decide**: accept, ask for changes, or reject. Record the decision (Studio → Decisions, or ask the agent).
7. **Commit and push** when you are happy. Agents share one branch (`main`), so commit one finished piece at a time.

### Done when
- The roadmap item is ticked, the decision is written down and the commit is pushed.
- Another agent could pick up from the docs alone, without this chat.

### Ask an agent
```text
In D:\Games\Balance5, read AGENTS.md and docs/GAME_DESIGN.md first. Task: <describe the task>.
Work in a separate test scene if this is an experiment. Verify it (play it or capture it) and look at every image before reporting.
When done: log the result in docs/EXPERIMENT_LOG_AND_LESSONS.md, tick or add the item in docs/ROADMAP.md, record any decision in docs/DECISIONS.md, and add any new technical term to docs/GLOSSARY.md in plain language. Explain what you did in simple terms; I am new to game development.
```

## Texture from an AI image (pixel or smooth)
Area: Art · Status: In use · Tools: ChatGPT, Perchance, Python, Aseprite, Godot
Turn a generated image into a game texture for one surface role (cliff strata, slate tops, road cobble, sand, dune, boulder, bush). Two procedures exist: **pixel snap** makes true pixel art, the **smooth procedure** makes a high-resolution tiling texture. Full prompts and palettes are in `docs/PIXEL_TEXTURE_PROMPTS.md`.

### Steps
1. **Generate** the image with ChatGPT or Perchance using the prompt for its role in `docs/PIXEL_TEXTURE_PROMPTS.md`. For ChatGPT, also ask for the matching height map. (Gemini is out: it draws brickwork.)
2. **Save** the image somewhere on disk and note its path.
3. **Preferred: the painted recipe.** Ask for a detailed *painted* texture (not pixel art), then:
   `C:/Python312/python.exe tools/python/pixel_snap.py cobble "C:\path\image.png" --painted --height "C:\path\height.png" --set art_look`
   It shrinks the image to 64 texels per metre at the role's size and uses the shared goal palette, like B64.
4. **Only for images drawn as real pixel art: run pixel snap** (or ask an agent to):
   `C:/Python312/python.exe tools/python/pixel_snap.py strata "C:\path\image.png" --height "C:\path\height.png" --set art_gpt`
4. **Run the smooth procedure** on the same image:
   `C:/Python312/python.exe tools/python/smooth_texture.py strata "C:\path\image.png" --height "C:\path\height.png" --set hr_gpt`
5. **Read the console**: grid fit above 85%, the repeat covers about the intended metres, height alignment above +0.30, seam ratio below about 1.5.
6. **Fix seams** if needed in Aseprite (*View → Tiled Mode*).
7. **Compare in game**: Developers Page → HD-2D Pixel A/B. Key 4 cycles pixel sets, 5 cycles smooth sets, 1 is the realistic control.

### Done when
- The set shows in the A/B scene, the repeat is not visible, and stones or rock beds look the right size next to the commander.
- The verdict is written in the experiment log.

### Ask an agent
```text
In D:\Games\Balance5, read AGENTS.md and docs/PIXEL_TEXTURE_PROMPTS.md. I generated <role> textures with <generator> at: <paths>. Run both pixel_snap.py (set art_<name>) and smooth_texture.py (set hr_<name>), report grid fit, covered metres, height alignment and seam ratio in plain words, and capture the HD-2D Pixel A/B scene at start, midway and exit in modes 1, 4 and 5. Show me the images side by side and log the verdict.
```

### Files
- `tools/python/pixel_snap.py`, `tools/python/smooth_texture.py`
- `assets/textures/pixel_ab/art_*`, `assets/textures/pixel_ab/hr_*`
- `scenes/maps/canyon_v2_pixel_ab.tscn`

## Compare scale and camera in a painted 2D room
Area: Canyon · Status: In use · Tools: Godot, Krita, FFmpeg

1. Put the comparison in its own playable scene. Keep the boots, road, foreground draw order and shot lanes in room coordinates. Keep controls and the reference painting in screen space.
2. Measure several ordinary paving stones across the road at each stop. Draft heights from the width ratios and judge the figures against the curb and masonry. Reuse the same local scale for travel speed, muzzle and shadow.
3. Extend the layered painting by the camera's maximum travel. Put the original rows at their original room coordinates and use their exact pixels at spawn.
4. Run the same input route in each mode. Capture the exact standing marks and record at game speed, with chapters at matched boot positions. Check the top edge at the travel limit, F2 restoration, stops, reversals and both room transitions.

[Pixel Canyon study, source and reproduction steps](PIXEL_CANYON_CAMERA_STUDY.md)

## Project a continuous 2D road with foreground cutouts
Area: Canyon · Status: Retired · Tools: Godot, Python with Pillow and NumPy, FFmpeg

Through the Bend proved the shared ground coordinates for the road, boots, roots and shots, with exact follow and follow with leeway. It also showed that large scenery cut from fixed-view paintings separates visibly from the ground as the camera goes past. Judge wall-to-ground contact, consistent lighting, and newly visible cliff faces in a short moving test before authoring a full route again.

[Through the Bend notes and commands](PIXEL_CANYON_FOLLOW_STUDY.md)

## Draw a connected scrolling 2D junction
Area: Canyon · Status: Trying · Tools: Python with Pillow and NumPy, Godot, FFmpeg

1. Draw the path, curb, cliff faces, bases and stair contacts at the same angle and art pixel size. Keep the rock silhouette that crosses in front of the player on a registered foreground layer.
2. Reuse the exploration sprite and move the whole view by pixels. Keep the road edges on the same map as the curb.
3. Run the same route uphill and downhill. Stop with the character partly covered and check that the same stair is visible on the way back. Compare the overlook at native size with the original painting.

[Session B source and reproduction commands](PIXEL_CANYON_SESSION_B.md)

## Fit a painting to a playable 2D bend
Area: Canyon · Status: Trying · Tools: ChatGPT Images, Krita, Godot, FFmpeg

1. Export the existing map without the character. Mark the road edges, near wall, stairs, deck and arch feet on a separate copy. Send that guide and the two style paintings with every candidate.
2. Review at the same camera positions with the gameplay sprite at native size. Check the road and wall outlines separately from how the paintings look.
3. Fit the chosen painting to the map points. Keep the near wall and the ground behind it on aligned Krita layers. Export the opaque ground and the transparent foreground at the original pixel scale.
4. Run the existing round trip on the painted scene. Check the reversal by the wall, the stair on both passes and the in-game overlook beside the original painting.

[Painted Bend source, captures and fit](PIXEL_CANYON_SESSION_B_PAINTED.md)

## 3D rock module (Blender to Godot)
Area: 3D · Status: In use · Tools: Blender, Godot
Make a reusable rock piece for the canyon and place it along the route.

### Steps
1. **Model** in Blender at real size (1 unit = 1 m), with the pivot at the foot and transforms applied. Paint vertex-colour flags only as 0 or 1 (red = slate, blue = ochre boulder).
2. **Export** as `.glb` into `assets/models/`. Agents usually do steps 1–2 with a script in `tools/blender/`.
3. **Re-import**: open Godot (or run it headless with `--editor --quit`) so it picks up the new file.
4. **Wrap** it: make a small scene in `scenes/canyon/modules/` that holds the mesh, the shared material `assets/materials/canyon_rock.tres` and a simple box blocker for collision.
5. **Place** it: add an entry to `scenes/canyon/canyon_v2_layout.tres` (z, lateral, yaw offset, scale). The layout rebuilds live in the editor.
6. **Test**: run the walk capture and the corridor test.

### Done when
- The module shows at the three walk stops, casts a real shadow, and the commander cannot walk through it.
- Changing the Blender file and re-exporting updates every placed copy without editing the scene.

### Ask an agent
```text
In D:\Games\Balance5, read AGENTS.md, docs/HD2D_CHECKLIST_AND_RUBRIC.md and docs/EXPERIMENT_LOG_AND_LESSONS.md. Author a new canyon module in Blender: <describe shape, size, which side>. Use a foot-level pivot, metres, binary vertex-colour flags. Export a GLB, wrap it in scenes/canyon/modules/ with canyon_rock.tres and a box blocker, place it in canyon_v2_layout.tres, then run tests/test_true_3d_walk.gd and tests/test_canyon_corridor.gd and show me start, midway and exit.
```

### Files
- `tools/blender/`, `assets/models/canyon_kit/`, `scenes/canyon/modules/`, `scenes/canyon/canyon_v2_layout.tres`

## Shape the canyon (route and placements)
Area: 3D · Status: In use · Tools: Godot
Bend the road or move rocks in canyon v2 by hand in the Godot editor, without code.

### Steps
1. Open `scenes/maps/canyon_v2.tscn` in Godot.
2. **To bend the road**: select the `Route` node (a Path3D) and drag its curve points. Keep the route always moving towards −Z.
3. **To move a rock**: open `scenes/canyon/canyon_v2_layout.tres` in the Inspector and change that placement's `z` (along the road), `lateral` (sideways), `yaw_offset_deg` (turn) or `scale`.
4. Watch the scene rebuild live, then press F6 to play the scene.

### Done when
- The commander walks start to exit without getting stuck and the exit signal fires (ask an agent to run the corridor test).

## AI image to 3D boulder
Area: 3D · Status: In use · Tools: ChatGPT, TRELLIS.2, Blender, Godot
Turn a generated image of a rock into a 3D boulder that matches the canyon.

### Steps
1. Generate a clean image of one rock on a plain background.
2. Convert it to a GLB with an image-to-3D tool (TRELLIS.2 on Hugging Face won our test).
3. Clean it in Blender with `tools/blender/blender_import_ai_boulders.py`: weld seams, fill holes, reduce triangles, set the foot pivot.
4. Give it the shared sandstone material (`hd2d_chatgpt_boulder.gdshader`) so it matches the walls, and a box blocker.
5. Place it and compare it at spawn in a matched capture.

### Done when
- The boulder reads as the same rock as the walls, has no holes or dark baked blobs, and stays under about 20,000 triangles.

## Raised road stones from a cobble texture
Area: Art · Status: Trying · Tools: Python, Godot
Lift every stone of a cobble set so it has real edges and casts real shadows.

### Steps
1. Make the cobble set as usual (ChatGPT texture plus height, both procedures).
2. Build its displacement height: `C:/Python312/python.exe tools/python/relief_height.py "C:\path\cobble.png" --height "C:\path\cobble_height.png" --sets art_gpt hr_gpt`. Check `tmp/relief_height/cobble_height_check.jpg`: white stones should sit exactly on the painted stones.
3. In the HD-2D Pixel A/B scene, pick the set (4 or 5) and press **R**. Capture with `PIXEL_AB_RELIEF=1` (and `PIXEL_AB_RELIEF_DEPTH=0.06`).
4. Measure the cost with `tests/test_relief_cost.gd`.

### Done when
- The stones look raised at spawn and midway, no floor shows through, and the GPU cost is logged.

## 3D kit piece from a ChatGPT face sheet (curb blocks)
Area: 3D · Status: Trying · Tools: ChatGPT, Python, Blender, Godot
Turn a flat drawing of a stone's faces into a real 3D block with pixel textures, and lay many of them along the road.

### Steps
1. **ChatGPT:** one sheet, top views in one row and side views in the row below, flat and front-on, on a plain dark purple background. Attach a style image (for curbs, the straight road with curbs from the Approach 2 kit). Save it in `assets/source_inputs/`.
2. **Python:** `C:/Python312/python.exe tools/python/build_curb_atlas.py assets/source_inputs/curb_faces_gpt.webp` cuts each face, resamples it to 64 texels per metre at the block's size, and writes two atlases (`gpt` and `goal` colours) plus normal maps and the face layout to `assets/textures/curbs/`. Check `tmp/curb_atlas_preview.png`.
3. **Blender:** `C:/Blender/blender.exe -b --factory-startup --disable-autoexec --python tools/blender/build_curb_blocks.py` builds the bevelled blocks with UVs on the atlas and exports `assets/models/curbs/curb_blocks.glb`.
4. **Godot:** `scripts/canyon/canyon_curbs.gd` lays the blocks along both road edges with colliders. Open `scenes/maps/canyon_v3_kit.tscn` (K toggles the curbs) and capture with and without.

### Done when
- The curbs follow the whole road, sit in the sand without gaps, match the road's colours, and the commander still walks start to exit.

## 3D cliffs from ChatGPT block and masonry sheets
Area: 3D · Status: Trying · Tools: ChatGPT, Python, Blender, Godot
Build stepped canyon walls from rounded sandstone blocks whose 3D shapes come from their drawn outlines.

### Steps
1. **ChatGPT:** sheet A, six blocks (tops above, fronts below, plain dark purple background); sheet B, a dry-stone wall tile and a paved terrace tile side by side. Attach the cliffs image of the 2D kit as the style. Save as `assets/source_inputs/cliff_blocks_gpt.webp` and `cliff_masonry_gpt.webp`.
2. **Python:** `C:/Python312/python.exe tools/python/build_cliff_atlas.py` writes the atlas, tiles, normal maps and block outlines to `assets/textures/cliffs/`. Check `tmp/cliff_atlas_preview.png`.
3. **Blender:** `C:/Blender/blender.exe -b --factory-startup --disable-autoexec --python tools/blender/build_cliff_blocks.py` writes `assets/models/cliffs/cliff_blocks.glb`.
4. **Godot:** `scripts/canyon/canyon_cliffs.gd` builds both walls along the route (row count, setback, rise and plateau are settings on the node). Open `scenes/maps/canyon_v3_kit.tscn`, press W to compare with the old walls, capture both.

### Done when
- Both walls follow the whole road, no gaps show through to the sky or the floor, and the commander still walks start to exit.

## Road and sand tiles for the 3D canyon
Area: Art · Status: Trying · Tools: ChatGPT, Python, Godot
Turn a ChatGPT cobble texture and a sand panel into seamless 64-texel-per-metre tiles for the road shader.

### Steps
1. **ChatGPT:** one square, seamless top-down cobble texture in the style of the 2D kit road (attach the road sheet). Save it as `assets/source_inputs/road_cobble_gpt.webp`. The sand comes from the left panel of `road_sheet_gpt.webp`.
2. **Python:** `C:/Python312/python.exe tools/python/build_road_tiles.py` cuts both images to tile, shrinks them to 64 texels per metre and writes the sets `art_road_gpt` and `art_road_goal`. Check `tmp/road_tiles_preview.png` for seams.
3. **Godot:** in `scenes/maps/canyon_v3_kit.tscn`, press N to swap the new road with the previous one; capture with `PIXEL_AB_MODE=art_road_goal` or `art_road_gpt`.

### Done when
- No seam lines on the road or sand, the stones read at walking distance, and the road still stands out from the sand and cliffs.

## Recolour the 3D kit to the goal image's colours
Area: Art · Status: Trying · Tools: Python, Godot
Repaint every kit texture with a few colour families taken from the goal image, keeping all shapes and pixel detail.

### Steps
1. Decide the families and where they appear in the goal image; the sample boxes are at the top of `tools/python/recolor_kit.py` (`REGIONS`).
2. Run `C:/Python312/python.exe tools/python/recolor_kit.py`. Check `tmp/kit_ramps_preview.png`: one row per family, dark to light.
3. In `scenes/maps/canyon_v3_kit.tscn` press M (or capture with `PIXEL_AB_MODE=art_road_ramp`).
4. Adjust a family by moving its boxes, its brightness window (`WINDOWS`) or the road and curb brightness, and run again.

### Done when
- Each material reads as its own family at walking distance, and the road stands out from the sand and cliffs.

## Pixel plants in the 3D canyon
Area: Art · Status: Trying · Tools: ChatGPT, Python, Godot
Turn a sheet of drawn plants into camera-facing pixel sprites scattered along the canyon.

### Steps
1. **ChatGPT:** a props sheet of bushes and grass tufts on a plain dark purple background (the 2D kit sheet works). Save it as `assets/source_inputs/props_kit_gpt.webp`.
2. **Python:** `C:/Python312/python.exe tools/python/build_kit_sprites.py` cuts each plant at its real size (64 texels per metre) into `assets/textures/kit_sprites/`. Edit the size list at the top of the script for new sheets. Check `tmp/kit_sprites_preview.png`.
3. **Godot:** `scripts/canyon/canyon_bushes.gd` scatters them (spacing and the sand strip are settings on the node). Open `scenes/maps/canyon_v3_kit.tscn`, press B to compare with the old bush cards, capture both.

### Done when
- Plants grow on the sand strip, at the wall foot and on the ledges, stay clear of boulders, keep their green, and do not hide the commander.

## Free pack model into the canyon
Area: 3D · Status: Trying · Tools: Blender, Godot
Use a downloaded model (FBX or OBJ) as a wall piece, landmark or boulder.

On the owner's PC, the **Balance game asset library** is at `D:\Pictures\Saved Pictures\Canyon\Canyon Asset Catalog.html`. Its first collection covers the 3D environment downloads gathered for the canyon, including BlenderKit models and individual CraftPix pieces. Filter by possible world or game use to find assets for other settings. The numerical score measures fit for the canyon walk. Expand **File, source & license** for Blender dimensions, available levels of detail, the original download and the publisher record. The library links to the [canyon audit and contact sheets](CANYON_ASSET_CATALOG.md). The white roadside rock is Austin Beaulier’s [Grand Canyon Rock (photogrammetry)](https://sketchfab.com/3d-models/grand-canyon-rock-photogrammetry-bc98301459854d57984c5a40525d536f) under the Sketchfab Free Standard licence; note that `export_presets.cfg` previously had `assets/models/packs_local/*` in `exclude_filter`, which caused the white boulder to appear in the Godot editor but disappear in `builds/Balance.exe`. `export_presets.cfg` now sets `exclude_filter="render_captures/*,tmp/*"` and a tracked copy also lives at `assets/models/way1b_free_3d/grand_canyon_rock.glb`, so the white boulder is always packed into `builds/Balance.exe`.

### Steps
1. Check the licence first. No licence found → keep it in `assets/models/packs_local/` (ignored by git) for tests only.
2. Convert single FBX/OBJ: `C:/Blender/blender.exe -b --factory-startup --disable-autoexec --python tools/blender/convert_pack_model.py -- in.fbx out.glb --height 9` (add `--keep-material` to keep a photo texture).
3. Place it in `scripts/canyon/canyon_packs_test.gd` (z, offset from the road, yaw, scale) with `canyon_rock.tres`, and capture `scenes/maps/canyon_v2_packs.tscn` with packs on and off.
4. **Full Way 1B photogrammetry kit pipeline (`canyon_way1b_free_3d.tscn`):**
   - `C:/Blender/blender.exe -b --python tools/blender/build_way1b_free_3d.py` extracts the game-ready LOD meshes (`LOD2`/`LOD3`) from the Poly Haven `.blend.zip` archives, BlenderKit `.blend` files and CraftPix FBX archives, aligns cliff scans so their long axis runs along `Z` and their scanned front face points toward `+X` with a foot pivot at `(0, 0, 0)`, bakes height-based vertex AO, and dumps linear `.exr` normal/roughness buffers.
   - `python tools/python/build_way1b_textures.py` converts the linear normal and roughness arrays into `2048²`/`1024²` PNGs and computes multi-scale normal divergence to pack `*_orm.png` (`R = crevice cavity AO`, `G = roughness`, `B = convex ridge highlight / translucency`).
   - `scripts/canyon/canyon_way1b_free_3d.gd` assembles all 5 canyon roles with `assets/shaders/way1b_scan_rock.gdshader` and `way1b_succulent.gdshader` (key `G` toggles warm palette harmonization vs raw scan colours). Verify with `tests/test_canyon_way1b_free_3d.gd` headless and `tests/test_composition_walk.gd` at `1376×768` Forward+.

### Done when
- It reads as the same rock as the walls in a matched capture, and its licence is recorded next to it.

## Add a build to the Developers Page
Area: Workflow · Status: In use · Tools: Godot
Make a new scene playable from the in-game menu so you can try it.

### Steps
1. Open `scenes/ui/opening_screen.tscn` and select the root node.
2. In the Inspector, append an entry to the **Builds** array with its title, description, scene path, AI credit and section.
3. Choose **Play** for playable scenes, **View** for static previews.
4. The opening button features the newest available entry, including local studies. The scene file's last saved time supplies the date when both date fields are blank. Set **Built UTC** (`YYYY-MM-DD HH:MM[:SS]`) to record a fixed build time and use **Milestone UTC** to record publication. For older entries with only a milestone, the catalog uses that date.
5. Launch it from the page and return with Esc.
6. Re-export (*Project → Export → Windows Desktop*) to update `builds/Balance.exe`.

### Done when
- The card launches, Esc returns, and Studio → Builds lists it after **Refresh**.
- In the game, use **Newest first** or **Oldest first** for date order. Drag a card within its section or drag a section heading to save a manual order. Choose **Edit** on a card to save a title and description on this computer. Shared edits go in the **Builds** array.

## Capture and compare a scene
Area: Testing · Status: In use · Tools: Godot, Balance Studio
Prove a visual change with matched screenshots instead of opinions.

### Steps
1. Keep a **control** (the unchanged scene) and make the change in a separate test scene.
2. Run the walk capture in a real window (never headless), at 1376×768:
   `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --script res://tests/test_true_3d_walk.gd -- --scene <scene> --capture-dir <dir> --prefix <name>`
3. For canyon v2, also run `tests/test_canyon_corridor.gd` headless (walls, end caps, exit signal, navigation).
4. Look at start (Z +6), midway (Z −3.5) and exit (Z −14) side by side. Studio → Builds → Canyon review compares indexed walks.
5. Log the result with image links in the experiment log and update the rubric.

### Done when
- Every image was looked at, positions and floor contact are recorded, and the verdict is in the log.

## RTS map from tiles
Area: RTS · Status: Planned · Tools: Tiled, Aseprite, Godot TileMap
Build Mission 1's battlefield from reusable tiles rather than one painted picture, so maps, fog of war and pathfinding scale. The desert kitbash library is the starting point; Blue's forest uses the same layout.

### Steps
1. Grid size is decided: 32 px tiles (DECISIONS.md, 2026-11-20). The test map is 48 × 30 tiles.
2. Build or generate the tile set: sand, dunes, rock, road, Orichalcum outcrop (start from `assets/textures/kitbash/` and the Tiled pack in `assets/textures/source/tiled/`). Draw height in with the light from the top-left: lit tops, visible front walls of cliffs, shadows falling down-right.
3. Lay out the Mission 1 map in a Godot `TileMapLayer` following `docs/references/rts_mission1_desert_red.webp`. `scenes/maps/rts_test_map.tscn` shows the node layout.
4. Give every tile the `walkable` custom data flag (on for sand and road, off for rock). The `RtsGrid` node reads it, so pathfinding updates when you repaint. Press F1 in game to see blocked tiles.
5. Make the forest version from the same layout with forest tiles.

### Done when
- Units can path across the map around rocks, the map matches the reference layout, and the forest version shares it.

## RTS art style test
Area: Art · Status: In use · Tools: Python, Godot, ChatGPT
Judge a change to the RTS look on one screen that has every layer, next to the reference at the same scale. Rules: `docs/RTS_ART_RULES.md`.

### Steps
1. (Once per map type) Extract the palette: `C:/Python312/python.exe tools/python/rts_palette.py`. Check `render_captures/rts_style/reference_palette_check.png` looks like the reference.
2. Change one layer at a time: a new painted texture, a tool setting or a shape in `tools/python/make_rts_style_test.py`. Painted inputs go in `assets/source_inputs/rts/` under the names in the art rules §7; the `SHRINK` and `TARGETS` tables in the tool set how much each is shrunk and which reference colours it is matched to.
3. Regenerate: `C:/Python312/python.exe tools/python/make_rts_style_test.py`, then `Godot --path . --headless --import`.
4. Capture: `Godot --path . --script res://tests/capture_rts_style_test.gd` writes `render_captures/rts_style/style_test.png` and `style_reference.png`.
5. Or look in game: Developers Page → RTS Style Test. **T** switches test 1 / test 2, keys 1–5 toggle layers, **R** lays the reference on top, **G** shows the 32 px tiles.
6. Measure the sand against the reference (light variation at 1–2, 2–5, 5–12 and 12–30 px, and colour variety; art rules §6c) as well as looking.
7. Write the verdict (right, gaps largest first) in the art rules §6, and a decision if a rule changes.

### Done when
- Both captures were looked at, the gaps are listed, and the next change targets the largest gap.

### Ask an agent
> Run the RTS art style test pipeline with these new textures (paths …) for the sand / dunes / rock top / cliff wall / road, compare against the reference and list the remaining gaps.

## RTS unit type
Area: RTS · Status: In use · Tools: Godot
Add a new kind of unit, or change an existing one's numbers.

### Steps
1. In Godot's FileSystem, duplicate a file in `scenes/rts/units/` (for example `blue_troop.tres`) and rename it.
2. Open it in the Inspector and set name, faction, kind, health, attack, armour, range, cooldown, guard range and speed. Leave **Sprite** empty for the placeholder disc, or pick a picture.
3. To put one on a map: drag `scenes/actors/rts_unit.tscn` under the map's `Units` node, move it onto a walkable tile, and drag the `.tres` file into its **Stats** slot.
4. Run `tests/test_rts_test_map.gd` headless, then play the map from the Developers Page.

### Done when
- The unit selects, moves and fights with its new numbers, and the test still passes.

### Ask an agent
> Add an RTS unit type called X for faction Y with these numbers (…). Follow PIPELINES.md → RTS unit type, place two on `rts_test_map`, and rerun the RTS test.

## Unit or character sprite
Area: Art · Status: Planned · Tools: ChatGPT, Aseprite, Python
Make a pixel-art unit with all its facing directions and animations.

### Steps
1. Agree sprite size, pixels per metre and number of directions (the blue tank uses 8) for RTS units; record it in DECISIONS.md.
2. Generate or draw the unit; clean with `tools/python/clean_blue_tank_sprite.py`-style processing or by hand in Aseprite.
3. Keep a common canvas, foot pivot and team colours.
4. Export the sprite sheet to `assets/textures/units/`.
5. Check it next to other units at RTS zoom, in sun and shade.

### Done when
- The unit reads at game zoom, faces the right way when moving, and its team is obvious.

## Storyboard briefing panel
Area: Story · Status: Planned · Tools: ChatGPT, Krita, Godot
Illustrated story panels between missions, in the manner of Dune II's mentat briefings.

### Steps
1. Write the panel text and speaker (Studio → Story → add a story panel).
2. Generate or paint the portrait and the framed illustration; keep everything original.
3. Lay out portrait, picture and text in a Godot UI scene.
4. Link it before or after a mission.

### Done when
- The briefing plays before Mission 1 and the text fits the story in `docs/GAME_DESIGN.md`.

## Fixed-screen 2D RPG room

1. Check the untouched 960×540 master in the study's viewport against the supplied 2× preview. Keep the original file.
2. Use a layered art file for the master, cobble repair and any foreground cutout. Export the ground plate with no actor painted into it. Export a foreground cutout at the original full-canvas coordinates.
3. In Godot, trace the walkable edge in the room's collision polygon and add a separate blocker for the roots or base of the foreground object. Place its drawing point at the roots so that the commander's feet determine whether it draws in front.
4. Keep the commander's cells at 128×144 with pivot (64, 135). Export the tagged animation in seven columns and keep the walk cel spacing tied to the planted boot's travel.
5. Capture the reference position, a shrub crossing and a depth test before reviewing a new room. Use the same light and road scale, with one recognizable landmark across the transition.

[Editable art, capture commands and test](PIXEL_CANYON_STUDY.md)

## 2D Parallel-Projection Canyon — Approach 1 (Uncut) & Approach 2 (Modular Kit)
Area: Art · Status: Trying · Tools: ChatGPT, Python, Laigter, Krita, Aseprite, Godot 2D
Build a constant-scale scrolling 2D RPG canyon (960×540 with 640×360 toggle, 192-colour palette, Laigter normal maps, locked follow camera) using either a continuous uncut 2D canvas (Approach 1) or modular cliff/road/prop sheets stitched and Y-sorted in Godot 2D (Approach 2).

### Steps
1. **Prompt ChatGPT with horizon-cropped references** (`tmp/chatgpt_refs/Ref1_Camera_Projection_SeaOfStars.jpg` for parallel 3/4 camera angle + `Ref2_Style_Palette_Image9_NoHorizon.png` for material palette without vanishing point). Save uncut plates or `#3A003A`-background modular sheets into `assets/source_inputs/rpg_2d/`.
2. **Stitch, slice, quantize to 192 colours, and generate Laigter normal maps**:
   `C:/Python312/python.exe tools/python/build_rpg_2d_canyon_assets.py`
   Uses dynamic-programming minimum-error graph cuts (`dp_horizontal_seam`, `dp_vertical_seam`) for seamless canvas/road stitching, exterior perimeter flood-fill for `#3A003A` magenta cutouts without eroding interior rock crevices, and `C:\Laigter\laigter.exe --no-gui --normal -d` for normal maps.
3. **Import and build the three Godot scenes**:
   `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --import`
   `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tools/godot/build_rpg_2d_canyon_scene.gd`
   Produces `canyon_orthographic_study.tscn` (`Tab`/`M` live A/B toggle), `canyon_approach1_uncut.tscn`, and `canyon_approach2_modular.tscn`.
4. **Verify logic & Forward+ captures**:
   Run `tests/test_rpg_2d_canyon_logic.gd` headless and `tests/capture_rpg_2d_canyon.gd` windowed (`1376×768`), then inspect `render_captures/rpg_2d/a1_*.png` and `a2_*.png`.

### Done when
- Both approaches scroll smoothly with zero seams, constant hero size, clean Y-sort depth occlusion behind boulders/bushes/archways, 192-colour palette compliance, and passing headless/windowed tests.

## 3D Kit Canyon · v2 (uniform 64 texels/m, <=32-colour kit, flush rock seating)
Area: Canyon · Status: In use · Tools: Python, Blender 5.2, Godot 4.7
Build the clean, option-free 3D Kit Canyon v2 assets and verify geometry clearances and Forward+ renders.

### Steps
1. **Generate uniform-density (`64 texels/m`) seamless textures (`<= 32` colours per object)** with cyclic minimum-error seam cuts and 2-px sprite RGB edge bleed:
   `C:/Python312/python.exe tools/python/build_kit_v2_assets.py` (writes `assets/textures/kit_v2/` + `manifest.json`).
2. **Author unscaled `1:1` metric meshes (`min_y = 0.0000`, exact metric UVs from `manifest.json`)** in Blender:
   `C:/Blender/blender.exe -b --factory-startup --disable-autoexec --python tools/blender/build_kit_v2_meshes.py` (writes `assets/models/kit_v2/kit_v2_meshes.glb` + `.json`).
3. **Import and run automated headless geometry & AA audit**:
   `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --headless --editor --quit`
   `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --headless --script res://tests/test_canyon_v3_kit_v2.gd`
4. **Capture real Forward+ walk stops (`1376×768`)** with `tests/test_composition_walk.gd` on `res://scenes/maps/canyon_v3_kit_v2.tscn` and inspect `render_captures/kit_v2/KV2_*.png`.

### Done when
- All tiling textures report seam ratios `<= 1.25` and `<= 32` colours, `test_canyon_v3_kit_v2.gd` prints `PASS`, and all walk captures pass visual review.

## RTS Reusable 2 Carbon (reusable painted landmarks + 960×540 pixel kit)
Area: RTS · Status: Trying · Tools: ChatGPT, Python, Godot 4.7
Turn isolated ChatGPT top-down landmark/unit sheets (`assets/source_inputs/rts_carbon/`) into a matched `2×` Detailed Painted and `1×` (`960×540`) Pixel reusable RTS kit (`assets/textures/rts/carbon/`) and verify gameplay and Forward+ captures.

### Steps
1. Save high-resolution ChatGPT sheets in `assets/source_inputs/rts_carbon/` following `assets/source_inputs/rts_carbon/PROMPTS.md` (`rts_mission1_desert_red.webp` attached as style/angle/light reference).
2. Run `C:/Python312/python.exe tools/python/make_rts_reusable_2_carbon.py` to slice, de-fringe, build signed-delta dune overlays, render 8-facing orthographic tank hulls/turrets and infantry walk sheets, and quantize the `1×` Pixel set onto the 74-colour desert+oasis+faction palette.
3. Import and verify headless + Forward+ `1376×768` captures:
   `C:/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --editor --import --path .`
   `C:/Godot/Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/test_rts_reusable_2_carbon.gd`
   `C:/Godot/Godot_v4.7.2-stable_win64_console.exe --path . --rendering-method forward_plus --resolution 1376x768 --script res://tests/test_rts_reusable_2_carbon.gd -- --capture`

### Done when
- `test_rts_reusable_2_carbon.gd` passes with `0 failures`, `render_captures/rts_carbon/01_*`..`05_*` pass visual inspection in both HD and Pixel modes, and `builds/Balance.exe` launches the card and returns on Esc.

## Record a decision or a new term
Area: Workflow · Status: In use · Tools: Balance Studio, any agent
Keep the project's memory in the repository instead of in chat histories.

### Steps
1. **Decision**: add an entry to `docs/DECISIONS.md` (date, title, area, status, why). Or save a local note in Studio and ask an agent to move it into the file.
2. **New word**: add it to `docs/GLOSSARY.md` in plain language.
3. **Plan change**: add or tick the item in `docs/ROADMAP.md`. Studio can tick boxes directly.
4. Commit with the work it belongs to.

### Done when
- Studio shows it after **Refresh**, and any agent reading the docs knows it.

## 2D Painted Canyon · Approach 3

1. Use the transparent Blue Commander illustration for the front idle. Keep her own colours and check it first at 149 visible pixels against the original sprite at the flat-lit modular entrance.
2. Keep pose references and the canyon painting under `assets/source_inputs/rpg_2d/approach3/`. The canyon guide records the road and cliff shapes used before painting. Run `python tools/python/build_approach3_assets.py` with Pillow and NumPy to make the game textures under `assets/textures/rpg_2d/approach3/`.
3. Keep sprite cells at 160 × 168, with the drawing origin at the boot anchor (80, 160). Rows 1–3 each hold idle plus four walking poses. Row 4 holds rifle idle, two steps and recoil. Record the recoil barrel tip relative to the boot anchor in `scripts/rpg_2d/approach3_commander.gd` for both picture sizes.
4. Survey the road centre and walkable edges in `scripts/rpg_2d/canyon_approach3.gd` against the final painting. Keep traced foreground masks in the art builder. Its crop positions map into the scene, where the boulder is drawn by its base and blocked only at its foot.
5. Import with Godot, run `tests/test_canyon_approach3.gd` headless and `tests/capture_approach3.gd` windowed. Capture the modular proof with `tests/capture_approach3_proof.gd`. The standalone study controls softly lift the camera toward the gate at the upper pass.
6. Compare the four matched stops and run the recorded round trip, resize checks and lighting timing. Re-export the Windows Desktop preset after a catalog change and verify Play and Esc on the exported executable.

[Commands and matched captures](CANYON_APPROACH_3_HANDOFF.md#implementation-and-verification)

## 2D Painted Forest Fight 2 (forest-to-cave mode transition & 2.5D bat arena)
Area: RPG 2D · Status: In use · Tools: ChatGPT Images, Python (Pillow + NumPy), Godot 4.7.2, FFmpeg

1. **Generate source plates from exact aspect-matched crops**:
   - Export a clean `3:2` character-free top half of `a-buttress-light.png` (`1086×724`) so ChatGPT Image (`1536×1024`) adds the clearing cave mouth without shifting the lower forest trail.
   - Generate the `1536×1024` side-on cave chamber (left sunlit forest archway + flat low-contrast floor band across `56–92%` height), a `2×2` alien-mutant bat sheet on uniform grey, and a `3×2` HD painted Blue Commander side-profile combat sheet on uniform neutral card.
2. **Build alpha-defringed game textures and foreground cave lip**:
   `python tools/python/build_forest_fight_2_art.py <cave_patch> <cave_int> <bat_sheet> <cmd_sheet>`
   Copies inputs to `assets/source_inputs/forest_fight_2/` and writes `assets/textures/forest_fight_2/` (`forest_cave_trail.png`, `forest_cave_lip.png`, `cave_chamber_bg.png`, `cave_foreground_rim.png`, `commander_hd_combat.png` centered on boot X `180`, `alien_bat_hd.png`, and HD bolt/spark sprites).
3. **Import and run automated logic, still capture, and live clip tests**:
   - Headless + catalog check: `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/test_forest_fight_2.gd -- --catalog`
   - Forward+ `1376×768` stills: `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --path . --rendering-method forward_plus --resolution 1376x768 --script res://tests/test_forest_fight_2.gd -- --stills --catalog`
   - Uninterrupted real-time `30 fps` recording + MP4 encode: run with `-- --record-clip`, then encode `render_captures/forest_fight_2/live_frames/%05d.jpg` with `C:\ffmpeg\bin\ffmpeg.exe` into `render_captures/forest_fight_2/forest_fight_2_sequence.mp4`.
4. **Re-export `builds/Balance.exe`** after adding or updating the Developers Page card.

## 2D Painted Forest Fight 3 (unified single-mode strictly-isometric trail & Miyazaki cavern)
Area: RPG 2D · Status: In use · Tools: ChatGPT Images, Python (Pillow + NumPy), Godot 4.7.2, FFmpeg

1. **Author native PNG source plates in `assets/source_inputs/forest_fight_3/`**:
   - `forest_trail.png` (`1536×1024`) and `forest_cave.png` (`1536×1024`) locked to the same `~30°` parallel isometric projection and scale.
   - `forest_commander_sheet1.png` (`3×2` diagonal `SE`/`NE`), `forest_commander_sheet2.png` (`3×3` cardinal `E`/`S`/`N`), and `forest_bats.png` (`2×2` front-iso & dorsal `NW` flight).
2. **Build normalized 8-way atlas, hanging bat frame, and foreground arch lips**:
   `python tools/python/build_forest_fight_3_art.py`
   Writes `assets/textures/forest_fight_3/` (`iso_forest_bg.png`, `iso_forest_cave_lip.png`, `iso_cavern_bg.png`, `iso_cavern_entry_lip.png`, `commander_iso_8way.png` normalized to `256 px` idle across all 5 rows, and `bat_iso_sheet.png` including Frame 4 upside-down branch roost).
3. **Verify and capture (`1376×768` Forward+)**:
   - Headless + catalog: `C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/test_forest_fight_3.gd -- --catalog`
   - Stills + live `30 fps` MP4: run `tests/test_forest_fight_3.gd` with `-- --stills` and `-- --record-clip`, encode `render_captures/forest_fight_3/forest_fight_3_sequence.mp4` via FFmpeg, and re-export `builds/Balance.exe`.

## RTS Isometric 2— Forest Claim Carbon (modular painted 35.264° isometric RTS kit & data-driven layouts)
Area: RTS · Status: In use · Tools: ChatGPT Images, Python 3.12 (OpenCV + Pillow + NumPy), Godot 4.7.2, FFmpeg

1. **Author 10 isolated source sheets in `assets/source_inputs/rts_forest_carbon/`** (`PROMPTS.md`):
   - Attach `render_captures/forest_fight_4/forest.png` (and `cave.png` / `commander.png`) at strict `35.264°` orthographic true isometry (`±30°` axes, upper-left warm sun, zero baked drop shadows on transparent PNGs): `01_ochre_earth.png`, `02_forest_moss_turf.png`, `03_cliff_bluff_kit.png` (`3×2` raised bluffs), `04_shelf_dropoff_and_props.png` (foreground cliff rims, boulders, slabs, rail fences), `05_trees_and_undergrowth.png`, `06_orichalcum_and_landmarks.png`, and `5×2` isometric pose sheets `07`–`10` for Blue/Red squads, Commanders, and separated Tank hulls + turrets.
2. **Extract modular pieces, split trunk/crown layers, and pack 8-way unit/tank atlases**:
   `C:/Python312/python.exe tools/python/make_rts_iso_forest_carbon.py`
   Writes `assets/textures/rts/forest_carbon/` + `kit_catalog.json` (connected-component island extraction, raised-cosine seamless ground tiles, exact Porter-Duff complementary `*_trunk.png` + `*_crown.png` tree layers, eroded turret-dome pivot registration onto hull mounting rings, and 8-direction atlases with upper-left relit horizontal mirrors).
3. **Generate or hand-edit `.tres` layouts (`Layout A` & `Layout B`)**:
   `C:/Python312/python.exe tools/python/build_rts_iso_forest_layouts.py`
   Writes `scenes/rts_iso_carbon/layout_a_shelf_clearing.tres`, `layout_b_split_bluff.tres`, and launchable scenes `scenes/maps/rts_isometric_2_forest_claim_carbon*.tscn`.
4. **Verify regressions, Forward+ stills, annotated comparison plates, MP4 clip, and Windows export**:
   Run `tests/test_rts_iso_forest_carbon.gd` headless, with `-- --stills`, `-- --clip` + FFmpeg (`forest_claim_carbon_playtest.mp4`), `make_rts_iso_handoff_sheets.py`, and `--main-pack builds/Balance.exe -- --catalog`.

## RTS Reusable 3 desert kit

Area: RTS · Status: Verified in play · Tools: ChatGPT Images, Godot 4.7.2, Python 3.12 (Pillow, NumPy, OpenCV), FFmpeg

1. Keep the isolated original paintings and exact [prompts](../assets/source_inputs/rts_reusable_3/PROMPTS.md) in `assets/source_inputs/rts_reusable_3/`. The art tool crops the sheets, preserves paint detail and prepares HD and Pixel textures. It paints the faction colours on the original Carbon walk frames.
2. Run `C:/Python312/python.exe tools/python/make_rts_reusable_3.py` and import the project in Godot. Dune paintings store light and dark relief around neutral grey so Carbon can flatten their crests in both tread lanes.
3. Place or edit the oasis and crystal groups in `scenes/rts/reusable_3/`. Move or scale the piece node to carry its ground footprint with it. In the map, reshape the road with the MainRoad and RoadsideSpur grips. Run the scene again after saving the layout so the movement grid and minimap rebuild.
4. Use the [capture and export commands](RTS_REUSABLE_3.md#reproduce) to verify the map in the game window and in the Windows export.
