class_name OfficeArena
extends Node3D

# POLTERRUSH v1.0 — 76m x 146m 3-Tier World-Built B.O.O. Skyscraper Fortress!
# 7 Genuinely Walled & Interconnected Zones + Flanking Catwalks + B.O.O. Lore Gallery + Interactive Traps:
#   Zone 1: Intake Lobby & Security Checkpoint (z=+34..+15, y=0)
#   Zone 2: Enclosed Glass Executive Boardroom (West Front, x=-37.5..-14.5, z=+15..-18)
#   Zone 3: Enclosed Cold-Aisle Server Data Center (East Front, x=+14.5..+37.5, z=+15..-18)
#   Zone 4: B.O.O. Confiscation Vault & Interrogation Wing (West Rear, x=-37.5..-14.5, z=-18..-54)
#   Zone 5: Archive Logistics & Storage Bay (East Rear, x=+14.5..+37.5, z=-18..-54)
#   Zone 6: Tier 2 Director's Suite (West), Cyber-Cafeteria (East) & Upper Flanking Catwalks (y=5.6 / y=8.4)
#   Zone 7: Tier 3 Grand Penthouse Boss Arena, Soul Vault & Extraction Elevator (z=-70..-112, y=11.2)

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

const FLOOR_2_Y: float = 5.6
const CATWALK_Y: float = 11.2 # Aligned flush with Tier 3 Penthouse (full 5.6m headroom over Floor 2!)
const FLOOR_3_Y: float = 11.2
const CEIL_Y: float = 24.0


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
	_build_skyscraper_shell()
	_build_enclosed_zones_and_ramps()
	_build_lore_rooms_and_world_details()
	_build_lighting_godrays_and_atmosphere()
	_build_skyline_outside()
	_build_glass_partitions()
	_build_furniture_and_clutter()
	if not decorative_only:
		_spawn_interactive_hazards()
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
	hmat.set_shader_parameter("opacity", 0.80)
	mi.material_override = hmat
	n.add_child(mi)

	var lbl := Label3D.new()
	lbl.text = title
	lbl.font_size = 52
	lbl.outline_size = 12
	lbl.outline_modulate = Color(0.02, 0.03, 0.06)
	lbl.modulate = Color(0.95, 0.98, 1.0, 0.98).lerp(col, 0.35)
	lbl.position = Vector3(0, 0, 0.06)
	n.add_child(lbl)


func _add_floor_chevron(pos: Vector3, col: Color, rot_y_deg: float = 0.0) -> void:
	# Glowing directional floor waypoint arrow so players NEVER get lost in the 7-zone complex!
	var n := Node3D.new()
	n.position = pos + Vector3(0, 0.02, 0)
	n.rotation_degrees = Vector3(0, rot_y_deg, 0)
	add_child(n)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(col.r, col.g, col.b, 0.72)
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 1.9
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for side in [-1.0, 1.0]:
		var seg := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.24, 0.02, 1.45)
		seg.mesh = bm
		seg.material_override = mat
		seg.position = Vector3(side * 0.45, 0, 0)
		seg.rotation_degrees = Vector3(0, side * 38.0, 0)
		n.add_child(seg)


func _add_ramp_with_trim(pos: Vector3, width: float = 5.0, length: float = 16.0, pitch_deg: float = 20.5) -> void:
	var ramp_col := Color(0.10, 0.12, 0.16) if sector_num == 1 else Color(0.14, 0.10, 0.10)
	var accent := _accent_col()
	var ramp := _add_static_box(Vector3(width, 0.36, length), pos, ramp_col, Vector3(pitch_deg, 0.0, 0.0), 0.0)
	var trim_mat := StandardMaterial3D.new()
	trim_mat.albedo_color = accent
	trim_mat.emission_enabled = true
	trim_mat.emission = accent
	trim_mat.emission_energy_multiplier = 2.0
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
	var spot := SpotLight3D.new()
	spot.position = pos
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = col
	spot.light_energy = 5.2
	spot.spot_range = height + 4.5
	spot.spot_angle = 40.0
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
	cmat.set_shader_parameter("intensity", 0.13)
	cone.material_override = cmat
	cone.position = pos - Vector3(0, height * 0.5, 0)
	add_child(cone)


func _build_skyscraper_shell() -> void:
	var wall_dark := Color(0.09, 0.10, 0.14) if sector_num == 1 else Color(0.14, 0.09, 0.10)
	var dark_steel := Color(0.055, 0.065, 0.095)
	var accent := _accent_col()
	var secondary := _secondary_col()

	# Massive 76m x 146m Wet Obsidian Marble Ground Floor (x = -38..+38, z = +34..-112)
	_add_tiled_slab(Vector3(76.0, 1.0, 146.0), Vector3(0.0, -0.5, -39.0))

	# Soaring 22m Steel Ceiling Trusses + Recessed Architectural LEDs + Smoked Glass Skylight Canopy
	var beam_mat := PropFactory.make_toon_material(dark_steel, 0.50, 0.30, Color.BLACK, 0.0, 0.0)
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = accent
	led_mat.emission_enabled = true
	led_mat.emission = accent
	led_mat.emission_energy_multiplier = 2.6
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for z_beam in [24.0, 10.0, -4.0, -18.0, -32.0, -46.0, -60.0, -74.0, -88.0, -102.0]:
		_add_decor_box(Vector3(76.0, 0.85, 1.0), Vector3(0, CEIL_Y, z_beam), beam_mat)
		_add_decor_box(Vector3(44.0, 0.14, 0.36), Vector3(0, CEIL_Y - 0.50, z_beam), led_mat)
	for x_rib in [-26.0, -14.5, 14.5, 26.0]:
		_add_decor_box(Vector3(0.65, 0.70, 146.0), Vector3(x_rib, CEIL_Y + 0.1, -39.0), beam_mat)

	var roof_glass := StandardMaterial3D.new()
	roof_glass.albedo_color = Color(0.025, 0.035, 0.065, 0.74)
	roof_glass.metallic = 0.35
	roof_glass.roughness = 0.14
	roof_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_decor_box(Vector3(76.0, 0.12, 146.0), Vector3(0, CEIL_Y + 0.55, -39.0), roof_glass)

	# South (Lobby Back) & North (Penthouse Elevator) Concrete Perimeter Walls
	_add_arch_wall(Vector3(76.0, 22.5, 1.2), Vector3(0, 11.25, 34.5), wall_dark)
	_add_arch_wall(Vector3(76.0, 22.5, 1.2), Vector3(0, 11.25, -112.5), wall_dark)

	# North Wall Accent Monoliths framing the Penthouse Vault & Elevator
	for mx in [-13.5, 13.5]:
		_add_static_box(Vector3(0.60, 21.0, 0.60), Vector3(mx, 10.6, -111.5), secondary, Vector3.ZERO, 0.0, secondary, 2.4)

	# 3-Story Rain-Streaked Exterior Curtain Walls (x = +-37.8) with Breakable Panoramic Windows!
	var rain_mat := ShaderMaterial.new()
	rain_mat.shader = _rain_window_shader
	rain_mat.set_shader_parameter("rain_color", accent)

	var bay_centers: Array[float] = [-106.0, -98.0, -90.0, -82.0, -74.0, -66.0, -58.0, -50.0, -42.0, -34.0, -26.0, -18.0, -10.0, -2.0, 6.0, 14.0, 22.0, 30.0]
	var tier_specs: Array[Dictionary] = [
		{"y": 2.75, "h": 5.1, "breakable_z": [-42.0, -10.0, -2.0, 6.0]},
		{"y": FLOOR_2_Y + 2.75, "h": 5.1, "breakable_z": [-42.0, -34.0, -26.0]},
		{"y": FLOOR_3_Y + 2.75, "h": 5.1, "breakable_z": [-98.0, -90.0, -82.0]},
	]

	for side_x in [-37.8, 37.8]:
		var boundary := StaticBody3D.new()
		boundary.collision_layer = 64
		boundary.collision_mask = 0
		boundary.position = Vector3(side_x, 11.2, -39.0)
		var bcol := CollisionShape3D.new()
		var bbs := BoxShape3D.new()
		bbs.size = Vector3(0.6, 22.5, 146.0)
		bcol.shape = bbs
		boundary.add_child(bcol)
		add_child(boundary)

		for tier_y in [0.25, FLOOR_2_Y, FLOOR_3_Y, 16.8, CEIL_Y]:
			_add_decor_box(Vector3(0.65, 0.48, 146.0), Vector3(side_x, tier_y, -39.0), beam_mat)
		for mz in range(-110, 35, 8):
			_add_decor_box(Vector3(0.48, 22.0, 0.42), Vector3(side_x, 11.0, float(mz)), beam_mat)

		_add_decor_box(Vector3(0.10, 4.9, 144.0), Vector3(side_x, 19.3, -39.0), rain_mat)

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


