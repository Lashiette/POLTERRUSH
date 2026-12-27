class_name OfficeArena
extends Node3D

static var _arch_wall_shader: Shader = null
static var _office_floor_shader: Shader = null
static var _rain_window_shader: Shader = null
static var _facade_shader: Shader = null
static var _server_rack_shader: Shader = null
static var _holo_sign_shader: Shader = null
static var _godray_shader: Shader = null

var enemy_count: int = 0
var sector_num: int = 1
var soul_vault: SoulVault = null
var elevator_portal: ElevatorPortal = null
var market_terminal: BlackMarketTerminal = null

const FLOOR_2_Y: float = 5.4
const FLOOR_3_Y: float = 10.8
const CEIL_Y: float = 20.5


static func clear_cache() -> void:
	_arch_wall_shader = null
	_office_floor_shader = null
	_rain_window_shader = null
	_facade_shader = null
	_server_rack_shader = null
	_holo_sign_shader = null
	_godray_shader = null


static func _ensure_shaders() -> void:
	if _arch_wall_shader == null:
		_arch_wall_shader = load("res://shaders/arch_wall.gdshader")
	if _office_floor_shader == null:
		_office_floor_shader = load("res://shaders/office_floor.gdshader")
	if _rain_window_shader == null:
		_rain_window_shader = load("res://shaders/rain_window.gdshader")
	if _facade_shader == null:
		_facade_shader = load("res://shaders/skyscraper_facade.gdshader")
	if _server_rack_shader == null:
		_server_rack_shader = load("res://shaders/server_rack.gdshader")
	if _holo_sign_shader == null:
		_holo_sign_shader = load("res://shaders/holo_sign.gdshader")
	if _godray_shader == null:
		_godray_shader = load("res://shaders/godray.gdshader")


func build_sector(p_sector: int = 1, decorative_only: bool = false) -> int:
	_ensure_shaders()
	sector_num = p_sector
	enemy_count = 0
	_build_atrium_shell()
	_build_multi_room_architecture()
	_build_lighting_godrays_and_atmosphere()
	_build_skyline_outside()
	_build_glass_partitions()
	_build_furniture_and_clutter()
	if not decorative_only:
		_spawn_lobby_terminal_and_debt_holo()
		_spawn_props()
		_spawn_hunters()
		_spawn_soul_vault_and_elevator()
	return enemy_count


func _accent_col() -> Color:
	return Color(0.10, 0.92, 1.0) if sector_num == 1 else Color(1.0, 0.44, 0.10)


func _secondary_col() -> Color:
	return Color(0.28, 0.56, 1.0) if sector_num == 1 else Color(1.0, 0.78, 0.22)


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
	mi.material_override = PropFactory.make_toon_material(color, 0.22, 0.40, emission, emission_e, outline, _accent_col(), 0.20)
	sb.add_child(mi)
	add_child(sb)
	return sb


func _add_arch_wall(size: Vector3, pos: Vector3, color: Color = Color(0.09, 0.10, 0.14)) -> StaticBody3D:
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
	wmat.shader = _arch_wall_shader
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
	floor_mat.shader = _office_floor_shader
	floor_mat.set_shader_parameter("stripe_color", _accent_col())
	if sector_num == 2:
		floor_mat.set_shader_parameter("tile_a", Color(0.11, 0.08, 0.09, 1.0))
		floor_mat.set_shader_parameter("tile_b", Color(0.07, 0.05, 0.06, 1.0))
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


func _add_server_rack(pos: Vector3, rot_y: float = 0.0) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.position = pos + Vector3(0, 1.95, 0)
	sb.rotation_degrees = Vector3(0, rot_y, 0)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.55, 3.9, 1.1)
	cs.shape = bs
	sb.add_child(cs)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = bs.size
	mi.mesh = bm
	var smat := ShaderMaterial.new()
	smat.shader = _server_rack_shader
	smat.set_shader_parameter("led_primary", _accent_col())
	mi.material_override = smat
	sb.add_child(mi)
	add_child(sb)


func _add_holo_billboard(pos: Vector3, size: Vector2, title: String, col: Color, rot_y: float = 0.0) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees = Vector3(0, rot_y, 0)
	add_child(n)

	var mi := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = size
	mi.mesh = qm
	var hmat := ShaderMaterial.new()
	hmat.shader = _holo_sign_shader
	hmat.set_shader_parameter("holo_color", col)
	hmat.set_shader_parameter("opacity", 0.78)
	mi.material_override = hmat
	n.add_child(mi)

	var lbl := Label3D.new()
	lbl.text = title
	lbl.font_size = 56
	lbl.outline_size = 12
	lbl.outline_modulate = Color(0.02, 0.03, 0.06)
	lbl.modulate = Color(0.95, 0.98, 1.0, 0.98).lerp(col, 0.35)
	lbl.position = Vector3(0, 0, 0.06)
	n.add_child(lbl)


func _add_ramp_with_trim(pos: Vector3, width: float = 5.0, length: float = 14.5, pitch_deg: float = 22.0) -> void:
	var ramp_col := Color(0.10, 0.12, 0.16) if sector_num == 1 else Color(0.14, 0.10, 0.10)
	var accent := _accent_col()
	var ramp := _add_static_box(Vector3(width, 0.36, length), pos, ramp_col, Vector3(pitch_deg, 0.0, 0.0), 0.012)
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = accent
	trim_mat.emission_enabled = true
	trim_mat.emission = accent
	trim_mat.emission_energy_multiplier = 2.2
	trim_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for sx in [-width * 0.48, width * 0.48]:
		var strip := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.12, 0.08, length - 0.1)
		strip.mesh = bm
		strip.material_override = trim_mat
		strip.position = Vector3(sx, 0.20, 0.0)
		ramp.add_child(strip)


