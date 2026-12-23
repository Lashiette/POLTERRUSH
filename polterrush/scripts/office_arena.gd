class_name OfficeArena
extends Node3D

var enemy_count: int = 0
var soul_vault: SoulVault = null

const FLOOR_2_Y: float = 4.8
const FLOOR_3_Y: float = 9.6


func build_floor() -> int:
	enemy_count = 0
	_build_atrium_shell()
	_build_floors_and_ramps()
	_build_architectural_decor_and_lights()
	_build_skyline_outside()
	_build_glass_partitions()
	_build_desks_and_clutter()
	_spawn_props()
	_spawn_hunters()
	_spawn_soul_vault()
	return enemy_count


func _add_arch_wall(size: Vector3, pos: Vector3, color: Color = Color(0.95, 0.96, 0.98)) -> StaticBody3D:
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
	mi.material_override = wmat
	sb.add_child(mi)
	add_child(sb)
	return sb


func _add_static_box(size: Vector3, pos: Vector3, color: Color, rot_deg: Vector3 = Vector3.ZERO, outline: float = 0.0, emission: Color = Color.BLACK, emission_e: float = 0.0) -> StaticBody3D:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1 # Environment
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
	mi.material_override = PropFactory.make_toon_material(color, 0.05, 0.62, emission, emission_e, outline, Color(0.5, 0.8, 1.0), 0.14)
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
	var wall_white := Color(0.95, 0.96, 0.98)
	var accent_red := Color(0.95, 0.18, 0.16)
	var dark_frame := Color(0.14, 0.16, 0.21)

	# Ground Floor (Floor 1: y = 0.0, covering z = +18 to -54)
	_add_tiled_slab(Vector3(40.0, 1.0, 74.0), Vector3(0, -0.5, -18.0))

	# Towering 3-Story Atrium Ceiling with Skylight Beams (y = 17.5m!)
	var beam_mat := PropFactory.make_toon_material(dark_frame, 0.3, 0.4, Color.BLACK, 0.0, 0.0)
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = Color(0.96, 0.99, 1.0)
	led_mat.emission_enabled = true
	led_mat.emission = Color(0.85, 0.96, 1.0)
	led_mat.emission_energy_multiplier = 2.8
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for z_beam in [12.0, 2.0, -8.0, -18.0, -28.0, -38.0, -48.0]:
		_add_decor_box(Vector3(40.0, 0.65, 0.8), Vector3(0, 17.2, z_beam), beam_mat)
		_add_decor_box(Vector3(24.0, 0.14, 0.42), Vector3(0, 16.8, z_beam), led_mat)

	# South Wall (behind spawn) & North Wall (behind Floor 3 Penthouse) using architectural paneled wall shader!
	_add_arch_wall(Vector3(40.0, 18.0, 1.0), Vector3(0, 9.0, 18.5), wall_white)
	_add_arch_wall(Vector3(40.0, 18.0, 1.0), Vector3(0, 9.0, -54.5), wall_white)

	# Bold Mirror's Edge Red Vertical Stripes on North Penthouse Wall
	_add_arch_wall(Vector3(11.0, 17.0, 0.3), Vector3(-13.5, 8.5, -53.8), accent_red)
	_add_arch_wall(Vector3(11.0, 17.0, 0.3), Vector3(13.5, 8.5, -53.8), accent_red)

	# 3-Story Panoramic Skyscraper Windows on East & West!
	var window_glass_mat := StandardMaterial3D.new()
	window_glass_mat.albedo_color = Color(0.75, 0.92, 1.0, 0.10)
	window_glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	window_glass_mat.roughness = 0.05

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

		# Floor-line steel spandrels at each tier
		for tier_y in [0.4, FLOOR_2_Y, FLOOR_3_Y, 17.2]:
			_add_decor_box(Vector3(0.55, 0.45, 74.0), Vector3(side_x, tier_y, -18.0), beam_mat)
		_add_decor_box(Vector3(0.10, 17.0, 72.0), Vector3(side_x, 8.8, -18.0), window_glass_mat)
		for mz in range(-50, 18, 8):
			_add_decor_box(Vector3(0.42, 17.5, 0.36), Vector3(side_x, 8.8, float(mz)), beam_mat)

	# Four giant 3-story structural atrium columns with glowing tier rings
	var pillar_col := Color(0.86, 0.89, 0.94)
	for p_pos in [
		Vector3(-9.5, 8.6, -4.0), Vector3(9.5, 8.6, -4.0),
		Vector3(-9.5, 8.6, -30.0), Vector3(9.5, 8.6, -30.0),
	]:
		_add_static_box(Vector3(1.3, 17.2, 1.3), p_pos, pillar_col, Vector3.ZERO, 0.02)
		for ring_y in [0.15, FLOOR_2_Y + 0.12, FLOOR_3_Y + 0.12]:
			_add_static_box(Vector3(1.44, 0.22, 1.44), Vector3(p_pos.x, ring_y, p_pos.z), Color(0.10, 0.86, 1.0), Vector3.ZERO, 0.0, Color(0.10, 0.86, 1.0), 1.6)


