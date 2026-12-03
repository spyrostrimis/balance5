extends SceneTree
## Windowed Forward+ A/B of Fight 4's background plates (P in game) at larger window sizes.
## Writes render_captures/forest_fight_4/plates/<window>_<spot>_<set>.png
## Run: godot --path . --script res://tests/capture_forest_fight_4_plates.gd

const Scene := preload("res://scenes/forest_fight_4/forest_fight_4.tscn")
const Study := preload("res://scripts/forest_fight_4/forest_fight_4.gd")
const Layout := preload("res://scripts/forest_fight_4/forest_fight_4_layout.gd")
const OUT := "res://render_captures/forest_fight_4/plates/"
const SPOTS := {"forest": Layout.SPAWN, "door": Layout.DOOR, "cave": Layout.CHAMBER}
const WINDOWS := [Vector2i(1706, 960), Vector2i(1280, 720)]


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("The plate A/B needs the real Forward+ window.")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var game: Study = Scene.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_physics_process(false)
	await process_frame
	var sizes: Array = WINDOWS.duplicate()
	sizes.append(DisplayServer.screen_get_size())
	for size: Vector2i in sizes:
		if size == DisplayServer.screen_get_size():
			root.mode = Window.MODE_FULLSCREEN
		else:
			root.mode = Window.MODE_WINDOWED
			root.size = size
		for _i in 6:
			await RenderingServer.frame_post_draw
		# Emulate canvas_items + keep stretch exactly: render at the window's own pixels and
		# let the camera apply the stretch factor. (With stretch on, this Godot build hands
		# back a root texture larger than the window, so it cannot be captured directly.)
		root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		var real := DisplayServer.window_get_size()
		var stretch := minf(real.x / float(Study.VIEW.x), real.y / float(Study.VIEW.y))
		game.camera.zoom = Vector2(stretch, stretch)
		for _i in 3:
			await RenderingServer.frame_post_draw
		print("window %s, stretch %.3f, texture %s" % [real, stretch, root.get_texture().get_size()])
		for spot: String in SPOTS:
			game.commander.position = SPOTS[spot]
			game.camera.position = game._camera_target(SPOTS[spot])
			game.camera.force_update_scroll()
			game._update_art(Vector2.ZERO)
			for i in Study.PLATE_SETS.size():
				game.set_plate_set(i, false)
				for _i in 3:
					await RenderingServer.frame_post_draw
				var name := "%dx%d_%s_%d_%s" % [real.x, real.y, spot, i, Study.PLATE_SETS[i].to_snake_case()]
				root.get_texture().get_image().save_png(OUT + name + ".png")
	quit(0)