func _add_godray_shaft(pos: Vector3, height: float, radius_bot: float, col: Color) -> void:
	# Silky Fresnel-soft volumetric spotlight shaft (ZERO hard cylinder edges!)
	var spot := SpotLight3D.new()
	spot.position = pos
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = col
	spot.light_energy = 5.4
	spot.spot_range = height + 4.0
	spot.spot_angle = 38.0
	spot.spot_attenuation = 1.25
	add_child(spot)

	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.55
	cm.bottom_radius = radius_bot
	cm.height = height
	cm.radial_segments = 24
	cm.cap_top = false
	cm.cap_bottom = false
	cone.mesh = cm
	var cmat := ShaderMaterial.new()
	cmat.shader = _godray_shader
	cmat.set_shader_parameter("beam_color", col)
	cmat.set_shader_parameter("intensity", 0.14)
	cone.material_override = cmat
	cone.position = pos - Vector3(0, height * 0.5, 0)
	add_child(cone)


func _build_atrium_shell() -> void:
	var wall_dark := Color(0.09, 0.10, 0.14) if sector_num == 1 else Color(0.14, 0.09, 0.10)
	var dark_steel := Color(0.055, 0.065, 0.095)
	var accent := _accent_col()
	var secondary := _secondary_col()

	# Massive 60m x 104m Wet Dark Marble Ground Floor (x = -30..30, z = +26..-78)
	_add_tiled_slab(Vector3(60.0, 1.0, 104.0), Vector3(0, -0.5, -26.0))

	# Soaring 20.5m Brutalist Ceiling Steel Beams + Recessed Architectural LEDs
	var beam_mat := PropFactory.make_toon_material(dark_steel, 0.50, 0.30, Color.BLACK, 0.0, 0.0)
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = accent
	led_mat.emission_enabled = true
	led_mat.emission = accent
	led_mat.emission_energy_multiplier = 2.8
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for z_beam in [18.0, 6.0, -6.0, -18.0, -30.0, -42.0, -54.0, -66.0]:
		_add_decor_box(Vector3(60.0, 0.85, 1.0), Vector3(0, CEIL_Y, z_beam), beam_mat)
		_add_decor_box(Vector3(34.0, 0.14, 0.36), Vector3(0, CEIL_Y - 0.50, z_beam), led_mat)
	# Longitudinal steel roof ribs + Dark Smoked Architectural Skylight Glass Canopy sealing the skyscraper!
	for x_rib in [-20.0, -10.5, 10.5, 20.0]:
		_add_decor_box(Vector3(0.65, 0.70, 104.0), Vector3(x_rib, CEIL_Y + 0.1, -26.0), beam_mat)
	var roof_glass := StandardMaterial3D.new()
	roof_glass.albedo_color = Color(0.025, 0.035, 0.065, 0.72)
	roof_glass.metallic = 0.35
	roof_glass.roughness = 0.14
	roof_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_decor_box(Vector3(60.0, 0.12, 104.0), Vector3(0, CEIL_Y + 0.55, -26.0), roof_glass)

	# South (Entrance) & North (Penthouse Elevator) Brutalist Concrete Perimeter Walls
	_add_arch_wall(Vector3(60.0, 21.0, 1.2), Vector3(0, 10.5, 26.5), wall_dark)
	_add_arch_wall(Vector3(60.0, 21.0, 1.2), Vector3(0, 10.5, -78.5), wall_dark)

	# Dramatic North Wall Vertical Accent Monoliths framing the Penthouse Vault & Elevator
	for mx in [-11.5, 11.5]:
		_add_static_box(Vector3(0.55, 19.5, 0.55), Vector3(mx, 10.0, -77.6), secondary, Vector3.ZERO, 0.0, secondary, 2.6)

	# 3-Story Rain-Streaked Exterior Curtain Walls (x = +-29.8)
	# Outer safety boundary on Layer 64 allows blasted robots to shatter windows and fly out into the rainy skyline!
	var rain_mat := ShaderMaterial.new()
	rain_mat.shader = _rain_window_shader
	rain_mat.set_shader_parameter("rain_color", accent)

	var bay_centers: Array[float] = [-70.0, -62.0, -54.0, -46.0, -38.0, -30.0, -22.0, -14.0, -6.0, 2.0, 10.0, 18.0]
	var tier_specs: Array[Dictionary] = [
		{"y": 2.65, "h": 4.9, "breakable_z": [-14.0, -6.0, 2.0]},
		{"y": FLOOR_2_Y + 2.65, "h": 4.9, "breakable_z": [-30.0, -22.0, -14.0]},
		{"y": FLOOR_3_Y + 2.65, "h": 4.9, "breakable_z": [-70.0, -62.0, -54.0]},
	]

	for side_x in [-29.8, 29.8]:
		var boundary := StaticBody3D.new()
		boundary.collision_layer = 64
		boundary.collision_mask = 0
		boundary.position = Vector3(side_x, 10.5, -26.0)
		var bcol := CollisionShape3D.new()
		var bbs := BoxShape3D.new()
		bbs.size = Vector3(0.6, 21.0, 104.0)
		bcol.shape = bbs
		boundary.add_child(bcol)
		add_child(boundary)

		for tier_y in [0.25, FLOOR_2_Y, FLOOR_3_Y, 16.0, CEIL_Y]:
			_add_decor_box(Vector3(0.65, 0.48, 104.0), Vector3(side_x, tier_y, -26.0), beam_mat)
		for mz in range(-74, 26, 8):
			_add_decor_box(Vector3(0.48, 20.5, 0.42), Vector3(side_x, 10.2, float(mz)), beam_mat)

		# Upper skylight rain glass strip
		_add_decor_box(Vector3(0.10, 4.3, 102.0), Vector3(side_x, 18.2, -26.0), rain_mat)

		for ts in tier_specs:
			var ty: float = float(ts["y"])
			var th: float = float(ts["h"])
			var bzs: Array = ts["breakable_z"]
			for bz in bay_centers:
				if bz in bzs:
					var ext_glass := BreakableGlass.new()
					ext_glass.is_exterior_window = true
					ext_glass.accent_color = accent
					ext_glass.pane_size = Vector3(0.14, th, 7.6)
					ext_glass.position = Vector3(side_x - signf(side_x) * 0.26, ty, bz)
					add_child(ext_glass)
				else:
					_add_decor_box(Vector3(0.10, th, 7.6), Vector3(side_x, ty, bz), rain_mat)


