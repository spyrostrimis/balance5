extends Node
## Runs the existing RPG and mission with independent cameras. The RTS is
## rendered in the main viewport and becomes the interactive scene in place.

enum Variant { WIPE, CLOCK, BRIEFING, FOLLOW, CAMERA }
enum Stage { MENU, CAVE, WIPE, FADE_OUT, BRIEFING, FADE_IN, SHADOW, IRIS_OUT, WALK, SETTLE, RELEASE, LIVE }

const FIGHT := preload("res://scenes/forest_fight_4/forest_fight_4.tscn")
const RPG := preload("res://scripts/forest_fight_4/forest_fight_4.gd")
const Layout := preload("res://scripts/forest_fight_4/forest_fight_4_layout.gd")
const FOREST := preload("res://scenes/maps/rts_mission_1_forest.tscn")
const WIPE := preload("res://scripts/forest_transition/forest_wipe.gdshader")
const IRIS := preload("res://scripts/forest_transition/forest_iris.gdshader")
const EXIT_GROUND := preload("res://scripts/forest_transition/woodland_ground.gdshader")
const EXIT_ROCK := preload("res://assets/textures/forest_transition/west_exit.png")
const EXIT_TREES := preload("res://assets/textures/rts/forest_kit/tree_cluster_medium_hd.png")
const WIPE_SECONDS := 1.12
const CLOCK_SECONDS := 2.30
const IRIS_CLOSE_SECONDS := 0.88
const IRIS_BLACK_BEAT := 0.12
const CAMERA_REVEAL_SECONDS := 0.72
const TAKE_COMMAND_DELAY := 1.22
const FOLLOW_BOOT := Vector2(0.5, 0.59)
const WEST_EXIT := Vector2(18, 572)
const NOTES := [
	"A broad, soft blend travels across the cave from left to right.",
	"The same soft colour blend sweeps clockwise from twelve o’clock.",
	"Read the mission at your own pace, then take command.",
	"Follow the Commander through the west woods to her waiting troops.",
	"The cave closes to black, then the camera follows her RTS unit through the trees.",
]
const HANDOFF_KEYS := [KEY_W, KEY_A, KEY_S, KEY_D, KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_ENTER, KEY_KP_ENTER]
const HANDOFF_BUTTONS := [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE]

var stage := Stage.MENU
var variant := Variant.WIPE
var crossings := 0
var rpg: RPG
var mission: RtsMissionBattlefield
var field_commander: RtsCarbonUnit
var _exit_label: Label
var _elapsed := 0.0
var _wipe_material := ShaderMaterial.new()
var _iris_material := ShaderMaterial.new()
var _briefing_armed := false
var _fire_latched := false
var _held_keys := {}
var _held_buttons := {}
var _route: Array[Vector2] = []
var _route_index := 0
var _traveled := 0.0
var _distance := 0.0
var _costume: Node2D
var _start_scale := Vector2.ONE
var _command_center := Vector2.ZERO
var _command_zoom := Vector2.ONE
var _command_facing := Vector2.RIGHT
var _arrived_facing := Vector2.RIGHT
var _cave_pan_from := Vector2.ZERO
var _settle_from := Vector2.ZERO
var _woodland: Node2D
var _woodland_canopy: Node2D

@onready var cave_view: SubViewport = $CaveViewport
@onready var cave_frame: TextureRect = %CaveFrame
@onready var shade: ColorRect = %Shade
@onready var iris: ColorRect = %Iris
@onready var chooser: Control = %Chooser
@onready var selector: OptionButton = %Variant
@onready var briefing: Control = %Briefing
@onready var release_hint: Label = %ReleaseHint


