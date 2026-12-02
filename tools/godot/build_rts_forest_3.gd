extends SceneTree
## Builds the popped-colour unit sheets, slices all paintings from assets/source_inputs/rts_forest_3/,
## enhances the kept forest_kit pieces, and writes the reusable forest kit piece scenes for
## RTS Mission 1 - Forest 3 Argon.
##
## Run:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path . --script res://tools/godot/build_rts_forest_3.gd

const SRC_FOREST_KIT := "res://assets/source_inputs/forest_kit/"
const SRC_FOREST_3 := "res://assets/source_inputs/rts_forest_3/"
const OUT_FOREST_KIT := "res://assets/textures/rts/forest_kit/"
const OUT_FOREST_3 := "res://assets/textures/rts/forest_3_argon/"
const DESERT_KIT_TEX := "res://assets/textures/rts/desert_kit/"
const CARBON_TEX := "res://assets/textures/rts/carbon/"
const REUSABLE_4_TEX := "res://assets/textures/rts/reusable_4/"
const FOREST_PIECES_DIR := "res://scenes/rts/forest_kit/pieces/"


func _initialize() -> void:
	_stage_refs()
	_copy_baseline_textures()
	_build_popped_units()
	_build_destriped_grass()
	_build_clearing_and_road_joins()
	_build_gravel_base_and_quarry()
	_build_enhanced_tree_clusters()
	_build_meadow_bushes_and_shrubs()
	_build_meadow_knoll_relief()
	_write_new_forest_piece_scenes()
	print("FOREST 3 ARGON ASSET BUILD COMPLETE -> ", OUT_FOREST_3)
	quit(0)


func _abs(res_path: String) -> String:
	return ProjectSettings.globalize_path(res_path)


func _load_img(res_path: String) -> Image:
	var img := Image.load_from_file(_abs(res_path))
	if img != null and img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	return img


func _save_img(img: Image, res_path: String) -> void:
	DirAccess.make_dir_recursive_absolute(_abs(res_path.get_base_dir()))
	img.save_png(_abs(res_path))


func _key_out_bg_if_opaque(img: Image) -> void:
	# If ChatGPT returned an opaque white/light-grey background instead of alpha, key it out cleanly
	var w := img.get_width()
	var h := img.get_height()
	var c0 := img.get_pixel(2, 2)
	var c1 := img.get_pixel(w - 3, 2)
	var c2 := img.get_pixel(2, h - 3)
	var c3 := img.get_pixel(w - 3, h - 3)
	if minf(minf(c0.a, c1.a), minf(c2.a, c3.a)) < 0.5:
		return
	var bg := (c0 + c1 + c2 + c3) * 0.25
	for y in range(h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			var dist := sqrt(pow(c.r - bg.r, 2.0) + pow(c.g - bg.g, 2.0) + pow(c.b - bg.b, 2.0))
			var a := clampf((dist - 0.05) / 0.12, 0.0, 1.0)
			img.set_pixel(x, y, Color(c.r, c.g, c.b, a))


func _crop_and_fit(src: Image, region: Rect2i, target_size: Vector2i) -> Image:
	var sub := src.get_region(region)
	var w := sub.get_width()
	var h := sub.get_height()
	var min_x := w
	var min_y := h
	var max_x := -1
	var max_y := -1
	for y in range(h):
		for x in range(w):
			if sub.get_pixel(x, y).a > 0.04:
				if x < min_x:
					min_x = x
				if y < min_y:
					min_y = y
				if x > max_x:
					max_x = x
				if y > max_y:
					max_y = y
	if max_x < min_x or max_y < min_y:
		sub.resize(target_size.x, target_size.y, Image.INTERPOLATE_LANCZOS)
		return sub
	var tight := sub.get_region(Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1))
	var tw := tight.get_width()
	var th := tight.get_height()
	var scale_k := minf(float(target_size.x) / float(tw), float(target_size.y) / float(th))
	var rw := maxi(1, int(round(float(tw) * scale_k)))
	var rh := maxi(1, int(round(float(th) * scale_k)))
	tight.resize(rw, rh, Image.INTERPOLATE_LANCZOS)
	var canvas := Image.create_empty(target_size.x, target_size.y, false, Image.FORMAT_RGBA8)
	canvas.blit_rect(tight, Rect2i(0, 0, rw, rh), Vector2i((target_size.x - rw) / 2, (target_size.y - rh) / 2))
	return canvas


