extends Control

enum SortOrder { NEWEST, OLDEST, MANUAL }

const PREFERENCES := "user://developer_catalog.cfg"
const EXPORTED_DATES := "res://developer_build_dates.cfg"
const RIB_SECTION := "R.I.B. - RestIng Builds"
const SECTIONS: Array[String] = [
	"RTS Forest builds",
	"RTS Desert builds",
	"RPG Forest builds",
	"RPG Desert builds",
	RIB_SECTION,
]
const LEGACY_SECTIONS := {
	"Forest RTS builds": "RTS Forest builds",
	"Desert RTS builds": "RTS Desert builds",
	"Battlefield previews": "RTS Desert builds",
	"Forest builds": "RPG Forest builds",
	"Canyon builds": "RPG Desert builds",
	"Earlier commander walks": "RPG Desert builds",
}

## Uncheck Listed to retire a build.
@export var builds: Array[DeveloperBuild]

@onready var _opening: Control = %Opening
@onready var _library: Control = %Library
@onready var _play_button: Button = %Play
@onready var _developers_button: Button = %DevelopersPage
@onready var _back_button: Button = %Back
@onready var _catalog: VBoxContainer = %Catalog
@onready var _notice: Label = %Notice
@onready var _sort: OptionButton = %SortOrder
@onready var _scroll: ScrollContainer = %Scroll
@onready var _edit: ConfirmationDialog = %EditBuild
@onready var _edit_title: LineEdit = %EditTitle
@onready var _edit_section: OptionButton = %EditSection
@onready var _edit_summary: TextEdit = %EditSummary

var _preferences := ConfigFile.new()
var _featured: DeveloperBuild
var _editing: DeveloperBuild
var _first_build_button: Button


func _ready() -> void:
	var result := _preferences.load(PREFERENCES)
	if result != OK and result != ERR_FILE_NOT_FOUND:
		_show_notice("Could not read catalog preferences. " + error_string(result))
	_developers_button.pressed.connect(_show_library)
	_back_button.pressed.connect(_show_opening)
	_play_button.pressed.connect(func(): _play(_featured))
	%Quit.pressed.connect(get_tree().quit)
	_sort.add_item("Newest first", SortOrder.NEWEST)
	_sort.add_item("Oldest first", SortOrder.OLDEST)
	_sort.add_item("Manual order", SortOrder.MANUAL)
	_sort.select(clampi(_preferences.get_value("catalog", "sort", SortOrder.NEWEST), 0, 2))
	_sort.item_selected.connect(_change_sort)
	for sec in SECTIONS:
		_edit_section.add_item(sec)
	_edit.confirmed.connect(_save_edit)
	_edit_title.text_changed.connect(func(value: String):
		_edit.get_ok_button().disabled = value.strip_edges().is_empty()
	)
	_build_catalog()
	if BuildLauncher.consume_return():
		_show_library()
	else:
		_show_opening()


static func normalize_section(raw: String) -> String:
	if raw in SECTIONS:
		return raw
	if LEGACY_SECTIONS.has(raw):
		return LEGACY_SECTIONS[raw]
	return "RPG Desert builds"


func _effective_section(build: DeveloperBuild) -> String:
	var raw: String = _preferences.get_value("section_overrides", build.scene_path, build.section)
	return normalize_section(raw)


