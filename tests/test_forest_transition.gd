extends SceneTree
## Headless end-to-end checks. Use --record with Forward+ fullscreen for
## the real-time comparison and matched handoff evidence.

const Study := preload("res://scripts/forest_transition/forest_transition.gd")
const Scene := preload("res://scenes/forest_transition/forest_transition.tscn")
const Fight := preload("res://scripts/forest_fight_4/forest_fight_4.gd")
const Bat := preload("res://scripts/forest_fight_4/forest_fight_4_bat.gd")
const OPENING := "res://scenes/ui/opening_screen.tscn"
const STUDY_PATH := "res://scenes/forest_transition/forest_transition.tscn"
const FOREST_PATH := "res://scenes/maps/rts_mission_1_forest.tscn"
const TICK := 1.0 / 60.0
const ACROSS := Vector2(0.70710678, -0.70710678)
const AIM := Vector2(2480, -480)
const RECORD_FPS := 30.0
const FRAME_DIR := "res://tmp/forest_transition/frames"

var study: Study
var failures := 0
var normal: Dictionary
var recording := false
var frames := 0
var duplicates := 0
var clip_dir := ""
var first_usec := 0
var last_image: Image
var frame_jobs: Array[int] = []


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	recording = "--record" in OS.get_cmdline_user_args()
	if recording:
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
		root.content_scale_size = Vector2i(1920, 1080)
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		var pixels := root.get_texture().get_size()
		if root.mode not in [Window.MODE_FULLSCREEN, Window.MODE_EXCLUSIVE_FULLSCREEN] or pixels != Vector2(1920, 1080):
			push_error("Use a real 1920×1080 fullscreen viewport. Got mode %s and %s pixels." % [root.mode, pixels])
			quit(1)
			return
		check(RenderingServer.get_current_rendering_method() == "forward_plus", "Forward+ capture")
	var direct := load(FOREST_PATH).instantiate() as RtsMissionBattlefield
	direct.process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(direct)
	await process_frame
	normal = _snapshot(direct)
	direct.free()
	await _launch_from_catalog()
	if not is_instance_valid(study):
		quit(1)
		return

	await _full_route()
	await _menu()
	for choice in Study.Variant.size():
		await _replay(choice)
		if choice < Study.Variant.CAMERA:
			await _menu()
	await _escape()
	print("Forest transitions %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(int(failures > 0))


func _launch_from_catalog() -> void:
	change_scene_to_file(OPENING)
	await scene_changed
	current_scene.get_node("%DevelopersPage").pressed.emit()
	var catalog := current_scene.get_node("%Catalog")
	for section in catalog.get_children():
		for card in section.get_children():
			if card.get_meta("catalog_key", "") != STUDY_PATH:
				continue
			for button in card.find_children("*", "Button", true, false):
				if button.text == "Play":
					button.pressed.emit()
					await scene_changed
					study = current_scene as Study
					check(study != null and study.stage == Study.Stage.MENU, "the Play card opens the chooser")
					return
	check(false, "study Play card found")


func _full_route() -> void:
	study.get_node("%FullRoute").pressed.emit()
	await process_frame
	study.set_physics_process(false)
	check(study.rpg.commander.position == Fight.Layout.SPAWN, "full route starts outdoors")
	check(study.rpg.bats_killed == 0 and study.rpg._passage_gate.collision_layer != 0, "the living bats keep the gate closed")
	await physics_frame
	var gate_hit := study.rpg._cast_wall(Vector2(2299, -208), Vector2(2299, -252))
	check(gate_hit.get("collider") == study.rpg._passage_gate, "the closed passage physically blocks the opening")
	await _walk_to(Vector2(1289, 140))
	await _walk_to(Vector2(1760, 54))
	check(study.rpg._encounter_started and study.rpg.bats.size() == 3, "crossed the original doorway into the real encounter")
	var positions: Dictionary[Bat, Vector2] = {}
	for i in range(840):
		await physics_frame
		var best: Bat
		var score := INF
		for bat in study.rpg.bats:
			if not bat.alive:
				continue
			var distance := study.rpg.gun_pivot.distance_to(bat.body_center())
			if distance + (0.0 if bat.hittable() else 340.0) < score:
				best = bat
				score = distance + (0.0 if bat.hittable() else 340.0)
		if best == null:
			break
		var body := best.body_center()
		var seen: Vector2 = positions.get(best, body)
		var lead := (body - seen) / TICK
		var pivot := study.rpg.gun_pivot
		var arrival := maxf(0.0, (Fight.GROUND * (body - pivot)).length() - Fight.RIFLE_REACH) / Fight.BOLT_SPEED
		var aim := body + lead * arrival
		var clear := study.rpg._cast_wall(pivot + Fight.SHOT_HEIGHT, aim + Fight.SHOT_HEIGHT).is_empty()
		for bat in study.rpg.bats:
			positions[bat] = bat.body_center()
		study.step_cave(Vector2(0, 0.63 * sin(i * TICK * 2.6)), aim, best.hittable() and clear, TICK)
	check(study.rpg.bats_killed == 3 and study.rpg._passage_gate.collision_layer == 0, "three live kills open the photographed passage")
	var last_kill := study.rpg.commander.position
	await _drive(Vector2.ZERO, 40)
	check(study.stage == Study.Stage.CAVE and study.crossings == 0 and study.rpg.commander.position == last_kill,
		"standing still after the last kill does not launch")
	await _walk_to(Vector2(2070, -81))
	await _walk_to(Fight.Layout.PASSAGE_REPLAY)
	await _cross()
	await _wait_stage(Study.Stage.LIVE)
	await _first_order()
	print("Full Fight 4 route, live kills and first Forest order checked")


func _replay(choice: Study.Variant) -> void:
	study.selector.select(choice)
	study.get_node("%Replay").pressed.emit()
	await process_frame
	study.set_physics_process(false)
	check(study.variant == choice and study.rpg.commander.position == Fight.Layout.PASSAGE_REPLAY
		and study.rpg.bats_killed == 3, "replay uses the chosen variant at the cleared passage")
	if recording:
		await RenderingServer.frame_post_draw
		_begin_record(choice)
		await _drive(Vector2.ZERO, 28)
	else:
		await _drive(ACROSS, 9)
		await _drive(-ACROSS, 10)
		check(study.stage == Study.Stage.CAVE and study.crossings == 0, "approach and back away without launching")
		await _walk_to(Fight.Layout.PASSAGE_REPLAY)

	# Hold fire across the threshold while playing the scripted walk.
	_mouse(MOUSE_BUTTON_LEFT, true, Vector2(452, 302))
	_key(KEY_D, true)
	await _cross(true)
	if choice == Study.Variant.BRIEFING:
		await _wait_stage(Study.Stage.BRIEFING)
		await _pause(0.21)
		check(not study._briefing_armed and study.mission.process_mode == Node.PROCESS_MODE_DISABLED,
			"held RPG click cannot dismiss the briefing")
		_mouse(MOUSE_BUTTON_LEFT, false, Vector2(452, 302))
		_key(KEY_D, false)
		await _pause(1.85 if recording else 0.08)
		check(study.stage == Study.Stage.BRIEFING and study._briefing_armed, "briefing waits for a fresh press")
		if recording:
			_key(KEY_ENTER, true)
			_key(KEY_ENTER, false)
		else:
			_mouse(MOUSE_BUTTON_LEFT, true, Vector2(452, 302))
			await _wait_stage(Study.Stage.RELEASE)
			check(study.mission.selection.is_empty(), "briefing click has not selected or ordered a unit")
			_mouse(MOUSE_BUTTON_LEFT, false, Vector2(452, 302))
	else:
		if choice in [Study.Variant.FOLLOW, Study.Variant.CAMERA]:
			if recording:
				_mouse(MOUSE_BUTTON_LEFT, false, Vector2(452, 302))
				_key(KEY_D, false)
			await _verify_centered_walk(choice == Study.Variant.CAMERA)
		if recording:
			_mouse(MOUSE_BUTTON_LEFT, false, Vector2(452, 302))
			_key(KEY_D, false)
		else:
			await _wait_stage(Study.Stage.RELEASE)
			check(study.mission.process_mode == Node.PROCESS_MODE_DISABLED, "held fire keeps RTS input gated")
			_mouse(MOUSE_BUTTON_LEFT, false, Vector2(452, 302))
			await _pause(0.10)
			check(study.stage == Study.Stage.RELEASE, "held movement still keeps RTS input gated")
			_key(KEY_D, false)
	await _wait_stage(Study.Stage.LIVE)
	await _first_order()
	if recording:
		await _pause(0.65)
		_end_record(choice)
		await _verify_minimap()
	print("Replay %s checked" % choice)


func _verify_centered_walk(camera_only: bool) -> void:
	var exit_stage := Study.Stage.IRIS_OUT if camera_only else Study.Stage.SHADOW
	await _wait_stage(exit_stage)
	var cave_zoom := study.rpg.camera.zoom
	var fixed_zoom := cave_zoom == Vector2.ONE
	var reached_black := false
	var cave_stayed_visible := true
	while study.stage == exit_stage:
		fixed_zoom = fixed_zoom and study.rpg.camera.zoom == cave_zoom
		if camera_only:
			reached_black = reached_black or is_equal_approx(study._iris_material.get_shader_parameter("darkness"), 1.0)
			cave_stayed_visible = cave_stayed_visible and study.cave_frame.visible and not study.mission.visible
		await process_frame
	check(fixed_zoom, "centering in the cave preserves the RPG zoom")
	await _wait_stage(Study.Stage.WALK)
	var cave_boot := study.rpg.commander.get_global_transform_with_canvas().origin / Vector2(study.cave_view.size)
	check(cave_boot.distance_to(Study.FOLLOW_BOOT) < 0.015, "the cave pan centers the Commander before going outside")
	if camera_only:
		check(reached_black and cave_stayed_visible and not study.cave_frame.visible
			and not study._iris_material.get_shader_parameter("closing"), "the scene changes at full black before the fade-in")
	var max_offset := 0.0
	var passed_ferns := false
	var native_art := true
	var reveal_zoom := study.mission.camera.zoom.x
	for tick in 720:
		if study.stage != Study.Stage.WALK:
			break
		var commander := study.field_commander
		var anchor: Vector2 = commander.global_position + Vector2(0, 6) + commander._draw_origin()
		var viewport_pos := study.mission.get_canvas_transform() * anchor
		max_offset = maxf(max_offset, absf(viewport_pos.x / root.get_visible_rect().size.x - 0.5))
		passed_ferns = passed_ferns or Rect2(94, 537, 66, 45).has_point(commander.position)
		native_art = native_art and study._costume == null and commander.self_modulate.a == 1.0
		await process_frame
	if camera_only:
		check(native_art, "Follow the Camera uses the fully visible RTS unit throughout the walk")
		check(reveal_zoom > study.mission.camera.zoom.x, "the outdoor camera pulls back to normal Command zoom")
	check(study.stage == Study.Stage.SETTLE and passed_ferns, "the actual Commander walks through the west forest gap before settling")
	check(max_offset < 0.015, "the Commander stays horizontally centered until arrival (%f viewport widths)" % max_offset)


func _snapshot(map: RtsMissionBattlefield) -> Dictionary:
	var forces: Dictionary = {}
	for unit in map.get_living_units():
		forces[unit.name] = [unit.position, unit.health, unit.team]
	return {"forces": forces, "center": map.camera.position, "zoom": map.camera.zoom,
		"hold": map.hold_seconds_left, "owner": map.hold_owner, "close": map.close_zoom, "red": map.red_ai_active}


func _first_order() -> void:
	var commander := study.field_commander
	check(study.stage == Study.Stage.LIVE and study.crossings == 1, "control released for exactly one crossing")
	check(study.mission.scene_file_path == FOREST_PATH and _snapshot(study.mission) == normal,
		"handoff matches the original Forest camera, forces, timer and Commander position")
	check(study.mission.selection.is_empty() and commander.order == RtsCarbonUnit.Order.NONE, "no RPG input leaks into the RTS")
	var screen := study.mission.get_canvas_transform()
	var at := screen * commander.position
	_mouse(MOUSE_BUTTON_LEFT, true, at)
	_mouse(MOUSE_BUTTON_LEFT, false, at)
	check(study.mission.selection == [commander], "fresh click selects the original Blue Commander")
	var target := Vector2(596, 562)
	_mouse(MOUSE_BUTTON_RIGHT, true, screen * target)
	_mouse(MOUSE_BUTTON_RIGHT, false, screen * target)
	check(commander.order == RtsCarbonUnit.Order.MOVE, "first deliberate order moves the Commander")
	var before := commander.position
	await _pause(0.16)
	check(before.distance_to(commander.position) > 3.0, "the Commander starts carrying out her first order")
	if not recording and DisplayServer.get_name() != "headless":
		await _verify_minimap()


func _verify_minimap() -> void:
	await RenderingServer.frame_post_draw
	var pan_before := study.mission.camera.position
	var minimap := study.mission.hud.minimap_screen_point(Vector2(1040, 400))
	_mouse(MOUSE_BUTTON_LEFT, true, minimap)
	_mouse(MOUSE_BUTTON_LEFT, false, minimap)
	check(pan_before.distance_to(study.mission.camera.position) > 60.0, "first minimap click pans the real camera")


func _cross(fire := false) -> void:
	for tick in range(60):
		await physics_frame
		study.step_cave(ACROSS, AIM, fire, TICK)
		if study.stage != Study.Stage.CAVE:
			break
	check(study.crossings == 1 and study.rpg.commander.position.y < -237.0, "held diagonal crosses the marked opening")
	check(study.mission.process_mode == Node.PROCESS_MODE_DISABLED, "opponent, combat and objective wait during presentation")
	study.set_physics_process(true)


func _drive(direction: Vector2, ticks: int) -> void:
	for i in ticks:
		await physics_frame
		study.step_cave(direction, AIM, false, TICK)


func _walk_to(target: Vector2) -> void:
	for i in range(430):
		await physics_frame
		var difference := target - study.rpg.commander.position
		if difference.length() < 4.0:
			return
		study.step_cave(difference.normalized(), AIM, false, TICK)
	check(false, "walk reached %s from %s" % [target, study.rpg.commander.position])


func _wait_stage(wanted: Study.Stage) -> void:
	for i in range(750):
		if study.stage == wanted:
			return
		await process_frame
	check(false, "reached stage %s, actual %s" % [wanted, study.stage])


func _pause(seconds: float) -> void:
	await create_timer(seconds).timeout


func _menu() -> void:
	_key(KEY_F5, true)
	_key(KEY_F5, false)
	await process_frame
	check(study.stage == Study.Stage.MENU and study.mission == null, "F5 returns to the comparison chooser and clears the last run")


func _escape() -> void:
	_key(KEY_ESCAPE, true)
	_key(KEY_ESCAPE, false)
	await scene_changed
	check(current_scene.scene_file_path == OPENING and current_scene.get_node("%Library").visible, "Esc returns to Developers Page")


func _key(code: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = pressed
	root.push_input(event, true)


func _mouse(button: MouseButton, pressed: bool, point: Vector2) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = button
	event.pressed = pressed
	event.position = point
	event.global_position = point
	root.push_input(event, true)


func _begin_record(choice: int) -> void:
	clip_dir = "%s/%d" % [FRAME_DIR, choice]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(clip_dir))
	frames = 0
	duplicates = 0
	last_image = null
	first_usec = Time.get_ticks_usec()
	RenderingServer.frame_post_draw.connect(_record)


func _end_record(choice: int) -> void:
	RenderingServer.frame_post_draw.disconnect(_record)
	for job in frame_jobs:
		WorkerThreadPool.wait_for_task_completion(job)
	frame_jobs.clear()
	print("CLIP %d frames=%d duplicates=%d" % [choice, frames, duplicates])


func _record() -> void:
	var slot := floori((Time.get_ticks_usec() - first_usec) * RECORD_FPS / 1000000.0)
	if slot < frames:
		return
	var pixels := root.get_texture().get_image()
	if frames < slot:
		frame_jobs.append(WorkerThreadPool.add_task(_write.bind(last_image if last_image != null else pixels, clip_dir, frames, slot)))
		duplicates += slot - frames
	frame_jobs.append(WorkerThreadPool.add_task(_write.bind(pixels, clip_dir, slot, slot + 1)))
	frames = slot + 1
	last_image = pixels


func _write(pixels: Image, directory: String, start: int, end: int) -> void:
	var jpeg := pixels.save_jpg_to_buffer(0.94)
	for id in range(start, end):
		var file := FileAccess.open("%s/%05d.jpg" % [directory, id], FileAccess.WRITE)
		if file != null:
			file.store_buffer(jpeg)


func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error("Forest transition: " + message)