func _stage_refs() -> void:
	var src_dir := _abs(SRC_FOREST_KIT + "refs")
	var dst_dir := _abs(SRC_FOREST_3 + "refs")
	DirAccess.make_dir_recursive_absolute(dst_dir)
	if DirAccess.dir_exists_absolute(src_dir):
		for f in DirAccess.get_files_at(src_dir):
			var s := src_dir.path_join(f)
			var d := dst_dir.path_join(f)
			if not FileAccess.file_exists(d):
				DirAccess.copy_absolute(s, d)


func _copy_baseline_textures() -> void:
	var src_dir := _abs(OUT_FOREST_KIT)
	var dst_dir := _abs(OUT_FOREST_3)
	DirAccess.make_dir_recursive_absolute(dst_dir)
	for f in DirAccess.get_files_at(src_dir):
		if f.ends_with(".png"):
			DirAccess.copy_absolute(src_dir.path_join(f), dst_dir.path_join(f))
	for shared_key in ["portrait_blue_hq", "portrait_orichalcum", "blue_field_hq", "outpost_pad", "orichalcum_outcrop"]:
		for variant in ["hd", "pixel"]:
			var fname := "%s_%s.png" % [shared_key, variant]
			var s := _abs(DESERT_KIT_TEX + fname)
			if not FileAccess.file_exists(s):
				s = _abs(CARBON_TEX + fname)
			if FileAccess.file_exists(s):
				DirAccess.copy_absolute(s, dst_dir.path_join(fname))


func _pop_blue_image(src: Image, is_commander: bool, is_tank: bool) -> Image:
	var out := src.duplicate() as Image
	var w := out.get_width()
	var h := out.get_height()
	for y in range(h):
		for x in range(w):
			var c := out.get_pixel(x, y)
			if c.a <= 0.001:
				continue
			var hd := minf(absf(c.h - 0.605), 1.0 - absf(c.h - 0.605))
			var hue_w := 1.0 - smoothstep(0.055, 0.12, hd)
			var sat_w := smoothstep(0.15, 0.35, c.s)
			var val_w := smoothstep(0.13, 0.27, c.v)
			var weight := hue_w * sat_w * val_w
			var nh := c.h
			var ns := c.s
			var nv := c.v
			if weight > 0.0:
				nh = lerpf(c.h, 0.603, 0.74 * weight)
				var sat_gain := 1.54 if is_tank else 1.44
				var sat_lift := 0.22 if is_tank else 0.19
				var val_gain := 1.34 if is_tank else 1.38
				var val_lift := 0.11 if is_tank else 0.16
				ns = clampf(c.s * (1.0 + (sat_gain - 1.0) * weight) + sat_lift * weight, 0.0, 0.98)
				nv = clampf(c.v * (1.0 + (val_gain - 1.0) * weight) + val_lift * weight, 0.0, 1.0)
			if is_commander:
				var scarf_w := (1.0 - smoothstep(0.12, 0.32, c.s)) * smoothstep(0.52, 0.72, c.v)
				if scarf_w > 0.0:
					nv = clampf(nv + 0.13 * scarf_w, 0.0, 1.0)
					ns = clampf(ns * (1.0 - 0.25 * scarf_w), 0.0, 1.0)
			out.set_pixel(x, y, Color.from_hsv(nh, ns, nv, c.a))
	return out


func _pop_red_image(src: Image, is_tank: bool) -> Image:
	var out := src.duplicate() as Image
	var w := out.get_width()
	var h := out.get_height()
	for y in range(h):
		for x in range(w):
			var c := out.get_pixel(x, y)
			if c.a <= 0.001:
				continue
			var hd := minf(absf(c.h - 0.010), 1.0 - absf(c.h - 0.010))
			var hue_w := 1.0 - smoothstep(0.06, 0.125, hd)
			var sat_w := smoothstep(0.18, 0.40, c.s)
			var val_w := smoothstep(0.12, 0.24, c.v)
			var weight := hue_w * sat_w * val_w
			if weight <= 0.0:
				continue
			var signed_h := c.h - 1.0 if c.h > 0.5 else c.h
			var nh := fposmod(lerpf(signed_h, 0.010, 0.72 * weight), 1.0)
			var sat_gain := 1.40 if is_tank else 1.46
			var sat_lift := 0.16 if is_tank else 0.21
			var val_gain := 1.30 if is_tank else 1.58
			var val_lift := 0.09 if is_tank else 0.19
			var ns := clampf(c.s * (1.0 + (sat_gain - 1.0) * weight) + sat_lift * weight, 0.0, 0.98)
			var nv := clampf(c.v * (1.0 + (val_gain - 1.0) * weight) + val_lift * weight, 0.0, 1.0)
			out.set_pixel(x, y, Color.from_hsv(nh, ns, nv, c.a))
	return out