func _build_floors_and_ramps() -> void:
	var dark_edge := Color(0.15, 0.18, 0.24)
	var ramp_col := Color(1.0, 0.78, 0.08)
	var accent_red := Color(0.95, 0.18, 0.16)
	var wall_white := Color(0.95, 0.96, 0.98)

	# --- FLOOR 1 START CORRIDOR FRAMES ---
	_add_arch_wall(Vector3(13.0, 4.2, 0.8), Vector3(-13.0, 2.1, 7.5), wall_white)
	_add_arch_wall(Vector3(13.0, 4.2, 0.8), Vector3(13.0, 2.1, 7.5), wall_white)
	_add_static_box(Vector3(12.2, 0.5, 0.9), Vector3(0, 3.65, 7.5), accent_red)

	var hint := Label3D.new()
	hint.text = "CIEĽ HORE NA 3. PODLAŽÍ: ROZBI VITRÍNU A ZÍSKAJ SPÄŤ SVOJU RUKU!\n[RMB] PRESKOČ NA STOLIČKU  •  [E] PRILEP HASIČÁK  •  [LMB] PRERAZ SKLO!"
	hint.font_size = 46
	hint.outline_size = 14
	hint.modulate = Color(1.0, 0.94, 0.22)
	hint.outline_modulate = Color(0.05, 0.06, 0.09)
	hint.position = Vector3(0, 4.85, 7.5)
	add_child(hint)

	# --- RAMPS: FLOOR 1 (y=0.0) -> FLOOR 2 (y=4.8) ---
	# Smooth 22-deg wide launch ramps on West & East (bottom z=-1.9, top z=-14.1 flush at y=4.8!)
	for side_x in [-13.5, 13.5]:
		_add_static_box(Vector3(4.8, 0.35, 13.2), Vector3(side_x, 2.24, -8.0), ramp_col, Vector3(22.0, 0.0, 0.0), 0.022)

	# --- FLOOR 2 MEZZANINE DECKS (y = 4.8) ---
	# West Wing (x = -19.5 .. -6.5, z = -14 .. -31)
	_add_tiled_slab(Vector3(13.0, 0.5, 17.5), Vector3(-13.0, FLOOR_2_Y - 0.25, -22.75))
	# East Wing — Breakroom Combo Balcony (x = +6.5 .. +19.5, z = -14 .. -31)
	_add_tiled_slab(Vector3(13.0, 0.5, 17.5), Vector3(13.0, FLOOR_2_Y - 0.25, -22.75))
	# Center North Connector on Floor 2 (x = -6.5 .. +6.5, z = -26 .. -31)
	_add_tiled_slab(Vector3(13.0, 0.5, 5.5), Vector3(0.0, FLOOR_2_Y - 0.25, -28.75))

	# Clean floor-edge trim & Tier 2 sign
	_add_static_box(Vector3(13.2, 0.25, 0.35), Vector3(-13.0, FLOOR_2_Y - 0.1, -14.0), dark_edge)
	_add_static_box(Vector3(13.2, 0.25, 0.35), Vector3(13.0, FLOOR_2_Y - 0.1, -14.0), dark_edge)

	# Kitchen Combo Counter on Floor 2 East Wing!
	_add_static_box(Vector3(2.2, 1.1, 10.5), Vector3(17.6, FLOOR_2_Y + 0.55, -22.5), Color(0.18, 0.22, 0.28), Vector3.ZERO, 0.02)
	_add_static_box(Vector3(2.35, 0.12, 10.7), Vector3(17.6, FLOOR_2_Y + 1.14, -22.5), Color(0.96, 0.97, 0.99))
	var kitchen_sign := Label3D.new()
	kitchen_sign.text = "⚡ 2. PODLAŽIE: KUCHYNKA KOMB ⚡"
	kitchen_sign.font_size = 54
	kitchen_sign.outline_size = 14
	kitchen_sign.modulate = Color(1.0, 0.86, 0.12)
	kitchen_sign.position = Vector3(15.6, FLOOR_2_Y + 3.2, -22.5)
	kitchen_sign.rotation_degrees = Vector3(0, -90, 0)
	add_child(kitchen_sign)

	# --- RAMPS: FLOOR 2 (y=4.8) -> FLOOR 3 (y=9.6) ---
	# Sweeping twin yellow Sky-Ramps climbing straight to the 3rd-Floor Penthouse!
	for side_x in [-13.5, 13.5]:
		_add_static_box(Vector3(4.8, 0.35, 13.2), Vector3(side_x, FLOOR_2_Y + 2.24, -32.0), ramp_col, Vector3(22.0, 0.0, 0.0), 0.022)

	# --- FLOOR 3 PENTHOUSE DECK (y = 9.6, z = -37.5 .. -54.0) ---
	_add_tiled_slab(Vector3(39.0, 0.6, 16.5), Vector3(0.0, FLOOR_3_Y - 0.3, -45.75))
	_add_static_box(Vector3(39.0, 0.30, 0.45), Vector3(0.0, FLOOR_3_Y - 0.1, -37.5), Color(1.0, 0.84, 0.12), Vector3.ZERO, 0.0, Color(1.0, 0.82, 0.1), 1.6)

	# Penthouse Elevator Backdrop behind the Soul Vault
	_add_static_box(Vector3(4.8, 4.2, 0.45), Vector3(0, FLOOR_3_Y + 2.1, -53.6), dark_edge, Vector3.ZERO, 0.024)
	_add_static_box(Vector3(5.2, 0.24, 0.55), Vector3(0, FLOOR_3_Y + 4.3, -53.55), Color(0.12, 0.96, 1.0), Vector3.ZERO, 0.0, Color(0.12, 0.96, 1.0), 2.4)
	var elev_lbl := Label3D.new()
	elev_lbl.text = "▲ VÝŤAH → SEKTOR 2 (KUCHYŇA) ▲"
	elev_lbl.font_size = 66
	elev_lbl.outline_size = 14
	elev_lbl.modulate = Color(0.15, 0.96, 1.0)
	elev_lbl.position = Vector3(0, FLOOR_3_Y + 5.1, -53.2)
	add_child(elev_lbl)