func _build_enclosed_zones_and_ramps() -> void:
	var wall_dark := Color(0.09, 0.10, 0.14) if sector_num == 1 else Color(0.14, 0.09, 0.10)
	var dark_pillar := Color(0.075, 0.085, 0.125)
	var dark_steel := Color(0.06, 0.07, 0.10)
	var accent := _accent_col()
	var sec := _secondary_col()

	# =====================================================================
	# ZONE 1: INTAKE LOBBY & SECURITY CHECKPOINT WALL (z = +15.0)
	# 3 Entrances: West Laser Gate (-23), Center Glass Breach (0), East Laser Gate (+23)
	# =====================================================================
	_add_arch_wall(Vector3(11.6, 5.4, 0.85), Vector3(-31.8, 2.7, 15.0), wall_dark) # Left of West Gate
	_add_arch_wall(Vector3(14.0, 5.4, 0.85), Vector3(-13.0, 2.7, 15.0), wall_dark) # Between West Gate & Center
	_add_arch_wall(Vector3(14.0, 5.4, 0.85), Vector3(13.0, 2.7, 15.0), wall_dark)  # Between Center & East Gate
	_add_arch_wall(Vector3(11.6, 5.4, 0.85), Vector3(31.8, 2.7, 15.0), wall_dark)  # Right of East Gate
	# Sleek Dark Steel Lintels over Center Breach & Side Gates
	_add_static_box(Vector3(12.2, 0.42, 0.92), Vector3(0.0, 4.18, 15.0), dark_steel)
	_add_static_box(Vector3(12.0, 0.07, 0.96), Vector3(0.0, 3.96, 15.0), accent, Vector3.ZERO, 0.0, accent, 1.5)
	for gx in [-23.0, 23.0]:
		_add_arch_wall(Vector3(6.2, 1.6, 0.85), Vector3(gx, 4.6, 15.0), wall_dark)

	# Lobby Security Guard Desk Booth (West of center entrance, z = +18.2)
	_add_static_box(Vector3(4.6, 1.15, 2.2), Vector3(-9.8, 0.575, 18.2), dark_steel)
	_add_static_box(Vector3(4.65, 0.06, 0.10), Vector3(-9.8, 1.16, 19.3), accent, Vector3.ZERO, 0.0, accent, 1.4)

	# =====================================================================
	# ZONE 2 (WEST FRONT: BOARDROOM) & ZONE 3 (EAST FRONT: DATA CENTER)
	# REAL ENCLOSED ROOMS! x = -37.5..-14.5 & +14.5..+37.5, z = +15.0..-18.0
	# =====================================================================
	# Atrium-Facing Interior Room Dividers (x = +-14.5) with wide glass wall bays in the middle!
	for sx in [-14.5, 14.5]:
		_add_arch_wall(Vector3(0.80, 5.4, 7.0), Vector3(sx, 2.7, 11.5), wall_dark)
		_add_arch_wall(Vector3(0.80, 5.4, 7.0), Vector3(sx, 2.7, -14.5), wall_dark)
		# Rear Wing Dividers (Zone 4 Confiscation Vault / Zone 5 Logistics) at x = +-14.5, z = -18..-54
		_add_arch_wall(Vector3(0.80, 5.4, 10.0), Vector3(sx, 2.7, -23.0), wall_dark)
		_add_arch_wall(Vector3(0.80, 5.4, 8.0), Vector3(sx, 2.7, -39.0), wall_dark)
		_add_arch_wall(Vector3(0.80, 5.4, 5.0), Vector3(sx, 2.7, -52.5), wall_dark)

	# Mid-Wing Cross Walls (z = -18.0) separating Front Rooms (Boardroom/Data Center) from Rear Wings (Vault/Archive)!
	# Leaves wide 7.0m interior breach doorways at x = -26.0 and x = +26.0!
	_add_arch_wall(Vector3(8.0, 5.4, 0.80), Vector3(-33.5, 2.7, -18.0), wall_dark)
	_add_arch_wall(Vector3(8.0, 5.4, 0.80), Vector3(-18.5, 2.7, -18.0), wall_dark)
	_add_arch_wall(Vector3(7.0, 1.5, 0.80), Vector3(-26.0, 4.65, -18.0), wall_dark)
	_add_arch_wall(Vector3(8.0, 5.4, 0.80), Vector3(18.5, 2.7, -18.0), wall_dark)
	_add_arch_wall(Vector3(8.0, 5.4, 0.80), Vector3(33.5, 2.7, -18.0), wall_dark)
	_add_arch_wall(Vector3(7.0, 1.5, 0.80), Vector3(26.0, 4.65, -18.0), wall_dark)

	# Low Dark Matte Ceilings over Front Wings (z = +15..-15) so Boardroom & Data Center feel truly ENCLOSED!
	var wing_ceil_mat := StandardMaterial3D.new()
	wing_ceil_mat.albedo_color = Color(0.055, 0.065, 0.095)
	wing_ceil_mat.metallic = 0.25
	wing_ceil_mat.roughness = 0.72
	for wcx in [-26.0, 26.0]:
		var csb := StaticBody3D.new()
		csb.collision_layer = 1
		csb.position = Vector3(wcx, FLOOR_2_Y - 0.25, 0.0)
		var ccol := CollisionShape3D.new()
		var cbs := BoxShape3D.new()
		cbs.size = Vector3(23.0, 0.50, 30.0)
		ccol.shape = cbs
		csb.add_child(ccol)
		var cmi := MeshInstance3D.new()
		var cbm := BoxMesh.new()
		cbm.size = cbs.size
		cmi.mesh = cbm
		cmi.material_override = wing_ceil_mat
		csb.add_child(cmi)
		add_child(csb)

	# Towering 3-Story Structural Atrium Columns flanking the Grand Central Void (x = +-14.5)
	for sx in [-14.5, 14.5]:
		for cz in [14.5, -4.0, -24.0, -44.0, -64.0]:
			_add_static_box(Vector3(1.50, CEIL_Y, 1.50), Vector3(sx, CEIL_Y * 0.5, cz), dark_pillar)
			for ring_y in [0.22, FLOOR_2_Y + 0.16, FLOOR_3_Y + 0.16]:
				_add_static_box(Vector3(1.66, 0.14, 1.66), Vector3(sx, ring_y, cz), accent, Vector3.ZERO, 0.0, accent, 2.1)

	# Central Grand Atrium Reception Monolith (z = +4.5)
	_add_static_box(Vector3(7.2, 1.25, 2.2), Vector3(0.0, 0.625, 4.5), Color(0.055, 0.065, 0.105))
	_add_static_box(Vector3(7.25, 0.06, 0.10), Vector3(0.0, 1.22, 5.62), accent, Vector3.ZERO, 0.0, accent, 1.5)

	# =====================================================================
	# OPEN-AIR RAMPS: TIER 1 -> TIER 2 (x = +-10.0, z = 0.0 -> -15.0)
	# Exact Math: dz=15.0m, dy=5.6m -> length=16.01m, pitch=20.47 deg, 16m open headroom!
	# =====================================================================
	_add_ramp_with_trim(Vector3(-10.0, 2.62, -7.5), 4.6, 16.05, 20.47)
	_add_ramp_with_trim(Vector3(10.0, 2.62, -7.5), 4.6, 16.05, 20.47)

	# =====================================================================
	# ZONE 6 (TIER 2, y = 5.6, z = -15.0 .. -56.0):
	# West = Director's Executive Gallery | East = Cyber-Cafeteria & Lounge
	# =====================================================================
	# West Tier 2 Slab (x = -37.5..-7.2, z = -15..-56) — meets West Ramp (x=-10) 100% flush!
	_add_tiled_slab(Vector3(30.3, 0.56, 41.0), Vector3(-22.35, FLOOR_2_Y - 0.28, -35.5))
	# East Tier 2 Slab (x = +7.2..+37.5, z = -15..-56) — meets East Ramp (x=+10) 100% flush!
	_add_tiled_slab(Vector3(30.3, 0.56, 41.0), Vector3(22.35, FLOOR_2_Y - 0.28, -35.5))
	# Rear Central Tier 2 Command Bridge (x = -7.2..+7.2, z = -46..-56)
	_add_tiled_slab(Vector3(14.4, 0.56, 10.0), Vector3(0.0, FLOOR_2_Y - 0.28, -51.0))

	# Enclosed Wall Dividers for Tier 2 Director's Suite (West) & Cyber-Cafeteria (East)
	for sx in [-14.5, 14.5]:
		_add_arch_wall(Vector3(0.75, 5.2, 8.0), Vector3(sx, FLOOR_2_Y + 2.6, -19.0), wall_dark)
		_add_arch_wall(Vector3(0.75, 5.2, 9.0), Vector3(sx, FLOOR_2_Y + 2.6, -42.5), wall_dark)

	# =====================================================================
	# PENTHOUSE SKY-CATWALKS (y = 11.2 — FULL 5.6m HEADROOM OVER FLOOR 2!)
	# Extends logically SOUTH straight from Tier 3 Penthouse (z = -70 -> -20)
	# Reachable directly from Penthouse OR via Tier 2 Kinetic Jump-Vents!
	# =====================================================================
	var cat_mat := Color(0.085, 0.10, 0.145)
	_add_static_box(Vector3(3.2, 0.26, 50.0), Vector3(-12.6, CATWALK_Y - 0.13, -45.0), cat_mat)
	_add_static_box(Vector3(3.2, 0.26, 50.0), Vector3(12.6, CATWALK_Y - 0.13, -45.0), cat_mat)
	# Cross-Atrium High Sky-Bridge (z = -36.0, y = 11.2)
	_add_static_box(Vector3(22.4, 0.26, 3.2), Vector3(0.0, CATWALK_Y - 0.13, -36.0), cat_mat)
	# Subtle edge neon safety handrails along Sky-Catwalks
	var rail_led := StandardMaterial3D.new()
	rail_led.albedo_color = sec
	rail_led.emission_enabled = true
	rail_led.emission = sec
	rail_led.emission_energy_multiplier = 1.6
	rail_led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_decor_box(Vector3(22.4, 0.07, 0.09), Vector3(0.0, CATWALK_Y + 0.95, -34.45), rail_led)
	_add_decor_box(Vector3(22.4, 0.07, 0.09), Vector3(0.0, CATWALK_Y + 0.95, -37.55), rail_led)
	for sx in [-11.05, 11.05]:
		_add_decor_box(Vector3(0.09, 0.07, 48.0), Vector3(sx, CATWALK_Y + 0.95, -45.0), rail_led)

	# =====================================================================
	# OPEN-AIR RAMPS: TIER 2 -> TIER 3 PENTHOUSE (x = +-23.0, z = -56.0 -> -70.0)
	# Exact Math: dz=14.0m, dy=5.6m -> length=15.08m, pitch=21.80 deg, 100% open headroom!
	# =====================================================================
	_add_ramp_with_trim(Vector3(-23.0, FLOOR_2_Y + 2.62, -63.0), 5.2, 15.10, 21.80)
	_add_ramp_with_trim(Vector3(23.0, FLOOR_2_Y + 2.62, -63.0), 5.2, 15.10, 21.80)

	# =====================================================================
	# ZONE 7 (TIER 3, y = 11.2, z = -70.0 .. -112.0): GRAND PENTHOUSE BOSS ARENA
	# =====================================================================
	_add_tiled_slab(Vector3(75.0, 0.68, 42.0), Vector3(0.0, FLOOR_3_Y - 0.34, -91.0))
	_add_static_box(Vector3(75.0, 0.22, 0.42), Vector3(0.0, FLOOR_3_Y - 0.08, -70.0), accent, Vector3.ZERO, 0.0, accent, 1.8)

	# Penthouse Tactical Cover Bays & Flanking Pillars
	for bx in [-16.0, 16.0]:
		_add_arch_wall(Vector3(6.8, 2.4, 0.75), Vector3(bx, FLOOR_3_Y + 1.2, -79.5), wall_dark)
		_add_arch_wall(Vector3(0.75, 4.4, 9.0), Vector3(bx * 1.45, FLOOR_3_Y + 2.2, -91.0), wall_dark)
		_add_server_rack(Vector3(bx * 1.75, FLOOR_3_Y, -94.0), 90.0 if bx < 0 else -90.0)

	# Directional Glowing Floor Wayfinding Chevrons guiding flow naturally toward Penthouse!
	for cz in [22.0, 9.0, -2.0]:
		_add_floor_chevron(Vector3(0.0, 0.0, cz), accent, 0.0)
	_add_floor_chevron(Vector3(-10.0, 0.0, 3.0), sec, 0.0)
	_add_floor_chevron(Vector3(10.0, 0.0, 3.0), accent, 0.0)
	_add_floor_chevron(Vector3(-23.0, FLOOR_2_Y, -52.5), sec, 0.0)
	_add_floor_chevron(Vector3(23.0, FLOOR_2_Y, -52.5), accent, 0.0)

	# Crisp Smoked-Glass Holographic Zone Signage across ALL 7 Zones!
	if sector_num == 1:
		_add_holo_billboard(Vector3(0.0, 6.2, 14.5), Vector2(13.5, 2.2), "B.O.O. ASSET RECOVERY  //  SECTOR 01", accent, 0.0)
		_add_holo_billboard(Vector3(-23.0, 4.4, 14.3), Vector2(7.0, 1.4), "WEST: EXECUTIVE BOARDROOM", sec, 0.0)
		_add_holo_billboard(Vector3(23.0, 4.4, 14.3), Vector2(7.0, 1.4), "EAST: COLD-AISLE DATA CENTER", accent, 0.0)
		_add_holo_billboard(Vector3(-26.0, 4.4, -17.3), Vector2(7.6, 1.4), "CONFISCATION VAULT [RESTRICTED]", Color(1.0, 0.26, 0.22), 0.0)
		_add_holo_billboard(Vector3(26.0, 4.4, -17.3), Vector2(7.2, 1.4), "ARCHIVE & EVIDENCE BAY", accent, 0.0)
		_add_holo_billboard(Vector3(-25.5, FLOOR_2_Y + 4.3, -15.5), Vector2(8.0, 1.5), "DIRECTOR VANCE // EXECUTIVE SUITE", sec, 0.0)
		_add_holo_billboard(Vector3(25.5, FLOOR_2_Y + 4.3, -15.5), Vector2(8.0, 1.5), "SYNTH-ESPRESSO & NOODLE LOUNGE", Color(1.0, 0.72, 0.16), 0.0)
		_add_holo_billboard(Vector3(0.0, FLOOR_3_Y + 7.2, -70.0), Vector2(14.5, 2.3), "LEVEL 03  //  SOUL VAULT & MECH PENTHOUSE", Color(1.0, 0.28, 0.20), 0.0)
	else:
		_add_holo_billboard(Vector3(0.0, 6.2, 14.5), Vector2(13.5, 2.2), "B.O.O. INDUSTRIAL PROCESSING  //  SECTOR 02", accent, 0.0)
		_add_holo_billboard(Vector3(-23.0, 4.4, 14.3), Vector2(7.0, 1.4), "WEST: BANQUET HALL & COLD LOCKER", sec, 0.0)
		_add_holo_billboard(Vector3(23.0, 4.4, 14.3), Vector2(7.0, 1.4), "EAST: FURNACE & REACTOR CORE", accent, 0.0)
		_add_holo_billboard(Vector3(-26.0, 4.4, -17.3), Vector2(7.6, 1.4), "HUMANITY PACKAGING VAULT", Color(1.0, 0.26, 0.22), 0.0)
		_add_holo_billboard(Vector3(26.0, 4.4, -17.3), Vector2(7.2, 1.4), "INDUSTRIAL LAUNDRY & SHIPPING", accent, 0.0)
		_add_holo_billboard(Vector3(-25.5, FLOOR_2_Y + 4.3, -15.5), Vector2(8.0, 1.5), "VIP TASTING LOUNGE", sec, 0.0)
		_add_holo_billboard(Vector3(25.5, FLOOR_2_Y + 4.3, -15.5), Vector2(8.0, 1.5), "MAIN CULINARY GALLEY", Color(1.0, 0.52, 0.10), 0.0)
		_add_holo_billboard(Vector3(0.0, FLOOR_3_Y + 7.2, -70.0), Vector2(14.5, 2.3), "LEVEL 03  //  PYRO MECH PENTHOUSE", Color(1.0, 0.38, 0.10), 0.0)


