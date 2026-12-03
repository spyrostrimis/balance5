# 2D Painted Forest Fight 4

Open **Developers Page → RPG Forest builds → 2D Painted Forest Fight 4 → Play** from Godot or `builds/Balance.exe`. Move with WASD or the arrow keys. Aim with the mouse and click or hold the left button to fire. Press R to restart, P to switch the background plates (A/B below) and Esc to return to the Developers Page.

The trail and cave share one [isometric view](GLOSSARY.md#isometric-projection), walking surface, and Commander. The forest opening uses the owner's painting as its composition reference. The widescreen view keeps the cliff and mist under the path and introduces a conspicuous cave mouth in the upper right. That opening pulls the eye farther right than the reference's tighter composition.

The three bats circle, cue their dive and break away from contact with an armour spark. Their shadows mark the ground below them. One hit to the visible body brings a bat down during a low pass. Rock stops shots. After the third kill the player can walk back outside.

The separate **Forest to The First Claim** Play card opens the far cave passage after the fight and lets you compare five ways into Blue’s Forest mission. [Transition study](FOREST_TRANSITION_STUDY.md)

## Forward+ evidence

| Standing measurement | Crown to soles | Share of frame |
| --- | ---: | ---: |
| Near forest | 130 px | 16.93% |
| Far forest | 130 px | 16.93% |
| Cave | 130 px | 16.93% |

The three measurements use the east-facing standing pose at 1376 × 768. The test compares consecutive captures with and without the body drawing to isolate the crown and soles. The cave uses the same zoom as the opening. The evidence folder contains the [matched forest comparison](../render_captures/forest_fight_4/forest_vs_reference.png), [doorway overlap](../render_captures/forest_fight_4/doorway.png), [cave still](../render_captures/forest_fight_4/cave.png) and [uninterrupted clip](../render_captures/forest_fight_4/forest_fight_4.mp4). The clip runs 8.67 seconds at 30 fps and shows the diagonal shot outside, the matching shot inside and the three kills while strafing.

## Checks and reproduction

The November 29 collision pass gives the Commander a [foot collider](GLOSSARY.md#collision), a rounded shape wide enough for her stance. The path edges follow the painted floor beside the east fence, the tall boulder, the southwest drop and the cave ledge. The small trail stone blocks boots. The same four approaches were captured before and after at matching camera positions. [Collision comparison](../render_captures/forest_fight_4/collision/comparison.png)

The Fight 4 suite verifies equal ground travel per tick, eight principal firing directions and two angles between them, continuity across pose changes, reversible doorway movement while firing, WASD and arrow input, the fence, lip and boulder passing in front, solid cliff and wall boundaries, a boulder stopping a shot, a clean miss, harmless bat contact, three one-shot kills, restart and catalog Play/Esc. The standalone Forest Walk, Forest Fight, Forest Fight 2, Approach 3 and RTS test-map suites passed. Fight 4's gameplay and catalog checks also ran from the embedded Windows export.

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
& $godot --path . --headless --fixed-fps 60 --script res://tests/test_forest_fight_4.gd
& $godot --path . --max-fps 60 --script res://tests/test_forest_fight_4.gd -- --stills
& $godot --path . --max-fps 60 --script res://tests/capture_forest_fight_4.gd
& $godot --headless --path . --export-release 'Windows Desktop' 'builds/Balance.exe'
& $godot --headless --main-pack builds/Balance.exe --fixed-fps 60 --script res://tests/test_forest_fight_4.gd
```

The recording harness writes numbered images under `tmp/forest_fight_4/clip/` and prints its frame count. Encode that many frames from the latest run at 30 fps. G toggles the development grid. F2 toggles the blockout. Both are hidden in the playable views and evidence.

## Sharper backgrounds for larger windows (plate A/B)

Fight 4 is laid out for a 1376 × 768 view, and Godot [stretches](GLOSSARY.md#texture-pixels-per-world-pixel) it to the window. At 1280 × 720 it is shrunk to 0.93×. At 1706 × 960 it is enlarged 1.24×, and full screen at 1920 × 1080 enlarges it 1.40×. Enlarging is what made the forest and cave look soft. The original plates were shrunk to 0.825 of the ImageGen paintings, so they had no extra pixels to show.

**AI upscale sharp** is the default since the owner chose it on 2026-12-03 (it replaced Full size sharp, chosen earlier that day). P cycles five plate sets. The game shows the name briefly in the top left.

| Set | Files | What it is |
| --- | --- | --- |
| **Original** | `forest.webp`, `cave.webp` | The plates as before: the paintings shrunk to 0.825, drawn 1:1. |
| **Full size** | `*_full.webp` | The paintings' own pixels (1.21× larger), drawn at 0.825, so the extra detail reaches the screen in larger windows. |
| **Full size sharp** | `*_full_sharp.webp` | Full size plus a light [unsharp mask](GLOSSARY.md#unsharp-mask) (radius 1.1 px, 70%, as on the RTS 3x Sharp skins). |
| **AI upscale** | `*_ai.webp` | The paintings enlarged 2× by [AI upscaling](GLOSSARY.md#ai-upscaling) (Upscayl, Real-ESRGAN *remacri* model), stored at 1.5 pixels per design pixel and drawn at 1/1.5. Enough real pixels for full screen at 1920 × 1080. |
| **AI upscale sharp** | `*_ai_sharp.webp` | AI upscale plus the same light unsharp mask. |

The layout, collision, props and Commander are unchanged; the suite checks that every set covers exactly the same area. `--plates=1` or `--plates=2` after `--` starts on a set.

**Measured (2026-12-03, Forward+).** Fine-detail sharpness (Laplacian variance) at the forest start, the doorway and the cave chamber, for Original → Full size → Full size sharp:

| Window | Forest | Doorway | Cave |
| --- | --- | --- | --- |
| 1280 × 720 | 1100 → 1397 → 2873 | 703 → 874 → 1780 | 477 → 593 → 1213 |
| 1706 × 960 | 490 → 622 → 1304 | 307 → 381 → 794 | 215 → 269 → 557 |
| 1920 × 1080 | 348 → 439 → 927 | 218 → 269 → 563 | 154 → 192 → 398 |

Full size is about 25% sharper everywhere. Sharpening roughly doubles that again, and at 1706 × 960 it is sharper than the original at 1280 × 720: 1304 against 1100 at the forest start. Full screen still has less real detail than the window sizes, because the paintings only hold 1.21 pixels per design pixel.

**AI upscale (same day).** Four Upscayl models were tried on the forest and cave. UltraSharp added a crosshatch pattern in dark foliage. Digital Art flattened texture into flat colour, and High Fidelity was soft. **Remacri** stayed crisp and true to the painting. Remacri's result, shrunk back, lines up with the original within 0.03 px, so the traced path and collision still fit. Sharpness at the same spots, Full size sharp → AI upscale → AI upscale sharp:

| Window | Forest | Doorway | Cave |
| --- | --- | --- | --- |
| 1280 × 720 | 2873 → 2280 → 4521 | 1780 → 1353 → 2651 | 1213 → 969 → 1931 |
| 1706 × 960 | 1304 → 1047 → 2142 | 794 → 609 → 1234 | 557 → 449 → 919 |
| 1920 × 1080 | 927 → 734 → 1516 | 563 → 427 → 870 | 398 → 317 → 652 |

AI upscale sharp at full screen beats Full size sharp at 1706 × 960. Crops (`compare_ai_*.png`) show cleaner leaf and stone edges without halos. The plain AI set has cleaner edges than Full size sharp but less contrast. The extension paintings at the far edges stay at their own resolution, which is hidden in fog. The 2× results are cached in `assets/source_inputs/forest_fight_4/upscaled/`, so the build runs without Upscayl. Where they are missing, it runs `C:/Upscayl/resources/bin/upscayl-bin.exe`. The Commander's sheet is always shrunk on screen and needs nothing.

Rebuild with `C:/Python312/python.exe tools/python/build_forest_fight_4_art.py` (it also rewrites the original plates, unchanged pixel for pixel). Capture the A/B with `& $godot --path . --script res://tests/capture_forest_fight_4_plates.gd`. It writes `render_captures/forest_fight_4/plates/<window>_<spot>_<set>.png` at 1706 × 960, 1280 × 720 and full screen. Under stretch this Godot build returns a viewport image larger than the window, so the capture renders at the window's own size and applies the stretch through the camera, which gives the same picture. Matched crops are in `compare_*.png`.

## Art

The current environment and Commander art use the built-in ImageGen tool. The forest and cave keep their original landmarks where the path was traced, with registered paintings beyond the edges for camera travel. The tree, fence, cave lip and boulder use cutouts from their ground paintings. The Commander uses five painted poses mirrored to eight directions, with a separately pivoting rifle so the flash and bolt follow the pointer between poses. The bat wing cycle, rifle cutout and effects use Fight 2 art. [Source paintings and final prompts](../assets/source_inputs/forest_fight_4/IMAGEGEN_PROMPTS.md)

A separate local Fight 3 appeared during the work. Its staged entrance and poses with the rifle already painted into them were reviewed. Fight 4 uses its own connected floor and independently aimed rifle. The Windows delivery was exported from the Fight 4 commit with the released Forest Walk, Fight and Fight 2 cards.