func _build_architectural_decor_and_lights() -> void:
	# Real-time ReflectionProbe so marble floors, glass, and chrome reflect the sunlit skyscraper atrium!
	var probe := ReflectionProbe.new()
	probe.size = Vector3(44.0, 20.0, 76.0)
	probe.position = Vector3(0.0, 8.5, -18.0)
	probe.intensity = 0.85
	probe.enable_shadows = false
	add_child(probe)

	# Interior architectural lighting pools (warm sunset accent + crisp cool cyan office ceiling lights)
	var light_specs := [
		{"pos": Vector3(0.0, 4.2, 11.0), "col": Color(0.88, 0.96, 1.0), "e": 2.4, "r": 16.0},
		{"pos": Vector3(0.0, 4.2, -5.0), "col": Color(0.85, 0.94, 1.0), "e": 2.6, "r": 18.0},
		{"pos": Vector3(14.5, FLOOR_2_Y + 3.4, -22.0), "col": Color(1.0, 0.84, 0.55), "e": 3.4, "r": 16.0}, # Warm Kitchen glow
		{"pos": Vector3(-13.0, FLOOR_2_Y + 3.4, -22.0), "col": Color(0.80, 0.94, 1.0), "e": 2.6, "r": 16.0},
		{"pos": Vector3(0.0, FLOOR_3_Y + 4.8, -44.0), "col": Color(1.0, 0.92, 0.75), "e": 3.0, "r": 22.0},
	]
	for ls in light_specs:
		var ol := OmniLight3D.new()
		ol.position = ls["pos"]
		ol.light_color = ls["col"]
		ol.light_energy = float(ls["e"])
		ol.omni_range = float(ls["r"])
		ol.omni_attenuation = 1.35
		add_child(ol)

	# Stylish dark-navy corporate carpet zones on Floor 2 & Floor 3
	var carpet_mat := StandardMaterial3D.new()
	carpet_mat.albedo_color = Color(0.14, 0.20, 0.32)
	carpet_mat.roughness = 0.92
	_add_decor_box(Vector3(9.5, 0.04, 13.5), Vector3(-13.5, FLOOR_2_Y + 0.02, -22.5), carpet_mat)
	_add_decor_box(Vector3(14.0, 0.04, 9.0), Vector3(0.0, FLOOR_3_Y + 0.02, -45.5), carpet_mat)

	# Warm modern wood-slat accent panels on Spawn Wall & Floor 3 Executive Wall
	var wood_mat := StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.66, 0.42, 0.22)
	wood_mat.roughness = 0.52
	for wx in range(-18, -7, 1):
		_add_decor_box(Vector3(0.32, 3.8, 0.16), Vector3(float(wx) + 0.4, 2.0, 8.0), wood_mat)
		_add_decor_box(Vector3(0.32, 3.8, 0.16), Vector3(float(-wx) - 0.4, 2.0, 8.0), wood_mat)

	# Sleek glass balcony railings with chrome handrails along Floor 2 & Floor 3 atrium edges!
	var rail_glass := StandardMaterial3D.new()
	rail_glass.albedo_color = Color(0.55, 0.90, 1.0, 0.22)
	rail_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rail_glass.roughness = 0.08
	var chrome := StandardMaterial3D.new()
	chrome.albedo_color = Color(0.88, 0.92, 0.96)
	chrome.metallic = 0.85
	chrome.roughness = 0.16
	for rail_spec in [
		{"pos": Vector3(-13.0, FLOOR_2_Y + 0.55, -14.1), "size": Vector3(12.4, 1.0, 0.08)},
		{"pos": Vector3(13.0, FLOOR_2_Y + 0.55, -14.1), "size": Vector3(12.4, 1.0, 0.08)},
		{"pos": Vector3(-12.0, FLOOR_3_Y + 0.55, -37.6), "size": Vector3(13.5, 1.0, 0.08)},
		{"pos": Vector3(12.0, FLOOR_3_Y + 0.55, -37.6), "size": Vector3(13.5, 1.0, 0.08)},
	]:
		var rp: Vector3 = rail_spec["pos"]
		var rs: Vector3 = rail_spec["size"]
		_add_decor_box(rs, rp, rail_glass)
		_add_decor_box(Vector3(rs.x, 0.08, 0.14), rp + Vector3(0, 0.52, 0), chrome)

	# Satirical Corporate B.O.O. Wall Posters (world-building + diegetic combo hints!)
	_add_office_poster(Vector3(-11.5, 2.5, 7.95), Vector3.ZERO, "⚠️ OZNAM AGENTÚRY B.O.O.\nNEVKLADAJ KOV DO MIKROVLNKY!\n(HROZÍ PLAZMOVÝ VÝBUCH)", Color(0.85, 0.22, 1.0))
	_add_office_poster(Vector3(11.5, 2.5, 7.95), Vector3.ZERO, "⚠️ BEZPEČNOSŤ PRÁCE\nHRIANKOVAČ NEPATRÍ K VODE!\n(10,000V ELEKTROŠOK)", Color(0.12, 0.94, 1.0))
	_add_office_poster(Vector3(-13.5, FLOOR_3_Y + 3.2, -53.55), Vector3.ZERO, "🏆 ZAMESTNANEC MESIACA\nVYSÁVAČ #04 — 42 DUCHOV", Color(1.0, 0.84, 0.14))


