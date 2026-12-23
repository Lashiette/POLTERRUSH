class_name OfficeArena
extends Node3D

var enemy_count: int = 0
var sector_num: int = 1
var soul_vault: SoulVault = null
var elevator_portal: ElevatorPortal = null

const FLOOR_2_Y: float = 4.8
const FLOOR_3_Y: float = 9.6


func build_sector(p_sector: int = 1) -> int:
	sector_num = p_sector
	enemy_count = 0
	_build_atrium_shell()
	_build_floors_and_ramps()
	_build_architectural_decor_and_lights()
	_build_skyline_outside()
	_build_glass_partitions()
	_build_furniture_and_clutter()
	_spawn_props()
	_spawn_hunters()
	_spawn_soul_vault_and_elevator()
	return enemy_count


func _accent_col() -> Color:
	return Color(0.10, 0.92, 1.0) if sector_num == 1 else Color(1.0, 0.36, 0.08)


func _secondary_col() -> Color:
	return Color(1.0, 0.16, 0.42) if sector_num == 1 else Color(1.0, 0.84, 0.12)


func _add_static_box(size: Vector3, pos: Vector3, color: Color, rot_deg: Vector3 = Vector3.ZERO, outline: float = 0.0, emission: Color = Color.BLACK, emission_e: float = 0.0) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	sb.position = pos
	sb.rotation_degrees = rot_deg
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	col.shape = bs
	sb.add_child(col)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = PropFactory.make_toon_material(color, 0.15, 0.45, emission, emission_e, outline, _accent_col(), 0.25)
	sb.add_child(mi)
	add_child(sb)
	return sb


func _add_arch_wall(size: Vector3, pos: Vector3, color: Color = Color(0.13, 0.16, 0.23)) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.position = pos
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	col.shape = bs
	sb.add_child(col)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var wmat := ShaderMaterial.new()
	wmat.shader = load("res://shaders/arch_wall.gdshader")
	wmat.set_shader_parameter("wall_color", color)
	wmat.set_shader_parameter("trim_glow", _accent_col())
	mi.material_override = wmat
	sb.add_child(mi)
	add_child(sb)
	return sb


func _add_tiled_slab(size: Vector3, pos: Vector3) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.position = pos
	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	col.shape = bs
	sb.add_child(col)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	var floor_mat := ShaderMaterial.new()
	floor_mat.shader = load("res://shaders/office_floor.gdshader")
	floor_mat.set_shader_parameter("stripe_color", _accent_col())
	if sector_num == 2:
		floor_mat.set_shader_parameter("tile_a", Color(0.15, 0.11, 0.12, 1.0))
		floor_mat.set_shader_parameter("tile_b", Color(0.09, 0.07, 0.08, 1.0))
	mi.material_override = floor_mat
	sb.add_child(mi)
	add_child(sb)
	return sb


