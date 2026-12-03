extends "res://tests/test_rts_mission_1_forest.gd"
## Checks and captures for RTS Mission 1 - Forest 3 Argon.
##
## Headless:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tests/test_rts_mission_1_forest_3_argon.gd
## Fullscreen Forward+ captures:
##   /Applications/Godot.app/Contents/MacOS/Godot --path . --rendering-method forward_plus --fullscreen --script res://tests/test_rts_mission_1_forest_3_argon.gd -- --capture

const ARGON_PATH := "res://scenes/maps/rts_mission_1_forest_3_argon.tscn"
const ARGON_ART := "res://assets/textures/rts/forest_3_argon/"
const ARGON_CAPS := "res://render_captures/rts_mission_1_forest_3_argon/"


func _run() -> void:
	create_timer(120).timeout.connect(func() -> void: quit(1))
	var args := OS.get_cmdline_user_args()
	var capture := "--capture" in args
	await _verify_catalog_and_esc([ARGON_PATH, KIT_PATH])
	_verify_kit_files()
	await _verify_argon_mission(capture)
	_check(_mission_done, "Forest 3 Argon mission checks ran to the end")
	_finish()


func _verify_argon_mission(capture: bool) -> void:
	var map := await _load_map(ARGON_PATH) as RtsMissionBattlefield
	var grid := map.grid
	_check(map != null, "Forest 3 Argon uses RtsMissionBattlefield")
	var loose: Array[String] = []
	_kit_only(map, map, loose)
	_check(loose.is_empty(), "Every placed piece comes from a kit (%s)" % ", ".join(loose))
	_check(map.has_node("GroundDecals/PlazaJoinSW") and map.has_node("GroundDecals/PlazaJoinEast"),
		"Flared dirt_road_join pieces blend the roads into the marker-stone clearing")
	_check(map.has_node("Dunes/MeadowKnollWest") and map.has_node("Dunes/MeadowKnollNorth"),
		"Gentle sunlit meadow knolls are placed in the Dunes relief layer")
	_check(map.terrain_lift_at(Vector2(224, 446)) > 0.5,
		"Units visibly lift over a meadow knoll (lift=%.2f px)" % map.terrain_lift_at(Vector2(224, 446)))
	_check(map._sand_hd.resource_path.begins_with(ARGON_ART) and map._road_hd.resource_path.begins_with(ARGON_ART),
		"Detailed ground and road load from forest_3_argon")
	_check(map.get("pixel_ground_from_kit") == true and map._sand_px.resource_path.begins_with(ARGON_ART),
		"Pixel ground loads de-striped grass from forest_3_argon")

	# Verify popped units: loaded from forest_3_argon and measurably higher saturation/brightness than desert_kit
	var blue_sq := map.get_node("YSortWorld/BlueSquad1") as RtsCarbonUnit
	var red_sq := map.get_node("YSortWorld/RedSquad1") as RtsCarbonUnit
	var blue_tank := map.get_node("YSortWorld/BlueTank") as RtsCarbonUnit
	var red_tank := map.get_node("YSortWorld/RedTank") as RtsCarbonUnit
	_check(blue_sq._tex_main.resource_path == ARGON_ART + "blue_soldier_hd.png",
		"Blue squad loads popped royal-sapphire sprite sheet")
	_check(red_sq._tex_main.resource_path == ARGON_ART + "red_soldier_hd.png",
		"Red squad loads popped vivid-scarlet sprite sheet")
	_check(blue_tank._tex_main.resource_path == ARGON_ART + "blue_tank_hull_hd.png",
		"Blue tank loads popped royal-sapphire tank hull")
	_check(red_tank._tex_main.resource_path == ARGON_ART + "red_tank_hull_hd.png",
		"Red tank loads popped vivid-scarlet tank hull")
	_verify_popped_unit_contrast()

	# Same forces and numbers as the desert map.
	_check(map.get_living_units().size() == UNIT_NAMES.size(), "Ten forces on the field")
	var desert := (load(DESERT_PATH) as PackedScene).instantiate()
	var same := true
	for uname in UNIT_NAMES:
		var a := map.get_node("YSortWorld/" + uname)
		var b := desert.get_node("YSortWorld/" + uname)
		for prop in ["team", "role", "max_health", "attack_damage", "armour", "attack_range_cells",
				"guard_range_cells", "attack_cooldown", "speed_px", "sprite_key", "display_name"]:
			if a.get(prop) != b.get(prop):
				same = false
				printerr("  %s.%s differs: %s vs %s" % [uname, prop, a.get(prop), b.get(prop)])
	desert.free()
	_check(same, "Forest 3 Argon forces keep the desert map's encounter numbers")
	for u in map.get_living_units():
		_check(grid.is_walkable(grid.cell_of(u.position)), "%s starts on open ground" % u.name)

	# Blocked ground agrees with the visible pieces.
	var masses := 0
	var mass_ok := true
	for p in _pieces(map):
		if p.canopy_fade and p.blocked_poly.size() >= 3 and p.piece_id.begins_with("tree_cluster"):
			var core := p.to_global(_deepest_point(p.blocked_poly))
			if _in_world(core):
				masses += 1
				if grid.is_walkable(grid.cell_of(core)):
					mass_ok = false
					printerr("  %s core is walkable" % p.name)
	_check(masses >= 18 and mass_ok, "Every tree mass blocks its trunks' core (%d masses)" % masses)
	var cluster := map.get_node("YSortWorld/NorthForest") as RtsCarbonPiece
	var overhang := cluster.global_position + Vector2(0, 12)
	_check(grid.is_walkable(grid.cell_of(overhang)) and cluster.texture != null,
		"The canopy overhangs open ground south of the trunks")
	_check(not grid.is_walkable(grid.cell_of(Vector2(704, 444))), "Central Orichalcum blocks its cells")
	_check(not grid.is_walkable(grid.cell_of(Vector2(250, 590))), "Blue Field HQ blocks its footprint")

	# River: water blocks, banks are open, the ford and bridge cross it.
	var river := map.get_node("GroundDecals/River") as RtsKitRiver
	var course := river.course()
	_check(course.width >= river.water_half_width * 2.0 + 24.0, "River strip is wider than its blocked water (banks stay walkable)")
	var ford := map.get_node("GroundDecals/RiverFord") as RtsCarbonPiece
	var bridge := map.get_node("GroundDecals/RiverBridge") as RtsCarbonPiece
	var water_blocked := true
	var samples := 0
	for i in range(course.get_point_count() - 1):
		var a := course.to_global(course.get_point_position(i))
		var b := course.to_global(course.get_point_position(i + 1))
		for k in range(0, 16):
			var pt := a.lerp(b, float(k) / 16.0)
			if not _in_world(pt) or ford.blocks_world_point(pt) or bridge.blocks_world_point(pt):
				continue
			if ford.global_position.distance_to(pt) < 120.0 or bridge.global_position.distance_to(pt) < 110.0:
				continue
			samples += 1
			if grid.is_walkable(grid.cell_of(pt)):
				water_blocked = false
				printerr("  river open at %s" % str(pt.round()))
	_check(samples > 12 and water_blocked, "Water blocks all along the river away from the crossings (%d samples)" % samples)
	var seg_a := course.to_global(course.get_point_position(4))
	var seg_b := course.to_global(course.get_point_position(5))
	var mid := seg_a.lerp(seg_b, 0.25)
	var normal := (seg_b - seg_a).normalized().orthogonal()
	_check(grid.is_walkable(grid.cell_of(mid + normal * (river.water_half_width + 22.0)))
		and grid.is_walkable(grid.cell_of(mid - normal * (river.water_half_width + 22.0))),
		"River banks beside the water are walkable on both sides")
	_check(grid.is_walkable(grid.cell_of(ford.global_position)) and grid.is_walkable(grid.cell_of(bridge.global_position)),
		"Ford and bridge reopen the water under them")
	_check(not grid.find_path(grid.cell_of(Vector2(452, 470)), grid.cell_of(MEADOW)).is_empty(), "The meadow beyond the river is reachable")
	_check(_corridor(grid, [Vector2(420, 330), ford.global_position, MEADOW], 3), "Ford carries a 3-cell tank route")
	var ford_pos := ford.position
	var bridge_pos := bridge.position
	ford.position = Vector2(-600, -600)
	map.call("rebuild_navigation_and_minimap")
	_check(not grid.find_path(grid.cell_of(Vector2(452, 470)), grid.cell_of(MEADOW)).is_empty(),
		"With the ford gone, infantry still cross by the bridge")
	_check(not _corridor(grid, [Vector2(420, 330), MEADOW], 3, 3.0), "Without the ford, no 3-cell route crosses the river")
	bridge.position = Vector2(-600, -400)
	map.call("rebuild_navigation_and_minimap")
	_check(grid.find_path(grid.cell_of(Vector2(452, 470)), grid.cell_of(MEADOW)).is_empty(),
		"Without ford and bridge the river cuts the meadow off")
	ford.position = ford_pos
	bridge.position = bridge_pos
	map.call("rebuild_navigation_and_minimap")
	_check(not grid.find_path(grid.cell_of(Vector2(452, 470)), grid.cell_of(MEADOW)).is_empty(), "Restored crossings reopen the meadow")

	# Lanes: room to manoeuvre.
	for lane in LANES:
		_check(_corridor(grid, LANES[lane], 4), "Lane %s carries a 4-cell-wide corridor" % lane)
	for route in TANK_ROUTES:
		_check(_corridor(grid, TANK_ROUTES[route], 3), "Tank route %s is at least 3 cells wide" % route)
	var plaza_room := 0
	for cy in 28:
		for cx in 44:
			var c := Vector2i(cx, cy)
			if grid.is_walkable(c) and grid.center_of(c).distance_to(Vector2(704, 448)) < 224.0:
				plaza_room += 1
	_check(plaza_room >= 120, "Central clearing has room for both forces (%d open cells within 7 cells of the rock)" % plaza_room)

	# Planet skin switch (P) cycles Forest 3 Argon, the 3x hi-res A/B skins and Forest 1 Kit without
	# changing blocked ground.
	var blocked_before := grid.blocked_cells
	map.apply_skin(map.skin_names.find("Forest 1 Kit"), false)
	_check(map.skin_name() == "Forest 1 Kit", "P switches skin to Forest 1 Kit")
	for skin: String in ["Argon 3x", "Argon 3x Sharp"]:
		map.apply_skin(map.skin_names.find(skin), false)
		var dir := "res://assets/textures/rts/forest_3_argon_3x%s/" % ("_sharp" if skin.ends_with("Sharp") else "")
		var tree := _first_piece(map, "broadleaf_tree")
		var tex_ok := tree != null and tree.texture != null and tree.texture.resource_path == dir + "broadleaf_tree_hd.png"
		var hq := _first_piece(map, "blue_field_hq")
		var falls_back := hq != null and hq.texture != null and hq.texture.resource_path.begins_with(ARGON_ART)
		_check(map.skin_name() == skin and tex_ok and falls_back and grid.blocked_cells == blocked_before,
			"%s draws 3x trees (%s), keeps Argon's buildings, same blocked ground" % [skin,
				tree.texture.get_size() if tex_ok else "missing"])
	map.apply_skin(0, false)
	_check(map.skin_name() == "Forest 3 Argon" and grid.blocked_cells == blocked_before,
		"P restores Forest 3 Argon skin with identical blocked ground")

	if capture:
		await _capture_argon_views(map)
	if DisplayServer.get_name() != "headless":
		await _verify_hud_styles(map, false)

	await _drive_routes(map)
	await _verify_canopy_mend_hold(map, false)
	if capture:
		for u in map.get_living_units():
			u.heal(999)
		var spots := {
			"BlueSquad1": Vector2(596, 548), "BlueSquad2": Vector2(620, 610), "BlueSquad3": Vector2(660, 566),
			"BlueCommander": Vector2(572, 600), "BlueTank": Vector2(548, 648),
			"RedSquad1": Vector2(780, 560), "RedSquad2": Vector2(800, 624), "RedSquad3": Vector2(756, 606),
			"RedCommander": Vector2(836, 592), "RedTank": Vector2(866, 640),
		}
		for n in spots:
			var u := map.get_node("YSortWorld/" + n) as RtsCarbonUnit
			u.position = spots[n]
			u.peaceful = false
			u.set_physics_process(false)
			u.command_stop()
		map.set_selection([])
		map.set_camera_focus(Vector2(704, 540))
		_advance_sim(map, 1.6)
		await _save_still("06_plaza_fight_hd", ARGON_CAPS)

	map.reset_encounter()
	await process_frame
	_check(map.get_living_units().size() == UNIT_NAMES.size(), "Reset restores all ten forces")
	_mission_done = true
	map.queue_free()
	await process_frame