func _add_office_poster(pos: Vector3, rot_deg: Vector3, text: String, accent: Color) -> void:
	var frame := StandardMaterial3D.new()
	frame.albedo_color = Color(0.08, 0.10, 0.14)
	var bg := StandardMaterial3D.new()
	bg.albedo_color = Color(0.14, 0.17, 0.24)
	bg.emission_enabled = true
	bg.emission = accent * 0.25
	bg.emission_energy_multiplier = 0.6
	var pnode := Node3D.new()
	pnode.position = pos
	pnode.rotation_degrees = rot_deg
	add_child(pnode)

	var fm := MeshInstance3D.new()
	var fb := BoxMesh.new()
	fb.size = Vector3(3.6, 2.1, 0.08)
	fm.mesh = fb
	fm.material_override = frame
	pnode.add_child(fm)

	var bm := MeshInstance3D.new()
	var bb := BoxMesh.new()
	bb.size = Vector3(3.3, 1.82, 0.10)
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
	rng.seed = 2026
	var facade_shader: Shader = load("res://shaders/skyscraper_facade.gdshader")
	var bldg_cols := [
		Color(0.14, 0.18, 0.28),
		Color(0.18, 0.22, 0.34),
		Color(0.12, 0.14, 0.22),
		Color(0.24, 0.22, 0.34),
	]
	var beacon_red := StandardMaterial3D.new()
	beacon_red.albedo_color = Color(1.0, 0.18, 0.14)
	beacon_red.emission_enabled = true
	beacon_red.emission = Color(1.0, 0.15, 0.12)
	beacon_red.emission_energy_multiplier = 3.2
	beacon_red.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for side in [-1.0, 1.0]:
		for i in range(14):
			var bx: float = side * rng.randf_range(34.0, 82.0)
			var bz: float = rng.randf_range(-88.0, 34.0)
			var bw: float = rng.randf_range(9.0, 19.0)
			var bd: float = rng.randf_range(9.0, 19.0)
			var bh: float = rng.randf_range(55.0, 138.0)
			var bmat := ShaderMaterial.new()
			bmat.shader = facade_shader
			bmat.set_shader_parameter("base_color", bldg_cols[i % bldg_cols.size()])
			bmat.set_shader_parameter("seed_offset", float(i) * 3.17 + side * 7.0)
			_add_decor_box(Vector3(bw, bh, bd), Vector3(bx, bh * 0.5 - 38.0, bz), bmat)
			# Glowing rooftop antenna / aviation beacon
			_add_decor_box(Vector3(0.45, 5.5, 0.45), Vector3(bx, bh - 35.5, bz), beacon_red)


