extends SceneTree
## Builds the popped-colour unit sheets, enhanced forest textures, and new reusable forest kit pieces
## for RTS Mission 1 - Forest 3 Argon.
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
	_build_marker_stone_plaza_and_road_join()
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
				# Match the electric royal sapphire blue of Blue's Field HQ banner & flag (h ~ 0.603)
				nh = lerpf(c.h, 0.603, 0.74 * weight)
				var sat_gain := 1.54 if is_tank else 1.44
				var sat_lift := 0.22 if is_tank else 0.19
				var val_gain := 1.34 if is_tank else 1.38
				var val_lift := 0.11 if is_tank else 0.16
				ns = clampf(c.s * (1.0 + (sat_gain - 1.0) * weight) + sat_lift * weight, 0.0, 0.98)
				nv = clampf(c.v * (1.0 + (val_gain - 1.0) * weight) + val_lift * weight, 0.0, 1.0)
			if is_commander:
				# Brighten the Blue Commander's warm ivory scarf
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
	# Start directly from raw source grass_tile.png so we don't inherit make_forest_kit.py's 512px roll seam
	var custom_grass := SRC_FOREST_3 + "grass_meadow_tile.png"
	var raw_grass := SRC_FOREST_KIT + "grass_tile.png"
	var src_path := custom_grass if FileAccess.file_exists(_abs(custom_grass)) else (raw_grass if FileAccess.file_exists(_abs(raw_grass)) else (OUT_FOREST_KIT + "sand_tile_hd.png"))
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
	var target_mean := Color(0.41, 0.53, 0.135, 1.0)
	for y in range(1024):
		for x in range(1024):
			var orig := base.get_pixel(x, y)
			var l1 := low.get_pixel(x, y)
			var fine_r := orig.r - l1.r
			var fine_g := orig.g - l1.g
			var fine_b := orig.b - l1.b
			# Gently flatten the diagonal macro yellow wave toward target_mean while keeping natural patches
			var macro_r := lerpf(target_mean.r, l1.r, 0.35)
			var macro_g := lerpf(target_mean.g, l1.g, 0.35)
			var macro_b := lerpf(target_mean.b, l1.b, 0.35)
			out_hd.set_pixel(x, y, Color(
				clampf(macro_r + fine_r * 1.06, 0.0, 1.0),
				clampf(macro_g + fine_g * 1.06, 0.0, 1.0),
				clampf(macro_b + fine_b * 1.06, 0.0, 1.0),
				1.0
			))
	out_hd = _make_periodic_tile(out_hd, 96)
	_save_img(out_hd, OUT_FOREST_3 + "sand_tile_hd.png")
	var out_px := out_hd.duplicate() as Image
	out_px.resize(512, 512, Image.INTERPOLATE_NEAREST)
	_save_img(out_px, OUT_FOREST_3 + "sand_tile_pixel.png")
	print("ok   De-striped lush meadow grass tile (Detailed & Pixel)")


func _stamp_alpha(dst: Image, src: Image, dst_pos: Vector2i, tint := Color.WHITE) -> void:
	var sw := src.get_width()
	var sh := src.get_height()
	var dw := dst.get_width()
	var dh := dst.get_height()
	for y in range(sh):
		var dy := dst_pos.y + y
		if dy < 0 or dy >= dh:
			continue
		for x in range(sw):
			var dx := dst_pos.x + x
			if dx < 0 or dx >= dw:
				continue
			var s := src.get_pixel(x, y) * tint
			if s.a <= 0.001:
				continue
			var d := dst.get_pixel(dx, dy)
			var out_a := s.a + d.a * (1.0 - s.a)
			var out_rgb := (Color(s.r, s.g, s.b) * s.a + Color(d.r, d.g, d.b) * d.a * (1.0 - s.a)) / maxf(out_a, 0.0001)
			dst.set_pixel(dx, dy, Color(out_rgb.r, out_rgb.g, out_rgb.b, out_a))