func _build_catalog() -> void:
	for child in _catalog.get_children():
		_catalog.remove_child(child)
		child.queue_free()
	_first_build_button = null

	var available: Array[DeveloperBuild] = []
	var dates: Dictionary[String, int] = {}
	var positions: Dictionary[String, int] = {}
	var exported_dates := ConfigFile.new()
	if FileAccess.file_exists(EXPORTED_DATES):
		exported_dates.load(EXPORTED_DATES)
	for index in builds.size():
		var build := builds[index]
		if build != null and build.is_available() and not positions.has(build.scene_path):
			available.append(build)
			dates[build.scene_path] = build.build_time(exported_dates.get_value("dates", build.scene_path, 0))
			positions[build.scene_path] = index
	available.sort_custom(func(a: DeveloperBuild, b: DeveloperBuild) -> bool:
		var a_time := dates[a.scene_path]
		var b_time := dates[b.scene_path]
		# Without a timestamp, use registration order. New undated entries are appended.
		if a_time == b_time:
			return positions[a.scene_path] > positions[b.scene_path]
		if a_time == 0 or b_time == 0:
			return a_time == 0
		return a_time > b_time
	)
	_featured = null if available.is_empty() else available[0]
	_play_button.visible = _featured != null
	if _featured != null:
		_play_button.text = "%s %s" % [_featured.action, _title(_featured)]
		_play_button.tooltip_text = _play_button.text
		var font := _play_button.get_theme_font("font")
		var font_size := _play_button.get_theme_font_size("font_size")
		var text_width := font.get_string_size(_play_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
		_play_button.custom_minimum_size.x = clampf(text_width + 40.0, 280.0, _opening.size.x)

	if _sort.selected == SortOrder.OLDEST:
		available.reverse()

	var sections: Dictionary[String, Array] = {}
	for sec in SECTIONS:
		sections[sec] = []
	for build in available:
		sections[_effective_section(build)].append(build)

	var section_names: Array[String] = SECTIONS.duplicate()
	if _sort.selected == SortOrder.MANUAL:
		var saved: PackedStringArray = _normalized_saved_sections(
			_preferences.get_value("ordering", "sections", PackedStringArray())
		)
		_apply_order(section_names, saved, func(sec: String): return sec)

	var fallback_button: Button = null
	for section: String in section_names:
		var cards: Array = sections[section]
		var is_collapsed: bool = bool(_preferences.get_value("collapsed_sections", section, false))
		var group := VBoxContainer.new()
		group.set_meta("catalog_key", section)
		group.add_theme_constant_override("separation", 9)
		_catalog.add_child(group)

		var header_row := HBoxContainer.new()
		header_row.add_theme_constant_override("separation", 6)
		group.add_child(header_row)

		var toggle := Button.new()
		toggle.text = "▸" if is_collapsed else "▾"
		toggle.theme_type_variation = &"QuietButton"
		toggle.custom_minimum_size = Vector2(30, 28)
		toggle.tooltip_text = ("Expand " if is_collapsed else "Collapse ") + section
		toggle.pressed.connect(_toggle_section_collapsed.bind(section))
		header_row.add_child(toggle)

		var heading := _label("↕  %s (%d)" % [section, cards.size()], "SectionLabel", 16)
		heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header_row.add_child(heading)
		_enable_section_drop_and_reorder(heading, group, section)

		if _sort.selected == SortOrder.MANUAL:
			var saved: PackedStringArray = _preferences.get_value("card_order", section, PackedStringArray())
			_apply_order(cards, saved, func(build: DeveloperBuild): return build.scene_path)

		if cards.is_empty() and not is_collapsed:
			var drop_hint := PanelContainer.new()
			var hint_text := (
				"Drag any build here, click R.I.B. on a card, or use Edit to rest builds here."
				if section == RIB_SECTION
				else "No builds here. Drag any build onto this section to move it here."
			)
			drop_hint.add_child(_label(hint_text, "MutedLabel", 14))
			_enable_empty_section_drop(drop_hint, section)
			group.add_child(drop_hint)

		for build: DeveloperBuild in cards:
			var button := _add_card(group, build, dates[build.scene_path], section, is_collapsed)
			if fallback_button == null:
				fallback_button = button
			if not is_collapsed and _first_build_button == null:
				_first_build_button = button

	if _first_build_button == null:
		_first_build_button = fallback_button
	if available.is_empty():
		_catalog.add_child(_label("No builds are currently available.", "MutedLabel", 18))


func _normalized_saved_sections(raw: PackedStringArray) -> PackedStringArray:
	var out := PackedStringArray()
	for entry in raw:
		var norm := normalize_section(entry)
		if not out.has(norm):
			out.append(norm)
	return out


func _apply_order(items: Array, saved: PackedStringArray, key: Callable) -> void:
	var ranks := {}
	# Unranked entries retain their default order at the top of the list.
	for index in items.size():
		var id: String = key.call(items[index])
		var saved_index := saved.find(id)
		ranks[id] = index if saved_index == -1 else items.size() + saved_index
	items.sort_custom(func(a, b): return ranks[key.call(a)] < ranks[key.call(b)])


func _add_card(
	group: VBoxContainer,
	build: DeveloperBuild,
	timestamp: int,
	current_section: String,
	is_collapsed: bool
) -> Button:
	var card := PanelContainer.new()
	card.set_meta("catalog_key", build.scene_path)
	card.visible = not is_collapsed
	group.add_child(card)
	_enable_card_drag_and_drop(card, build, current_section)

	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_theme_constant_override("separation", 10)
	card.add_child(row)
	var details := VBoxContainer.new()
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 2)
	row.add_child(details)
	details.add_child(_label("↕  " + _title(build), "DisplayLabel", 22))
	var summary: String = _preferences.get_value("summaries", build.scene_path, build.summary)
	if not summary.is_empty():
		details.add_child(_label(summary, "", 16))
	var date := "Build date unknown"
	if timestamp > 0:
		date = Time.get_datetime_string_from_unix_time(timestamp, true).left(16) + " UTC"
	var credit := "AI: %s  ·  " % build.credit if not build.credit.is_empty() else ""
	details.add_child(_label(credit + date, "MutedLabel", 14))

	var rib_button := Button.new()
	rib_button.theme_type_variation = &"QuietButton"
	rib_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if current_section == RIB_SECTION:
		var home_section := normalize_section(build.section)
		rib_button.text = "Restore"
		rib_button.custom_minimum_size = Vector2(74, 36)
		rib_button.tooltip_text = "Restore to " + home_section
		rib_button.pressed.connect(restore_build_section.bind(build))
	else:
		rib_button.text = "R.I.B."
		rib_button.custom_minimum_size = Vector2(58, 36)
		rib_button.tooltip_text = "Move to " + RIB_SECTION
		rib_button.pressed.connect(move_build_to_section.bind(build.scene_path, RIB_SECTION, "", false))
	row.add_child(rib_button)

	var edit_button := Button.new()
	edit_button.text = "Edit"
	edit_button.theme_type_variation = &"QuietButton"
	edit_button.custom_minimum_size = Vector2(58, 36)
	edit_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	edit_button.tooltip_text = "Edit title, section, and description"
	edit_button.pressed.connect(_start_edit.bind(build))
	row.add_child(edit_button)

	var button := Button.new()
	button.text = build.action
	button.custom_minimum_size = Vector2(72, 36)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.tooltip_text = build.action + " " + _title(build)
	button.pressed.connect(_play.bind(build))
	row.add_child(button)
	return button