func _build_multi_room_architecture() -> void:
	var wall_dark := Color(0.09, 0.10, 0.14) if sector_num == 1 else Color(0.14, 0.09, 0.10)
	var dark_pillar := Color(0.08, 0.09, 0.13)
	var accent := _accent_col()

	# === TIER 1: LOBBY SAFE ROOM ENTRANCE ARCH (z = 11.5) ===
	_add_arch_wall(Vector3(23.5, 5.2, 0.9), Vector3(-18.0, 2.6, 11.5), wall_dark)
	_add_arch_wall(Vector3(23.5, 5.2, 0.9), Vector3(18.0, 2.6, 11.5), wall_dark)
	_add_static_box(Vector3(12.8, 0.42, 0.95), Vector3(0, 4.18, 11.5), Color(0.06, 0.07, 0.10), Vector3.ZERO, 0.0)
	_add_static_box(Vector3(12.6, 0.07, 0.98), Vector3(0, 3.96, 11.5), accent, Vector3.ZERO, 0.0, accent, 1.4)

	# === TIER 1: WEST WING (CONFERENCE SUITE) & EAST WING (SERVER CORE) STRUCTURAL DIVIDERS ===
	# Partial walls with wide flanking doorways + breakable glass walls between them!
	for sx in [-11.5, 11.5]:
		_add_arch_wall(Vector3(0.85, 5.2, 7.0), Vector3(sx, 2.6, 6.0), wall_dark)
		_add_arch_wall(Vector3(0.85, 5.2, 7.0), Vector3(sx, 2.6, -21.0), wall_dark)
		# Towering 3-story structural atrium columns
		for cz in [10.0, -6.0, -24.0, -44.0]:
			_add_static_box(Vector3(1.45, CEIL_Y, 1.45), Vector3(sx, CEIL_Y * 0.5, cz), dark_pillar, Vector3.ZERO, 0.010)
			for ring_y in [0.22, FLOOR_2_Y + 0.16, FLOOR_3_Y + 0.16]:
				_add_static_box(Vector3(1.60, 0.14, 1.60), Vector3(sx, ring_y, cz), accent, Vector3.ZERO, 0.0, accent, 2.2)

	# Central Grand Atrium Reception Monolith (sleek dark obsidian with thin accent inlay)
	_add_static_box(Vector3(6.8, 1.25, 2.2), Vector3(0.0, 0.625, -3.5), Color(0.06, 0.07, 0.11), Vector3.ZERO, 0.010)
	_add_static_box(Vector3(6.85, 0.06, 0.10), Vector3(0.0, 1.22, -2.42), accent, Vector3.ZERO, 0.0, accent, 1.4)

	# EAST WING SERVER ROOM: 8 Towering Animated Blinking LED Server Racks (clear of East Ramp at x=16.5!)
	if sector_num == 1:
		for rz in [4.0, -2.5, -9.0, -16.5]:
			_add_server_rack(Vector3(24.5, 0.0, rz), 180.0)
			_add_server_rack(Vector3(21.0, 0.0, rz - 18.0), 0.0)
	else:
		for rz in [4.0, -2.5, -9.0, -16.5]:
			_add_static_box(Vector3(2.2, 3.6, 1.2), Vector3(24.5, 1.8, rz), Color(0.14, 0.15, 0.19))

	# === RAMPS: TIER 1 -> TIER 2 (OPEN-AIR ATRIUM ASCENTS: z=+2.0 -> z=-12.0, ZERO CEILING OBSTRUCTION!) ===
	# Math: dz=14.0m, dy=5.4m -> length=15.01m, pitch=21.09 deg, flush with Floor 2 front edge at z=-12.0!
	_add_ramp_with_trim(Vector3(-16.5, 2.52, -5.0), 4.8, 15.05, 21.1)
	_add_ramp_with_trim(Vector3(16.5, 2.52, -5.0), 4.8, 15.05, 21.1)

	# === TIER 2: MEZZANINE WINGS & CENTRAL BRIDGE (y = 5.4, z = -12.0 .. -44.0) ===
	# West Executive Lounge & Media Gallery (x = -29.5..-11.5, z = -12..-44)
	_add_tiled_slab(Vector3(18.0, 0.55, 32.0), Vector3(-20.5, FLOOR_2_Y - 0.275, -28.0))
	# East Breakroom Lab / Culinary Galley (x = +11.5..+29.5, z = -12..-44)
	_add_tiled_slab(Vector3(18.0, 0.55, 32.0), Vector3(20.5, FLOOR_2_Y - 0.275, -28.0))
	# Rear Central Security Platform (x = -11.5..+11.5, z = -34..-44)
	_add_tiled_slab(Vector3(23.0, 0.55, 10.0), Vector3(0.0, FLOOR_2_Y - 0.275, -39.0))

	# East Wing Tier 2 Kitchen / Lab Cabinets & Range Hoods (CC0 Kenney GLBs)
	for kz in [-16.0, -20.0, -24.0, -28.0, -32.0]:
		var cab := PropFactory.build_decor_glb("kitchenCabinetDrawer.glb", 1.15, -90.0)
		if cab != null:
			cab.position = Vector3(27.5, FLOOR_2_Y, kz)
			add_child(cab)
		if sector_num == 2:
			var hood := PropFactory.build_decor_glb("hoodLarge.glb", 1.15, -90.0)
			if hood != null:
				hood.position = Vector3(27.5, FLOOR_2_Y + 2.8, kz)
				add_child(hood)
	_add_static_box(Vector3(2.2, 1.12, 19.0), Vector3(27.5, FLOOR_2_Y + 0.56, -24.0), Color(0.08, 0.10, 0.14))

	# === RAMPS: TIER 2 -> TIER 3 PENTHOUSE (OPEN STAIRWELL BAY: z=-44.0 -> z=-56.0, ZERO OBSTRUCTION!) ===
	# Math: dz=12.0m, dy=5.4m -> length=13.16m, pitch=24.23 deg, flush with Floor 3 front edge at z=-56.0!
	_add_ramp_with_trim(Vector3(-20.0, FLOOR_2_Y + 2.52, -50.0), 5.2, 13.20, 24.23)
	_add_ramp_with_trim(Vector3(20.0, FLOOR_2_Y + 2.52, -50.0), 5.2, 13.20, 24.23)

	# === TIER 3: GRAND PENTHOUSE VAULT & BOSS ARENA (y = 10.8, z = -56..-78) ===
	_add_tiled_slab(Vector3(59.0, 0.65, 22.0), Vector3(0.0, FLOOR_3_Y - 0.325, -67.0))
	_add_static_box(Vector3(59.0, 0.22, 0.40), Vector3(0.0, FLOOR_3_Y - 0.08, -56.0), accent, Vector3.ZERO, 0.0, accent, 1.8)

	# Penthouse Tactical Cover Walls & Server Monoliths
	for bx in [-13.5, 13.5]:
		_add_arch_wall(Vector3(5.8, 2.2, 0.7), Vector3(bx, FLOOR_3_Y + 1.1, -61.5), wall_dark)
		_add_server_rack(Vector3(bx * 1.75, FLOOR_3_Y, -68.0), 90.0 if bx < 0 else -90.0)

	# Crisp Smoked-Glass Holographic Corporate Signage across the Complex!
	if sector_num == 1:
		_add_holo_billboard(Vector3(0.0, 6.2, 11.0), Vector2(11.5, 2.2), "B.O.O. ASSET RECOVERY  //  SECTOR 01", accent, 0.0)
		_add_holo_billboard(Vector3(-23.5, 4.3, 3.0), Vector2(6.5, 1.5), "CONFERENCE SUITE", _secondary_col(), 0.0)
		_add_holo_billboard(Vector3(23.5, 4.3, 3.0), Vector2(6.5, 1.5), "SERVER CORE [EAST]", accent, 0.0)
		_add_holo_billboard(Vector3(0.0, FLOOR_3_Y + 6.8, -56.0), Vector2(13.0, 2.2), "LEVEL 03  //  SOUL VAULT & MECH BAY", Color(1.0, 0.28, 0.20), 0.0)
	else:
		_add_holo_billboard(Vector3(0.0, 6.2, 11.0), Vector2(11.5, 2.2), "B.O.O. CULINARY DECK  //  SECTOR 02", accent, 0.0)
		_add_holo_billboard(Vector3(-23.5, 4.3, 3.0), Vector2(6.5, 1.5), "COLD STORAGE [WEST]", _secondary_col(), 0.0)
		_add_holo_billboard(Vector3(23.5, 4.3, 3.0), Vector2(6.5, 1.5), "GALLEY & LAUNDRY", accent, 0.0)
		_add_holo_billboard(Vector3(0.0, FLOOR_3_Y + 6.8, -56.0), Vector2(13.0, 2.2), "LEVEL 03  //  PYRO MECH PENTHOUSE", Color(1.0, 0.38, 0.10), 0.0)