func _build_marker_stone_plaza_and_road_join() -> void:
	var plaza := _load_img(OUT_FOREST_KIT + "dirt_clearing_plaza_hd.png")
	var boulder := _load_img(OUT_FOREST_KIT + "mossy_boulder_hd.png")
	var pw := plaza.get_width()
	var ph := plaza.get_height()

	# Prepare a pale limestone marker stone sprite from the painted boulder
	var stone_a := boulder.duplicate() as Image
	stone_a.resize(16, 13, Image.INTERPOLATE_LANCZOS)
	var stone_b := stone_a.duplicate() as Image
	stone_b.flip_x()
	for s_img: Image in [stone_a, stone_b]:
		for y in range(s_img.get_height()):
			for x in range(s_img.get_width()):
				var c: Color = s_img.get_pixel(x, y)
				if c.a <= 0.01:
					continue
				# Desaturate green moss into warm pale grey-cream marker limestone
				var lum: float = c.get_luminance()
				var nr := clampf(lerpf(c.r, lum, 0.72) * 1.32 + 0.10, 0.0, 1.0)
				var ng := clampf(lerpf(c.g, lum, 0.76) * 1.28 + 0.09, 0.0, 1.0)
				var nb := clampf(lerpf(c.b, lum, 0.68) * 1.24 + 0.07, 0.0, 1.0)
				s_img.set_pixel(x, y, Color(nr, ng, nb, c.a))

	# Dark shadow stamp for each marker stone
	var shadow_stamp := stone_a.duplicate() as Image
	for y in range(shadow_stamp.get_height()):
		for x in range(shadow_stamp.get_width()):
			var a := shadow_stamp.get_pixel(x, y).a
			shadow_stamp.set_pixel(x, y, Color(0.12, 0.08, 0.04, a * 0.48))

	# Place 26 pale marker stones along the painted outer rim of the dirt clearing (skipping road entries)
	var num_stones := 26
	for i in range(num_stones):
		var ang := (float(i) / float(num_stones)) * TAU + sin(float(i) * 3.7) * 0.02
		var deg := fposmod(rad_to_deg(ang), 360.0)
		# Leave gaps for the SW road mouth (~118-146 deg) and East road mouth (~340-15 deg)
		if (deg >= 114.0 and deg <= 148.0) or deg >= 338.0 or deg <= 14.0:
			continue
		var dir := Vector2(cos(ang), sin(ang))
		var rim_r := 0.42
		for step in range(30):
			var r_try := 0.30 + float(step) * 0.006
			var sx := clampi(int(round(pw * (0.5 + dir.x * r_try))), 0, pw - 1)
			var sy := clampi(int(round(ph * (0.5 + dir.y * r_try))), 0, ph - 1)
			if plaza.get_pixel(sx, sy).a < 0.48:
				rim_r = r_try - 0.015
				break
		var cx := int(round(pw * (0.5 + dir.x * rim_r)))
		var cy := int(round(ph * (0.5 + dir.y * rim_r)))
		var st := stone_a if (i % 2 == 0) else stone_b
		_stamp_alpha(plaza, shadow_stamp, Vector2i(cx - 8 + 3, cy - 6 + 2))
		_stamp_alpha(plaza, st, Vector2i(cx - 8, cy - 6))

	_save_img(plaza, OUT_FOREST_3 + "dirt_clearing_plaza_hd.png")
	var plaza_px := plaza.duplicate() as Image
	plaza_px.resize(pw / 2, ph / 2, Image.INTERPOLATE_NEAREST)
	_save_img(plaza_px, OUT_FOREST_3 + "dirt_clearing_plaza_pixel.png")

	# Build the flared bell-mouth dirt_road_join piece (224x168 HD = 112x84 world)
	var road := _load_img(OUT_FOREST_KIT + "road_strip_hd.png")
	var road_scaled := road.duplicate() as Image
	road_scaled.resize(224, 168, Image.INTERPOLATE_LANCZOS)
	var join_hd := Image.create_empty(224, 168, false, Image.FORMAT_RGBA8)
	for y in range(168):
		var v := (float(y) - 84.0) / 84.0
		for x in range(224):
			var u := float(x) / 223.0
			var half_w := 0.36 + 0.44 * pow(u, 1.25) + sin(float(x) * 0.13 + float(y) * 0.09) * 0.03
			var rad_y := absf(v) / maxf(half_w, 0.1)
			var rad_x := absf(u - 0.5) / 0.48
			var ellip := sqrt(rad_x * rad_x * 0.85 + rad_y * rad_y)
			var a := clampf(1.0 - smoothstep(0.38, 0.94, ellip), 0.0, 1.0) * 0.88
			if a <= 0.001:
				continue
			var pc := plaza.get_pixel(pw / 2 - 112 + x, ph / 2 - 84 + y)
			var rc := road_scaled.get_pixel(x, y)
			var col := pc.lerp(rc, 0.25 * (1.0 - u))
			join_hd.set_pixel(x, y, Color(col.r, col.g, col.b, a))
	for dir in [OUT_FOREST_KIT, OUT_FOREST_3]:
		_save_img(join_hd, dir + "dirt_road_join_hd.png")
		var join_px := join_hd.duplicate() as Image
		join_px.resize(112, 84, Image.INTERPOLATE_NEAREST)
		_save_img(join_px, dir + "dirt_road_join_pixel.png")
	print("ok   Marker-stone dirt plaza and flared dirt_road_join piece")