func _enable_section_drop_and_reorder(heading: Control, group: Control, section: String) -> void:
	heading.mouse_filter = Control.MOUSE_FILTER_STOP
	heading.mouse_force_pass_scroll_events = true
	heading.tooltip_text = "Drag to reorder sections, or drop any build here to move it into " + section
	heading.set_drag_forwarding(
		func(_position: Vector2):
			_set_drag_preview(heading, section)
			return {"kind": "section", "node": group, "section": section},
		func(_position: Vector2, data: Variant):
			if not (data is Dictionary):
				return false
			var kind: String = data.get("kind", "")
			if kind == "section":
				return data.get("section", "") != section
			return kind == "card",
		func(position: Vector2, data: Variant):
			if not (data is Dictionary):
				return
			var kind: String = data.get("kind", "")
			if kind == "section":
				_reorder_section(data.get("section", ""), section, position.y >= heading.size.y / 2.0)
			elif kind == "card":
				move_build_to_section(data.get("scene_path", ""), section, "", false)
	)


func _enable_card_drag_and_drop(card: Control, build: DeveloperBuild, current_section: String) -> void:
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.mouse_force_pass_scroll_events = true
	card.tooltip_text = "Drag above/below any build (even in another section or R.I.B.) to move it"
	card.set_drag_forwarding(
		func(_position: Vector2):
			_set_drag_preview(card, _title(build))
			return {
				"kind": "card",
				"node": card,
				"scene_path": build.scene_path,
				"section": current_section,
			},
		func(_position: Vector2, data: Variant):
			return data is Dictionary and data.get("kind", "") == "card" and data.get("node", null) != card,
		func(position: Vector2, data: Variant):
			if not (data is Dictionary) or data.get("kind", "") != "card":
				return
			move_build_to_section(
				data.get("scene_path", ""),
				current_section,
				build.scene_path,
				position.y >= card.size.y / 2.0
			)
	)