func _build_lighting_godrays_and_atmosphere() -> void:
	var accent := _accent_col()
	var secondary := _secondary_col()

	if GameManager.graphics_quality >= 1:
		var probe := ReflectionProbe.new()
		probe.size = Vector3(64.0, 24.0, 108.0)
		probe.position = Vector3(0.0, 10.0, -26.0)
		probe.intensity = 1.05
		probe.enable_shadows = false
		add_child(probe)

	# Volumetric God-Ray Spotlights slicing down through the dark Neon-Noir Atrium & Penthouse!
	_add_godray_shaft(Vector3(0.0, 18.5, 18.0), 17.5, 5.2, Color(0.75, 0.94, 1.0))
	_add_godray_shaft(Vector3(0.0, 19.2, -6.0), 18.5, 6.5, accent)
	_add_godray_shaft(Vector3(-20.0, 18.5, -10.0), 18.0, 5.5, secondary)
	_add_godray_shaft(Vector3(20.0, 18.5, -10.0), 18.0, 5.5, accent)
	_add_godray_shaft(Vector3(0.0, 19.5, -62.0), 9.2, 7.5, Color(1.0, 0.84, 0.42))

	# Dramatic localized accent light pools
	var light_specs := [
		{"pos": Vector3(-20.5, 4.2, -8.0), "col": secondary, "e": 3.4, "r": 22.0},
		{"pos": Vector3(20.5, 4.2, -8.0), "col": accent, "e": 3.6, "r": 22.0},
		{"pos": Vector3(-20.5, FLOOR_2_Y + 4.0, -26.0), "col": secondary, "e": 3.4, "r": 22.0},
		{"pos": Vector3(20.5, FLOOR_2_Y + 4.0, -26.0), "col": accent, "e": 4.0, "r": 22.0},
		{"pos": Vector3(0.0, FLOOR_3_Y + 5.5, -64.0), "col": Color(1.0, 0.86, 0.55), "e": 4.4, "r": 28.0},
	]
	for ls in light_specs:
		var ol := OmniLight3D.new()
		ol.position = ls["pos"]
		ol.light_color = ls["col"]
		ol.light_energy = float(ls["e"])
		ol.omni_range = float(ls["r"])
		ol.omni_attenuation = 1.25
		add_child(ol)

	# Atmospheric Floating Neon Dust / Spark Motes drifting through the Grand Atrium!
	if GameManager.graphics_quality >= 1:
		var dust := GPUParticles3D.new()
		dust.amount = 140
		dust.lifetime = 6.5
		dust.preprocess = 3.0
		dust.position = Vector3(0.0, 9.0, -26.0)
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pmat.emission_box_extents = Vector3(26.0, 9.0, 44.0)
		pmat.direction = Vector3(0.0, -1.0, 0.0)
		pmat.spread = 35.0
		pmat.gravity = Vector3(0.0, -0.18, 0.0)
		pmat.initial_velocity_min = 0.25
		pmat.initial_velocity_max = 0.85
		dust.process_material = pmat
		var qm := QuadMesh.new()
		qm.size = Vector2(0.09, 0.09)
		var dmat := StandardMaterial3D.new()
		dmat.albedo_color = Color(accent.r, accent.g, accent.b, 0.55)
		dmat.emission_enabled = true
		dmat.emission = accent
		dmat.emission_energy_multiplier = 2.4
		dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = dmat
		dust.draw_pass_1 = qm
		add_child(dust)

	# Glass Balcony Safety Railings — CLEANLY SPLIT AROUND ALL 4 RAMP LANDINGS (ZERO BLOCKED RAMPS!)
	var rail_glass := StandardMaterial3D.new()
	rail_glass.albedo_color = Color(accent.r, accent.g, accent.b, 0.16)
	rail_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rail_glass.roughness = 0.06
	var rail_top := StandardMaterial3D.new()
	rail_top.albedo_color = accent
	rail_top.emission_enabled = true
	rail_top.emission = accent
	rail_top.emission_energy_multiplier = 1.6
	for rail_spec in [
		# Tier 2 front edge (z = -12.1): leaves x = +-16.5 (width 5.4m) WIDE OPEN for Tier 1->2 ramps!
		{"pos": Vector3(-24.2, FLOOR_2_Y + 0.55, -12.1), "size": Vector3(9.6, 1.0, 0.08)},
		{"pos": Vector3(24.2, FLOOR_2_Y + 0.55, -12.1), "size": Vector3(9.6, 1.0, 0.08)},
		# Tier 3 front edge (z = -56.1): leaves x = +-20.0 (width 5.8m) WIDE OPEN for Tier 2->3 ramps!
		{"pos": Vector3(-13.8, FLOOR_3_Y + 0.55, -56.1), "size": Vector3(6.2, 1.0, 0.08)},
		{"pos": Vector3(13.8, FLOOR_3_Y + 0.55, -56.1), "size": Vector3(6.2, 1.0, 0.08)},
		{"pos": Vector3(-26.3, FLOOR_3_Y + 0.55, -56.1), "size": Vector3(6.2, 1.0, 0.08)},
		{"pos": Vector3(26.3, FLOOR_3_Y + 0.55, -56.1), "size": Vector3(6.2, 1.0, 0.08)},
	]:
		var rp: Vector3 = rail_spec["pos"]
		var rs: Vector3 = rail_spec["size"]
		_add_decor_box(rs, rp, rail_glass)
		_add_decor_box(Vector3(rs.x, 0.07, 0.12), rp + Vector3(0, 0.52, 0), rail_top)


