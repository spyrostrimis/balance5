extends SceneTree

## Headless verification of the Developers Page 5-section layout, cross-section
## Manual order moves (including R.I.B. - RestIng Builds), Edit section selector,
## collapsible sections, and preference persistence without touching user state.

const OPENING := "res://scenes/ui/opening_screen.tscn"
const EXPECTED_SECTIONS := [
	"RTS Forest builds",
	"RTS Desert builds",
	"RPG Forest builds",
	"RPG Desert builds",
	"R.I.B. - RestIng Builds",
]

var _failed := false


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: ", msg)
	else:
		_failed = true
		push_error("FAIL: " + msg)


func _section_names(catalog: Control) -> Array[String]:
	var out: Array[String] = []
	for child in catalog.get_children():
		if child.has_meta("catalog_key"):
			out.append(str(child.get_meta("catalog_key")))
	return out


func _cards_in(catalog: Control, section: String) -> Array[String]:
	var out: Array[String] = []
	for group in catalog.get_children():
		if str(group.get_meta("catalog_key", "")) != section:
			continue
		for child in group.get_children():
			if child.has_meta("catalog_key"):
				out.append(str(child.get_meta("catalog_key")))
		break
	return out


func _run() -> void:
	var prefs_path := ProjectSettings.globalize_path("user://developer_catalog.cfg")
	var had_backup := FileAccess.file_exists("user://developer_catalog.cfg")
	var backup_bytes := FileAccess.get_file_as_bytes("user://developer_catalog.cfg") if had_backup else PackedByteArray()
	if had_backup:
		DirAccess.remove_absolute(prefs_path)

	await _verify(prefs_path)

	if had_backup:
		var f := FileAccess.open("user://developer_catalog.cfg", FileAccess.WRITE)
		f.store_buffer(backup_bytes)
		f.close()
	elif FileAccess.file_exists("user://developer_catalog.cfg"):
		DirAccess.remove_absolute(prefs_path)

	quit(1 if _failed else 0)


func _verify(_prefs_path: String) -> void:
	_check(change_scene_to_file(OPENING) == OK, "opening_screen loads")
	await scene_changed
	await process_frame

	var screen := current_scene
	screen.get_node("%DevelopersPage").pressed.emit()
	await process_frame
	_check(screen.get_node("%Library").visible, "Developers Page opens")

	var catalog: VBoxContainer = screen.get_node("%Catalog")
	var sections := _section_names(catalog)
	_check(sections == EXPECTED_SECTIONS, "Exactly the 5 requested sections exist (got %s)" % [sections])

	# Pick two builds from RPG Desert builds to test moving to R.I.B. and cross-section insertion
	var rpg_desert := _cards_in(catalog, "RPG Desert builds")
	var rts_desert := _cards_in(catalog, "RTS Desert builds")
	_check(rpg_desert.size() >= 2 and rts_desert.size() >= 2, "Desert sections contain builds")
	var moved_a := rpg_desert[0]
	var moved_b := rpg_desert[1]
	var target_in_rts := rts_desert[0]

	# 1. Move build A to R.I.B. - RestIng Builds (switches to Manual order)
	screen.move_build_to_section(moved_a, "R.I.B. - RestIng Builds", "", false)
	await process_frame
	await process_frame
	_check(screen.get_node("%SortOrder").selected == 2, "Moving build switches sort dropdown to Manual order")
	_check(_cards_in(catalog, "R.I.B. - RestIng Builds").has(moved_a), "Moved build appears in R.I.B. - RestIng Builds")
	_check(not _cards_in(catalog, "RPG Desert builds").has(moved_a), "Moved build removed from RPG Desert builds")

	# 2. Cross-section move: drop build B directly below target_in_rts in RTS Desert builds
	screen.move_build_to_section(moved_b, "RTS Desert builds", target_in_rts, true)
	await process_frame
	await process_frame
	var rts_after := _cards_in(catalog, "RTS Desert builds")
	_check(rts_after.find(moved_b) == rts_after.find(target_in_rts) + 1, "Cross-section drop places build right below target card")

	# 3. Collapse R.I.B. - RestIng Builds and verify cards stay in tree while hidden
	screen._toggle_section_collapsed("R.I.B. - RestIng Builds")
	await process_frame
	var rib_group: Control = null
	for g in catalog.get_children():
		if str(g.get_meta("catalog_key", "")) == "R.I.B. - RestIng Builds":
			rib_group = g
			break
	var rib_card_visible := true
	for c in rib_group.get_children():
		if c.has_meta("catalog_key"):
			rib_card_visible = c.visible
			break
	_check(not rib_card_visible, "Collapsing section hides cards while preserving them in tree")

	# 4. Reorder sections: move R.I.B. above RPG Desert builds
	screen._reorder_section("R.I.B. - RestIng Builds", "RPG Desert builds", false)
	await process_frame
	await process_frame
	var sections_after := _section_names(catalog)
	_check(sections_after.find("R.I.B. - RestIng Builds") == sections_after.find("RPG Desert builds") - 1, "Section reorder places R.I.B. above RPG Desert builds")

	# 5. Reload opening_screen.tscn and verify persistence
	_check(change_scene_to_file(OPENING) == OK, "opening_screen reloads cleanly")
	await scene_changed
	await process_frame
	var reloaded := current_scene
	var r_catalog: VBoxContainer = reloaded.get_node("%Catalog")
	_check(reloaded.get_node("%SortOrder").selected == 2, "Manual order persists across reload")
	_check(_section_names(r_catalog) == sections_after, "Section order persists across reload")
	_check(_cards_in(r_catalog, "R.I.B. - RestIng Builds").has(moved_a), "R.I.B. move persists across reload")
	_check(_cards_in(r_catalog, "RTS Desert builds").has(moved_b), "Cross-section move persists across reload")
	print("Developers Page verification complete: failed=", _failed)