func _build_popped_units() -> void:
	for variant in ["hd", "pixel"]:
		for entry in [["blue_soldier", false], ["blue_commander", true]]:
			var key: String = entry[0]
			var is_cmd: bool = entry[1]
			var src_path := REUSABLE_4_TEX + "%s_%s.png" % [key, variant]
			if not FileAccess.file_exists(_abs(src_path)):
				src_path = DESERT_KIT_TEX + "%s_%s.png" % [key, variant]
			var img := _load_img(src_path)
			_save_img(_pop_blue_image(img, is_cmd, false), OUT_FOREST_3 + "%s_%s.png" % [key, variant])

		for key in ["blue_tank_hull", "blue_tank_turret"]:
			var img := _load_img(CARBON_TEX + "%s_%s.png" % [key, variant])
			_save_img(_pop_blue_image(img, false, true), OUT_FOREST_3 + "%s_%s.png" % [key, variant])

		for key in ["red_soldier", "red_commander"]:
			var src_path := DESERT_KIT_TEX + "%s_%s.png" % [key, variant]
			if not FileAccess.file_exists(_abs(src_path)):
				src_path = CARBON_TEX + "%s_%s.png" % [key, variant]
			var img := _load_img(src_path)
			_save_img(_pop_red_image(img, false), OUT_FOREST_3 + "%s_%s.png" % [key, variant])

		for key in ["red_tank_hull", "red_tank_turret"]:
			var img := _load_img(CARBON_TEX + "%s_%s.png" % [key, variant])
			_save_img(_pop_red_image(img, true), OUT_FOREST_3 + "%s_%s.png" % [key, variant])

		var portraits := [
			["portrait_blue_squad", true, false, false],
			["portrait_blue_commander", true, true, false],
			["portrait_blue_tank", true, false, true],
			["portrait_red_squad", false, false, false],
			["portrait_red_commander", false, true, false],
			["portrait_red_tank", false, false, true],
		]
		for p in portraits:
			var pkey: String = p[0]
			var is_blue: bool = p[1]
			var is_cmd: bool = p[2]
			var is_tank: bool = p[3]
			var sp := DESERT_KIT_TEX + "%s_%s.png" % [pkey, variant]
			if not FileAccess.file_exists(_abs(sp)):
				sp = CARBON_TEX + "%s_%s.png" % [pkey, variant]
			if FileAccess.file_exists(_abs(sp)):
				var pimg := _load_img(sp)
				var popped := _pop_blue_image(pimg, is_cmd, is_tank) if is_blue else _pop_red_image(pimg, is_tank)
				_save_img(popped, OUT_FOREST_3 + "%s_%s.png" % [pkey, variant])
	print("ok   Popped Blue (HQ sapphire) and Red (vivid scarlet) units & portraits")


func _make_periodic_tile(src: Image, band := 112) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var pass_x := src.duplicate() as Image
	for y in range(h):
		for d in range(band):
			var weight := 0.5 * (1.0 - smoothstep(0.0, float(band), float(d)))
			var c_left := src.get_pixel(d, y)
			var c_right := src.get_pixel(w - 1 - d, y)
			pass_x.set_pixel(d, y, c_left.lerp(c_right, weight))
			pass_x.set_pixel(w - 1 - d, y, c_right.lerp(c_left, weight))
	var pass_xy := pass_x.duplicate() as Image
	for x in range(w):
		for d in range(band):
			var weight := 0.5 * (1.0 - smoothstep(0.0, float(band), float(d)))
			var c_top := pass_x.get_pixel(x, d)
			var c_bot := pass_x.get_pixel(x, h - 1 - d)
			pass_xy.set_pixel(x, d, c_top.lerp(c_bot, weight))
			pass_xy.set_pixel(x, h - 1 - d, c_bot.lerp(c_top, weight))
	return pass_xy