func _enable_empty_section_drop(drop_box: Control, section: String) -> void:
	drop_box.mouse_filter = Control.MOUSE_FILTER_STOP
	drop_box.mouse_force_pass_scroll_events = true
	drop_box.set_drag_forwarding(
		func(_position: Vector2):
			return null,
		func(_position: Vector2, data: Variant):
			return data is Dictionary and data.get("kind", "") == "card",
		func(_position: Vector2, data: Variant):
			if data is Dictionary and data.get("kind", "") == "card":
				move_build_to_section(data.get("scene_path", ""), section, "", false)
	)


func _set_drag_preview(handle: Control, caption: String) -> void:
	var preview := PanelContainer.new()
	preview.theme = theme
	var label := _label(caption, "", 16)
	label.custom_minimum_size.x = 210
	preview.add_child(label)
	handle.set_drag_preview(preview)


func _current_section_keys() -> PackedStringArray:
	var keys := PackedStringArray()
	for child in _catalog.get_children():
		if child.has_meta("catalog_key"):
			keys.append(child.get_meta("catalog_key"))
	return keys


func _current_card_keys(section: String) -> PackedStringArray:
	var keys := PackedStringArray()
	for group in _catalog.get_children():
		if group.get_meta("catalog_key", "") != section:
			continue
		for child in group.get_children():
			if child.has_meta("catalog_key"):
				keys.append(child.get_meta("catalog_key"))
		break
	return keys


func _reorder_section(source_section: String, target_section: String, below: bool) -> void:
	var keys := _current_section_keys()
	var source_index := keys.find(source_section)
	if source_index != -1:
		keys.remove_at(source_index)
	var target_index := keys.find(target_section)
	if target_index == -1:
		keys.append(source_section)
	else:
		keys.insert(target_index + int(below), source_section)
	_preferences.set_value("ordering", "sections", keys)
	_sort.select(SortOrder.MANUAL)
	_save_sort()
	_refresh_at_scroll.call_deferred()


func move_build_to_section(
	scene_path: String,
	target_section: String,
	target_scene_path: String = "",
	below: bool = false
) -> void:
	if scene_path.is_empty():
		return
	var dest_section := normalize_section(target_section)
	var all_sections := _current_section_keys()
	if not _preferences.has_section_key("ordering", "sections"):
		_preferences.set_value("ordering", "sections", all_sections)

	for sec in all_sections:
		var keys := _current_card_keys(sec)
		var existing := keys.find(scene_path)
		if existing != -1 and sec != dest_section:
			keys.remove_at(existing)
			_preferences.set_value("card_order", sec, keys)

	var dest_keys := _current_card_keys(dest_section)
	var dup_index := dest_keys.find(scene_path)
	if dup_index != -1:
		dest_keys.remove_at(dup_index)
	if target_scene_path.is_empty():
		dest_keys.insert(0, scene_path)
	else:
		var target_index := dest_keys.find(target_scene_path)
		if target_index == -1:
			dest_keys.append(scene_path)
		else:
			dest_keys.insert(target_index + int(below), scene_path)

	_preferences.set_value("section_overrides", scene_path, dest_section)
	_preferences.set_value("card_order", dest_section, dest_keys)
	_sort.select(SortOrder.MANUAL)
	_save_sort()
	_refresh_at_scroll.call_deferred()