func _build_skyline_outside() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2077 + sector_num * 131
	var bldg_cols := [
		Color(0.05, 0.07, 0.13),
		Color(0.08, 0.10, 0.18),
		Color(0.04, 0.06, 0.11),
		Color(0.10, 0.08, 0.16),
	]
	var beacon_col := StandardMaterial3D.new()
	beacon_col.albedo_color = Color(1.0, 0.16, 0.22)
	beacon_col.emission_enabled = true
	beacon_col.emission = Color(1.0, 0.16, 0.22)
	beacon_col.emission_energy_multiplier = 4.2
	beacon_col.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for side in [-1.0, 1.0]:
		for i in range(18):
			var bx: float = side * rng.randf_range(44.0, 105.0)
			var bz: float = rng.randf_range(-120.0, 48.0)
			var bw: float = rng.randf_range(10.0, 22.0)
			var bd: float = rng.randf_range(10.0, 22.0)
			var bh: float = rng.randf_range(68.0, 165.0)
			var bmat := ShaderMaterial.new()
			bmat.shader = _facade_shader
			bmat.set_shader_parameter("base_color", bldg_cols[i % bldg_cols.size()])
			bmat.set_shader_parameter("seed_offset", float(i) * 3.17 + side * 7.0)
			_add_decor_box(Vector3(bw, bh, bd), Vector3(bx, bh * 0.5 - 42.0, bz), bmat)
			_add_decor_box(Vector3(0.45, 7.0, 0.45), Vector3(bx, bh - 38.0, bz), beacon_col)