func _build_destriped_grass() -> void:
	var custom_grass := SRC_FOREST_3 + "grass_meadow_tile.png"
	var raw_grass := SRC_FOREST_KIT + "grass_tile.png"
	var src_path := custom_grass if FileAccess.file_exists(_abs(custom_grass)) else raw_grass
	var base := _load_img(src_path)
	if base.get_width() != 1024 or base.get_height() != 1024:
		base.resize(1024, 1024, Image.INTERPOLATE_LANCZOS)
	base = _make_periodic_tile(base, 120)

	# Low-frequency periodic macro field: tile 3x3 at 32x32, upscale to 3072x3072, crop center 1024x1024
	var small := base.duplicate() as Image
	small.resize(32, 32, Image.INTERPOLATE_BILINEAR)
	var tiled_small := Image.create_empty(96, 96, false, Image.FORMAT_RGBA8)
	for ty in range(3):
		for tx in range(3):
			tiled_small.blit_rect(small, Rect2i(0, 0, 32, 32), Vector2i(tx * 32, ty * 32))
	tiled_small.resize(3072, 3072, Image.INTERPOLATE_CUBIC)
	var low := tiled_small.get_region(Rect2i(1024, 1024, 1024, 1024))

	var out_hd := Image.create_empty(1024, 1024, false, Image.FORMAT_RGB8)
	var target_mean := Color(0.36, 0.51, 0.125, 1.0)
	for y in range(1024):
		for x in range(1024):
			var orig := base.get_pixel(x, y)
			var l1 := low.get_pixel(x, y)
			var fine_r := orig.r - l1.r
			var fine_g := orig.g - l1.g
			var fine_b := orig.b - l1.b
			var macro_r := lerpf(target_mean.r, l1.r, 0.42)
			var macro_g := lerpf(target_mean.g, l1.g, 0.42)
			var macro_b := lerpf(target_mean.b, l1.b, 0.42)
			out_hd.set_pixel(x, y, Color(
				clampf(macro_r + fine_r * 1.04, 0.0, 1.0),
				clampf(macro_g + fine_g * 1.04, 0.0, 1.0),
				clampf(macro_b + fine_b * 1.04, 0.0, 1.0),
				1.0
			))
	out_hd = _make_periodic_tile(out_hd, 96)
	_save_img(out_hd, OUT_FOREST_3 + "sand_tile_hd.png")
	var out_px := out_hd.duplicate() as Image
	out_px.resize(512, 512, Image.INTERPOLATE_NEAREST)
	_save_img(out_px, OUT_FOREST_3 + "sand_tile_pixel.png")
	print("ok   Seamless periodic meadow grass tile from ", src_path.get_file())


