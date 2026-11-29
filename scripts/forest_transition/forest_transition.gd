extends Node
## Runs the existing RPG and mission with independent cameras. The RTS is
## rendered in the main viewport and becomes the interactive scene in place.

enum Variant { WIPE, CLOCK, BRIEFING, FOLLOW }
enum Stage { MENU, CAVE, WIPE, FADE_OUT, BRIEFING, FADE_IN, SHADOW, WALK, SETTLE, RELEASE, LIVE }

const FIGHT := preload("res://scenes/forest_fight_4/forest_fight_4.tscn")
const RPG := preload("res://scripts/forest_fight_4/forest_fight_4.gd")
const Layout := preload("res://scripts/forest_fight_4/forest_fight_4_layout.gd")
const FOREST := preload("res://scenes/maps/rts_mission_1_forest.tscn")
const WIPE := preload("res://scripts/forest_transition/forest_wipe.gdshader")
const WIPE_SECONDS := 1.0
const TAKE_COMMAND_DELAY := 0.85
const NOTES := [
	"A vertical edge reveals the battlefield from left to right.",
	"The same two views, revealed clockwise from twelve o’clock.",
	"Read the mission at your own pace, then take command.",
	"Follow the Commander along the road to her waiting troops.",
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
var _match_boot := Vector2.ZERO
var _command_center := Vector2.ZERO
var _command_zoom := Vector2.ONE
var _command_facing := Vector2.RIGHT
var _arrived_facing := Vector2.RIGHT

@onready var cave_view: SubViewport = $CaveViewport
@onready var cave_frame: TextureRect = %CaveFrame
@onready var shade: ColorRect = %Shade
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
	cave_frame.texture = cave_view.get_texture()
	_wipe_material.shader = WIPE
	cave_frame.material = _wipe_material
	_make_passage_marker()
	for label in ["Left-to-right wipe", "Clock wipe", "Black mission briefing", "Follow the Commander"]:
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


func _show_cave() -> void:
	cave_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_wipe_material.set_shader_parameter("progress", 0.0)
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
	elif stage == Stage.SHADOW:
		var toward := rpg.commander.position.direction_to(Layout.PASSAGE_SHADOW)
		var move := toward * minf(1.0, rpg.commander.position.distance_to(Layout.PASSAGE_SHADOW) / 12.0)
		rpg.step(move, rpg.commander.position + RPG.AIM_PIVOT + toward * 440.0, false, delta)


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
		Variant.FOLLOW:
			_set_stage(Stage.SHADOW)


func _process(delta: float) -> void:
	_elapsed += delta
	match stage:
		Stage.WIPE:
			_wipe_material.set_shader_parameter("progress", minf(1.0, _elapsed / WIPE_SECONDS))
			if _elapsed >= WIPE_SECONDS:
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
			_set_shade(smoothstep(0.09, 0.56, _elapsed))
			if _elapsed >= 0.60:
				_begin_road_walk()
		Stage.WALK:
			_walk_road(delta)
		Stage.SETTLE:
			var turn := smoothstep(0.05, 0.42, _elapsed)
			field_commander.facing = Vector2.from_angle(lerp_angle(_arrived_facing.angle(), _command_facing.angle(), turn))
			field_commander.queue_redraw()
			mission.hud._panel.modulate.a = smoothstep(0.13, 0.57, _elapsed)
			if _elapsed >= TAKE_COMMAND_DELAY:
				_request_control()
		Stage.RELEASE:
			release_hint.visible = _elapsed > 0.20 and _input_is_held()
			if _elapsed > 0.025 and not _input_is_held():
				release_hint.hide()
				_set_stage(Stage.LIVE)
				mission.process_mode = Node.PROCESS_MODE_INHERIT


func _begin_road_walk() -> void:
	var road := mission.get_node("RoadNetwork/MainRoad") as Line2D
	var driveway := mission.get_node("RoadNetwork/BaseDriveway") as Line2D
	var start_point := road.to_global(road.points[2].lerp(road.points[3], 0.30))
	var fork := driveway.to_global(driveway.points[0])
	var road_above_fork := road.to_global(road.points[3].lerp(road.points[4], 0.51))
	# Go around the east side of the squad waiting on the road.
	var east_of_squad := Vector2(road_above_fork.x + 7.0, fork.y - 6.0)
	_route.assign([fork, east_of_squad, Vector2(east_of_squad.x, 588), field_commander.global_position])
	_distance = start_point.distance_to(_route[0])
	for i in range(1, _route.size()):
		_distance += _route[i - 1].distance_to(_route[i])
	_traveled = 0.0
	_route_index = 0
	var viewport_size := get_viewport().get_visible_rect().size
	_match_boot = rpg.commander.get_global_transform_with_canvas().origin / Vector2(cave_view.size) * viewport_size
	_command_center = mission.camera.position
	_command_zoom = mission.camera.zoom
	_command_facing = field_commander.facing

	# This is the live RTS Commander. Her near-view costume uses the same
	# art and foot anchor as Fight 4 while the camera is still close.
	field_commander.global_position = start_point
	field_commander._update_cell_claim()
	field_commander.facing = start_point.direction_to(_route[0])
	field_commander.self_modulate.a = 0.0
	_costume = rpg.hero.duplicate(Node.DUPLICATE_SCRIPTS) as Node2D
	field_commander.add_child(_costume)
	_costume.position = Vector2(0, 6) + field_commander._draw_origin()
	_start_scale = (viewport_size / Vector2(cave_view.size)) / _near_zoom()
	_costume.scale = _start_scale
	_costume.direction = field_commander.facing
	_costume.light = Color(0.85, 0.89, 0.77)
	_costume.update_look()
	field_commander.command_move(_route[0])
	_show_mission(false)
	_hide_cave()
	_frame_road(0.0)
	_set_stage(Stage.WALK)


func _near_zoom() -> Vector2:
	return _command_zoom * Vector2(3.7, 3.08)


func _frame_road(progress: float) -> void:
	var camera := mission.camera
	camera.zoom = _near_zoom().lerp(_command_zoom, smoothstep(0.0, 0.94, progress))
	var center := get_viewport().get_visible_rect().size * 0.5
	var anchor := field_commander.global_position + _costume.position
	var tracking := anchor - (_match_boot - center) / camera.zoom
	camera.position = tracking.lerp(_command_center, smoothstep(0.43, 1.0, progress))
	camera.force_update_scroll()


func _walk_road(delta: float) -> void:
	var before := field_commander.global_position
	field_commander.tick(delta)
	var travel := before.distance_to(field_commander.global_position)
	_traveled += travel
	var progress := clampf(_traveled / _distance, 0.0, 1.0)
	_costume.direction = field_commander.facing
	_costume.pivot = RPG.grip_for(_costume.direction)
	_costume.muzzle = _costume.pivot + _costume.direction * 49.0
	_costume.moving = travel > 0.01
	_costume.distance_walked += travel / maxf(_costume.scale.x, 0.1)
	_costume.position = Vector2(0, 6) + field_commander._draw_origin()
	_costume.scale = _start_scale.lerp(Vector2.ONE * 0.155, smoothstep(0.05, 0.42, progress))
	field_commander.self_modulate.a = smoothstep(0.17, 0.25, progress)
	_costume.modulate.a = 1.0 - smoothstep(0.24, 0.37, progress)
	_costume.update_look()
	_frame_road(progress)
	_set_shade(1.0 - smoothstep(0.0, 0.48, _elapsed))
	if field_commander.order == RtsCarbonUnit.Order.NONE and field_commander.global_position.distance_to(_route[_route_index]) < 2.0:
		_route_index += 1
		if _route_index < _route.size():
			field_commander.command_move(_route[_route_index])
		else:
			_finish_road()


func _finish_road() -> void:
	_costume.queue_free()
	_costume = null
	field_commander.self_modulate.a = 1.0
	_arrived_facing = field_commander.facing
	field_commander.queue_redraw()
	mission.apply_zoom_framing()
	mission.focus_view(0)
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