func _build_glass_partitions() -> void:
	var accent := _accent_col()
	var glass_specs := [
		# Lobby Entrance Breach Doors
		{"pos": Vector3(0.0, 1.9, 11.5), "size": Vector3(12.2, 3.8, 0.16), "rot": Vector3.ZERO},
		# West Conference Suite Glass Walls (cleanly West of the x=-16.5 ramp!)
		{"pos": Vector3(-11.5, 1.9, -4.0), "size": Vector3(0.16, 3.8, 12.0), "rot": Vector3.ZERO},
		{"pos": Vector3(-24.2, 1.9, -10.5), "size": Vector3(9.6, 3.8, 0.16), "rot": Vector3.ZERO},
		# East Server Core Glass Walls
		{"pos": Vector3(11.5, 1.9, -4.0), "size": Vector3(0.16, 3.8, 12.0), "rot": Vector3.ZERO},
		# Tier 2 Horizontal Breakable Glass Skybridges over the 20m Atrium Drop!
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -16.0), "size": Vector3(22.4, 0.20, 4.6), "rot": Vector3.ZERO},
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -26.0), "size": Vector3(22.4, 0.20, 4.6), "rot": Vector3.ZERO},
		# Tier 2 Side Partition Walls
		{"pos": Vector3(-20.5, FLOOR_2_Y + 1.8, -24.0), "size": Vector3(10.5, 3.6, 0.16), "rot": Vector3.ZERO},
		{"pos": Vector3(20.5, FLOOR_2_Y + 1.8, -24.0), "size": Vector3(10.5, 3.6, 0.16), "rot": Vector3.ZERO},
		# Tier 3 Penthouse Arena Glass Front (aligned cleanly with Tier 3 edge at z = -58.5!)
		{"pos": Vector3(0.0, FLOOR_3_Y + 1.9, -58.5), "size": Vector3(18.0, 3.8, 0.16), "rot": Vector3.ZERO},
	]
	for spec in glass_specs:
		var g := BreakableGlass.new()
		g.pane_size = spec["size"]
		g.accent_color = accent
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
	# Executive Conference Table (West Wing) + Workstations across all 3 tiers
	var desk_positions := [
		Vector3(-21.0, 0.0, -2.0),
		Vector3(-21.0, 0.0, -5.5),
		Vector3(-5.8, 0.0, 4.5),
		Vector3(5.8, 0.0, 4.5),
		Vector3(-5.8, 0.0, -14.0),
		Vector3(5.8, 0.0, -14.0),
		Vector3(-21.5, FLOOR_2_Y, -17.0),
		Vector3(-21.5, FLOOR_2_Y, -32.0),
		Vector3(-18.0, FLOOR_3_Y, -62.0),
		Vector3(18.0, FLOOR_3_Y, -62.0),
	]
	for d_pos in desk_positions:
		var glb_file := "desk.glb" if sector_num == 1 else "kitchenCabinet.glb"
		var d_vis := PropFactory.build_decor_glb(glb_file, 0.92, 0.0)
		if d_vis != null:
			d_vis.position = d_pos
			d_vis.scale = Vector3(1.55, 1.0, 1.35)
			add_child(d_vis)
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

	for sx in [-26.5, 26.5]:
		var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.4, 90.0 if sx < 0 else -90.0)
		if bk != null:
			bk.position = Vector3(sx, 0.0, 19.0)
			add_child(bk)

	for p_pos in [
		Vector3(-7.5, 0.0, 14.0), Vector3(7.5, 0.0, 14.0),
		Vector3(-15.5, FLOOR_2_Y, -12.5), Vector3(15.5, FLOOR_2_Y, -12.5),
		Vector3(-8.5, FLOOR_3_Y, -70.0), Vector3(8.5, FLOOR_3_Y, -70.0),
	]:
		_spawn_clutter("plant", p_pos)


func _spawn_lobby_terminal_and_debt_holo() -> void:
	# Physical In-Game Black Market Terminal right inside the Entrance Safe Lobby!
	market_terminal = BlackMarketTerminal.new()
	market_terminal.position = Vector3(-6.2, 0.0, 18.8)
	market_terminal.rotation_degrees = Vector3(0, 32.0, 0)
	add_child(market_terminal)

	# Lore Reminder Hologram on Right Side of Lobby (Shows your stolen body & $1,000,000 Debt!)
	var holo_hub := Node3D.new()
	holo_hub.position = Vector3(6.2, 0.0, 18.8)
	holo_hub.rotation_degrees = Vector3(0, -32.0, 0)
	add_child(holo_hub)

	var body_holo := PropFactory.build_humanity_hologram(
		GameManager.has_soul_part("left_hand"),
		GameManager.has_soul_part("legs")
	)
	body_holo.position = Vector3(0, 0.15, 0)
	holo_hub.add_child(body_holo)

	var debt_lbl := Label3D.new()
	debt_lbl.text = "B.O.O. DEBT ACCOUNT #409\nCONFISCATED BODY: %d / 5 PARTS\nRECKONING GOAL: $1,000,000" % GameManager.unlocked_soul_parts.size()
	debt_lbl.font_size = 34
	debt_lbl.outline_size = 8
	debt_lbl.modulate = Color(1.0, 0.28, 0.22)
	debt_lbl.position = Vector3(0, 2.55, 0)
	holo_hub.add_child(debt_lbl)


func _spawn_prop(p_type: String, pos: Vector3) -> void:
	var p := PropItem.new()
	p.prop_type = p_type
	p.position = pos
	add_child(p)


