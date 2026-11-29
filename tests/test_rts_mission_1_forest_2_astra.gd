extends "res://tests/test_rts_mission_1_forest.gd"
## Pass -- --capture in fullscreen Forward+ for the opening, terrain and matched Forest comparison.

const ASTRA := "res://scenes/maps/rts_mission_1_forest_2_astra.tscn"
const STILLS := "res://render_captures/rts_mission_1_forest_2_astra/"
const WEST_RING := Vector2(592, 464)
const EAST_RING := Vector2(816, 464)
const QUARRY := Vector2(1168, 720)
const NORTH_GLADE := Vector2(1040, 144)


func _run() -> void:
	create_timer(100).timeout.connect(func() -> void: quit(1))
	await _verify_catalog_and_esc([ASTRA])
	var map := await _load_map(ASTRA) as RtsMissionBattlefield
	var blue := map.get_node("YSortWorld/BlueTank") as RtsCarbonUnit
	var red := map.get_node("YSortWorld/RedTank") as RtsCarbonUnit
	var squad := map.get_node("YSortWorld/BlueSquad1") as RtsCarbonUnit
	var desert := (load(DESERT_PATH) as PackedScene).instantiate()
	for unit in map.get_living_units():
		var original := desert.get_node_or_null("YSortWorld/" + str(unit.name)) as RtsCarbonUnit
		_check(original != null, "Desert roster includes " + str(unit.name))
		if original != null:
			for property in ["sprite_key", "portrait_key", "team", "role", "max_health", "attack_damage",
					"armour", "attack_range_cells", "guard_range_cells", "attack_cooldown", "speed_px", "turn_rate"]:
				if unit.get(property) != original.get(property):
					_check(false, "%s matches Desert %s" % [unit.name, property])
		_check(map.grid.is_walkable(map.grid.cell_of(unit.position)), "%s starts on open ground" % unit.name)
	_check(map.get_living_units().size() == 10, "Both armies have a commander and four troops")
	_check(squad._tex_main.resource_path == desert.detailed_art_directory + "/blue_soldier_hd.png",
			"Command view loads the Desert soldiers")
	_check(blue.material != null and red.material == blue.material, "Both armies use the stronger field colours")
	map.apply_visual_mode(true)
	_check(squad._tex_main.resource_path == desert.detailed_art_directory + "/blue_soldier_pixel.png"
			and map._sand_px.resource_path.begins_with("res://assets/textures/rts/forest_astra/"), "Pixel uses Desert soldiers and forest grass")
	map.apply_visual_mode(false)
	desert.free()

	var river := map.get_node("GroundDecals/River") as RtsKitRiver
	for point in river.course().points:
		if _in_world(point):
			_check(not map.grid.is_walkable(map.grid.cell_of(point)), "Water blocks at %s" % point)
	_check(_corridor(map.grid, [blue.position, WEST_RING], 4), "Four-cell approach from Blue")
	_check(_corridor(map.grid, [red.position, EAST_RING], 4), "Four-cell approach from Red")
	_check(_corridor(map.grid, [EAST_RING, QUARRY], 3, 2.5), "Tank lane into southeast gravel")
	_check(_corridor(map.grid, [red.position, NORTH_GLADE], 3, 2.5), "Tank lane into northeast glade")

	if "--capture" in OS.get_cmdline_user_args():
		await _save_still("01_command", STILLS)
		await _overview(map, "02_battlefield")
		map.apply_visual_mode(true)
		await _save_still("02_pixel", STILLS)
		map.apply_visual_mode(false)
		map.focus_view(1)
		await _save_still("03_river", STILLS)
		map.focus_view(5)
		await _save_still("04_gravel", STILLS)
		map.focus_view(6)
		await _save_still("05_east_road", STILLS)

	_check(_drive(map, blue, [WEST_RING]), "Blue drives from HQ into the claim area")
	_check(_drive(map, red, [EAST_RING]), "Red drives from the east into the claim area")
	_advance_sim(map, 1)
	_check(map.hud.hold_state.contains("Contested"), "The two tanks contest the rock")
	if "--capture" in OS.get_cmdline_user_args():
		map.set_camera_focus(Vector2(704, 448))
		await _save_still("06_contested", STILLS)
	_check(_drive(map, red, [QUARRY], 24.0), "Red tank reaches the gravel field")
	_advance_sim(map, 31)
	_check(map.match_finished and map.hud.hold_state.contains("Victory"), "Blue wins the uncontested hold")
	map.reset_encounter()
	await process_frame
	_check(map.get_living_units().size() == 10 and not map.match_finished, "Retry restores both armies")
	for unit in map.get_living_units():
		if unit.team == RtsCarbonUnit.Team.RED and unit.role == RtsCarbonUnit.Role.SQUAD:
			_check(_drive(map, unit, [NORTH_GLADE], 20.0), "Red infantry reaches the northeast glade")
			break
	map.reset_encounter()
	await process_frame
	seed(52)
	map._on_hud_toggle("ai")
	_advance_sim(map, 75.0, 1.0 / 30.0)
	_check(map.match_finished and map.get_living_units().size() < 10,
			"Red attacks and the live opening reaches a combat result")
	map.reset_encounter()
	await process_frame
	# The normal Blue guards defend automatically. Hold their fire to isolate Red's capture route.
	for unit in map.get_living_units():
		if unit.team == RtsCarbonUnit.Team.BLUE:
			unit.peaceful = true
	seed(52)
	_advance_sim(map, 75.0, 1.0 / 30.0)
	_check(map.match_finished and map.hud.hold_state.contains("Red Claimed Rock"),
			"Red AI wins the hold when Blue gives up the clearing")
	map.queue_free()
	await process_frame
	if "--capture" in OS.get_cmdline_user_args():
		var first := await _load_map(SCENE_PATH) as RtsMissionBattlefield
		first.set_camera_focus(Vector2(523, 490))
		await _save_still("before_command", STILLS)
		await _overview(first, "before_battlefield")
		first.queue_free()
		await process_frame
	if _failures.is_empty():
		print("ALL FOREST 2 ASTRA CHECKS PASSED")
	quit(0 if _failures.is_empty() else 1)


func _overview(map: RtsMissionBattlefield, stem: String) -> void:
	var viewport_size := map.get_viewport_rect().size
	var zoom_factor := minf(viewport_size.x / map.WORLD_SIZE.x, viewport_size.y / map.WORLD_SIZE.y)
	map.hud.hide()
	map.camera.zoom = Vector2.ONE * zoom_factor
	map.camera.position = map.WORLD_SIZE * 0.5
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var field_size := Vector2i((map.WORLD_SIZE * zoom_factor * Vector2(frame.get_size()) / viewport_size).round())
	var field := frame.get_region(Rect2i((frame.get_size() - field_size) / 2, field_size))
	_check(field.save_png(STILLS + stem + ".png") == OK, "Saved full battlefield " + stem)
	map.hud.show()
	map.focus_view(0)