func _build_lore_rooms_and_world_details() -> void:
	# =====================================================================
	# RICH WORLD-BUILDING INTERIORS: Boardroom, Cold-Aisle Data Center,
	# B.O.O. Confiscated Debtors Gallery, Interrogation Cell, Cafeteria & Director's Office!
	# =====================================================================
	var accent := _accent_col()
	var sec := _secondary_col()
	var dark_metal := Color(0.07, 0.08, 0.12)
	var obsidian_tbl := Color(0.05, 0.06, 0.09)

	# --- ZONE 2: EXECUTIVE BOARDROOM (West Front, x=-37.5..-14.5, z=+15..-18) ---
	# Massive 11m Obsidian Conference Table + Wall Presentation Screen
	_add_static_box(Vector3(3.4, 0.92, 11.2), Vector3(-26.0, 0.46, -1.5), obsidian_tbl)
	_add_static_box(Vector3(3.48, 0.05, 11.28), Vector3(-26.0, 0.94, -1.5), sec, Vector3.ZERO, 0.0, sec, 1.3)
	_add_holo_billboard(
		Vector3(-36.9, 2.75, -1.5), Vector2(8.2, 2.6),
		"B.O.O. Q4 SEIZURE REPORT\nCOLLATERAL EXTRACTION: +420%\nTARGET: $1,000,000 PER DEBTOR",
		sec, 90.0
	)
	for cz in [-5.5, -2.5, 0.5, 3.5]:
		for cx_side in [-28.6, -23.4]:
			var ch := PropFactory.build_decor_glb("chairDesk.glb", 1.0, 90.0 if cx_side < -26.0 else -90.0)
			if ch != null:
				ch.position = Vector3(cx_side, 0.0, cz)
				add_child(ch)

	# --- ZONE 3: COLD-AISLE SERVER DATA CENTER (East Front, x=+14.5..+37.5, z=+15..-18) ---
	# 3 Tight Rows of Blinking Server Racks + Overhead Steel Cable Trays!
	for rz in [8.5, 2.0, -4.5, -11.0]:
		_add_server_rack(Vector3(19.0, 0.0, rz), 90.0)
		_add_server_rack(Vector3(26.5, 0.0, rz), -90.0)
		_add_server_rack(Vector3(33.5, 0.0, rz), -90.0)
	for tx in [22.8, 30.0]:
		_add_static_box(Vector3(1.1, 0.16, 26.0), Vector3(tx, 4.75, -1.5), dark_metal)

	# --- ZONE 4: B.O.O. CONFISCATION VAULT & INTERROGATION CELL (West Rear, z=-18..-54) ---
	# 3 Illuminated Confiscated Debtor Glass Pods along the West Wall (PURE LORE!)
	var pod_glass := StandardMaterial3D.new()
	pod_glass.albedo_color = Color(1.0, 0.22, 0.24, 0.18)
	pod_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pod_glass.roughness = 0.08
	var lore_pods := [
		{"z": -23.5, "txt": "SUBJECT #312 // DEBT: $450K\nSTATUS: ARMS SEIZED", "arm": false, "legs": true},
		{"z": -30.5, "txt": "SUBJECT #388 // DEBT: $820K\nSTATUS: LEGS SEIZED", "arm": true, "legs": false},
		{"z": -37.5, "txt": "SUBJECT #409 [YOU] // $1,000,000\nSTATUS: FULL EXTRACTION", "arm": false, "legs": false},
	]
	for lp in lore_pods:
		var pz: float = float(lp["z"])
		_add_static_box(Vector3(2.8, 0.30, 2.8), Vector3(-34.2, 0.15, pz), dark_metal)
		_add_static_box(Vector3(2.8, 0.24, 2.8), Vector3(-34.2, 3.65, pz), dark_metal)
		_add_decor_box(Vector3(2.5, 3.2, 2.5), Vector3(-34.2, 1.9, pz), pod_glass)
		var h_body := PropFactory.build_humanity_hologram(bool(lp["arm"]), bool(lp["legs"]))
		h_body.position = Vector3(-34.2, 0.34, pz)
		h_body.rotation_degrees = Vector3(0, 90, 0)
		add_child(h_body)
		var dlbl := Label3D.new()
		dlbl.text = String(lp["txt"])
		dlbl.font_size = 28
		dlbl.outline_size = 7
		dlbl.modulate = Color(1.0, 0.36, 0.30)
		dlbl.position = Vector3(-32.6, 3.15, pz)
		dlbl.rotation_degrees = Vector3(0, 90, 0)
		add_child(dlbl)

	# Enclosed Interrogation Room (West Rear Corner, x=-37..-23, z=-43..-53)
	_add_arch_wall(Vector3(14.0, 5.4, 0.65), Vector3(-30.0, 2.7, -43.0), Color(0.08, 0.085, 0.11))
	_add_static_box(Vector3(2.6, 0.90, 1.4), Vector3(-30.0, 0.45, -48.5), dark_metal)
	_add_holo_billboard(Vector3(-36.9, 2.8, -48.5), Vector2(5.5, 1.4), "COMPLIANCE INTERROGATION // CELL 04", Color(1.0, 0.24, 0.20), 90.0)
	var int_spot := SpotLight3D.new()
	int_spot.position = Vector3(-30.0, 5.1, -48.5)
	int_spot.rotation_degrees = Vector3(-90, 0, 0)
	int_spot.light_color = Color(0.95, 0.96, 1.0)
	int_spot.light_energy = 7.0
	int_spot.spot_angle = 36.0
	int_spot.spot_range = 8.0
	add_child(int_spot)

	# --- ZONE 5: ARCHIVE & CONFISCATED GOODS BAY (East Rear, z=-18..-54) ---
	for az in [-24.0, -32.0, -40.0, -48.0]:
		var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.5, -90.0)
		if bk != null:
			bk.position = Vector3(34.5, 0.0, az)
			add_child(bk)

	# --- ZONE 6 EAST (TIER 2): CYBER-CAFETERIA & SYNTH-ESPRESSO BAR ---
	_add_static_box(Vector3(2.4, 1.12, 22.0), Vector3(34.5, FLOOR_2_Y + 0.56, -34.0), Color(0.09, 0.10, 0.14))
	_add_static_box(Vector3(2.5, 0.06, 22.1), Vector3(34.5, FLOOR_2_Y + 1.14, -34.0), Color(1.0, 0.72, 0.16), Vector3.ZERO, 0.0, Color(1.0, 0.72, 0.16), 1.4)
	for kz in [-24.0, -28.0, -32.0, -36.0, -40.0, -44.0]:
		var cab := PropFactory.build_decor_glb("kitchenCabinetDrawer.glb", 1.12, -90.0)
		if cab != null:
			cab.position = Vector3(35.2, FLOOR_2_Y, kz)
			add_child(cab)
		if sector_num == 2:
			var hood := PropFactory.build_decor_glb("hoodLarge.glb", 1.15, -90.0)
			if hood != null:
				hood.position = Vector3(35.2, FLOOR_2_Y + 2.9, kz)
				add_child(hood)
	# Cafeteria Dining Island Tables
	for tz in [-26.0, -36.0, -46.0]:
		_add_static_box(Vector3(3.0, 0.88, 1.8), Vector3(23.5, FLOOR_2_Y + 0.44, tz), obsidian_tbl)

	# --- ZONE 6 WEST (TIER 2): DIRECTOR'S EXECUTIVE SUITE ---
	_add_static_box(Vector3(4.8, 0.96, 2.2), Vector3(-28.0, FLOOR_2_Y + 0.48, -34.0), obsidian_tbl)
	_add_static_box(Vector3(4.9, 0.06, 2.26), Vector3(-28.0, FLOOR_2_Y + 0.98, -34.0), sec, Vector3.ZERO, 0.0, sec, 1.5)
	_add_holo_billboard(
		Vector3(-36.9, FLOOR_2_Y + 2.9, -34.0), Vector2(8.5, 2.4),
		"DIRECTOR VANCE // B.O.O. BOARD\n\"PEOPLE ARE ASSETS. ASSETS CAN BE SEIZED.\"",
		accent, 90.0
	)


