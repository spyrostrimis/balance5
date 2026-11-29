# Forest to The First Claim — Transition Study

Open **Developers Page → RPG Forest builds → Forest to The First Claim — Transition Study → Play**. Choose a transition and select **Replay from cave entrance** to start a few steps from the marked passage. Walk up and right with **W+D** or the arrow keys. Press **F5** to compare again and **Esc** to return to the Developers Page.

**Play the full route from the forest** starts at the regular Fight 4 spawn. Go through the original doorway and defeat the three bats. The marked passage in the far wall opens after the third kill. Walk through it to start the selected transition.

| Variant | What to watch |
| --- | --- |
| Left-to-right wipe | The Forest battlefield appears on the left as a softened vertical edge travels across the cave in one second. |
| Clock wipe | The same views and timing. The reveal starts at twelve o’clock and sweeps clockwise. |
| Black mission briefing | The cave fades to black. Take time to read, then press Enter or click once to begin. |
| Follow the Commander | She steps into the cave shadow and emerges on Forest’s actual MainRoad. The camera follows her past BaseDriveway and around the waiting squad, then settles in normal Command view before the HUD appears. |

The follow version gives the strongest feeling of accompanying the same woman. The shadow covers the change of location and her boots pick up at the same screen position. The near view uses Fight 4’s painted costume on the actual RTS Commander, then reveals her normal unit art as the camera pulls back and the apparent view steepens. That version includes a short shadow cut between the two maps. The transition choice stays open for the owner.

## Shared handoff

Each variant uses the original `scenes/maps/rts_mission_1_forest.tscn` and its modular forest kit. The mission is drawn while the units, combat and objective are held. RPG movement and mouse buttons must be released before control passes to the mission. The Commander arrives at her normal starting position and is ready to select. The opening forces, Command framing and hold timer match a direct launch. The direct Forest card still opens with its usual selection.

The follow walk joins MainRoad at the southwest approach, passes the point where BaseDriveway branches, skirts the squad to its east and stops at `YSortWorld/BlueCommander`’s authored position. Her own movement and cell claims run along that route. Control returns after she settles into the formation.

## Evidence

The fullscreen Forward+ comparison was recorded live at 1920 × 1080 and 30 fps. It shows every variant from the same replay point through the first successful RTS order. The follow clip includes her entire road walk. [Four-transition comparison](../render_captures/forest_transition/four_transitions.mp4)

The full route was driven from the outdoor spawn through the existing fight, with three live kills and a selection and move order in Forest. The checks also covered the closed gate before the fight, stopping after the last kill, approaching and backing away, one launch per crossing, held movement and fire, fresh Enter and click on the briefing, first minimap pan, F5 replays and Esc. The original Fight 4, Desert and Forest mission tests passed.

```powershell
$godot = 'C:/Godot/Godot_v4.7.2-stable_win64_console.exe'
& $godot --path . --headless --fixed-fps 60 --script res://tests/test_forest_transition.gd
& $godot --path . --rendering-method forward_plus --fullscreen --max-fps 60 --script res://tests/test_forest_transition.gd -- --record
& $godot --headless --path . --export-release 'Windows Desktop' 'builds/Balance.exe'
& $godot --headless --main-pack builds/Balance.exe --fixed-fps 60 --script res://tests/test_forest_transition.gd
```

The recorder writes one numbered JPEG sequence per variant to `tmp/forest_transition/frames/` and prints the exact frame counts. Encode each sequence at 30 fps and join them in variant order.