func _ready() -> void:
	cave_view.world_2d = World2D.new()
	cave_view.size = RPG.VIEW
	rpg = FIGHT.instantiate()
	rpg.passage_enabled = true
	cave_view.add_child(rpg)
	rpg.set_physics_process(false)
	rpg.set_process_unhandled_input(false)
	rpg.set_process_unhandled_key_input(false)
	# The full-size pan can see a little past the painted right wall.
	var cave_shadow := ColorRect.new()
	cave_shadow.position = rpg.cavern.position + Vector2(rpg.cavern.texture.get_width() - 8, 0)
	cave_shadow.size = Vector2(200, rpg.cavern.texture.get_height())
	cave_shadow.color = Color8(26, 24, 36)
	cave_shadow.z_index = rpg.cavern.z_index - 1
	cave_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rpg.add_child(cave_shadow)
	cave_frame.texture = cave_view.get_texture()
	_wipe_material.shader = WIPE
	cave_frame.material = _wipe_material
	_iris_material.shader = IRIS
	iris.material = _iris_material
	_make_passage_marker()
	for label in ["Left-to-right wipe", "Clock wipe", "Black mission briefing", "Follow the Commander", "Follow the Camera"]:
		selector.add_item(label)
	selector.item_selected.connect(func(index: int) -> void: %Description.text = NOTES[index])
	%FullRoute.pressed.connect(func() -> void: start.call_deferred(selector.selected, false))
	%Replay.pressed.connect(func() -> void: start.call_deferred(selector.selected, true))
	_show_menu()


func _make_passage_marker() -> void:
	_exit_label = Label.new()
	_exit_label.text = "Forest passage\n▲"
	_exit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_exit_label.position = Vector2(2198, -412)
	_exit_label.size.x = 180
	_exit_label.z_index = 4
	_exit_label.add_theme_font_size_override("font_size", 21)
	_exit_label.add_theme_color_override("font_color", Color("ffe2a0"))
	_exit_label.add_theme_color_override("font_outline_color", Color("1b1722"))
	_exit_label.add_theme_constant_override("outline_size", 6)
	rpg.add_child(_exit_label)


func _show_menu() -> void:
	_discard_mission()
	_set_stage(Stage.MENU)
	chooser.show()
	briefing.hide()
	release_hint.hide()
	rpg.reset(true)
	_exit_label.hide()
	_show_cave()
	_set_shade(0.48)
	%Description.text = NOTES[selector.selected]
	%Replay.grab_focus()


func start(choice: Variant, replay: bool) -> void:
	_discard_mission()
	variant = choice
	selector.select(choice)
	crossings = 0
	_fire_latched = false
	chooser.hide()
	briefing.hide()
	release_hint.hide()
	_set_shade(0.0)
	_show_cave()
	rpg.reset(replay)
	_exit_label.visible = replay

	mission = FOREST.instantiate()
	mission.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(mission)
	mission.hide()
	mission.hud.hide()
	mission.set_selection([])
	mission._sync_hud_state()
	field_commander = mission.get_node("YSortWorld/BlueCommander")
	_set_stage(Stage.CAVE)


func _discard_mission() -> void:
	if is_instance_valid(mission):
		remove_child(mission)
		mission.queue_free()
	mission = null
	field_commander = null
	_costume = null
	_woodland = null
	_woodland_canopy = null


func _show_cave() -> void:
	iris.hide()
	cave_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_wipe_material.set_shader_parameter("progress", 0.0)
	_wipe_material.set_shader_parameter("scene_alpha", 1.0)
	cave_frame.show()


func _show_mission(with_hud: bool) -> void:
	mission.show()
	mission.hud.visible = with_hud
	mission.camera.make_current()
	mission.camera.force_update_scroll()


func _set_shade(alpha: float) -> void:
	shade.color.a = alpha
	shade.visible = alpha > 0.0


func _set_stage(next: Stage) -> void:
	stage = next
	_elapsed = 0.0


func _physics_process(delta: float) -> void:
	if stage == Stage.CAVE:
		var local_mouse := get_viewport().get_mouse_position() * Vector2(cave_view.size) / get_viewport().get_visible_rect().size
		var aim_at := cave_view.get_canvas_transform().affine_inverse() * local_mouse
		var fire := _fire_latched or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
		_fire_latched = false
		step_cave(rpg._movement_input(), aim_at, fire, delta)
	elif stage in [Stage.SHADOW, Stage.IRIS_OUT]:
		var toward := rpg.commander.position.direction_to(Layout.PASSAGE_SHADOW)
		var move := toward * minf(1.0, rpg.commander.position.distance_to(Layout.PASSAGE_SHADOW) / 12.0)
		var look := Vector2.RIGHT.lerp(Vector2(0.6, -0.8), 1.0 - smoothstep(0.16, 0.57, _elapsed))
		rpg.step(move, rpg.commander.position + RPG.AIM_PIVOT + look * 440.0, false, delta)
		var pan := smoothstep(0.0, 0.77, _elapsed)
		var center := _follow_center(rpg.commander.position, Vector2(cave_view.size), rpg.camera.zoom)
		rpg.camera.position = _cave_pan_from.lerp(center, pan)
		rpg.camera.force_update_scroll()