func _spawn_interactive_hazards() -> void:
	var accent := _accent_col()

	# 3 Interactive Laser Security Gates (Checkpoint West/East + Confiscation Vault Exit!)
	MapHazards.spawn_laser_gate(self, Vector3(-23.0, 0.0, 15.0), 5.6, 3.8, 0.0)
	MapHazards.spawn_laser_gate(self, Vector3(23.0, 0.0, 15.0), 5.6, 3.8, 0.0)
	MapHazards.spawn_laser_gate(self, Vector3(-14.5, 0.0, -46.5), 5.2, 3.8, 90.0)

	# 6 Interactive Explosive Overclocked Server Cores (Chain-Reaction 10.5m Plasma Meltdowns!)
	MapHazards.spawn_explosive_core(self, Vector3(22.8, 0.0, 5.0), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(30.0, 0.0, -4.5), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(22.8, 0.0, -13.5), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(25.0, 0.0, -35.0), Color(1.0, 0.36, 0.10))
	MapHazards.spawn_explosive_core(self, Vector3(-15.5, FLOOR_3_Y, -88.0), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(15.5, FLOOR_3_Y, -88.0), Color(1.0, 0.26, 0.12))

	# 3 Interactive Hanging Chandelier Traps (Boardroom Table, Grand Atrium & Penthouse Boss!)
	MapHazards.spawn_chandelier_trap(self, Vector3(-26.0, FLOOR_2_Y - 0.4, -1.5), 0.0, accent)
	MapHazards.spawn_chandelier_trap(self, Vector3(0.0, 14.5, -18.0), 0.0, _secondary_col())
	MapHazards.spawn_chandelier_trap(self, Vector3(0.0, 21.0, -84.0), FLOOR_3_Y, Color(1.0, 0.72, 0.18))

	# 6 Interactive Kinetic Air Jump-Vents (logical high-speed vertical shortcuts across all 3 tiers!)
	# Floor 1 -> Floor 2 Shortcuts (Rear Atrium Corners)
	MapHazards.spawn_jump_vent(self, Vector3(-9.5, 0.0, -32.0), Vector3(-2.5, 19.5, -2.0), "VENT -> FLOOR 2")
	MapHazards.spawn_jump_vent(self, Vector3(9.5, 0.0, -32.0), Vector3(2.5, 19.5, -2.0), "VENT -> FLOOR 2")
	# Floor 2 -> Floor 3 Sky-Catwalks (Launches straight onto the y=11.2 Penthouse Overlook Catwalks!)
	MapHazards.spawn_jump_vent(self, Vector3(-18.5, FLOOR_2_Y, -22.0), Vector3(3.5, 19.5, -1.5), "VENT -> SKY CATWALK")
	MapHazards.spawn_jump_vent(self, Vector3(18.5, FLOOR_2_Y, -22.0), Vector3(-3.5, 19.5, -1.5), "VENT -> SKY CATWALK")
	# Penthouse Arena Boss-Shockwave Evasion & Air-Slam Launch Vents!
	MapHazards.spawn_jump_vent(self, Vector3(-24.0, FLOOR_3_Y, -84.0), Vector3(5.5, 18.5, 0.0), "AIR SLAM VENT")
	MapHazards.spawn_jump_vent(self, Vector3(24.0, FLOOR_3_Y, -84.0), Vector3(-5.5, 18.5, 0.0), "AIR SLAM VENT")

	# 2 Dynamic Security Lockdown Encounters (Breaching triggers alarm + deploys tactical reinforcements!)
	MapHazards.spawn_lockdown_zone(self, Vector3(-26.0, 2.5, -34.0), Vector3(20.0, 5.0, 26.0), "CONFISCATION VAULT", [
		{"type": "striker", "pos": Vector3(-19.0, 0.2, -24.0)},
		{"type": "riot", "pos": Vector3(-22.0, 0.2, -44.0)},
	])
	MapHazards.spawn_lockdown_zone(self, Vector3(26.0, FLOOR_2_Y + 2.5, -34.0), Vector3(20.0, 5.0, 28.0), "UPPER CAFETERIA", [
		{"type": "striker", "pos": Vector3(20.0, FLOOR_2_Y + 0.2, -46.0)},
		{"type": "striker", "pos": Vector3(28.0, FLOOR_2_Y + 0.2, -22.0)},
	])