func _add_decor_box(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	add_child(mi)
	return mi


func _build_atrium_shell() -> void:
	var wall_dark := Color(0.13, 0.15, 0.22) if sector_num == 1 else Color(0.18, 0.12, 0.13)
	var dark_steel := Color(0.08, 0.09, 0.13)
	var accent := _accent_col()
	var secondary := _secondary_col()

	# Glossy dark cyberpunk marble Ground Floor
	_add_tiled_slab(Vector3(40.0, 1.0, 74.0), Vector3(0, -0.5, -18.0))

	# Towering 3-Story Neon Skylight Ceiling Beams (y = 17.5m)
	var beam_mat := PropFactory.make_toon_material(dark_steel, 0.4, 0.35, Color.BLACK, 0.0, 0.0)
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = accent
	led_mat.emission_enabled = true
	led_mat.emission = accent
	led_mat.emission_energy_multiplier = 3.2
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for z_beam in [12.0, 2.0, -8.0, -18.0, -28.0, -38.0, -48.0]:
		_add_decor_box(Vector3(40.0, 0.65, 0.8), Vector3(0, 17.2, z_beam), beam_mat)
		_add_decor_box(Vector3(24.0, 0.14, 0.38), Vector3(0, 16.8, z_beam), led_mat)

	# South & North Perimeter Walls
	_add_arch_wall(Vector3(40.0, 18.0, 1.0), Vector3(0, 9.0, 18.5), wall_dark)
	_add_arch_wall(Vector3(40.0, 18.0, 1.0), Vector3(0, 9.0, -54.5), wall_dark)

	# Bold Neon Accent Vertical Monoliths on North Wall
	_add_static_box(Vector3(0.45, 16.5, 0.45), Vector3(-7.5, 8.5, -53.7), secondary, Vector3.ZERO, 0.0, secondary, 3.0)
	_add_static_box(Vector3(0.45, 16.5, 0.45), Vector3(7.5, 8.5, -53.7), secondary, Vector3.ZERO, 0.0, secondary, 3.0)

	# 3-Story RAIN-STREAKED Panoramic Night Skyscraper Windows!
	var rain_mat := ShaderMaterial.new()
	rain_mat.shader = load("res://shaders/rain_window.gdshader")
	rain_mat.set_shader_parameter("rain_color", accent)

	for side_x in [-19.8, 19.8]:
		var boundary := StaticBody3D.new()
		boundary.collision_layer = 1
		boundary.position = Vector3(side_x, 9.0, -18.0)
		var bcol := CollisionShape3D.new()
		var bbs := BoxShape3D.new()
		bbs.size = Vector3(0.6, 18.0, 74.0)
		bcol.shape = bbs
		boundary.add_child(bcol)
		add_child(boundary)

		for tier_y in [0.4, FLOOR_2_Y, FLOOR_3_Y, 17.2]:
			_add_decor_box(Vector3(0.55, 0.45, 74.0), Vector3(side_x, tier_y, -18.0), beam_mat)
		_add_decor_box(Vector3(0.10, 17.0, 72.0), Vector3(side_x, 8.8, -18.0), rain_mat)
		for mz in range(-50, 18, 8):
			_add_decor_box(Vector3(0.42, 17.5, 0.36), Vector3(side_x, 8.8, float(mz)), beam_mat)

	# Four 3-Story Neon Columns
	for p_pos in [
		Vector3(-9.5, 8.6, -4.0), Vector3(9.5, 8.6, -4.0),
		Vector3(-9.5, 8.6, -30.0), Vector3(9.5, 8.6, -30.0),
	]:
		_add_static_box(Vector3(1.3, 17.2, 1.3), p_pos, Color(0.14, 0.16, 0.22), Vector3.ZERO, 0.015)
		for ring_y in [0.18, FLOOR_2_Y + 0.14, FLOOR_3_Y + 0.14]:
			_add_static_box(Vector3(1.44, 0.20, 1.44), Vector3(p_pos.x, ring_y, p_pos.z), accent, Vector3.ZERO, 0.0, accent, 2.4)


func _build_floors_and_ramps() -> void:
	var wall_dark := Color(0.14, 0.16, 0.24) if sector_num == 1 else Color(0.18, 0.12, 0.13)
	var accent := _accent_col()
	var secondary := _secondary_col()
	var ramp_col := Color(1.0, 0.78, 0.08) if sector_num == 1 else Color(1.0, 0.40, 0.08)

	# Floor 1 Start Corridor Frames
	_add_arch_wall(Vector3(13.0, 4.2, 0.8), Vector3(-13.0, 2.1, 7.5), wall_dark)
	_add_arch_wall(Vector3(13.0, 4.2, 0.8), Vector3(13.0, 2.1, 7.5), wall_dark)
	_add_static_box(Vector3(12.2, 0.42, 0.9), Vector3(0, 3.65, 7.5), secondary, Vector3.ZERO, 0.0, secondary, 2.2)

	var hint := Label3D.new()
	if sector_num == 1:
		hint.text = "SEKTOR 1: NOČNÁ KANCELÁRIA  •  DRŽ [SPACE] = LIETANIE!\nZBIERKA KOMB: [RMB] STOLIČKA + [E] HASIČÁK → PORAZ MINI-BOSSA NA 3. PODLAŽÍ!"
	else:
		hint.text = "🔥 SEKTOR 2: NEÓNOVÁ KUCHYŇA  •  ZÍSKAJ NOHY (WALL-RUN & DOUBLE-JUMP)!\nNOVÉ KOMBÁ: FRITÉZA+VODA • PLYN+HRIANKOVAČ • MIXÉR+KOV!"
	hint.font_size = 46
	hint.outline_size = 14
	hint.modulate = Color(1.0, 0.94, 0.22)
	hint.outline_modulate = Color(0.03, 0.04, 0.07)
	hint.position = Vector3(0, 4.9, 7.5)
	add_child(hint)

	# Ramps Floor 1 -> Floor 2
	for side_x in [-13.5, 13.5]:
		_add_static_box(Vector3(4.8, 0.35, 13.2), Vector3(side_x, 2.24, -8.0), ramp_col, Vector3(22.0, 0.0, 0.0), 0.018, ramp_col, 0.35)

	# Floor 2 Mezzanine Decks (y = 4.8)
	_add_tiled_slab(Vector3(13.0, 0.5, 17.5), Vector3(-13.0, FLOOR_2_Y - 0.25, -22.75))
	_add_tiled_slab(Vector3(13.0, 0.5, 17.5), Vector3(13.0, FLOOR_2_Y - 0.25, -22.75))
	_add_tiled_slab(Vector3(13.0, 0.5, 5.5), Vector3(0.0, FLOOR_2_Y - 0.25, -28.75))

	# Floor 2 East Wing Kitchen Counter (using real CC0 Kenney GLB cabinets!)
	for kz in [-17.5, -20.5, -23.5, -26.5]:
		var cab := PropFactory.build_decor_glb("kitchenCabinetDrawer.glb", 1.15, -90.0)
		if cab != null:
			cab.position = Vector3(17.4, FLOOR_2_Y, kz)
			add_child(cab)
		var hood := PropFactory.build_decor_glb("hoodLarge.glb", 1.1, -90.0)
		if hood != null and sector_num == 2:
			hood.position = Vector3(17.4, FLOOR_2_Y + 2.7, kz)
			add_child(hood)
	_add_static_box(Vector3(2.2, 1.12, 11.5), Vector3(17.4, FLOOR_2_Y + 0.56, -22.0), Color(0.10, 0.12, 0.16))

	var zone2_lbl := Label3D.new()
	zone2_lbl.text = "⚡ 2. PODLAŽIE: LABORATÓRIUM KOMB ⚡" if sector_num == 1 else "🔥 2. PODLAŽIE: VARNÁ LINKA KOMB 🔥"
	zone2_lbl.font_size = 54
	zone2_lbl.outline_size = 14
	zone2_lbl.modulate = Color(1.0, 0.86, 0.14)
	zone2_lbl.position = Vector3(15.2, FLOOR_2_Y + 3.4, -22.0)
	zone2_lbl.rotation_degrees = Vector3(0, -90, 0)
	add_child(zone2_lbl)

	# Ramps Floor 2 -> Floor 3
	for side_x in [-13.5, 13.5]:
		_add_static_box(Vector3(4.8, 0.35, 13.2), Vector3(side_x, FLOOR_2_Y + 2.24, -32.0), ramp_col, Vector3(22.0, 0.0, 0.0), 0.018, ramp_col, 0.35)

	# Floor 3 Penthouse Arena (y = 9.6)
	_add_tiled_slab(Vector3(39.0, 0.6, 16.5), Vector3(0.0, FLOOR_3_Y - 0.3, -45.75))
	_add_static_box(Vector3(39.0, 0.28, 0.45), Vector3(0.0, FLOOR_3_Y - 0.1, -37.5), accent, Vector3.ZERO, 0.0, accent, 2.6)


func _build_architectural_decor_and_lights() -> void:
	var accent := _accent_col()
	var secondary := _secondary_col()

	var probe := ReflectionProbe.new()
	probe.size = Vector3(44.0, 20.0, 76.0)
	probe.position = Vector3(0.0, 8.5, -18.0)
	probe.intensity = 1.0
	probe.enable_shadows = false
	add_child(probe)

	# Dramatic Neon-Noir interior light pools!
	var light_specs := [
		{"pos": Vector3(0.0, 4.4, 11.5), "col": accent, "e": 3.4, "r": 18.0},
		{"pos": Vector3(0.0, 4.8, -5.0), "col": Color(0.55, 0.80, 1.0), "e": 3.0, "r": 20.0},
		{"pos": Vector3(14.5, FLOOR_2_Y + 3.5, -22.0), "col": Color(1.0, 0.56, 0.18), "e": 4.4, "r": 18.0},
		{"pos": Vector3(-13.5, FLOOR_2_Y + 3.5, -22.0), "col": secondary, "e": 3.4, "r": 18.0},
		{"pos": Vector3(0.0, FLOOR_3_Y + 5.0, -44.0), "col": Color(1.0, 0.85, 0.45), "e": 4.2, "r": 24.0},
	]
	for ls in light_specs:
		var ol := OmniLight3D.new()
		ol.position = ls["pos"]
		ol.light_color = ls["col"]
		ol.light_energy = float(ls["e"])
		ol.omni_range = float(ls["r"])
		ol.omni_attenuation = 1.25
		add_child(ol)

	# Glass Balcony Safety Railings with Neon Chrome Handrails
	var rail_glass := StandardMaterial3D.new()
	rail_glass.albedo_color = Color(accent.r, accent.g, accent.b, 0.18)
	rail_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rail_glass.roughness = 0.06
	var rail_top := StandardMaterial3D.new()
	rail_top.albedo_color = accent
	rail_top.emission_enabled = true
	rail_top.emission = accent
	rail_top.emission_energy_multiplier = 2.0
	for rail_spec in [
		{"pos": Vector3(-13.0, FLOOR_2_Y + 0.55, -14.1), "size": Vector3(12.4, 1.0, 0.08)},
		{"pos": Vector3(13.0, FLOOR_2_Y + 0.55, -14.1), "size": Vector3(12.4, 1.0, 0.08)},
		{"pos": Vector3(-12.0, FLOOR_3_Y + 0.55, -37.6), "size": Vector3(13.5, 1.0, 0.08)},
		{"pos": Vector3(12.0, FLOOR_3_Y + 0.55, -37.6), "size": Vector3(13.5, 1.0, 0.08)},
	]:
		var rp: Vector3 = rail_spec["pos"]
		var rs: Vector3 = rail_spec["size"]
		_add_decor_box(rs, rp, rail_glass)
		_add_decor_box(Vector3(rs.x, 0.08, 0.14), rp + Vector3(0, 0.52, 0), rail_top)

	# Glowing B.O.O. Neon Wall Posters
	if sector_num == 1:
		_add_office_poster(Vector3(-11.5, 2.5, 7.98), Vector3.ZERO, "⚠️ OZNAM B.O.O.\nNEVKLADAJ KOV DO MIKROVLNKY!\n(PLAZMOVÝ VÝBUCH)", Color(0.85, 0.25, 1.0))
		_add_office_poster(Vector3(11.5, 2.5, 7.98), Vector3.ZERO, "⚠️ BEZPEČNOSŤ PRÁCE\nHRIANKOVAČ + VODA = 10,000V!", Color(0.14, 0.96, 1.0))
	else:
		_add_office_poster(Vector3(-11.5, 2.5, 7.98), Vector3.ZERO, "🔥 KUCHYNSKÝ ZÁKAZ\nNELEJ VODU DO FRITÉZY!\n(TUKOVÁ OHNIVÁ GUĽA)", Color(1.0, 0.42, 0.08))
		_add_office_poster(Vector3(11.5, 2.5, 7.98), Vector3.ZERO, "🌪️ POZOR V KUCHYNI\nMIXÉR + KOV = BEYBLADE!\nPLYN + HRIANKOVAČ = TORPÉDO!", Color(0.32, 1.0, 0.58))


func _add_office_poster(pos: Vector3, rot_deg: Vector3, text: String, accent: Color) -> void:
	var frame := StandardMaterial3D.new()
	frame.albedo_color = Color(0.05, 0.06, 0.09)
	var bg := StandardMaterial3D.new()
	bg.albedo_color = Color(0.09, 0.11, 0.17)
	bg.emission_enabled = true
	bg.emission = accent * 0.35
	bg.emission_energy_multiplier = 0.8
	var pnode := Node3D.new()
	pnode.position = pos
	pnode.rotation_degrees = rot_deg
	add_child(pnode)

	var fm := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(3.8, 2.1, 0.08)
	fm.mesh = fb
	fm.material_override = frame
	pnode.add_child(fm)

	var bm := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(3.5, 1.82, 0.10)
	bm.mesh = bb
	bm.material_override = bg
	pnode.add_child(bm)

	var lbl := Label3D.new()
	lbl.text = text
	lbl.font_size = 38
	lbl.outline_size = 10
	lbl.modulate = accent
	lbl.position = Vector3(0, 0, 0.07)
	pnode.add_child(lbl)


func _build_skyline_outside() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026 + sector_num * 99
	var facade_shader: Shader = load("res://shaders/skyscraper_facade.gdshader")
	var bldg_cols := [
		Color(0.07, 0.09, 0.16),
		Color(0.10, 0.12, 0.22),
		Color(0.06, 0.07, 0.13),
		Color(0.14, 0.10, 0.20),
	]
	var beacon_col := StandardMaterial3D.new()
	beacon_col.albedo_color = _secondary_col()
	beacon_col.emission_enabled = true
	beacon_col.emission = _secondary_col()
	beacon_col.emission_energy_multiplier = 4.0
	beacon_col.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for side in [-1.0, 1.0]:
		for i in range(15):
			var bx: float = side * rng.randf_range(34.0, 86.0)
			var bz: float = rng.randf_range(-90.0, 36.0)
			var bw: float = rng.randf_range(9.0, 19.0)
			var bd: float = rng.randf_range(9.0, 19.0)
			var bh: float = rng.randf_range(60.0, 145.0)
			var bmat := ShaderMaterial.new()
			bmat.shader = facade_shader
			bmat.set_shader_parameter("base_color", bldg_cols[i % bldg_cols.size()])
			bmat.set_shader_parameter("seed_offset", float(i) * 3.17 + side * 7.0)
			_add_decor_box(Vector3(bw, bh, bd), Vector3(bx, bh * 0.5 - 38.0, bz), bmat)
			_add_decor_box(Vector3(0.45, 6.0, 0.45), Vector3(bx, bh - 35.0, bz), beacon_col)


func _build_glass_partitions() -> void:
	var glass_specs := [
		{"pos": Vector3(0.0, 1.7, 7.5), "size": Vector3(12.0, 3.4, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(-5.0, 1.6, -2.5), "size": Vector3(6.2, 3.2, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(5.0, 1.6, -2.5), "size": Vector3(6.2, 3.2, 0.16), "rot": Vector3.ZERO},
		# Horizontal Breakable Glass Skybridges on Floor 2!
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -17.0), "size": Vector3(12.6, 0.20, 4.6), "rot": Vector3.ZERO},
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -23.0), "size": Vector3(12.6, 0.20, 4.6), "rot": Vector3.ZERO},
		{"pos": Vector3(-11.5, FLOOR_2_Y + 1.6, -21.0), "size": Vector3(6.8, 3.2, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(11.5, FLOOR_2_Y + 1.6, -21.0), "size": Vector3(6.8, 3.2, 0.16), "rot": Vector3.ZERO},
		# Floor 3 Boss Arena Glass Front
		{"pos": Vector3(0.0, FLOOR_3_Y + 1.7, -39.5), "size": Vector3(13.5, 3.4, 0.16), "rot": Vector3.ZERO},
	]
	for spec in glass_specs:
		var g := BreakableGlass.new()
		g.pane_size = spec["size"]
		g.position = spec["pos"]
		g.rotation_degrees = spec["rot"]
		add_child(g)