func _verify_popped_unit_contrast() -> void:
	# Verify that Blue and Red units in forest_3_argon have measurably stronger saturation & value than desert_kit
	var old_blue := Image.load_from_file(ProjectSettings.globalize_path("res://assets/textures/rts/desert_kit/blue_soldier_hd.png"))
	var new_blue := Image.load_from_file(ProjectSettings.globalize_path(ARGON_ART + "blue_soldier_hd.png"))
	var old_red := Image.load_from_file(ProjectSettings.globalize_path("res://assets/textures/rts/desert_kit/red_soldier_hd.png"))
	var new_red := Image.load_from_file(ProjectSettings.globalize_path(ARGON_ART + "red_soldier_hd.png"))
	var b_old_sv := _mean_faction_sv(old_blue, true)
	var b_new_sv := _mean_faction_sv(new_blue, true)
	var r_old_sv := _mean_faction_sv(old_red, false)
	var r_new_sv := _mean_faction_sv(new_red, false)
	_check(b_new_sv.x > b_old_sv.x + 0.08 and b_new_sv.y > b_old_sv.y + 0.08,
		"Blue soldier armour pops stronger in saturation (%.2f -> %.2f) and brightness (%.2f -> %.2f)" % [b_old_sv.x, b_new_sv.x, b_old_sv.y, b_new_sv.y])
	_check(r_new_sv.x > r_old_sv.x + 0.08 and r_new_sv.y > r_old_sv.y + 0.12,
		"Red soldier armour pops stronger in saturation (%.2f -> %.2f) and brightness (%.2f -> %.2f)" % [r_old_sv.x, r_new_sv.x, r_old_sv.y, r_new_sv.y])