func _build_lighting_godrays_and_atmosphere() -> void:
	var accent := _accent_col()
	var secondary := _secondary_col()

	if GameManager.graphics_quality >= 1:
		var probe := ReflectionProbe.new()
		probe.size = Vector3(80.0, 26.0, 152.0)
		probe.position = Vector3(0.0, 11.0, -39.0)
		probe.intensity = 1.05
		probe.enable_shadows = false
		add_child(probe)

	# Volumetric Fresnel God-Ray Spotlights slicing down through the Grand Atrium & Penthouse!
	_add_godray_shaft(Vector3(0.0, 20.5, 24.0), 19.5, 5.8, Color(0.75, 0.94, 1.0))
	_add_godray_shaft(Vector3(0.0, 21.0, -4.0), 20.0, 7.2, accent)
	_add_godray_shaft(Vector3(0.0, 21.0, -36.0), 20.0, 7.2, secondary)
	_add_godray_shaft(Vector3(-25.0, 20.5, -34.0), 14.5, 5.5, secondary)
	_add_godray_shaft(Vector3(25.0, 20.5, -34.0), 14.5, 5.5, Color(1.0, 0.72, 0.28))
	_add_godray_shaft(Vector3(0.0, 21.2, -88.0), 10.0, 8.2, Color(1.0, 0.84, 0.42))

	# Distinct Room Mood Lighting (Cool Executive Blue, Crimson Vault, Warm Cafeteria, Golden Penthouse!)
	var light_specs := [
		{"pos": Vector3(-26.0, 4.4, -1.5), "col": secondary, "e": 3.8, "r": 24.0},        # Boardroom
		{"pos": Vector3(26.0, 4.4, -1.5), "col": accent, "e": 4.0, "r": 24.0},            # Data Center
		{"pos": Vector3(-28.0, 4.4, -32.0), "col": Color(1.0, 0.24, 0.22), "e": 3.6, "r": 22.0}, # Confiscation Vault
		{"pos": Vector3(26.0, 4.4, -34.0), "col": accent, "e": 3.2, "r": 22.0},           # Archive Bay
		{"pos": Vector3(-26.0, FLOOR_2_Y + 4.4, -34.0), "col": secondary, "e": 3.8, "r": 26.0},  # Director's Suite
		{"pos": Vector3(26.0, FLOOR_2_Y + 4.4, -34.0), "col": Color(1.0, 0.74, 0.36), "e": 4.0, "r": 26.0}, # Cafeteria
		{"pos": Vector3(0.0, FLOOR_3_Y + 6.0, -88.0), "col": Color(1.0, 0.86, 0.55), "e": 4.8, "r": 34.0},  # Penthouse
	]
	for ls in light_specs:
		var ol := OmniLight3D.new()
		ol.position = ls["pos"]
		ol.light_color = ls["col"]
		ol.light_energy = float(ls["e"])
		ol.omni_range = float(ls["r"])
		ol.omni_attenuation = 1.25
		add_child(ol)

	if GameManager.graphics_quality >= 1:
		var dust := GPUParticles3D.new()
		dust.amount = 160
		dust.lifetime = 6.5
		dust.preprocess = 3.0
		dust.position = Vector3(0.0, 10.0, -39.0)
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pmat.emission_box_extents = Vector3(34.0, 10.0, 62.0)
		pmat.direction = Vector3(0.0, -1.0, 0.0)
		pmat.spread = 35.0
		pmat.gravity = Vector3(0.0, -0.18, 0.0)
		pmat.initial_velocity_min = 0.25
		pmat.initial_velocity_max = 0.85
		dust.process_material = pmat
		var qm := QuadMesh.new()
		qm.size = Vector2(0.09, 0.09)
		var dmat := StandardMaterial3D.new()
		dmat.albedo_color = Color(accent.r, accent.g, accent.b, 0.50)
		dmat.emission_enabled = true
		dmat.emission = accent
		dmat.emission_energy_multiplier = 2.2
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
		# Tier 2 front edge (z=-15.1): leaves x=+-10.0 (width 5.4m) WIDE OPEN for Tier 1->2 ramps!
		{"pos": Vector3(-25.2, FLOOR_2_Y + 0.55, -15.1), "size": Vector3(24.2, 1.0, 0.08)},
		{"pos": Vector3(25.2, FLOOR_2_Y + 0.55, -15.1), "size": Vector3(24.2, 1.0, 0.08)},
		# Tier 3 front edge (z=-70.1): leaves x=+-23.0 (ramps) AND x=+-12.6 (Sky-Catwalks) WIDE OPEN!
		{"pos": Vector3(0.0, FLOOR_3_Y + 0.55, -70.1), "size": Vector3(20.8, 1.0, 0.08)},
		{"pos": Vector3(-17.2, FLOOR_3_Y + 0.55, -70.1), "size": Vector3(5.0, 1.0, 0.08)},
		{"pos": Vector3(17.2, FLOOR_3_Y + 0.55, -70.1), "size": Vector3(5.0, 1.0, 0.08)},
		{"pos": Vector3(-31.8, FLOOR_3_Y + 0.55, -70.1), "size": Vector3(11.0, 1.0, 0.08)},
		{"pos": Vector3(31.8, FLOOR_3_Y + 0.55, -70.1), "size": Vector3(11.0, 1.0, 0.08)},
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
		for i in range(22):
			var bx: float = side * rng.randf_range(54.0, 120.0)
			var bz: float = rng.randf_range(-145.0, 56.0)
			var bw: float = rng.randf_range(11.0, 24.0)
			var bd: float = rng.randf_range(11.0, 24.0)
			var bh: float = rng.randf_range(72.0, 175.0)
			var bmat := ShaderMaterial.new()
			bmat.shader = _facade_shader
			bmat.set_shader_parameter("base_color", bldg_cols[i % bldg_cols.size()])
			bmat.set_shader_parameter("seed_offset", float(i) * 3.17 + side * 7.0)
			_add_decor_box(Vector3(bw, bh, bd), Vector3(bx, bh * 0.5 - 42.0, bz), bmat)
			_add_decor_box(Vector3(0.45, 7.0, 0.45), Vector3(bx, bh - 38.0, bz), beacon_col)