func _spawn_props() -> void:
	if sector_num == 1:
		# === SECTOR 1: SPRAWLING NIGHT TOWER ===
		# Safe Lobby Starter Breach Pair: Chair + Extinguisher + Laptop + Crate
		_spawn_prop("chair", Vector3(-1.3, 0.6, 15.8))
		_spawn_prop("extinguisher", Vector3(1.5, 0.6, 15.2))
		_spawn_prop("laptop", Vector3(3.6, 0.5, 16.5))
		_spawn_prop("crate", Vector3(-3.6, 0.5, 16.5))

		# Central Grand Atrium
		_spawn_prop("chair", Vector3(-3.5, 0.6, 1.5))
		_spawn_prop("radio", Vector3(0.0, 1.65, -3.5))
		_spawn_prop("microwave", Vector3(-3.0, 0.6, -10.5))
		_spawn_prop("metal_bin", Vector3(2.8, 0.6, -10.5))
		_spawn_prop("speaker", Vector3(0.0, 0.6, -18.5))
		_spawn_prop("coffee_machine", Vector3(5.8, 1.35, 4.5))

		# West Wing: Executive Glass Conference Suite (100% clear of x=-16.5 ramp!)
		_spawn_prop("sofa", Vector3(-25.5, 0.6, 4.0))
		_spawn_prop("tv", Vector3(-25.5, 0.6, -2.0))
		_spawn_prop("water_cooler", Vector3(-24.5, 0.9, -6.0))
		_spawn_prop("floor_lamp", Vector3(-25.0, 0.9, 7.5))
		_spawn_prop("extinguisher", Vector3(-22.5, 0.6, 6.5))
		_spawn_prop("chair", Vector3(-22.0, 0.6, -15.5))
		_spawn_prop("toaster", Vector3(-25.0, 0.6, -16.5))

		# East Wing: Blinking Server Core (100% clear of x=+16.5 ramp!)
		_spawn_prop("speaker", Vector3(22.5, 0.6, 6.5))
		_spawn_prop("microwave", Vector3(22.0, 0.6, -4.5))
		_spawn_prop("metal_bin", Vector3(22.0, 0.6, -8.5))
		_spawn_prop("floor_lamp", Vector3(24.5, 0.9, 7.5))
		_spawn_prop("extinguisher", Vector3(21.5, 0.6, -15.0))
		_spawn_prop("laptop", Vector3(15.0, 0.5, -17.0))

		# Tier 2: West Lounge, Glass Skybridges & East Breakroom Lab
		_spawn_prop("ceiling_fan", Vector3(0.0, FLOOR_2_Y + 0.5, -16.0))
		_spawn_prop("toaster", Vector3(0.0, FLOOR_2_Y + 0.6, -26.0))
		_spawn_prop("sofa", Vector3(-25.0, FLOOR_2_Y + 0.6, -14.0))
		_spawn_prop("tv", Vector3(-25.0, FLOOR_2_Y + 0.6, -21.0))
		_spawn_prop("water_cooler", Vector3(-23.0, FLOOR_2_Y + 0.9, -23.5))
		_spawn_prop("floor_lamp", Vector3(-15.5, FLOOR_2_Y + 0.9, -31.0))
		_spawn_prop("extinguisher", Vector3(-15.5, FLOOR_2_Y + 0.6, -34.0))
		_spawn_prop("microwave", Vector3(24.5, FLOOR_2_Y + 1.55, -18.0))
		_spawn_prop("metal_bin", Vector3(22.5, FLOOR_2_Y + 0.6, -20.0))
		_spawn_prop("speaker", Vector3(22.5, FLOOR_2_Y + 0.6, -23.5))
		_spawn_prop("toaster", Vector3(24.5, FLOOR_2_Y + 1.55, -27.0))
		_spawn_prop("water_cooler", Vector3(22.5, FLOOR_2_Y + 0.9, -30.5))
		_spawn_prop("coffee_machine", Vector3(0.0, FLOOR_2_Y + 0.5, -38.5))

		# Tier 3: Penthouse Boss Vault Arena (grounded cleanly on Tier 3 z = -56..-78!)
		_spawn_prop("chair", Vector3(-4.5, FLOOR_3_Y + 0.6, -57.2))
		_spawn_prop("extinguisher", Vector3(4.5, FLOOR_3_Y + 0.6, -57.2))
		_spawn_prop("microwave", Vector3(-8.5, FLOOR_3_Y + 0.6, -62.5))
		_spawn_prop("metal_bin", Vector3(-6.2, FLOOR_3_Y + 0.6, -64.0))
		_spawn_prop("speaker", Vector3(-11.5, FLOOR_3_Y + 0.6, -65.0))
		_spawn_prop("tv", Vector3(8.5, FLOOR_3_Y + 0.6, -62.5))
		_spawn_prop("water_cooler", Vector3(6.2, FLOOR_3_Y + 0.9, -64.0))
		_spawn_prop("toaster", Vector3(11.5, FLOOR_3_Y + 0.6, -65.0))
		_spawn_prop("sofa", Vector3(-22.5, FLOOR_3_Y + 0.6, -69.0))
		_spawn_prop("floor_lamp", Vector3(22.5, FLOOR_3_Y + 0.9, -69.0))
		_spawn_prop("radio", Vector3(0.0, FLOOR_3_Y + 0.5, -57.2))
	else:
		# === SECTOR 2: SPRAWLING NEON CULINARY & INDUSTRIAL TOWER ===
		_spawn_prop("blender", Vector3(-1.4, 0.6, 15.8))
		_spawn_prop("metal_bin", Vector3(1.4, 0.6, 15.2))
		_spawn_prop("gas_canister", Vector3(-3.8, 0.6, 16.4))
		_spawn_prop("toaster", Vector3(3.6, 0.6, 16.4))

		# Central & West Cold-Storage / Laundry
		_spawn_prop("deep_fryer", Vector3(-3.0, 0.6, -9.5))
		_spawn_prop("water_cooler", Vector3(3.0, 0.9, -9.5))
		_spawn_prop("washer", Vector3(-24.5, 0.6, 2.0))
		_spawn_prop("metal_bin", Vector3(-22.0, 0.6, -1.0))
		_spawn_prop("gas_canister", Vector3(-16.0, 0.6, -14.0))
		_spawn_prop("toaster", Vector3(-18.5, 0.6, -16.0))
		_spawn_prop("radio", Vector3(0.0, 1.65, -3.5))
		_spawn_prop("coffee_machine", Vector3(-5.8, 1.35, 4.5))

		# East Kitchen & Utility Bay (100% clear of x=+16.5 ramp!)
		_spawn_prop("deep_fryer", Vector3(22.5, 0.6, 6.5))
		_spawn_prop("water_cooler", Vector3(24.5, 0.9, 4.5))
		_spawn_prop("blender", Vector3(22.0, 0.6, -6.5))
		_spawn_prop("metal_bin", Vector3(22.0, 0.6, -10.0))
		_spawn_prop("chair", Vector3(15.5, 0.6, -18.0))
		_spawn_prop("extinguisher", Vector3(21.5, 0.6, -18.0))

		# Tier 2 Galley & Mezzanine
		_spawn_prop("ceiling_fan", Vector3(0.0, FLOOR_2_Y + 0.5, -16.0))
		_spawn_prop("washer", Vector3(-23.5, FLOOR_2_Y + 0.6, -18.0))
		_spawn_prop("metal_bin", Vector3(-21.0, FLOOR_2_Y + 0.6, -20.5))
		_spawn_prop("speaker", Vector3(-16.0, FLOOR_2_Y + 0.6, -28.0))
		_spawn_prop("microwave", Vector3(-16.0, FLOOR_2_Y + 0.6, -31.0))
		_spawn_prop("deep_fryer", Vector3(24.5, FLOOR_2_Y + 1.55, -18.0))
		_spawn_prop("water_cooler", Vector3(22.5, FLOOR_2_Y + 0.9, -21.0))
		_spawn_prop("gas_canister", Vector3(22.5, FLOOR_2_Y + 0.6, -25.0))
		_spawn_prop("toaster", Vector3(24.5, FLOOR_2_Y + 1.55, -28.0))
		_spawn_prop("blender", Vector3(0.0, FLOOR_2_Y + 0.6, -38.5))
		_spawn_prop("floor_lamp", Vector3(15.5, FLOOR_2_Y + 0.9, -34.0))

		# Tier 3 Pyro Penthouse Arena (aligned cleanly on Tier 3 z = -56..-78!)
		_spawn_prop("deep_fryer", Vector3(-6.0, FLOOR_3_Y + 0.6, -57.4))
		_spawn_prop("water_cooler", Vector3(-3.5, FLOOR_3_Y + 0.9, -57.4))
		_spawn_prop("gas_canister", Vector3(4.5, FLOOR_3_Y + 0.6, -57.4))
		_spawn_prop("toaster", Vector3(6.8, FLOOR_3_Y + 0.6, -57.4))
		_spawn_prop("blender", Vector3(-9.5, FLOOR_3_Y + 0.6, -63.5))
		_spawn_prop("metal_bin", Vector3(-7.0, FLOOR_3_Y + 0.6, -65.0))
		_spawn_prop("washer", Vector3(-15.5, FLOOR_3_Y + 0.6, -67.0))
		_spawn_prop("microwave", Vector3(9.5, FLOOR_3_Y + 0.6, -63.5))
		_spawn_prop("speaker", Vector3(12.0, FLOOR_3_Y + 0.6, -65.0))
		_spawn_prop("extinguisher", Vector3(0.0, FLOOR_3_Y + 0.6, -57.4))

	if GameManager.get_mutator_id() == "volatile_warehouse":
		for vp in [
			Vector3(-6.0, 0.6, -3.5), Vector3(6.0, 0.6, -3.5),
			Vector3(-18.0, FLOOR_2_Y + 0.6, -26.0), Vector3(18.0, FLOOR_2_Y + 0.6, -26.0),
			Vector3(-4.0, FLOOR_3_Y + 0.6, -64.0), Vector3(4.0, FLOOR_3_Y + 0.6, -64.0),
		]:
			_spawn_prop("gas_canister" if randf() < 0.6 else "microwave", vp)