func _build_clearing_and_road_joins() -> void:
	var sheet_path := SRC_FOREST_3 + "clearing_and_road_joins.png"
	if not FileAccess.file_exists(_abs(sheet_path)):
		return
	var sheet := _load_img(sheet_path)
	_key_out_bg_if_opaque(sheet)
	var sw := sheet.get_width()
	var sh := sheet.get_height()

	# Cleanly separate the 3 pieces using their exact empty channel boundary so zero neighbor pixels bleed in:
	# - Plaza is left of x = 63.2% (for y < 68.5%) and left of x = 60.2% (for y >= 68.5%)
	var plaza_src := sheet.duplicate() as Image
	for y in range(sh):
		var cut_x := int(sw * (0.632 if float(y) < float(sh) * 0.685 else 0.602))
		for x in range(cut_x, sw):
			plaza_src.set_pixel(x, y, Color(0, 0, 0, 0))

	var min_x := sw
	var min_y := sh
	var max_x := 0
	var max_y := 0
	for y in range(sh):
		for x in range(sw):
			if plaza_src.get_pixel(x, y).a > 0.04:
				min_x = mini(min_x, x)
				min_y = mini(min_y, y)
				max_x = maxi(max_x, x)
				max_y = maxi(max_y, y)
	var plaza_hd := plaza_src.get_region(Rect2i(min_x, min_y, max_x - min_x + 1, max_y - min_y + 1))
	plaza_hd.resize(800, 576, Image.INTERPOLATE_LANCZOS)

	_save_img(plaza_hd, OUT_FOREST_3 + "dirt_clearing_plaza_hd.png")
	var plaza_px := plaza_hd.duplicate() as Image
	plaza_px.resize(400, 288, Image.INTERPOLATE_NEAREST)
	_save_img(plaza_px, OUT_FOREST_3 + "dirt_clearing_plaza_pixel.png")

	# 2. Top-right region: flared bell-mouth dirt_road_join (224x168 HD = 112x84 world)
	var join_x0 := int(sw * 0.633)
	var join_y1 := int(sh * 0.61)
	var join_hd := _crop_and_fit(sheet, Rect2i(join_x0, 0, sw - join_x0, join_y1), Vector2i(224, 168))
	var join_orig := join_hd.duplicate() as Image
	for y in range(168):
		for x in range(224):
			var c := join_orig.get_pixel(x, y)
			if c.a <= 0.01:
				continue
			var u := float(x) / 223.0
			var v := (float(y) - 84.0) / 84.0
			# On the right flared arc (u > 0.54, which sits inside the dirt plaza) and the left road tip (u < 0.30),
			# replace green grass border tufts with a wrapped 2D patch of the central dirt and feather the outer edge.
			var right_arc := smoothstep(0.50, 0.68, u)
			var left_tip := 1.0 - smoothstep(0.10, 0.28, u)
			var greenness := clampf((c.g - c.r * 0.74) * 4.8, 0.0, 1.0)
			var replace_w := clampf(maxf(left_tip * greenness, right_arc * maxf(greenness, smoothstep(0.62, 0.78, u))), 0.0, 1.0)
			var sx := 78 + posmod(x - 78, 52)
			var sy := 72 + posmod(y - 72, 24)
			var inner := join_orig.get_pixel(sx, sy)
			var col := c.lerp(Color(inner.r, inner.g, inner.b, c.a), replace_w)
			# Smoothly feather the right arc (into the plaza) and left neck (into the road)
			var right_dist := sqrt(pow(maxf(0.0, u - 0.52) / 0.38, 2.0) + pow(v * 0.88, 2.0))
			var right_fade := 1.0 - smoothstep(0.52, 0.90, right_dist) if u > 0.52 else 1.0
			var left_fade := smoothstep(0.10, 0.34, u)
			join_hd.set_pixel(x, y, Color(col.r, col.g, col.b, col.a * left_fade * right_fade))

	for dir in [OUT_FOREST_KIT, OUT_FOREST_3]:
		_save_img(join_hd, dir + "dirt_road_join_hd.png")
		var join_px := join_hd.duplicate() as Image
		join_px.resize(112, 84, Image.INTERPOLATE_NEAREST)
		_save_img(join_px, dir + "dirt_road_join_pixel.png")

	# 3. Bottom-right region: tapering dirt_road_end (224x112 HD = 112x56 world)
	var end_x0 := int(sw * 0.602)
	var end_y0 := int(sh * 0.66)
	var end_hd := _crop_and_fit(sheet, Rect2i(end_x0, end_y0, sw - end_x0, sh - end_y0), Vector2i(224, 112))
	var end_orig := end_hd.duplicate() as Image
	for y in range(112):
		for x in range(224):
			var c := end_orig.get_pixel(x, y)
			if c.a <= 0.01:
				continue
			var u := float(x) / 223.0
			var v := (float(y) - 56.0) / 56.0
			var left_zone := 1.0 - smoothstep(0.08, 0.32, u)
			var greenness := clampf((c.g - c.r * 0.78) * 4.2, 0.0, 1.0)
			var inner := end_orig.get_pixel(56 + posmod(x, 40), 46 + posmod(y, 20))
			var col := c.lerp(Color(inner.r, inner.g, inner.b, c.a), left_zone * greenness)
			var left_fade := smoothstep(0.09, 0.38, u) * (1.0 - 0.5 * left_zone * clampf(absf(v) * 1.4, 0.0, 1.0))
			end_hd.set_pixel(x, y, Color(col.r, col.g, col.b, col.a * left_fade))

	for dir in [OUT_FOREST_KIT, OUT_FOREST_3]:
		_save_img(end_hd, dir + "dirt_road_end_hd.png")
		var end_px := end_hd.duplicate() as Image
		end_px.resize(112, 56, Image.INTERPOLATE_NEAREST)
		_save_img(end_px, dir + "dirt_road_end_pixel.png")
	print("ok   Sliced clearing_and_road_joins.png -> dirt_clearing_plaza, dirt_road_join, dirt_road_end")