func _build_glass_partitions() -> void:
	var glass_specs := [
		# Floor 1: Iconic starter glass breach!
		{"pos": Vector3(0.0, 1.7, 7.5), "size": Vector3(12.0, 3.4, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(-5.0, 1.6, -2.5), "size": Vector3(6.2, 3.2, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(5.0, 1.6, -2.5), "size": Vector3(6.2, 3.2, 0.16), "rot": Vector3.ZERO},

		# Floor 2: HORIZONTAL BREAKABLE GLASS SKYBRIDGES across the open atrium!
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -17.0), "size": Vector3(12.6, 0.20, 4.6), "rot": Vector3.ZERO},
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -23.0), "size": Vector3(12.6, 0.20, 4.6), "rot": Vector3.ZERO},
		# Floor 2: Vertical glass walls on mezzanine wings
		{"pos": Vector3(-11.5, FLOOR_2_Y + 1.6, -21.0), "size": Vector3(6.8, 3.2, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(11.5, FLOOR_2_Y + 1.6, -21.0), "size": Vector3(6.8, 3.2, 0.16), "rot": Vector3.ZERO},

		# Floor 3: Executive Glass Wall guarding the Soul Vault!
		{"pos": Vector3(0.0, FLOOR_3_Y + 1.7, -39.5), "size": Vector3(13.5, 3.4, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(-8.5, FLOOR_3_Y + 1.7, -44.0), "size": Vector3(8.0, 3.4, 0.16), "rot": Vector3(0, 90, 0)},
		{"pos": Vector3(8.5, FLOOR_3_Y + 1.7, -44.0), "size": Vector3(8.0, 3.4, 0.16), "rot": Vector3(0, 90, 0)},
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


func _build_desks_and_clutter() -> void:
	var desk_top := Color(0.95, 0.96, 0.98)
	var desk_leg := Color(0.18, 0.20, 0.25)

	var desk_positions := [
		# Floor 1 desks
		Vector3(-6.0, 0.0, 1.5),
		Vector3(6.0, 0.0, 1.5),
		Vector3(-5.0, 0.0, -14.0),
		Vector3(5.0, 0.0, -14.0),
		# Floor 2 desks
		Vector3(-14.0, FLOOR_2_Y, -18.0),
		Vector3(-14.0, FLOOR_2_Y, -25.0),
		# Floor 3 executive desks
		Vector3(-12.5, FLOOR_3_Y, -44.5),
		Vector3(12.5, FLOOR_3_Y, -44.5),
	]
	for d_pos in desk_positions:
		_add_static_box(Vector3(3.2, 0.14, 1.4), d_pos + Vector3(0, 0.85, 0), desk_top, Vector3.ZERO, 0.015)
		_add_static_box(Vector3(0.16, 0.82, 1.2), d_pos + Vector3(-1.45, 0.41, 0), desk_leg)
		_add_static_box(Vector3(0.16, 0.82, 1.2), d_pos + Vector3(1.45, 0.41, 0), desk_leg)
		_spawn_clutter("monitor", d_pos + Vector3(-0.65, 0.92, 0.0), randf_range(-15, 15))
		_spawn_clutter("paper_stack", d_pos + Vector3(0.45, 0.92, 0.12), randf_range(0, 360))
		_spawn_clutter("coffee", d_pos + Vector3(1.10, 0.92, -0.22))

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
	# === FLOOR 1 (Instant Turbo Drift Combo + Vertical Catapult!) ===
	_spawn_prop("chair", Vector3(-1.1, 0.6, 11.2))
	_spawn_prop("extinguisher", Vector3(1.4, 0.6, 10.6))
	_spawn_prop("chair", Vector3(3.4, 0.6, 12.2))
	_spawn_prop("toaster", Vector3(0.0, 0.6, -6.5)) # Catapult straight up to Floor 2!
	_spawn_prop("chair", Vector3(-12.5, 0.6, -0.5))
	_spawn_prop("extinguisher", Vector3(12.5, 0.6, -0.5))
	_spawn_prop("microwave", Vector3(-3.0, 0.6, -10.0))
	_spawn_prop("metal_bin", Vector3(3.0, 0.6, -10.0))

	# === FLOOR 2 (Mezzanine, Skybridge Grapple Anchors & Kitchen Combo Lab!) ===
	# Grapple-zip targets right on the Floor 2 ledge (visible from Floor 1!)
	_spawn_prop("chair", Vector3(0.0, FLOOR_2_Y + 0.6, -15.2))
	_spawn_prop("extinguisher", Vector3(-9.5, FLOOR_2_Y + 0.6, -15.5))
	_spawn_prop("chair", Vector3(9.5, FLOOR_2_Y + 0.6, -15.5))
	# Kitchen Combo Lab (East Wing)
	_spawn_prop("microwave", Vector3(15.2, FLOOR_2_Y + 1.55, -19.5))
	_spawn_prop("metal_bin", Vector3(14.2, FLOOR_2_Y + 0.6, -21.2))
	_spawn_prop("toaster", Vector3(15.2, FLOOR_2_Y + 1.55, -24.0))
	_spawn_prop("water_cooler", Vector3(14.2, FLOOR_2_Y + 0.9, -26.0))
	# West Wing & North Connector
	_spawn_prop("microwave", Vector3(-11.5, FLOOR_2_Y + 0.6, -22.5))
	_spawn_prop("metal_bin", Vector3(-9.8, FLOOR_2_Y + 0.6, -23.5))
	_spawn_prop("toaster", Vector3(0.0, FLOOR_2_Y + 0.6, -28.0)) # Catapult up to Floor 3!

	# === FLOOR 3 (Executive Penthouse & Soul Vault Grapple Anchors!) ===
	# Ledge anchors so Ghostrunner players can RMB-Zip straight from Floor 2 to Floor 3!
	_spawn_prop("chair", Vector3(-3.2, FLOOR_3_Y + 0.6, -38.2))
	_spawn_prop("extinguisher", Vector3(3.2, FLOOR_3_Y + 0.6, -38.2))
	_spawn_prop("microwave", Vector3(-6.0, FLOOR_3_Y + 0.6, -42.5))
	_spawn_prop("metal_bin", Vector3(-4.2, FLOOR_3_Y + 0.6, -43.5))
	_spawn_prop("toaster", Vector3(6.0, FLOOR_3_Y + 0.6, -42.5))
	_spawn_prop("water_cooler", Vector3(4.5, FLOOR_3_Y + 0.9, -43.8))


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

	# Floor 2 (3 Hunters — guarding skybridges & kitchen)
	_spawn_hunter("sweeper", Vector3(-11.0, FLOOR_2_Y + 0.1, -18.5))
	_spawn_hunter("sweeper", Vector3(11.0, FLOOR_2_Y + 0.1, -22.0))
	_spawn_hunter("sniper", Vector3(0.0, FLOOR_2_Y + 0.1, -28.5))

	# Floor 3 Penthouse Vault Defenders (2 Hunters flanking the Soul Vault!)
	_spawn_hunter("sweeper", Vector3(-3.5, FLOOR_3_Y + 0.1, -42.0))
	_spawn_hunter("sniper", Vector3(4.0, FLOOR_3_Y + 0.1, -46.5))


func _spawn_soul_vault() -> void:
	soul_vault = SoulVault.new()
	soul_vault.position = Vector3(0.0, FLOOR_3_Y, -45.5)
	add_child(soul_vault)