func _spawn_hunter(h_type: String, pos: Vector3, is_vip: bool = false) -> void:
	var h := GhostHunter.new()
	h.hunter_type = h_type
	h.is_vip_golden = is_vip
	h.position = pos
	add_child(h)
	enemy_count += 1


func _spawn_hunters() -> void:
	var jx := func() -> float: return randf_range(-1.8, 1.8) if GameManager.onboarding_completed else 0.0

	# Tier 1: Atrium Guard + West Conference Guard + East Server Room Enforcer (3 bots)
	_spawn_hunter("sweeper", Vector3(0.0 + jx.call(), 0.1, 3.5))
	_spawn_hunter("sniper", Vector3(-19.5 + jx.call(), 0.1, -8.0))
	_spawn_hunter("sweeper", Vector3(19.5 + jx.call(), 0.1, -9.0))

	# Tier 2: West Lounge + East Galley + Central Bridge Sniper + Optional VIP Golden Unit (3-4 bots)
	_spawn_hunter("sweeper", Vector3(-19.5 + jx.call(), FLOOR_2_Y + 0.1, -20.0))
	_spawn_hunter("sweeper", Vector3(19.5 + jx.call(), FLOOR_2_Y + 0.1, -24.0))
	_spawn_hunter("sniper", Vector3(0.0 + jx.call(), FLOOR_2_Y + 0.1, -38.5))
	if GameManager.get_mutator_id() == "vip_golden":
		_spawn_hunter("sweeper", Vector3(0.0, FLOOR_2_Y + 0.1, -25.5), true)

	# Tier 3 Penthouse: 2 Wing Enforcers + THE SECTOR MECH MINI-BOSS (3 units)
	_spawn_hunter("sniper", Vector3(-14.5 + jx.call(), FLOOR_3_Y + 0.1, -67.0))
	_spawn_hunter("sniper", Vector3(14.5 + jx.call(), FLOOR_3_Y + 0.1, -67.0))
	var boss_type := "boss_shield" if sector_num == 1 else "boss_pyro"
	_spawn_hunter(boss_type, Vector3(0.0, FLOOR_3_Y + 0.1, -61.5))


func _spawn_soul_vault_and_elevator() -> void:
	soul_vault = SoulVault.new()
	if sector_num == 1:
		soul_vault.part_id = "left_hand"
		soul_vault.part_name = "LEFT ARM // 1/5 HUMANITY"
		soul_vault.ability_desc = "TELEKINETIC GRIP ONLINE: +60% [E] Combo Fuse Reach + Live Spectral Hand!"
	else:
		soul_vault.part_id = "legs"
		soul_vault.part_name = "KINETIC LEGS // 2/5 HUMANITY"
		soul_vault.ability_desc = "KINETIC BOOTS ONLINE: Ghostrunner Wall-Run + Shockwave Double-Jump!"
	soul_vault.requires_boss_defeat = true
	soul_vault.position = Vector3(0.0, FLOOR_3_Y, -69.0)
	add_child(soul_vault)

	elevator_portal = ElevatorPortal.new()
	elevator_portal.position = Vector3(0.0, FLOOR_3_Y, -76.5)
	add_child(elevator_portal)