func _build_gravel_base_and_quarry() -> void:
	var sheet_path := SRC_FOREST_3 + "gravel_base_and_quarry.png"
	if not FileAccess.file_exists(_abs(sheet_path)):
		return
	var sheet := _load_img(sheet_path)
	_key_out_bg_if_opaque(sheet)
	var sw := sheet.get_width()
	var sh := sheet.get_height()

	# Left half: gravel_pad_base (576x448 HD = 288x224 world)
	var base_hd := _crop_and_fit(sheet, Rect2i(0, 0, int(sw * 0.49), sh), Vector2i(576, 448))
	_save_img(base_hd, OUT_FOREST_3 + "gravel_pad_base_hd.png")
	var base_px := base_hd.duplicate() as Image
	base_px.resize(288, 224, Image.INTERPOLATE_NEAREST)
	_save_img(base_px, OUT_FOREST_3 + "gravel_pad_base_pixel.png")

	# Right half: gravel_field (576x416 HD = 288x208 world)
	var field_hd := _crop_and_fit(sheet, Rect2i(int(sw * 0.49), 0, sw - int(sw * 0.49), sh), Vector2i(576, 416))
	_save_img(field_hd, OUT_FOREST_3 + "gravel_field_hd.png")
	var field_px := field_hd.duplicate() as Image
	field_px.resize(288, 208, Image.INTERPOLATE_NEAREST)
	_save_img(field_px, OUT_FOREST_3 + "gravel_field_pixel.png")
	print("ok   Sliced gravel_base_and_quarry.png -> gravel_pad_base, gravel_field")


func _build_enhanced_tree_clusters() -> void:
	for cid in ["tree_cluster_large", "tree_cluster_medium", "tree_cluster_small"]:
		var img := _load_img(OUT_FOREST_KIT + "%s_hd.png" % cid)
		var w := img.get_width()
		var h := img.get_height()
		var skirt := img.duplicate() as Image
		skirt.resize(maxi(8, w / 16), maxi(8, h / 16), Image.INTERPOLATE_BILINEAR)
		skirt.resize(w, h, Image.INTERPOLATE_CUBIC)
		var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			var lower_bias := clampf((float(y) - float(h) * 0.22) / (float(h) * 0.68), 0.0, 1.0)
			for x in range(w):
				var c := img.get_pixel(x, y)
				var sk_a := skirt.get_pixel(x, y).a * lower_bias * 0.52
				var r := clampf((c.r - 0.35) * 1.08 + 0.35, 0.0, 1.0)
				var g := clampf((c.g - 0.38) * 1.10 + 0.38, 0.0, 1.0)
				var b := clampf((c.b - 0.32) * 1.06 + 0.32, 0.0, 1.0)
				var out_a := c.a + sk_a * (1.0 - c.a)
				if out_a <= 0.001:
					continue
				var bg := Color(0.04, 0.11, 0.06)
				var mix_w := c.a / out_a
				out.set_pixel(x, y, Color(
					lerpf(bg.r, r, mix_w),
					lerpf(bg.g, g, mix_w),
					lerpf(bg.b, b, mix_w),
					out_a
				))
		_save_img(out, OUT_FOREST_3 + "%s_hd.png" % cid)
		var px := out.duplicate() as Image
		px.resize(w / 2, h / 2, Image.INTERPOLATE_NEAREST)
		_save_img(px, OUT_FOREST_3 + "%s_pixel.png" % cid)
	print("ok   Enhanced tree clusters with forest-floor understory depth")