func _spawn_clutter(c_type: String, pos: Vector3, rot_y: float = 0.0) -> void:
	var c := OfficeClutter.new()
	c.clutter_type = c_type
	c.position = pos
	c.rotation_degrees = Vector3(0, rot_y, 0)
	add_child(c)


func _build_furniture_and_clutter() -> void:
	# REAL Sculpted CC0 Kenney Desks, Sofas, Bookcases & Kitchen Islands!
	var desk_positions := [
		Vector3(-6.2, 0.0, 1.5),
		Vector3(6.2, 0.0, 1.5),
		Vector3(-5.2, 0.0, -14.0),
		Vector3(5.2, 0.0, -14.0),
		Vector3(-14.2, FLOOR_2_Y, -18.0),
		Vector3(-14.2, FLOOR_2_Y, -25.0),
		Vector3(-13.0, FLOOR_3_Y, -44.5),
		Vector3(13.0, FLOOR_3_Y, -44.5),
	]
	for d_pos in desk_positions:
		var glb_file := "desk.glb" if sector_num == 1 else "kitchenCabinet.glb"
		var d_vis := PropFactory.build_decor_glb(glb_file, 0.92, 0.0)
		if d_vis != null:
			d_vis.position = d_pos
			d_vis.scale = Vector3(1.5, 1.0, 1.3)
			add_child(d_vis)
		# Invisible clean collision box matching desk
		var col_b := StaticBody3D.new()
		col_b.collision_layer = 1
		col_b.position = d_pos + Vector3(0, 0.45, 0)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.4, 0.9, 1.3)
		cs.shape = bs
		col_b.add_child(cs)
		add_child(col_b)

		_spawn_clutter("monitor" if sector_num == 1 else "coffee", d_pos + Vector3(-0.55, 0.92, 0.0), randf_range(-15, 15))
		_spawn_clutter("paper_stack", d_pos + Vector3(0.45, 0.92, 0.12), randf_range(0, 360))

	# Real CC0 Bookcases & Lounge Sofas along walls for rich architectural depth!
	for sx in [-17.5, 17.5]:
		var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.3, 90.0 if sx < 0 else -90.0)
		if bk != null:
			bk.position = Vector3(sx, 0.0, 12.0)
			add_child(bk)
	var sofa := PropFactory.build_decor_glb("loungeSofa.glb", 1.1, 0.0)
	if sofa != null:
		sofa.position = Vector3(-14.0, FLOOR_3_Y, -50.5)
		add_child(sofa)

	for p_pos in [
		Vector3(-5.5, 0.0, 10.5), Vector3(5.5, 0.0, 10.5),
		Vector3(-8.0, FLOOR_2_Y, -15.0), Vector3(8.0, FLOOR_2_Y, -15.0),
		Vector3(-6.2, FLOOR_3_Y, -49.5), Vector3(6.2, FLOOR_3_Y, -49.5),
	]:
		_spawn_clutter("plant", p_pos)