func _mean_faction_sv(img: Image, is_blue: bool) -> Vector2:
	var sum_s := 0.0
	var sum_v := 0.0
	var count := 0
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.a < 0.5 or c.s < 0.25 or c.v < 0.18:
				continue
			var target_h := 0.605 if is_blue else 0.010
			var hd := minf(absf(c.h - target_h), 1.0 - absf(c.h - target_h))
			if hd < 0.11:
				sum_s += c.s
				sum_v += c.v
				count += 1
	return Vector2(sum_s / maxf(count, 1), sum_v / maxf(count, 1))


func _capture_argon_views(map: RtsMissionBattlefield) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(ARGON_CAPS))
	# Whole map overview
	var vp_size := map.get_viewport_rect().size
	var zf := minf(vp_size.x / map.WORLD_SIZE.x, vp_size.y / map.WORLD_SIZE.y)
	map.hud.hide()
	map.camera.zoom = Vector2.ONE * zf
	map.camera.position = map.WORLD_SIZE * 0.5
	await process_frame
	await process_frame
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var field_size := Vector2i((map.WORLD_SIZE * zf * Vector2(frame.get_size()) / vp_size).round())
	var field := frame.get_region(Rect2i((frame.get_size() - field_size) / 2, field_size))
	field.save_png(ProjectSettings.globalize_path(ARGON_CAPS + "00_whole_map.png"))
	map.hud.show()

	map.set_selection([])
	map.focus_view(0)
	await _save_still("01_opening_command_hd", ARGON_CAPS)
	map.apply_visual_mode(true)
	await _save_still("01_opening_command_pixel", ARGON_CAPS)
	map.apply_visual_mode(false)
	map.grid.show_debug = true
	await _save_still("01_opening_f1_blocked", ARGON_CAPS)
	map.grid.show_debug = false
	var views := {
		1: "02_river_ford_hd",
		2: "03_north_lane_hd",
		3: "04_south_lane_hd",
		4: "05_blue_base_hd",
		5: "07_gravel_field_hd",
		6: "08_red_road_hd",
	}
	for i in views:
		map.focus_view(i)
		await _save_still(views[i], ARGON_CAPS)
	# Hi-res A/B: the same views in Forest 3 Argon (2x), Argon 3x and Argon 3x Sharp.
	for skin: String in ["Forest 3 Argon", "Argon 3x", "Argon 3x Sharp"]:
		map.apply_skin(map.skin_names.find(skin), false)
		var tag := skin.to_lower().replace(" ", "_")
		for i in [0, 1, 4]:
			map.focus_view(i)
			await _save_still("ab_%d_%s" % [i, tag], ARGON_CAPS)
	map.apply_skin(0, false)
	map.focus_view(0)


func _first_piece(node: Node, piece_id: String) -> RtsCarbonPiece:
	for c in node.get_children():
		if c is RtsCarbonPiece and (c as RtsCarbonPiece).piece_id == piece_id:
			return c
		var found := _first_piece(c, piece_id)
		if found != null:
			return found
	return null