func step_cave(move: Vector2, aim_at: Vector2, fire: bool, delta: float) -> void:
	if stage != Stage.CAVE:
		return
	var before := rpg.commander.position
	rpg.step(move, aim_at, fire, delta)
	var cleared := rpg.bats_killed == rpg.bats.size()
	_exit_label.visible = cleared
	var feet := rpg.commander.position
	if cleared and before.y >= Layout.PASSAGE_THRESHOLD.end.y and Layout.PASSAGE_THRESHOLD.has_point(feet):
		_cross_passage()


func _cross_passage() -> void:
	crossings += 1
	_exit_label.hide()
	rpg.clear_label.hide()
	match variant:
		Variant.WIPE, Variant.CLOCK:
			_wipe_material.set_shader_parameter("radial", variant == Variant.CLOCK)
			_show_mission(true)
			_set_stage(Stage.WIPE)
		Variant.BRIEFING:
			_set_stage(Stage.FADE_OUT)
		Variant.FOLLOW, Variant.CAMERA:
			_cave_pan_from = rpg.camera.position
			if variant == Variant.CAMERA:
				_iris_material.set_shader_parameter("closing", true)
				_iris_material.set_shader_parameter("darkness", 0.0)
				iris.show()
				_set_stage(Stage.IRIS_OUT)
			else:
				_set_stage(Stage.SHADOW)


func _process(delta: float) -> void:
	_elapsed += delta
	match stage:
		Stage.WIPE:
			var duration := CLOCK_SECONDS if variant == Variant.CLOCK else WIPE_SECONDS
			_wipe_material.set_shader_parameter("progress", minf(1.0, _elapsed / duration))
			if _elapsed >= duration:
				_request_control()
		Stage.FADE_OUT:
			_set_shade(smoothstep(0.0, 0.48, _elapsed))
			if _elapsed >= 0.48:
				_briefing_armed = false
				briefing.show()
				_set_stage(Stage.BRIEFING)
		Stage.BRIEFING:
			if not _input_is_held():
				_briefing_armed = true
		Stage.FADE_IN:
			_set_shade(1.0 - smoothstep(0.0, 0.52, _elapsed))
			if _elapsed >= 0.52:
				_request_control()
		Stage.SHADOW:
			_set_shade(0.62 * smoothstep(0.48, 0.92, _elapsed))
			if _elapsed >= 0.94:
				_begin_road_walk()
		Stage.IRIS_OUT:
			_iris_material.set_shader_parameter("darkness", smoothstep(0.0, IRIS_CLOSE_SECONDS, _elapsed))
			if _elapsed >= IRIS_CLOSE_SECONDS + IRIS_BLACK_BEAT:
				_begin_road_walk()
		Stage.WALK:
			_walk_road(delta)
		Stage.SETTLE:
			var turn := smoothstep(0.05, 0.42, _elapsed)
			field_commander.facing = Vector2.from_angle(lerp_angle(_arrived_facing.angle(), _command_facing.angle(), turn))
			field_commander.queue_redraw()
			mission.camera.position = _settle_from.lerp(_command_center, smoothstep(0.18, 1.03, _elapsed))
			mission.camera.force_update_scroll()
			mission.hud._panel.modulate.a = smoothstep(0.52, 1.11, _elapsed)
			if _elapsed >= TAKE_COMMAND_DELAY:
				mission.apply_zoom_framing()
				mission.focus_view(0)
				mission.camera.force_update_scroll()
				_request_control()
		Stage.RELEASE:
			release_hint.visible = _elapsed > 0.20 and _input_is_held()
			if _elapsed > 0.025 and not _input_is_held():
				release_hint.hide()
				_set_stage(Stage.LIVE)
				mission.process_mode = Node.PROCESS_MODE_INHERIT


