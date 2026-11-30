# Forest to The First Claim — Transition Study

Open **Developers Page → RPG Forest builds → Forest to The First Claim — Transition Study → Play**. Choose a transition and select **Replay from cave entrance** to start a few steps from the marked passage. Walk up and right with **W+D** or the arrow keys. Press **F5** to compare again and **Esc** to return to the Developers Page.

**Play the full route from the forest** starts at the regular Fight 4 spawn. Go through the original doorway and defeat the three bats. The marked passage in the far wall opens after the third kill. Walk through it to start the selected transition.

| Variant | What to watch |
| --- | --- |
| Left-to-right wipe | Both pictures blend through a broad band of blur and subtle colour overlap. The edge moves across in 1.12 seconds. |
| Clock wipe | The same blurred colour blend sweeps clockwise from twelve o’clock over 2.30 seconds. |
| Black mission briefing | The cave fades to black. Take time to read, then press Enter or click once to begin. |
| Follow the Commander | The RPG camera pans to center her at its usual scale. She emerges through the woodland exit, where the camera starts moving toward the RTS view. |
| Follow the Camera | A soft [iris](GLOSSARY.md#iris) closes from the edges to black. The forest fades in with the normal RTS Commander already walking through the trees as the camera pulls back. |

The woodland exit uses a passage cutout from Fight 4’s forest painting with the Forest kit’s live grass and trees. In Follow the Commander, a shaded dissolve carries her close RPG art into this exterior approach and gradually reveals her normal unit art. In Follow the Camera, the switch happens at full black. Her normal RTS unit art is visible from the first forest frame that fades in. Both walks use the same path and arrive at the same formation. The transition choice stays open for the owner.

## Shared handoff

Each variant uses the original `scenes/maps/rts_mission_1_forest.tscn` and its modular forest kit. The mission is drawn while the units, combat and objective are held. RPG movement and mouse buttons must be released before control passes to the mission. The Commander arrives at her normal starting position and is ready to select. The opening forces, Command framing and hold timer match a direct launch. The direct Forest card still opens with its usual selection.

The follow walk passes the real `GroundDecals/FernsWest` on the west side of the headquarters, then turns around the north of the base and stops at `YSortWorld/BlueCommander`’s authored position. Her feet stay at the same screen position during the outdoor walk. Once she reaches the formation, the camera glides into Command framing and the HUD returns.

## Evidence

The fullscreen Forward+ comparison was recorded live at 1920 × 1080 and 30 fps. It shows every variant from the same replay point through the first successful RTS order, including the two full woodland walks. [Five transitions](../render_captures/forest_transition/five_transitions.mp4) · [Previous four-transition comparison](../render_captures/forest_transition/four_transitions.mp4)

The full route was driven from the outdoor spawn through the existing fight, with three live kills and a selection and move order in Forest. The checks also covered the closed gate before the fight, stopping after the last kill, approaching and backing away, one launch per crossing, held movement and fire, fresh Enter and click on the briefing, first minimap pan, F5 replays and Esc. The original Fight 4, Desert and Forest mission tests passed.

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
& $godot --path . --headless --fixed-fps 60 --script res://tests/test_forest_transition.gd
& $godot --path . --rendering-method forward_plus --fullscreen --max-fps 60 --script res://tests/test_forest_transition.gd -- --record
& $godot --headless --path . --export-release 'Windows Desktop' 'builds/Balance.exe'
& $godot --headless --main-pack builds/Balance.exe --fixed-fps 60 --script res://tests/test_forest_transition.gd
```

The recorder writes one numbered JPEG sequence per variant to `tmp/forest_transition/frames/` and prints the exact frame counts. Encode each sequence at 30 fps and join them in variant order.