func _build_glass_partitions() -> void:
	var accent := _accent_col()
	var glass_specs := [
		# Lobby Entrance Breach Doors (z = +15.0)
		{"pos": Vector3(0.0, 1.9, 15.0), "size": Vector3(11.8, 3.8, 0.16), "rot": Vector3.ZERO},
		# Security Booth Glass Window
		{"pos": Vector3(-9.8, 2.45, 19.2), "size": Vector3(4.2, 2.3, 0.14), "rot": Vector3.ZERO},
		# Boardroom Panoramic Glass Wall facing Atrium (x = -14.5) + Rear Doorway to Confiscation Vault (z = -18.0)
		{"pos": Vector3(-14.5, 2.1, -1.5), "size": Vector3(0.16, 4.2, 18.0), "rot": Vector3.ZERO},
		{"pos": Vector3(-26.0, 1.9, -18.0), "size": Vector3(6.8, 3.8, 0.16), "rot": Vector3.ZERO},
		# Data Center Glass Wall facing Atrium (x = +14.5) + Rear Doorway to Archive Bay (z = -18.0)
		{"pos": Vector3(14.5, 2.1, -1.5), "size": Vector3(0.16, 4.2, 18.0), "rot": Vector3.ZERO},
		{"pos": Vector3(26.0, 1.9, -18.0), "size": Vector3(6.8, 3.8, 0.16), "rot": Vector3.ZERO},
		# Interrogation Room One-Way Observation Glass (x = -23.0, z = -48.0)
		{"pos": Vector3(-23.0, 2.1, -48.0), "size": Vector3(0.16, 4.2, 9.6), "rot": Vector3.ZERO},
		# Confiscation Vault & Archive Atrium Glass Windows
		{"pos": Vector3(-14.5, 2.1, -31.5), "size": Vector3(0.16, 4.2, 6.8), "rot": Vector3.ZERO},
		{"pos": Vector3(14.5, 2.1, -31.5), "size": Vector3(0.16, 4.2, 6.8), "rot": Vector3.ZERO},
		# Tier 2 Breakable Glass Skybridges over the 22m Atrium Drop!
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -24.0), "size": Vector3(14.4, 0.20, 5.2), "rot": Vector3.ZERO},
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.12, -38.0), "size": Vector3(14.4, 0.20, 5.2), "rot": Vector3.ZERO},
		# Tier 2 Director's Suite & Cyber-Cafeteria Atrium Glass Walls
		{"pos": Vector3(-14.5, FLOOR_2_Y + 2.0, -30.5), "size": Vector3(0.16, 4.0, 14.8), "rot": Vector3.ZERO},
		{"pos": Vector3(14.5, FLOOR_2_Y + 2.0, -30.5), "size": Vector3(0.16, 4.0, 14.8), "rot": Vector3.ZERO},
		# Tier 3 Penthouse Arena Front Glass Wall (z = -73.0)
		{"pos": Vector3(0.0, FLOOR_3_Y + 2.0, -73.0), "size": Vector3(22.0, 4.0, 0.16), "rot": Vector3.ZERO},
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
	# Workstations across Lobby, Atrium, Rear Bays, Director's Suite & Penthouse
	var desk_positions := [
		Vector3(-5.5, 0.0, 10.0),
		Vector3(5.5, 0.0, 10.0),
		Vector3(-5.5, 0.0, -24.0),
		Vector3(5.5, 0.0, -24.0),
		Vector3(24.0, 0.0, -26.0),
		Vector3(24.0, 0.0, -44.0),
		Vector3(-25.0, FLOOR_2_Y, -21.0),
		Vector3(-25.0, FLOOR_2_Y, -46.0),
		Vector3(-23.0, FLOOR_3_Y, -82.0),
		Vector3(23.0, FLOOR_3_Y, -82.0),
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

	# Paper stacks & laptops along the giant Boardroom Conference Table
	for bz in [-5.0, -1.5, 2.0]:
		_spawn_clutter("paper_stack", Vector3(-26.0, 0.96, bz), randf_range(0, 360))

	for sx in [-34.5, 34.5]:
		var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.4, 90.0 if sx < 0 else -90.0)
		if bk != null:
			bk.position = Vector3(sx, 0.0, 26.5)
			add_child(bk)

	for p_pos in [
		Vector3(-8.5, 0.0, 21.0), Vector3(8.5, 0.0, 21.0),
		Vector3(-17.5, FLOOR_2_Y, -16.5), Vector3(17.5, FLOOR_2_Y, -16.5),
		Vector3(-10.5, FLOOR_3_Y, -98.0), Vector3(10.5, FLOOR_3_Y, -98.0),
	]:
		_spawn_clutter("plant", p_pos)