func _begin_road_walk() -> void:
	var start_point := WEST_EXIT
	var ferns := mission.get_node("GroundDecals/FernsWest") as Node2D
	# The first bend follows the open gap beside the ferns in the west
	# of the mission. The second goes north of the headquarters pad.
	_route.assign([ferns.global_position + Vector2(-7, 4), Vector2(171, 536),
		Vector2(192, 485), Vector2(237, 452), Vector2(449, 452), Vector2(507, 481),
		field_commander.global_position])
	_distance = start_point.distance_to(_route[0])
	for i in range(1, _route.size()):
		_distance += _route[i - 1].distance_to(_route[i])
	_traveled = 0.0
	_route_index = 0
	_command_center = mission.camera.position
	_command_zoom = mission.camera.zoom
	_command_facing = field_commander.facing
	_add_woodland_exit()

	field_commander.global_position = start_point
	field_commander._update_cell_claim()
	field_commander.facing = start_point.direction_to(_route[0])
	if variant == Variant.FOLLOW:
		# Follow the Commander uses the close RPG art on the same actor
		# until the camera is far enough out for the normal unit art.
		field_commander.self_modulate.a = 0.0
		_costume = rpg.hero.duplicate(Node.DUPLICATE_SCRIPTS) as Node2D
		field_commander.add_child(_costume)
		_costume.position = Vector2(0, 6) + field_commander._draw_origin()
		var viewport_size := get_viewport().get_visible_rect().size
		_start_scale = (viewport_size / Vector2(cave_view.size)) * rpg.camera.zoom / _near_zoom()
		_costume.scale = _start_scale
		_costume.direction = field_commander.facing
		_costume.light = rpg.hero.light
		_costume.update_look()
	else:
		# The forest and the native RTS unit replace the cave at full black.
		_hide_cave()
		_iris_material.set_shader_parameter("closing", false)
	field_commander.command_move(_route[0])
	_show_mission(false)
	_frame_road(0.0)
	_set_stage(Stage.WALK)


func _add_woodland_exit() -> void:
	_woodland = Node2D.new()
	mission.add_child(_woodland)
	var ground := ColorRect.new()
	var paint := ShaderMaterial.new()
	paint.shader = EXIT_GROUND
	paint.set_shader_parameter("grass", mission._sand_hd)
	ground.material = paint
	ground.z_index = -9
	ground.position = Vector2(-530, 240)
	ground.size = Vector2(554, 620)
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_woodland.add_child(ground)
	var rock := Sprite2D.new()
	rock.texture = EXIT_ROCK
	rock.centered = false
	rock.position = Vector2(-138, 453)
	rock.scale = Vector2.ONE * 0.48
	rock.z_index = -7
	_woodland.add_child(rock)
	_woodland_canopy = Node2D.new()
	_woodland_canopy.y_sort_enabled = true
	mission.world_ysort.add_child(_woodland_canopy)
	for point in [Vector2(-117, 527), Vector2(-142, 645)]:
		var tree := Sprite2D.new()
		tree.texture = EXIT_TREES
		tree.scale = Vector2(163.0, 131.0) / EXIT_TREES.get_size()
		tree.position = point
		tree.offset = Vector2(0, -46) / tree.scale
		_woodland_canopy.add_child(tree)


func _near_zoom() -> Vector2:
	return _command_zoom * Vector2(3.2, 2.78)


func _follow_center(boot: Vector2, viewport_size: Vector2, zoom: Vector2) -> Vector2:
	return boot - (FOLLOW_BOOT - Vector2(0.5, 0.5)) * viewport_size / zoom


func _frame_road(progress: float) -> void:
	var camera := mission.camera
	var pull_start := 0.0 if variant == Variant.CAMERA else 0.05
	camera.zoom = _near_zoom().lerp(_command_zoom, smoothstep(pull_start, 0.98, progress))
	var anchor := field_commander.global_position + Vector2(0, 6) + field_commander._draw_origin()
	camera.position = _follow_center(anchor, get_viewport().get_visible_rect().size, camera.zoom)
	camera.force_update_scroll()


func _walk_road(delta: float) -> void:
	var before := field_commander.global_position
	field_commander.tick(delta)
	var travel := before.distance_to(field_commander.global_position)
	_traveled += travel
	var progress := clampf(_traveled / _distance, 0.0, 1.0)
	if _costume != null:
		_blend_commander_art(travel, progress)
	elif iris.visible:
		_iris_material.set_shader_parameter("darkness", 1.0 - smoothstep(0.0, CAMERA_REVEAL_SECONDS, _elapsed))
		if _elapsed >= CAMERA_REVEAL_SECONDS:
			iris.hide()
	_frame_road(progress)
	if field_commander.order == RtsCarbonUnit.Order.NONE and field_commander.global_position.distance_to(_route[_route_index]) < 2.0:
		_route_index += 1
		if _route_index < _route.size():
			field_commander.command_move(_route[_route_index])
		else:
			_finish_road()