func _spawn_prop(p_type: String, pos: Vector3) -> void:
	var p := PropItem.new()
	p.prop_type = p_type
	p.position = pos
	add_child(p)


func _spawn_props() -> void:
	if sector_num == 1:
		# === SECTOR 1: NIGHT OFFICE (Clear, readable combo pairs!) ===
		_spawn_prop("chair", Vector3(-1.1, 0.6, 11.2))
		_spawn_prop("extinguisher", Vector3(1.4, 0.6, 10.6))
		_spawn_prop("chair", Vector3(3.4, 0.6, 12.2))
		_spawn_prop("toaster", Vector3(0.0, 0.6, -6.5))
		_spawn_prop("chair", Vector3(-12.5, 0.6, -0.5))
		_spawn_prop("extinguisher", Vector3(12.5, 0.6, -0.5))
		_spawn_prop("microwave", Vector3(-2.5, 0.6, -10.0))
		_spawn_prop("metal_bin", Vector3(2.0, 0.6, -10.0))

		# Floor 2
		_spawn_prop("chair", Vector3(0.0, FLOOR_2_Y + 0.6, -15.2))
		_spawn_prop("extinguisher", Vector3(-9.5, FLOOR_2_Y + 0.6, -15.5))
		_spawn_prop("chair", Vector3(9.5, FLOOR_2_Y + 0.6, -15.5))
		_spawn_prop("microwave", Vector3(15.0, FLOOR_2_Y + 1.55, -19.5))
		_spawn_prop("metal_bin", Vector3(14.0, FLOOR_2_Y + 0.6, -21.2))
		_spawn_prop("toaster", Vector3(15.0, FLOOR_2_Y + 1.55, -24.0))
		_spawn_prop("water_cooler", Vector3(14.0, FLOOR_2_Y + 0.9, -26.0))
		_spawn_prop("microwave", Vector3(-11.5, FLOOR_2_Y + 0.6, -22.5))
		_spawn_prop("metal_bin", Vector3(-9.6, FLOOR_2_Y + 0.6, -23.5))
		_spawn_prop("toaster", Vector3(0.0, FLOOR_2_Y + 0.6, -28.0))

		# Floor 3 (Boss Arena Combos!)
		_spawn_prop("chair", Vector3(-3.2, FLOOR_3_Y + 0.6, -38.2))
		_spawn_prop("extinguisher", Vector3(3.2, FLOOR_3_Y + 0.6, -38.2))
		_spawn_prop("microwave", Vector3(-6.2, FLOOR_3_Y + 0.6, -42.5))
		_spawn_prop("metal_bin", Vector3(-4.4, FLOOR_3_Y + 0.6, -43.5))
		_spawn_prop("toaster", Vector3(6.2, FLOOR_3_Y + 0.6, -42.5))
		_spawn_prop("water_cooler", Vector3(4.5, FLOOR_3_Y + 0.9, -43.8))
	else:
		# === SECTOR 2: NEON RESTAURANT KITCHEN (All 3 New Kitchen Combos!) ===
		# Start Breach Pair: Blender + Metal Bin (Metal Beyblade!) + Gas Canister + Toaster (Rocket Torpedo!)
		_spawn_prop("blender", Vector3(-1.4, 0.6, 11.4))
		_spawn_prop("metal_bin", Vector3(1.2, 0.6, 11.0))
		_spawn_prop("gas_canister", Vector3(-3.6, 0.6, 12.2))
		_spawn_prop("toaster", Vector3(3.4, 0.6, 12.0))

		# Floor 1 Kitchen Floor: Deep Fryer + Water Cooler (Grease Fireball!)
		_spawn_prop("deep_fryer", Vector3(-2.6, 0.6, -8.5))
		_spawn_prop("water_cooler", Vector3(2.4, 0.9, -8.5))
		_spawn_prop("gas_canister", Vector3(-12.5, 0.6, -0.5))
		_spawn_prop("toaster", Vector3(12.5, 0.6, -0.5))

		# Floor 2 Cooking Line Combo Playground
		_spawn_prop("blender", Vector3(0.0, FLOOR_2_Y + 0.6, -15.2))
		_spawn_prop("metal_bin", Vector3(-9.5, FLOOR_2_Y + 0.6, -15.5))
		_spawn_prop("gas_canister", Vector3(9.5, FLOOR_2_Y + 0.6, -15.5))
		_spawn_prop("deep_fryer", Vector3(15.0, FLOOR_2_Y + 1.55, -19.5))
		_spawn_prop("water_cooler", Vector3(14.0, FLOOR_2_Y + 0.9, -21.8))
		_spawn_prop("gas_canister", Vector3(14.5, FLOOR_2_Y + 0.6, -24.5))
		_spawn_prop("toaster", Vector3(15.0, FLOOR_2_Y + 1.55, -26.5))
		_spawn_prop("blender", Vector3(-11.5, FLOOR_2_Y + 0.6, -22.5))
		_spawn_prop("metal_bin", Vector3(-9.5, FLOOR_2_Y + 0.6, -23.5))
		_spawn_prop("toaster", Vector3(0.0, FLOOR_2_Y + 0.6, -28.0))

		# Floor 3 Pyro-Chef Boss Arena Combos!
		_spawn_prop("deep_fryer", Vector3(-4.0, FLOOR_3_Y + 0.6, -38.4))
		_spawn_prop("water_cooler", Vector3(-2.0, FLOOR_3_Y + 0.9, -38.4))
		_spawn_prop("gas_canister", Vector3(3.5, FLOOR_3_Y + 0.6, -38.4))
		_spawn_prop("toaster", Vector3(5.2, FLOOR_3_Y + 0.6, -38.4))
		_spawn_prop("blender", Vector3(-6.2, FLOOR_3_Y + 0.6, -43.5))
		_spawn_prop("metal_bin", Vector3(-4.5, FLOOR_3_Y + 0.6, -44.2))
		_spawn_prop("microwave", Vector3(6.2, FLOOR_3_Y + 0.6, -43.5))
		_spawn_prop("metal_bin", Vector3(4.5, FLOOR_3_Y + 0.6, -44.2))