func _build_enhanced_tree_clusters() -> void:
	for cid in ["tree_cluster_large", "tree_cluster_medium", "tree_cluster_small"]:
		var img := _load_img(OUT_FOREST_KIT + "%s_hd.png" % cid)
		var w := img.get_width()
		var h := img.get_height()
		# Soft low-res alpha for dark understory forest-floor skirt under the lower trunk core
		var skirt := img.duplicate() as Image
		skirt.resize(maxi(8, w / 16), maxi(8, h / 16), Image.INTERPOLATE_BILINEAR)
		skirt.resize(w, h, Image.INTERPOLATE_CUBIC)
		var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
		for y in range(h):
			var lower_bias := clampf((float(y) - float(h) * 0.22) / (float(h) * 0.68), 0.0, 1.0)
			for x in range(w):
				var c := img.get_pixel(x, y)
				var sk_a := skirt.get_pixel(x, y).a * lower_bias * 0.52
				# Deepen pine shadow contrast & warm sunlit crown highlights slightly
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
	# Compose standalone meadow_bush_large (112x96 HD) and flowering_shrub (104x88 HD) from the
	# owner's painted broadleaf, verge and wildflower sheets in forest_kit
	var broad := _load_img(OUT_FOREST_KIT + "broadleaf_tree_hd.png")
	var verge := _load_img(OUT_FOREST_KIT + "forest_verge_hd.png")
	var flowers := _load_img(OUT_FOREST_KIT + "grass_flowers_hd.png")

	var bush_hd := broad.duplicate() as Image
	bush_hd.resize(112, 96, Image.INTERPOLATE_LANCZOS)
	var v_crop := verge.get_region(Rect2i(verge.get_width() / 4, 0, mini(160, verge.get_width() / 2), verge.get_height()))
	v_crop.resize(96, 68, Image.INTERPOLATE_LANCZOS)
	for y in range(68):
		var ny := (float(y) - 34.0) / 34.0
		for x in range(96):
			var nx := (float(x) - 48.0) / 48.0
			var falloff := 1.0 - smoothstep(0.55, 0.96, sqrt(nx * nx + ny * ny))
			var c := v_crop.get_pixel(x, y)
			v_crop.set_pixel(x, y, Color(c.r, c.g, c.b, c.a * falloff))
	_stamp_alpha(bush_hd, v_crop, Vector2i(8, 18), Color(1.0, 1.02, 0.96, 0.85))

	var shrub_hd := bush_hd.duplicate() as Image
	shrub_hd.resize(104, 88, Image.INTERPOLATE_LANCZOS)
	var fl_a := flowers.duplicate() as Image
	fl_a.resize(58, 44, Image.INTERPOLATE_LANCZOS)
	var fl_b := fl_a.duplicate() as Image
	fl_b.flip_x()
	_stamp_alpha(shrub_hd, fl_a, Vector2i(14, 14), Color(1.08, 1.08, 1.05, 0.95))
	_stamp_alpha(shrub_hd, fl_b, Vector2i(34, 24), Color(1.08, 1.08, 1.05, 0.92))

	for dir in [OUT_FOREST_KIT, OUT_FOREST_3]:
		_save_img(bush_hd, dir + "meadow_bush_large_hd.png")
		var bush_px := bush_hd.duplicate() as Image
		bush_px.resize(56, 48, Image.INTERPOLATE_NEAREST)
		_save_img(bush_px, dir + "meadow_bush_large_pixel.png")

		_save_img(shrub_hd, dir + "flowering_shrub_hd.png")
		var shrub_px := shrub_hd.duplicate() as Image
		shrub_px.resize(52, 44, Image.INTERPOLATE_NEAREST)
		_save_img(shrub_px, dir + "flowering_shrub_pixel.png")
	print("ok   Meadow bush and flowering shrub pieces")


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
			# Analytic gradient of height = t^2 -> d/dx = -4*t*nx, d/dy = -4*t*ny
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
			"id": "meadow_bush_large", "node": "MeadowBushLarge", "size": "Vector2(56, 48)",
			"role": "prop", "offset": "Vector2(0, -6)", "sh_size": "Vector2(60, 44)",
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
	print("ok   Wrote 4 reusable forest kit piece scenes in ", FOREST_PIECES_DIR)