func _spawn_lobby_terminal_and_debt_holo() -> void:
	market_terminal = BlackMarketTerminal.new()
	market_terminal.position = Vector3(-7.5, 0.0, 26.5)
	market_terminal.rotation_degrees = Vector3(0, 32.0, 0)
	add_child(market_terminal)

	var holo_hub := Node3D.new()
	holo_hub.position = Vector3(7.5, 0.0, 26.5)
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
	# All props strictly clear of Tier 1->2 ramps (x=+-10, z=0..-15) & Tier 2->3 ramps (x=+-23, z=-56..-70)!
	if sector_num == 1:
		# Zone 1: Safe Intake Lobby Starter Breach Set
		_spawn_prop("chair", Vector3(-1.5, 0.6, 23.0))
		_spawn_prop("extinguisher", Vector3(1.6, 0.6, 22.4))
		_spawn_prop("laptop", Vector3(4.2, 0.5, 24.0))
		_spawn_prop("crate", Vector3(-4.2, 0.5, 24.0))

		# Central Grand Atrium
		_spawn_prop("chair", Vector3(-3.2, 0.6, 9.0))
		_spawn_prop("radio", Vector3(0.0, 1.65, 4.5))
		_spawn_prop("microwave", Vector3(-3.0, 0.6, -18.5))
		_spawn_prop("metal_bin", Vector3(3.0, 0.6, -18.5))
		_spawn_prop("speaker", Vector3(0.0, 0.6, -30.0))
		_spawn_prop("coffee_machine", Vector3(5.5, 1.35, 10.0))

		# Zone 2: Enclosed Executive Boardroom (West Front)
		_spawn_prop("chair", Vector3(-20.0, 0.6, 6.0))
		_spawn_prop("extinguisher", Vector3(-20.0, 0.6, 2.5))
		_spawn_prop("tv", Vector3(-33.0, 0.6, 6.5))
		_spawn_prop("water_cooler", Vector3(-33.0, 0.9, -9.5))
		_spawn_prop("toaster", Vector3(-20.0, 0.6, -9.5))
		_spawn_prop("laptop", Vector3(-26.0, 1.35, 1.5))

		# Zone 3: Enclosed Cold-Aisle Data Center (East Front)
		_spawn_prop("microwave", Vector3(22.5, 0.6, 10.5))
		_spawn_prop("metal_bin", Vector3(29.5, 0.6, 10.5))
		_spawn_prop("speaker", Vector3(22.5, 0.6, -2.0))
		_spawn_prop("floor_lamp", Vector3(29.5, 0.9, -11.5))
		_spawn_prop("extinguisher", Vector3(17.5, 0.6, -11.5))

		# Zone 4 & 5: Confiscation Vault (West Rear) & Archive Bay (East Rear)
		_spawn_prop("sofa", Vector3(-25.0, 0.6, -26.0))
		_spawn_prop("tv", Vector3(-25.0, 0.6, -34.0))
		_spawn_prop("water_cooler", Vector3(-20.0, 0.9, -34.0))
		_spawn_prop("floor_lamp", Vector3(-28.0, 0.9, -47.0))
		_spawn_prop("crate", Vector3(22.0, 0.5, -28.0))
		_spawn_prop("chair", Vector3(28.0, 0.6, -32.0))
		_spawn_prop("extinguisher", Vector3(28.0, 0.6, -42.0))

		# Zone 6: Tier 2 Director's Suite, Cyber-Cafeteria & Skybridges + Catwalks
		_spawn_prop("ceiling_fan", Vector3(0.0, FLOOR_2_Y + 0.5, -24.0))
		_spawn_prop("toaster", Vector3(0.0, FLOOR_2_Y + 0.6, -38.0))
		_spawn_prop("coffee_machine", Vector3(0.0, FLOOR_2_Y + 0.5, -51.0))
		_spawn_prop("sofa", Vector3(-31.0, FLOOR_2_Y + 0.6, -24.0))
		_spawn_prop("tv", Vector3(-31.0, FLOOR_2_Y + 0.6, -42.0))
		_spawn_prop("water_cooler", Vector3(-21.0, FLOOR_2_Y + 0.9, -42.0))
		_spawn_prop("floor_lamp", Vector3(-20.0, FLOOR_2_Y + 0.9, -28.0))
		_spawn_prop("extinguisher", Vector3(-20.0, FLOOR_2_Y + 0.6, -31.0))
		_spawn_prop("microwave", Vector3(31.5, FLOOR_2_Y + 1.55, -26.0))
		_spawn_prop("metal_bin", Vector3(28.5, FLOOR_2_Y + 0.6, -28.5))
		_spawn_prop("speaker", Vector3(28.5, FLOOR_2_Y + 0.6, -34.0))
		_spawn_prop("toaster", Vector3(31.5, FLOOR_2_Y + 1.55, -39.0))
		_spawn_prop("water_cooler", Vector3(28.5, FLOOR_2_Y + 0.9, -42.0))
		_spawn_prop("laptop", Vector3(0.0, CATWALK_Y + 0.45, -36.0))

		# Zone 7: Tier 3 Penthouse Boss Arena
		_spawn_prop("chair", Vector3(-5.0, FLOOR_3_Y + 0.6, -71.5))
		_spawn_prop("extinguisher", Vector3(5.0, FLOOR_3_Y + 0.6, -71.5))
		_spawn_prop("microwave", Vector3(-10.0, FLOOR_3_Y + 0.6, -80.5))
		_spawn_prop("metal_bin", Vector3(-7.0, FLOOR_3_Y + 0.6, -82.5))
		_spawn_prop("speaker", Vector3(-13.5, FLOOR_3_Y + 0.6, -84.0))
		_spawn_prop("tv", Vector3(10.0, FLOOR_3_Y + 0.6, -80.5))
		_spawn_prop("water_cooler", Vector3(7.0, FLOOR_3_Y + 0.9, -82.5))
		_spawn_prop("toaster", Vector3(13.5, FLOOR_3_Y + 0.6, -84.0))
		_spawn_prop("sofa", Vector3(-28.0, FLOOR_3_Y + 0.6, -92.0))
		_spawn_prop("floor_lamp", Vector3(28.0, FLOOR_3_Y + 0.9, -92.0))
		_spawn_prop("radio", Vector3(0.0, FLOOR_3_Y + 0.5, -71.5))
	else:
		# === SECTOR 2: INDUSTRIAL CULINARY & PROCESSING COMPLEX ===
		_spawn_prop("blender", Vector3(-1.5, 0.6, 23.0))
		_spawn_prop("metal_bin", Vector3(1.6, 0.6, 22.4))
		_spawn_prop("gas_canister", Vector3(-4.2, 0.6, 24.0))
		_spawn_prop("toaster", Vector3(4.2, 0.6, 24.0))

		_spawn_prop("deep_fryer", Vector3(-3.2, 0.6, -18.5))
		_spawn_prop("water_cooler", Vector3(3.2, 0.9, -18.5))
		_spawn_prop("radio", Vector3(0.0, 1.65, 4.5))
		_spawn_prop("coffee_machine", Vector3(-5.5, 1.35, 10.0))

		# West Banquet & Cold Locker + Packaging Vault
		_spawn_prop("washer", Vector3(-20.0, 0.6, 6.0))
		_spawn_prop("metal_bin", Vector3(-20.0, 0.6, 2.0))
		_spawn_prop("gas_canister", Vector3(-33.0, 0.6, 5.5))
		_spawn_prop("toaster", Vector3(-33.0, 0.6, -8.5))
		_spawn_prop("deep_fryer", Vector3(-25.0, 0.6, -26.0))
		_spawn_prop("water_cooler", Vector3(-25.0, 0.9, -32.0))

		# East Furnace Core & Industrial Laundry
		_spawn_prop("deep_fryer", Vector3(22.5, 0.6, 10.5))
		_spawn_prop("water_cooler", Vector3(29.5, 0.9, 10.5))
		_spawn_prop("blender", Vector3(22.5, 0.6, -3.0))
		_spawn_prop("metal_bin", Vector3(29.5, 0.6, -11.5))
		_spawn_prop("washer", Vector3(25.0, 0.6, -28.0))
		_spawn_prop("gas_canister", Vector3(28.0, 0.6, -40.0))

		# Tier 2 Galley, Tasting Lounge & Catwalks
		_spawn_prop("ceiling_fan", Vector3(0.0, FLOOR_2_Y + 0.5, -24.0))
		_spawn_prop("washer", Vector3(-30.0, FLOOR_2_Y + 0.6, -25.0))
		_spawn_prop("metal_bin", Vector3(-26.5, FLOOR_2_Y + 0.6, -28.0))
		_spawn_prop("speaker", Vector3(-20.5, FLOOR_2_Y + 0.6, -40.0))
		_spawn_prop("microwave", Vector3(-20.5, FLOOR_2_Y + 0.6, -44.0))
		_spawn_prop("deep_fryer", Vector3(31.5, FLOOR_2_Y + 1.55, -26.0))
		_spawn_prop("water_cooler", Vector3(28.5, FLOOR_2_Y + 0.9, -30.0))
		_spawn_prop("gas_canister", Vector3(28.5, FLOOR_2_Y + 0.6, -36.0))
		_spawn_prop("toaster", Vector3(31.5, FLOOR_2_Y + 1.55, -40.0))
		_spawn_prop("blender", Vector3(0.0, FLOOR_2_Y + 0.6, -51.0))
		_spawn_prop("gas_canister", Vector3(0.0, CATWALK_Y + 0.5, -36.0))

		# Tier 3 Pyro Penthouse Arena
		_spawn_prop("deep_fryer", Vector3(-6.5, FLOOR_3_Y + 0.6, -71.5))
		_spawn_prop("water_cooler", Vector3(-3.5, FLOOR_3_Y + 0.9, -71.5))
		_spawn_prop("gas_canister", Vector3(4.5, FLOOR_3_Y + 0.6, -71.5))
		_spawn_prop("toaster", Vector3(7.5, FLOOR_3_Y + 0.6, -71.5))
		_spawn_prop("blender", Vector3(-11.0, FLOOR_3_Y + 0.6, -82.0))
		_spawn_prop("metal_bin", Vector3(-8.0, FLOOR_3_Y + 0.6, -84.0))
		_spawn_prop("washer", Vector3(-20.0, FLOOR_3_Y + 0.6, -89.0))
		_spawn_prop("microwave", Vector3(11.0, FLOOR_3_Y + 0.6, -82.0))
		_spawn_prop("speaker", Vector3(14.0, FLOOR_3_Y + 0.6, -84.0))
		_spawn_prop("extinguisher", Vector3(0.0, FLOOR_3_Y + 0.6, -71.5))

	if GameManager.get_mutator_id() == "volatile_warehouse":
		for vp in [
			Vector3(-6.0, 0.6, 2.0), Vector3(6.0, 0.6, 2.0),
			Vector3(-22.0, FLOOR_2_Y + 0.6, -34.0), Vector3(22.0, FLOOR_2_Y + 0.6, -34.0),
			Vector3(-5.0, FLOOR_3_Y + 0.6, -85.0), Vector3(5.0, FLOOR_3_Y + 0.6, -85.0),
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
	var jx := func() -> float: return randf_range(-1.5, 1.5) if GameManager.onboarding_completed else 0.0

	# TIER 1 (7 Tactical Units across Atrium, Boardroom, Data Center, Confiscation Vault & Archive!)
	_spawn_hunter("striker", Vector3(-3.0 + jx.call(), 0.1, 10.0))        # Atrium Front Striker
	_spawn_hunter("striker", Vector3(3.5 + jx.call(), 0.1, 5.5))          # Atrium Flanking Striker
	_spawn_hunter("riot", Vector3(-26.0 + jx.call(), 0.1, 4.0))           # Boardroom Riot Shield (under chandelier!)
	_spawn_hunter("striker", Vector3(-21.0 + jx.call(), 0.1, -9.0))       # Boardroom Rear Escort
	_spawn_hunter("riot", Vector3(26.0 + jx.call(), 0.1, -4.0))           # Data Center Riot Shield (near Volatile Cores!)
	_spawn_hunter("sniper", Vector3(-26.0 + jx.call(), 0.1, -32.0))       # Confiscation Vault Sniper
	_spawn_hunter("striker", Vector3(26.0 + jx.call(), 0.1, -34.0))       # Archive Logistics Striker

	# TIER 2 + HIGH SKY-CATWALKS (6-7 Units: Crossfire + Riot Squads + Catwalk Snipers!)
	_spawn_hunter("riot", Vector3(-25.0 + jx.call(), FLOOR_2_Y + 0.1, -28.0))     # Director's Suite Riot Enforcer
	_spawn_hunter("striker", Vector3(-22.0 + jx.call(), FLOOR_2_Y + 0.1, -42.0))  # Director's Suite Pursuer
	_spawn_hunter("riot", Vector3(25.0 + jx.call(), FLOOR_2_Y + 0.1, -30.0))      # Cyber-Cafeteria Riot Enforcer
	_spawn_hunter("sniper", Vector3(0.0 + jx.call(), FLOOR_2_Y + 0.1, -50.0))     # Rear Command Bridge Sniper
	_spawn_hunter("sniper", Vector3(-12.6, CATWALK_Y + 0.2, -36.0))               # West Sky-Catwalk Overwatch Sniper!
	_spawn_hunter("sniper", Vector3(12.6, CATWALK_Y + 0.2, -36.0))                # East Sky-Catwalk Overwatch Sniper!
	if GameManager.get_mutator_id() == "vip_golden":
		_spawn_hunter("striker", Vector3(0.0, FLOOR_2_Y + 0.1, -24.0), true)

	# TIER 3 GRAND PENTHOUSE (4 Units: Riot Guard + 2 Wing Snipers + 2-PHASE SECTOR BOSS MECH!)
	_spawn_hunter("sniper", Vector3(-17.5 + jx.call(), FLOOR_3_Y + 0.1, -90.0))
	_spawn_hunter("sniper", Vector3(17.5 + jx.call(), FLOOR_3_Y + 0.1, -90.0))
	_spawn_hunter("riot", Vector3(0.0, FLOOR_3_Y + 0.1, -76.0))
	var boss_type := "boss_shield" if sector_num == 1 else "boss_pyro"
	_spawn_hunter(boss_type, Vector3(0.0, FLOOR_3_Y + 0.1, -85.0))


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
	soul_vault.position = Vector3(0.0, FLOOR_3_Y, -98.0)
	add_child(soul_vault)

	elevator_portal = ElevatorPortal.new()
	elevator_portal.position = Vector3(0.0, FLOOR_3_Y, -109.5)
	add_child(elevator_portal)