func _blend_commander_art(travel: float, progress: float) -> void:
	_costume.direction = field_commander.facing
	_costume.pivot = RPG.grip_for(_costume.direction)
	_costume.muzzle = _costume.pivot + _costume.direction * 49.0
	_costume.moving = travel > 0.01
	_costume.distance_walked += travel / maxf(_costume.scale.x, 0.1)
	_costume.position = Vector2(0, 6) + field_commander._draw_origin()
	_costume.scale = _start_scale.lerp(Vector2.ONE * 0.155, smoothstep(0.08, 0.55, progress))
	_costume.light = rpg.hero.light.lerp(Color(0.93, 0.96, 0.86), smoothstep(0.15, 1.0, _elapsed))
	field_commander.self_modulate.a = smoothstep(0.30, 0.42, progress)
	_costume.modulate.a = 1.0 - smoothstep(0.41, 0.49, progress)
	_costume.update_look()
	_set_shade(0.62 * (1.0 - smoothstep(0.07, 0.66, _elapsed)))
	if cave_frame.visible:
		_wipe_material.set_shader_parameter("scene_alpha", 1.0 - smoothstep(0.0, 0.42, _elapsed))
		if _elapsed >= 0.42:
			_hide_cave()


func _finish_road() -> void:
	if _costume != null:
		_costume.queue_free()
		_costume = null
	field_commander.self_modulate.a = 1.0
	_arrived_facing = field_commander.facing
	field_commander.queue_redraw()
	_woodland.queue_free()
	_woodland_canopy.queue_free()
	_woodland = null
	_woodland_canopy = null
	_settle_from = mission.camera.position
	mission.camera.zoom = _command_zoom
	mission.camera.force_update_scroll()
	mission.hud._panel.modulate.a = 0.0
	mission.hud.show()
	_set_stage(Stage.SETTLE)


func _hide_cave() -> void:
	cave_frame.hide()
	cave_view.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _request_control() -> void:
	_hide_cave()
	_set_shade(0.0)
	_set_stage(Stage.RELEASE)


func _input_is_held() -> bool:
	if not _held_keys.is_empty() or not _held_buttons.is_empty():
		return true
	for key in HANDOFF_KEYS:
		if Input.is_physical_key_pressed(key) or Input.is_key_pressed(key):
			return true
	for button in HANDOFF_BUTTONS:
		if Input.is_mouse_button_pressed(button):
			return true
	return false


func _input(event: InputEvent) -> void:
	var continuing := false
	if event is InputEventKey:
		var physical: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if physical in HANDOFF_KEYS:
			_remember(_held_keys, physical, event.pressed)
		if physical == KEY_ESCAPE:
			var launcher := get_node_or_null("/root/BuildLauncher")
			if event.pressed and (launcher == null or not launcher.is_build_active()):
				get_tree().change_scene_to_file("res://scenes/ui/opening_screen.tscn")
				get_viewport().set_input_as_handled()
			return
		if physical == KEY_F5 and event.pressed and not event.echo:
			_show_menu.call_deferred()
			get_viewport().set_input_as_handled()
			return
		continuing = physical in [KEY_ENTER, KEY_KP_ENTER] and event.pressed and not event.echo
	elif event is InputEventMouseButton:
		if event.button_index in HANDOFF_BUTTONS:
			_remember(_held_buttons, event.button_index, event.pressed)
		continuing = event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	if stage in [Stage.MENU, Stage.LIVE]:
		return
	if stage == Stage.CAVE and event is InputEventMouseButton:
		_fire_latched = _fire_latched or continuing
	if stage == Stage.BRIEFING and _briefing_armed and continuing:
		briefing.hide()
		_show_mission(true)
		_hide_cave()
		_set_stage(Stage.FADE_IN)
	get_viewport().set_input_as_handled()


func _remember(held: Dictionary, id: int, pressed: bool) -> void:
	if pressed:
		held[id] = true
	else:
		held.erase(id)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_held_keys.clear()
		_held_buttons.clear()
		_fire_latched = false