func _spawn_hunter(h_type: String, pos: Vector3) -> void:
	var h := GhostHunter.new()
	h.hunter_type = h_type
	h.position = pos
	add_child(h)
	enemy_count += 1


func _spawn_hunters() -> void:
	# Floor 1 (2 Hunters)
	_spawn_hunter("sweeper", Vector3(0.0, 0.1, 2.2))
	_spawn_hunter("sniper", Vector3(-10.5, 0.1, -6.0))

	# Floor 2 (3 Hunters)
	_spawn_hunter("sweeper", Vector3(-11.0, FLOOR_2_Y + 0.1, -18.5))
	_spawn_hunter("sweeper", Vector3(11.0, FLOOR_2_Y + 0.1, -22.0))
	_spawn_hunter("sniper", Vector3(0.0, FLOOR_2_Y + 0.1, -28.5))

	# Floor 3 Penthouse: 1 Support Hunter + THE SECTOR MINI-BOSS!
	_spawn_hunter("sniper", Vector3(7.5, FLOOR_3_Y + 0.1, -46.5))
	var boss_type := "boss_shield" if sector_num == 1 else "boss_pyro"
	_spawn_hunter(boss_type, Vector3(0.0, FLOOR_3_Y + 0.1, -42.5))


func _spawn_soul_vault_and_elevator() -> void:
	soul_vault = SoulVault.new()
	if sector_num == 1:
		soul_vault.part_id = "left_hand"
		soul_vault.part_name = "PRÍZRAČNÁ RUKA (1/5 ČLOVEKA)"
		soul_vault.ability_desc = "Odomknuté: +60% Magnetický dosah [E] + Prízračná ruka!"
	else:
		soul_vault.part_id = "legs"
		soul_vault.part_name = "PRÍZRAČNÉ NOHY (2/5 ČLOVEKA)"
		soul_vault.ability_desc = "Odomknuté: Ghostrunner WALL-RUN & DOUBLE-JUMP!"
	soul_vault.requires_boss_defeat = true
	soul_vault.position = Vector3(0.0, FLOOR_3_Y, -46.8)
	add_child(soul_vault)

	# Physical Sliding Elevator Portal right behind the Soul Vault!
	elevator_portal = ElevatorPortal.new()
	elevator_portal.position = Vector3(0.0, FLOOR_3_Y, -53.2)
	add_child(elevator_portal)