func _build_meadow_bushes_and_shrubs() -> void:
	var sheet_path := SRC_FOREST_3 + "meadow_bushes_and_shrubs.png"
	if not FileAccess.file_exists(_abs(sheet_path)):
		return
	var sheet := _load_img(sheet_path)
	_key_out_bg_if_opaque(sheet)
	var sw := sheet.get_width()
	var sh := sheet.get_height()
	var c1 := int(sw * 0.325)
	var c2 := int(sw * 0.64)
	var r1 := int(sh * 0.49)

	# 3x2 grid of painted bushes and shrubs
	var cells := [
		["meadow_bush_large", Rect2i(0, 0, c1, r1), Vector2i(112, 96)],
		["flowering_shrub", Rect2i(c1, 0, c2 - c1, r1), Vector2i(104, 88)],
		["meadow_scrub_pair", Rect2i(c2, 0, sw - c2, r1), Vector2i(136, 96)],
		["meadow_bush_small", Rect2i(0, r1, c1, sh - r1), Vector2i(88, 76)],
		["flowering_shrub_gold", Rect2i(c1, r1, c2 - c1, sh - r1), Vector2i(108, 92)],
		["bramble_fern_clump", Rect2i(c2, r1, sw - c2, sh - r1), Vector2i(116, 96)],
	]
	for item in cells:
		var pid: String = item[0]
		var rect: Rect2i = item[1]
		var hd_size: Vector2i = item[2]
		var hd := _crop_and_fit(sheet, rect, hd_size)
		var px := hd.duplicate() as Image
		px.resize(hd_size.x / 2, hd_size.y / 2, Image.INTERPOLATE_NEAREST)
		for dir in [OUT_FOREST_KIT, OUT_FOREST_3]:
			_save_img(hd, dir + "%s_hd.png" % pid)
			_save_img(px, dir + "%s_pixel.png" % pid)
	print("ok   Sliced all 6 painted bushes & shrubs from meadow_bushes_and_shrubs.png")


func _build_meadow_knoll_relief() -> void:
	var W := 512
	var H := 352
	var hd := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	for y in range(H):
		var ny := (float(y) - H * 0.5) / (H * 0.46)
		for x in range(W):
			var nx := (float(x) - W * 0.5) / (W * 0.46)
			var r2 := nx * nx + ny * ny
			if r2 >= 1.0:
				continue
			var t := 1.0 - r2
			var gx := -4.0 * t * nx
			var gy := -4.0 * t * ny
			var slope := -(gx * 0.60 + gy * 0.72)
			var delta := clampf(0.5 + slope * 0.14, 0.36, 0.66)
			var a := pow(clampf(t * 1.6, 0.0, 1.0), 1.4) * 0.82
			hd.set_pixel(x, y, Color(
				clampf(0.5 + (delta - 0.5) * 1.06, 0.0, 1.0),
				clampf(0.5 + (delta - 0.5) * 1.02, 0.0, 1.0),
				clampf(0.5 + (delta - 0.5) * 0.90, 0.0, 1.0),
				a
			))
	var px := hd.duplicate() as Image
	px.resize(W / 2, H / 2, Image.INTERPOLATE_BILINEAR)
	for dir in [OUT_FOREST_KIT, OUT_FOREST_3]:
		_save_img(hd, dir + "meadow_knoll_hd.png")
		_save_img(px, dir + "meadow_knoll_pixel.png")
	print("ok   Meadow knoll signed-delta relief piece")