func restore_build_section(build: DeveloperBuild) -> void:
	var home_section := normalize_section(build.section)
	move_build_to_section(build.scene_path, home_section, "", false)


func _toggle_section_collapsed(section: String) -> void:
	var current: bool = bool(_preferences.get_value("collapsed_sections", section, false))
	_preferences.set_value("collapsed_sections", section, not current)
	_save_preferences()
	_refresh_at_scroll()


func _process(delta: float) -> void:
	if not _library.visible or not get_viewport().gui_is_dragging():
		return
	var mouse := _scroll.get_local_mouse_position()
	if Rect2(Vector2.ZERO, _scroll.size).has_point(mouse):
		var direction := int(mouse.y > _scroll.size.y - 40) - int(mouse.y < 40)
		_scroll.scroll_vertical += roundi(direction * 650.0 * delta)


func _change_sort(_index: int) -> void:
	_save_sort()
	_scroll.scroll_vertical = 0
	_build_catalog()


func _save_sort() -> void:
	_preferences.set_value("catalog", "sort", _sort.selected)
	_save_preferences()


func _start_edit(build: DeveloperBuild) -> void:
	_editing = build
	_edit_title.text = _title(build)
	var current_sec := _effective_section(build)
	var sec_index := SECTIONS.find(current_sec)
	_edit_section.select(sec_index if sec_index != -1 else 0)
	_edit_summary.text = _preferences.get_value("summaries", build.scene_path, build.summary)
	_edit.get_ok_button().disabled = _edit_title.text.strip_edges().is_empty()
	_edit.popup_centered()
	_edit_title.grab_focus()
	_edit_title.select_all()


func _save_edit() -> void:
	var title := _edit_title.text.strip_edges()
	if title.is_empty() or _editing == null:
		return
	_preferences.set_value("titles", _editing.scene_path, title)
	_preferences.set_value("summaries", _editing.scene_path, _edit_summary.text.strip_edges())
	var chosen_section := SECTIONS[clampi(_edit_section.selected, 0, SECTIONS.size() - 1)]
	if chosen_section != _effective_section(_editing):
		move_build_to_section(_editing.scene_path, chosen_section, "", false)
		return
	_save_preferences()
	_refresh_at_scroll()


func _refresh_at_scroll() -> void:
	var scroll_position := _scroll.scroll_vertical
	_build_catalog()
	_scroll.set_deferred("scroll_vertical", scroll_position)


func _save_preferences() -> void:
	var result := _preferences.save(PREFERENCES)
	if result != OK:
		_show_notice("Could not save catalog changes. " + error_string(result))


func _title(build: DeveloperBuild) -> String:
	return _preferences.get_value("titles", build.scene_path, build.title)


func _label(value: String, variation: StringName, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.theme_type_variation = variation
	label.add_theme_font_size_override("font_size", font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _play(build: DeveloperBuild) -> void:
	var result := BuildLauncher.launch(build)
	if result != OK:
		_show_library()
		_show_notice("Could not open %s. %s" % [_title(build), error_string(result)])


func _show_notice(message: String) -> void:
	_notice.text = message
	_notice.show()


func _show_library() -> void:
	_opening.hide()
	_library.show()
	if _first_build_button:
		_first_build_button.grab_focus()
	else:
		_back_button.grab_focus()


func _show_opening() -> void:
	_library.hide()
	_opening.show()
	if _play_button.visible:
		_play_button.grab_focus()
	else:
		_developers_button.grab_focus()


func _unhandled_key_input(event: InputEvent) -> void:
	if _library.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_show_opening()