func _write_new_forest_piece_scenes() -> void:
	var specs := [
		{
			"id": "dirt_road_join", "node": "DirtRoadJoin", "size": "Vector2(112, 84)",
			"role": "ground_decal", "offset": "Vector2(0, 0)", "sh_size": "Vector2(0, 0)",
			"sh_alpha": "0.0", "shade": "0.0", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.68, 0.48, 0.26, 0.55)", "tags": 'PackedStringArray("forest", "ground", "road")',
		},
		{
			"id": "dirt_road_end", "node": "DirtRoadEnd", "size": "Vector2(112, 56)",
			"role": "ground_decal", "offset": "Vector2(0, 0)", "sh_size": "Vector2(0, 0)",
			"sh_alpha": "0.0", "shade": "0.0", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.68, 0.48, 0.26, 0.45)", "tags": 'PackedStringArray("forest", "ground", "road")',
		},
		{
			"id": "meadow_bush_large", "node": "MeadowBushLarge", "size": "Vector2(56, 48)",
			"role": "prop", "offset": "Vector2(0, -6)", "sh_size": "Vector2(60, 44)",
			"sh_alpha": "0.28", "shade": "0.16", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.16, 0.38, 0.16, 0.5)", "tags": 'PackedStringArray("forest", "plants")',
		},
		{
			"id": "meadow_bush_small", "node": "MeadowBushSmall", "size": "Vector2(44, 38)",
			"role": "prop", "offset": "Vector2(0, -4)", "sh_size": "Vector2(48, 34)",
			"sh_alpha": "0.26", "shade": "0.12", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.16, 0.38, 0.16, 0.45)", "tags": 'PackedStringArray("forest", "plants")',
		},
		{
			"id": "meadow_scrub_pair", "node": "MeadowScrubPair", "size": "Vector2(68, 48)",
			"role": "prop", "offset": "Vector2(0, -5)", "sh_size": "Vector2(72, 44)",
			"sh_alpha": "0.28", "shade": "0.16", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.16, 0.38, 0.16, 0.5)", "tags": 'PackedStringArray("forest", "plants")',
		},
		{
			"id": "flowering_shrub", "node": "FloweringShrub", "size": "Vector2(52, 44)",
			"role": "prop", "offset": "Vector2(0, -5)", "sh_size": "Vector2(56, 40)",
			"sh_alpha": "0.26", "shade": "0.14", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.22, 0.44, 0.18, 0.45)", "tags": 'PackedStringArray("forest", "plants")',
		},
		{
			"id": "flowering_shrub_gold", "node": "FloweringShrubGold", "size": "Vector2(54, 46)",
			"role": "prop", "offset": "Vector2(0, -5)", "sh_size": "Vector2(58, 42)",
			"sh_alpha": "0.26", "shade": "0.14", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.26, 0.46, 0.16, 0.45)", "tags": 'PackedStringArray("forest", "plants")',
		},
		{
			"id": "bramble_fern_clump", "node": "BrambleFernClump", "size": "Vector2(58, 48)",
			"role": "prop", "offset": "Vector2(0, -4)", "sh_size": "Vector2(60, 42)",
			"sh_alpha": "0.24", "shade": "0.12", "relief_h": "0.0", "relief_r": "Vector2(110, 80)",
			"mm": "Color(0.18, 0.40, 0.16, 0.45)", "tags": 'PackedStringArray("forest", "plants")',
		},
		{
			"id": "meadow_knoll", "node": "MeadowKnoll", "size": "Vector2(256, 176)",
			"role": "dune", "offset": "Vector2(0, 0)", "sh_size": "Vector2(0, 0)",
			"sh_alpha": "0.0", "shade": "0.0", "relief_h": "0.62", "relief_r": "Vector2(118, 82)",
			"mm": "Color(0, 0, 0, 0)", "tags": 'PackedStringArray("forest", "ground", "hill")',
		},
	]
	for s in specs:
		var text := """[gd_scene format=3]

[ext_resource type="Script" path="res://scripts/rts_carbon/rts_carbon_piece.gd" id="1_piece"]
[ext_resource type="Texture2D" path="res://assets/textures/rts/forest_kit/%s_hd.png" id="2_hd"]
[ext_resource type="Texture2D" path="res://assets/textures/rts/forest_kit/%s_pixel.png" id="3_px"]

[node name="%s" type="Node2D"]
script = ExtResource("1_piece")
piece_id = "%s"
world_size = %s
layer_role = "%s"
draw_offset = %s
detailed_texture_override = ExtResource("2_hd")
pixel_texture_override = ExtResource("3_px")
blocked_poly = PackedVector2Array()
shadow_offset = Vector2(7, 5)
shadow_size = %s
shadow_alpha = %s
shade_offset = Vector2(10, 8)
shade_radii = %s
shade_strength = %s
relief_height = %s
relief_radii = %s
minimap_color = %s
canopy_fade = false
metadata/tags = %s
""" % [s["id"], s["id"], s["node"], s["id"], s["size"], s["role"], s["offset"], s["sh_size"],
		s["sh_alpha"], s["sh_size"], s["shade"], s["relief_h"], s["relief_r"], s["mm"], s["tags"]]
		var f := FileAccess.open(_abs(FOREST_PIECES_DIR + s["id"] + ".tscn"), FileAccess.WRITE)
		f.store_string(text)
		f.close()
	print("ok   Wrote 9 reusable forest kit piece scenes in ", FOREST_PIECES_DIR)
