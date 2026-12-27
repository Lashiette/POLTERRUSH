class_name OfficeArena
extends Node3D

# POLTERRUSH v1.2 — Monumental 112m x 214m 3-Tier World-Built B.O.O. Skyscraper Complex!
# Spacious 7-Zone Layout with 7.2m Floor Clearances, 42m Central Atrium, High F3 Sky-Catwalks & 8 Jump-Vents:
#   Zone 1: Grand Intake Lobby & Security Checkpoint (z=+50..+22, y=0)
#   Zone 2: Enclosed Glass Executive Boardroom (West Front, x=-55.5..-21.0, z=+22..-24)
#   Zone 3: Enclosed Cold-Aisle Server Data Center (East Front, x=+21.0..+55.5, z=+22..-24)
#   Zone 4: B.O.O. Confiscation Vault & Interrogation Wing (West Rear, x=-55.5..-21.0, z=-24..-80)
#   Zone 5: Archive Logistics & Storage Bay (East Rear, x=+21.0..+55.5, z=-24..-80)
#   Zone 6: Tier 2 Director's Suite (West), Cyber-Cafeteria (East) (y=7.2) & High Sky-Catwalks (y=14.4)
#   Zone 7: Tier 3 Grand Penthouse Boss Arena, Soul Vault & Extraction Elevator (z=-104..-164, y=14.4)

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

const FLOOR_2_Y: float = 7.2
const CATWALK_Y: float = 14.4 # Aligned flush with Tier 3 Penthouse (massive 7.2m headroom over Floor 2!)
const FLOOR_3_Y: float = 14.4
const CEIL_Y: float = 29.0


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
	sb.position = pos + Vector3(0, 2.2, 0)
	sb.rotation_degrees = Vector3(0, rot_y, 0)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.75, 4.4, 1.25)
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
	lbl.font_size = 58
	lbl.outline_size = 13
	lbl.outline_modulate = Color(0.02, 0.03, 0.06)
	lbl.modulate = Color(0.95, 0.98, 1.0, 0.98).lerp(col, 0.35)
	lbl.position = Vector3(0, 0, 0.06)
	n.add_child(lbl)


func _add_floor_chevron(pos: Vector3, col: Color, rot_y_deg: float = 0.0) -> void:
	# Glowing directional floor waypoint arrow so players flow effortlessly through the 112m x 214m complex!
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
		bm.size = Vector3(0.28, 0.02, 1.85)
		seg.mesh = bm
		seg.material_override = mat
		seg.position = Vector3(side * 0.56, 0, 0)
		seg.rotation_degrees = Vector3(0, side * 38.0, 0)
		n.add_child(seg)


func _add_ramp_with_trim(pos: Vector3, width: float = 6.2, length: float = 23.2, pitch_deg: float = 18.12) -> void:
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
		bm.size = Vector3(0.14, 0.09, length - 0.1)
		strip.mesh = bm
		strip.material_override = trim_mat
		strip.position = Vector3(sx, 0.21, 0.0)
		ramp.add_child(strip)


func _add_godray_shaft(pos: Vector3, height: float, radius_bot: float, col: Color) -> void:
	var spot := SpotLight3D.new()
	spot.position = pos
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = col
	spot.light_energy = 6.2
	spot.spot_range = height + 6.5
	spot.spot_angle = 44.0
	spot.spot_attenuation = 1.2
	add_child(spot)

	var cone := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.72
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

	# Monumental 112m x 214m Wet Obsidian Marble Ground Floor (x = -56..+56, z = +50..-164)
	_add_tiled_slab(Vector3(112.0, 1.0, 214.0), Vector3(0.0, -0.5, -57.0))

	# Soaring 29m Steel Ceiling Trusses + Recessed Architectural LEDs + Smoked Glass Skylight Canopy
	var beam_mat := PropFactory.make_toon_material(dark_steel, 0.50, 0.30, Color.BLACK, 0.0, 0.0)
	var led_mat := StandardMaterial3D.new()
	led_mat.albedo_color = accent
	led_mat.emission_enabled = true
	led_mat.emission = accent
	led_mat.emission_energy_multiplier = 2.6
	led_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	for z_beam in [38.0, 22.0, 6.0, -10.0, -26.0, -42.0, -58.0, -74.0, -90.0, -106.0, -122.0, -138.0, -154.0]:
		_add_decor_box(Vector3(112.0, 1.0, 1.2), Vector3(0, CEIL_Y, z_beam), beam_mat)
		_add_decor_box(Vector3(64.0, 0.16, 0.42), Vector3(0, CEIL_Y - 0.58, z_beam), led_mat)
	for x_rib in [-38.0, -21.0, 21.0, 38.0]:
		_add_decor_box(Vector3(0.75, 0.80, 214.0), Vector3(x_rib, CEIL_Y + 0.12, -57.0), beam_mat)

	var roof_glass := StandardMaterial3D.new()
	roof_glass.albedo_color = Color(0.025, 0.035, 0.065, 0.74)
	roof_glass.metallic = 0.35
	roof_glass.roughness = 0.14
	roof_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_decor_box(Vector3(112.0, 0.14, 214.0), Vector3(0, CEIL_Y + 0.62, -57.0), roof_glass)

	# South (Lobby Back) & North (Penthouse Elevator) Concrete Perimeter Walls
	_add_arch_wall(Vector3(112.0, 29.5, 1.4), Vector3(0, 14.75, 50.6), wall_dark)
	_add_arch_wall(Vector3(112.0, 29.5, 1.4), Vector3(0, 14.75, -164.6), wall_dark)

	# North Wall Accent Monoliths framing the Penthouse Vault & Elevator
	for mx in [-18.5, 18.5]:
		_add_static_box(Vector3(0.75, 27.5, 0.75), Vector3(mx, 13.8, -163.4), secondary, Vector3.ZERO, 0.0, secondary, 2.4)

	# 3-Story Rain-Streaked Exterior Curtain Walls (x = +-55.8) with Breakable Panoramic Windows!
	var rain_mat := ShaderMaterial.new()
	rain_mat.shader = _rain_window_shader
	rain_mat.set_shader_parameter("rain_color", accent)

	var bay_centers: Array[float] = []
	for bz_i in range(-158, 46, 8):
		bay_centers.append(float(bz_i))

	var tier_specs: Array[Dictionary] = [
		{"y": 3.55, "h": 6.7, "breakable_z": [-54.0, -14.0, -6.0, 2.0, 10.0]},
		{"y": FLOOR_2_Y + 3.55, "h": 6.7, "breakable_z": [-62.0, -54.0, -46.0, -38.0]},
		{"y": FLOOR_3_Y + 3.55, "h": 6.7, "breakable_z": [-142.0, -134.0, -126.0, -118.0]},
	]

	for side_x in [-55.8, 55.8]:
		var boundary := StaticBody3D.new()
		boundary.collision_layer = 64
		boundary.collision_mask = 0
		boundary.position = Vector3(side_x, 14.75, -57.0)
		var bcol := CollisionShape3D.new()
		var bbs := BoxShape3D.new()
		bbs.size = Vector3(0.6, 29.5, 214.0)
		bcol.shape = bbs
		boundary.add_child(bcol)
		add_child(boundary)

		for tier_y in [0.25, FLOOR_2_Y, FLOOR_3_Y, 21.6, CEIL_Y]:
			_add_decor_box(Vector3(0.75, 0.54, 214.0), Vector3(side_x, tier_y, -57.0), beam_mat)
		for mz in range(-162, 50, 8):
			_add_decor_box(Vector3(0.52, 29.0, 0.45), Vector3(side_x, 14.5, float(mz)), beam_mat)

		_add_decor_box(Vector3(0.10, 7.1, 212.0), Vector3(side_x, 25.3, -57.0), rain_mat)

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
					ext_glass.position = Vector3(side_x - signf(side_x) * 0.28, ty, bz)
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
	# ZONE 1: GRAND INTAKE LOBBY & SECURITY CHECKPOINT WALL (z = +22.0)
	# 3 Wide Entrances: West Laser Gate (-35), Center Grand Breach (0), East Laser Gate (+35)
	# =====================================================================
	_add_arch_wall(Vector3(16.8, 7.0, 0.95), Vector3(-47.4, 3.5, 22.0), wall_dark) # -55.8..-39.0
	_add_arch_wall(Vector3(23.0, 7.0, 0.95), Vector3(-19.5, 3.5, 22.0), wall_dark) # -31.0..-8.0
	_add_arch_wall(Vector3(23.0, 7.0, 0.95), Vector3(19.5, 3.5, 22.0), wall_dark)  # +8.0..+31.0
	_add_arch_wall(Vector3(16.8, 7.0, 0.95), Vector3(47.4, 3.5, 22.0), wall_dark)  # +39.0..+55.8
	# Sleek Dark Steel Lintels over 16m Center Breach & 8m Side Laser Gates
	_add_static_box(Vector3(16.4, 0.48, 1.02), Vector3(0.0, 5.05, 22.0), dark_steel)
	_add_static_box(Vector3(16.2, 0.08, 1.06), Vector3(0.0, 4.80, 22.0), accent, Vector3.ZERO, 0.0, accent, 1.5)
	for gx in [-35.0, 35.0]:
		_add_arch_wall(Vector3(8.2, 2.6, 0.95), Vector3(gx, 5.7, 22.0), wall_dark)

	# Spacious Lobby Security Guard Desk Booth (West of center entrance, z = +26.5)
	_add_static_box(Vector3(5.6, 1.15, 2.6), Vector3(-13.5, 0.575, 26.5), dark_steel)
	_add_static_box(Vector3(5.65, 0.06, 0.12), Vector3(-13.5, 1.16, 27.82), accent, Vector3.ZERO, 0.0, accent, 1.4)

	# =====================================================================
	# ZONE 2 (WEST FRONT: BOARDROOM) & ZONE 3 (EAST FRONT: DATA CENTER)
	# HUGE 34.5m x 46m x 7.2m ENCLOSED HALLS! x = +-21.0..+-55.5, z = +22.0..-24.0
	# =====================================================================
	for sx in [-21.0, 21.0]:
		# Front Wings Atrium-Facing Dividers with wide 26m glass bay in center!
		_add_arch_wall(Vector3(0.90, 7.0, 10.0), Vector3(sx, 3.5, 17.0), wall_dark)   # +22..+12
		_add_arch_wall(Vector3(0.90, 1.8, 26.0), Vector3(sx, 6.1, -1.0), wall_dark)   # Upper soffit over +12..-14 glass
		_add_arch_wall(Vector3(0.90, 7.0, 10.0), Vector3(sx, 3.5, -19.0), wall_dark)  # -14..-24
		# Rear Wing Dividers (Zone 4 Confiscation Vault / Zone 5 Archive) z = -24..-80
		_add_arch_wall(Vector3(0.90, 7.0, 14.0), Vector3(sx, 3.5, -31.0), wall_dark)  # -24..-38
		_add_arch_wall(Vector3(0.90, 1.8, 12.0), Vector3(sx, 6.1, -44.0), wall_dark)  # Upper soffit over -38..-50 glass
		_add_arch_wall(Vector3(0.90, 7.0, 12.0), Vector3(sx, 3.5, -56.0), wall_dark)  # -50..-62
		_add_arch_wall(Vector3(0.90, 2.4, 10.0), Vector3(sx, 5.8, -67.0), wall_dark)  # Lintel over -62..-72 doorway/gate
		_add_arch_wall(Vector3(0.90, 7.0, 8.0), Vector3(sx, 3.5, -76.0), wall_dark)   # -72..-80

	# Mid-Wing Cross Walls (z = -24.0) separating Front Halls from Rear Wings
	# Huge 10.5m interior breach doorways centered at x = +-38.25!
	_add_arch_wall(Vector3(12.3, 7.0, 0.90), Vector3(-49.65, 3.5, -24.0), wall_dark)
	_add_arch_wall(Vector3(12.0, 7.0, 0.90), Vector3(-27.0, 3.5, -24.0), wall_dark)
	_add_arch_wall(Vector3(10.6, 2.4, 0.90), Vector3(-38.25, 5.8, -24.0), wall_dark)
	_add_arch_wall(Vector3(12.0, 7.0, 0.90), Vector3(27.0, 3.5, -24.0), wall_dark)
	_add_arch_wall(Vector3(12.3, 7.0, 0.90), Vector3(49.65, 3.5, -24.0), wall_dark)
	_add_arch_wall(Vector3(10.6, 2.4, 0.90), Vector3(38.25, 5.8, -24.0), wall_dark)

	# Tall 7.2m Enclosed Ceilings over Front Wings (z = +22..-22, flush with Tier 2 slab at z = -22!)
	var wing_ceil_mat := StandardMaterial3D.new()
	wing_ceil_mat.albedo_color = Color(0.055, 0.065, 0.095)
	wing_ceil_mat.metallic = 0.25
	wing_ceil_mat.roughness = 0.72
	for wcx in [-38.25, 38.25]:
		var csb := StaticBody3D.new()
		csb.collision_layer = 1
		csb.position = Vector3(wcx, FLOOR_2_Y - 0.28, 0.0)
		var ccol := CollisionShape3D.new()
		var cbs := BoxShape3D.new()
		cbs.size = Vector3(34.5, 0.56, 44.0)
		ccol.shape = cbs
		csb.add_child(ccol)
		var cmi := MeshInstance3D.new()
		var cbm := BoxMesh.new()
		cbm.size = cbs.size
		cmi.mesh = cbm
		cmi.material_override = wing_ceil_mat
		csb.add_child(cmi)
		add_child(csb)

	# Towering 29m Structural Atrium Columns flanking the 42m Grand Central Void (x = +-21.0)
	for sx in [-21.0, 21.0]:
		for cz in [21.5, 0.0, -24.0, -48.0, -72.0, -96.0]:
			_add_static_box(Vector3(1.85, CEIL_Y, 1.85), Vector3(sx, CEIL_Y * 0.5, cz), dark_pillar)
			for ring_y in [0.25, FLOOR_2_Y + 0.18, FLOOR_3_Y + 0.18, 21.8]:
				_add_static_box(Vector3(2.04, 0.16, 2.04), Vector3(sx, ring_y, cz), accent, Vector3.ZERO, 0.0, accent, 2.1)

	# Central Grand Atrium Reception Monolith (z = +8.0)
	_add_static_box(Vector3(10.0, 1.30, 2.8), Vector3(0.0, 0.65, 8.0), Color(0.055, 0.065, 0.105))
	_add_static_box(Vector3(10.06, 0.07, 0.12), Vector3(0.0, 1.28, 9.42), accent, Vector3.ZERO, 0.0, accent, 1.5)

	# =====================================================================
	# OPEN-AIR RAMPS: TIER 1 (y=0) -> TIER 2 (y=7.2) at x = +-14.5, z = 0.0 -> -22.0
	# Exact Math: dz=22.0m, dy=7.2m -> length=23.15m, pitch=18.12 deg, 25m open headroom!
	# Leaves a massive 22.8m-wide Central Atrium corridor straight between the ramps!
	# =====================================================================
	_add_ramp_with_trim(Vector3(-14.5, 3.42, -11.0), 6.2, 23.2, 18.12)
	_add_ramp_with_trim(Vector3(14.5, 3.42, -11.0), 6.2, 23.2, 18.12)

	# =====================================================================
	# ZONE 6 (TIER 2, y = 7.2, z = -22.0 .. -82.0 — 60m DEEP!):
	# West = Director's Executive Gallery | East = Cyber-Cafeteria & Synth-Espresso Lounge
	# =====================================================================
	# West Tier 2 Slab (x = -55.5..-10.5) — meets West Ramp (x=-14.5) 100% flush!
	_add_tiled_slab(Vector3(45.0, 0.60, 60.0), Vector3(-33.0, FLOOR_2_Y - 0.30, -52.0))
	# East Tier 2 Slab (x = +10.5..+55.5) — meets East Ramp (x=+14.5) 100% flush!
	_add_tiled_slab(Vector3(45.0, 0.60, 60.0), Vector3(33.0, FLOOR_2_Y - 0.30, -52.0))
	# Rear Central Tier 2 Command Bridge (x = -10.5..+10.5, z = -68..-82)
	_add_tiled_slab(Vector3(21.0, 0.60, 14.0), Vector3(0.0, FLOOR_2_Y - 0.30, -75.0))

	# Enclosed Wall Dividers for Tier 2 Director's Suite (West) & Cyber-Cafeteria (East)
	for sx in [-21.0, 21.0]:
		_add_arch_wall(Vector3(0.85, 6.8, 11.0), Vector3(sx, FLOOR_2_Y + 3.4, -27.5), wall_dark) # -22..-33
		_add_arch_wall(Vector3(0.85, 6.8, 12.0), Vector3(sx, FLOOR_2_Y + 3.4, -63.0), wall_dark) # -57..-69

	# =====================================================================
	# PENTHOUSE SKY-CATWALKS (y = 14.4 — MASSIVE 7.2m HEADROOM OVER FLOOR 2!)
	# Extends SOUTH straight from Tier 3 Penthouse (z = -104 -> -30)
	# =====================================================================
	var cat_mat := Color(0.085, 0.10, 0.145)
	_add_static_box(Vector3(4.4, 0.28, 74.0), Vector3(-18.5, CATWALK_Y - 0.14, -67.0), cat_mat)
	_add_static_box(Vector3(4.4, 0.28, 74.0), Vector3(18.5, CATWALK_Y - 0.14, -67.0), cat_mat)
	# Cross-Atrium High Sky-Bridge (z = -52.0, y = 14.4)
	_add_static_box(Vector3(33.0, 0.28, 4.4), Vector3(0.0, CATWALK_Y - 0.14, -52.0), cat_mat)
	# Glowing edge neon handrails along Sky-Catwalks
	var rail_led := StandardMaterial3D.new()
	rail_led.albedo_color = sec
	rail_led.emission_enabled = true
	rail_led.emission = sec
	rail_led.emission_energy_multiplier = 1.6
	rail_led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_decor_box(Vector3(33.0, 0.08, 0.10), Vector3(0.0, CATWALK_Y + 1.0, -49.85), rail_led)
	_add_decor_box(Vector3(33.0, 0.08, 0.10), Vector3(0.0, CATWALK_Y + 1.0, -54.15), rail_led)
	for sx in [-16.35, 16.35]:
		_add_decor_box(Vector3(0.10, 0.08, 72.0), Vector3(sx, CATWALK_Y + 1.0, -67.0), rail_led)

	# =====================================================================
	# OPEN-AIR RAMPS: TIER 2 (y=7.2) -> TIER 3 PENTHOUSE (y=14.4)
	# x = +-34.0, z = -82.0 -> -104.0 (dz=22.0m, dy=7.2m -> len=23.2m, pitch=18.12 deg)
	# Completely clear of Sky-Catwalks (x=+-18.5), 14.6m open sky headroom!
	# =====================================================================
	_add_ramp_with_trim(Vector3(-34.0, FLOOR_2_Y + 3.42, -93.0), 6.8, 23.2, 18.12)
	_add_ramp_with_trim(Vector3(34.0, FLOOR_2_Y + 3.42, -93.0), 6.8, 23.2, 18.12)

	# =====================================================================
	# ZONE 7 (TIER 3, y = 14.4, z = -104.0 .. -164.0): MASSIVE 111m x 60m PENTHOUSE ARENA!
	# =====================================================================
	_add_tiled_slab(Vector3(111.0, 0.72, 60.0), Vector3(0.0, FLOOR_3_Y - 0.36, -134.0))
	_add_static_box(Vector3(111.0, 0.24, 0.48), Vector3(0.0, FLOOR_3_Y - 0.08, -104.0), accent, Vector3.ZERO, 0.0, accent, 1.8)

	# Spacious Penthouse Tactical Cover Bays & Flanking Pillars
	for bx in [-24.0, 24.0]:
		_add_arch_wall(Vector3(9.0, 2.8, 0.85), Vector3(bx, FLOOR_3_Y + 1.4, -118.0), wall_dark)
		_add_arch_wall(Vector3(0.85, 5.4, 13.0), Vector3(bx * 1.5, FLOOR_3_Y + 2.7, -134.0), wall_dark)
		_add_server_rack(Vector3(bx * 1.85, FLOOR_3_Y, -138.0), 90.0 if bx < 0 else -90.0)

	# Directional Glowing Floor Wayfinding Chevrons guiding flow naturally across the 214m complex!
	for cz in [32.0, 15.0, -2.0, -34.0]:
		_add_floor_chevron(Vector3(0.0, 0.0, cz), accent, 0.0)
	_add_floor_chevron(Vector3(-14.5, 0.0, 4.5), sec, 0.0)
	_add_floor_chevron(Vector3(14.5, 0.0, 4.5), accent, 0.0)
	_add_floor_chevron(Vector3(-34.0, FLOOR_2_Y, -77.0), sec, 0.0)
	_add_floor_chevron(Vector3(34.0, FLOOR_2_Y, -77.0), accent, 0.0)

	# Crisp Smoked-Glass Holographic Zone Signage across ALL 7 Expanded Zones!
	if sector_num == 1:
		_add_holo_billboard(Vector3(0.0, 8.2, 21.4), Vector2(18.0, 2.8), "B.O.O. ASSET RECOVERY  //  SECTOR 01", accent, 0.0)
		_add_holo_billboard(Vector3(-35.0, 5.6, 21.2), Vector2(9.2, 1.7), "WEST: EXECUTIVE BOARDROOM", sec, 0.0)
		_add_holo_billboard(Vector3(35.0, 5.6, 21.2), Vector2(9.2, 1.7), "EAST: COLD-AISLE DATA CENTER", accent, 0.0)
		_add_holo_billboard(Vector3(-38.25, 5.6, -23.2), Vector2(10.0, 1.7), "CONFISCATION VAULT [RESTRICTED]", Color(1.0, 0.26, 0.22), 0.0)
		_add_holo_billboard(Vector3(38.25, 5.6, -23.2), Vector2(9.6, 1.7), "ARCHIVE & EVIDENCE BAY", accent, 0.0)
		_add_holo_billboard(Vector3(-38.0, FLOOR_2_Y + 5.2, -22.8), Vector2(10.5, 1.8), "DIRECTOR VANCE // EXECUTIVE SUITE", sec, 0.0)
		_add_holo_billboard(Vector3(38.0, FLOOR_2_Y + 5.2, -22.8), Vector2(10.5, 1.8), "SYNTH-ESPRESSO & NOODLE LOUNGE", Color(1.0, 0.72, 0.16), 0.0)
		_add_holo_billboard(Vector3(0.0, FLOOR_3_Y + 8.6, -104.0), Vector2(19.5, 3.0), "LEVEL 03  //  SOUL VAULT & MECH PENTHOUSE", Color(1.0, 0.28, 0.20), 0.0)
	else:
		_add_holo_billboard(Vector3(0.0, 8.2, 21.4), Vector2(18.0, 2.8), "B.O.O. INDUSTRIAL PROCESSING  //  SECTOR 02", accent, 0.0)
		_add_holo_billboard(Vector3(-35.0, 5.6, 21.2), Vector2(9.2, 1.7), "WEST: BANQUET HALL & COLD LOCKER", sec, 0.0)
		_add_holo_billboard(Vector3(35.0, 5.6, 21.2), Vector2(9.2, 1.7), "EAST: FURNACE & REACTOR CORE", accent, 0.0)
		_add_holo_billboard(Vector3(-38.25, 5.6, -23.2), Vector2(10.0, 1.7), "HUMANITY PACKAGING VAULT", Color(1.0, 0.26, 0.22), 0.0)
		_add_holo_billboard(Vector3(38.25, 5.6, -23.2), Vector2(9.6, 1.7), "INDUSTRIAL LAUNDRY & SHIPPING", accent, 0.0)
		_add_holo_billboard(Vector3(-38.0, FLOOR_2_Y + 5.2, -22.8), Vector2(10.5, 1.8), "VIP TASTING LOUNGE", sec, 0.0)
		_add_holo_billboard(Vector3(38.0, FLOOR_2_Y + 5.2, -22.8), Vector2(10.5, 1.8), "MAIN CULINARY GALLEY", Color(1.0, 0.52, 0.10), 0.0)
		_add_holo_billboard(Vector3(0.0, FLOOR_3_Y + 8.6, -104.0), Vector2(19.5, 3.0), "LEVEL 03  //  PYRO MECH PENTHOUSE", Color(1.0, 0.38, 0.10), 0.0)


func _build_lore_rooms_and_world_details() -> void:
	# =====================================================================
	# SPACIOUS WORLD-BUILDING INTERIORS across all 7 Expanded Zones!
	# =====================================================================
	var accent := _accent_col()
	var sec := _secondary_col()
	var dark_metal := Color(0.07, 0.08, 0.12)
	var obsidian_tbl := Color(0.05, 0.06, 0.09)

	# --- ZONE 2: EXECUTIVE BOARDROOM (West Front, x=-55.5..-21.0, z=+22..-24) ---
	# Massive 16m Obsidian Conference Table leaving 15m combat lanes on every side!
	_add_static_box(Vector3(4.4, 0.96, 16.0), Vector3(-38.25, 0.48, -1.0), obsidian_tbl)
	_add_static_box(Vector3(4.5, 0.06, 16.1), Vector3(-38.25, 0.98, -1.0), sec, Vector3.ZERO, 0.0, sec, 1.3)
	_add_holo_billboard(
		Vector3(-54.8, 3.5, -1.0), Vector2(11.0, 3.2),
		"B.O.O. Q4 SEIZURE REPORT\nCOLLATERAL EXTRACTION: +420%\nTARGET: $1,000,000 PER DEBTOR",
		sec, 90.0
	)
	for cz in [-6.5, -2.8, 0.9, 4.6]:
		for cx_side in [-41.6, -34.9]:
			var ch := PropFactory.build_decor_glb("chairDesk.glb", 1.0, 90.0 if cx_side < -38.25 else -90.0)
			if ch != null:
				ch.position = Vector3(cx_side, 0.0, cz)
				add_child(ch)

	# --- ZONE 3: COLD-AISLE SERVER DATA CENTER (East Front, x=+21.0..+55.5, z=+22..-24) ---
	# 3 Widely Spaced Server Rack Rows (10.75m wide Cold Aisles for high-speed combat!)
	for rz in [13.0, 3.5, -6.0, -15.5]:
		_add_server_rack(Vector3(27.5, 0.0, rz), 90.0)
		_add_server_rack(Vector3(38.25, 0.0, rz), -90.0)
		_add_server_rack(Vector3(49.0, 0.0, rz), -90.0)
	for tx in [32.9, 43.6]:
		_add_static_box(Vector3(1.4, 0.18, 38.0), Vector3(tx, 6.2, -1.0), dark_metal)

	# --- ZONE 4: B.O.O. CONFISCATION VAULT & INTERROGATION WING (West Rear, z=-24..-80) ---
	# 3 Illuminated Confiscated Debtor Glass Pods along the West Wall with generous spacing!
	var pod_glass := StandardMaterial3D.new()
	pod_glass.albedo_color = Color(1.0, 0.22, 0.24, 0.18)
	pod_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	pod_glass.roughness = 0.08
	var lore_pods := [
		{"z": -32.0, "txt": "SUBJECT #312 // DEBT: $450K\nSTATUS: ARMS SEIZED", "arm": false, "legs": true},
		{"z": -43.0, "txt": "SUBJECT #388 // DEBT: $820K\nSTATUS: LEGS SEIZED", "arm": true, "legs": false},
		{"z": -54.0, "txt": "SUBJECT #409 [YOU] // $1,000,000\nSTATUS: FULL EXTRACTION", "arm": false, "legs": false},
	]
	for lp in lore_pods:
		var pz: float = float(lp["z"])
		_add_static_box(Vector3(3.4, 0.34, 3.4), Vector3(-51.2, 0.17, pz), dark_metal)
		_add_static_box(Vector3(3.4, 0.26, 3.4), Vector3(-51.2, 4.15, pz), dark_metal)
		_add_decor_box(Vector3(3.0, 3.6, 3.0), Vector3(-51.2, 2.15, pz), pod_glass)
		var h_body := PropFactory.build_humanity_hologram(bool(lp["arm"]), bool(lp["legs"]))
		h_body.position = Vector3(-51.2, 0.38, pz)
		h_body.rotation_degrees = Vector3(0, 90, 0)
		add_child(h_body)
		var dlbl := Label3D.new()
		dlbl.text = String(lp["txt"])
		dlbl.font_size = 32
		dlbl.outline_size = 8
		dlbl.modulate = Color(1.0, 0.36, 0.30)
		dlbl.position = Vector3(-49.2, 3.55, pz)
		dlbl.rotation_degrees = Vector3(0, 90, 0)
		add_child(dlbl)

	# Spacious Interrogation Room (West Rear Corner, x=-55.5..-35.0, z=-62..-80)
	_add_arch_wall(Vector3(20.5, 7.0, 0.75), Vector3(-45.25, 3.5, -62.0), Color(0.08, 0.085, 0.11))
	_add_static_box(Vector3(3.2, 0.94, 1.7), Vector3(-45.25, 0.47, -71.0), dark_metal)
	_add_holo_billboard(Vector3(-54.8, 3.4, -71.0), Vector2(7.5, 1.8), "COMPLIANCE INTERROGATION // CELL 04", Color(1.0, 0.24, 0.20), 90.0)
	var int_spot := SpotLight3D.new()
	int_spot.position = Vector3(-45.25, 6.6, -71.0)
	int_spot.rotation_degrees = Vector3(-90, 0, 0)
	int_spot.light_color = Color(0.95, 0.96, 1.0)
	int_spot.light_energy = 8.0
	int_spot.spot_angle = 40.0
	int_spot.spot_range = 10.5
	add_child(int_spot)

	# --- ZONE 5: ARCHIVE & CONFISCATED GOODS BAY (East Rear, z=-24..-80) ---
	for az in [-32.0, -44.0, -56.0, -68.0]:
		var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.9, -90.0)
		if bk != null:
			bk.position = Vector3(51.5, 0.0, az)
			add_child(bk)

	# --- ZONE 6 EAST (TIER 2): CYBER-CAFETERIA & SYNTH-ESPRESSO BAR ---
	_add_static_box(Vector3(2.8, 1.15, 34.0), Vector3(51.2, FLOOR_2_Y + 0.575, -52.0), Color(0.09, 0.10, 0.14))
	_add_static_box(Vector3(2.9, 0.07, 34.1), Vector3(51.2, FLOOR_2_Y + 1.17, -52.0), Color(1.0, 0.72, 0.16), Vector3.ZERO, 0.0, Color(1.0, 0.72, 0.16), 1.4)
	for kz in [-36.0, -42.0, -48.0, -54.0, -60.0, -66.0]:
		var cab := PropFactory.build_decor_glb("kitchenCabinetDrawer.glb", 1.18, -90.0)
		if cab != null:
			cab.position = Vector3(52.0, FLOOR_2_Y, kz)
			add_child(cab)
		if sector_num == 2:
			var hood := PropFactory.build_decor_glb("hoodLarge.glb", 1.22, -90.0)
			if hood != null:
				hood.position = Vector3(52.0, FLOOR_2_Y + 3.2, kz)
				add_child(hood)
	# Spacious Cafeteria Dining Island Tables (lots of combat room around them!)
	for tz in [-36.0, -52.0, -68.0]:
		_add_static_box(Vector3(3.8, 0.90, 2.2), Vector3(36.0, FLOOR_2_Y + 0.45, tz), obsidian_tbl)

	# --- ZONE 6 WEST (TIER 2): DIRECTOR'S EXECUTIVE SUITE ---
	_add_static_box(Vector3(6.2, 1.0, 2.8), Vector3(-41.0, FLOOR_2_Y + 0.50, -52.0), obsidian_tbl)
	_add_static_box(Vector3(6.3, 0.07, 2.88), Vector3(-41.0, FLOOR_2_Y + 1.02, -52.0), sec, Vector3.ZERO, 0.0, sec, 1.5)
	_add_holo_billboard(
		Vector3(-54.8, FLOOR_2_Y + 3.6, -52.0), Vector2(11.5, 3.0),
		"DIRECTOR VANCE // B.O.O. BOARD\n\"PEOPLE ARE ASSETS. ASSETS CAN BE SEIZED.\"",
		accent, 90.0
	)


func _spawn_interactive_hazards() -> void:
	var accent := _accent_col()

	# 3 Interactive Laser Security Gates (Checkpoint West/East + Confiscation Vault Exit!)
	MapHazards.spawn_laser_gate(self, Vector3(-35.0, 0.0, 22.0), 7.6, 4.4, 0.0)
	MapHazards.spawn_laser_gate(self, Vector3(35.0, 0.0, 22.0), 7.6, 4.4, 0.0)
	MapHazards.spawn_laser_gate(self, Vector3(-21.0, 0.0, -67.0), 9.2, 4.4, 90.0)

	# 8 Interactive Explosive Overclocked Server Cores (Chain-Reaction Plasma Meltdowns across big rooms!)
	MapHazards.spawn_explosive_core(self, Vector3(32.8, 0.0, 8.5), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(43.6, 0.0, -6.0), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(32.8, 0.0, -18.5), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(-34.0, 0.0, -44.0), Color(1.0, 0.28, 0.14))
	MapHazards.spawn_explosive_core(self, Vector3(37.0, 0.0, -52.0), Color(1.0, 0.36, 0.10))
	MapHazards.spawn_explosive_core(self, Vector3(36.0, FLOOR_2_Y, -44.0), Color(1.0, 0.42, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(-23.0, FLOOR_3_Y, -130.0), Color(1.0, 0.26, 0.12))
	MapHazards.spawn_explosive_core(self, Vector3(23.0, FLOOR_3_Y, -130.0), Color(1.0, 0.26, 0.12))

	# 4 Interactive Hanging Chandelier Traps (Boardroom, Grand Atrium, Mid Atrium & Penthouse Boss!)
	MapHazards.spawn_chandelier_trap(self, Vector3(-38.25, FLOOR_2_Y - 0.5, -1.0), 0.0, accent)
	MapHazards.spawn_chandelier_trap(self, Vector3(0.0, 18.5, -12.0), 0.0, _secondary_col())
	MapHazards.spawn_chandelier_trap(self, Vector3(0.0, 19.0, -46.0), 0.0, accent)
	MapHazards.spawn_chandelier_trap(self, Vector3(0.0, 26.2, -126.0), FLOOR_3_Y, Color(1.0, 0.72, 0.18))

	# 8 Interactive Kinetic Air Jump-Vents (ALL verified 100% OPEN SKY above, v_y=22.8 clears 7.2m tiers cleanly!)
	# Front Atrium F1 -> F2 Rapid Breach Vents
	MapHazards.spawn_jump_vent(self, Vector3(-8.5, 0.0, -14.0), Vector3(-3.0, 22.8, -7.5), "VENT -> FLOOR 2")
	MapHazards.spawn_jump_vent(self, Vector3(8.5, 0.0, -14.0), Vector3(3.0, 22.8, -7.5), "VENT -> FLOOR 2")
	# Rear Atrium F1 -> F2 Flanking Vents (centered between Glass Skybridges at z=-36 and z=-56!)
	MapHazards.spawn_jump_vent(self, Vector3(-8.5, 0.0, -46.0), Vector3(-5.2, 22.8, 0.0), "VENT -> FLOOR 2")
	MapHazards.spawn_jump_vent(self, Vector3(8.5, 0.0, -46.0), Vector3(5.2, 22.8, 0.0), "VENT -> FLOOR 2")
	# Floor 2 -> Floor 3 Sky-Catwalks (Launches straight onto the y=14.4 Penthouse Overlook Catwalks!)
	MapHazards.spawn_jump_vent(self, Vector3(-26.5, FLOOR_2_Y, -34.0), Vector3(5.5, 22.8, -1.5), "VENT -> SKY CATWALK")
	MapHazards.spawn_jump_vent(self, Vector3(26.5, FLOOR_2_Y, -34.0), Vector3(-5.5, 22.8, -1.5), "VENT -> SKY CATWALK")
	# Penthouse Boss Arena Air-Slam & Shockwave-Dodge Vents!
	MapHazards.spawn_jump_vent(self, Vector3(-36.0, FLOOR_3_Y, -126.0), Vector3(7.5, 20.5, 0.0), "AIR SLAM VENT")
	MapHazards.spawn_jump_vent(self, Vector3(36.0, FLOOR_3_Y, -126.0), Vector3(-7.5, 20.5, 0.0), "AIR SLAM VENT")

	# 2 Dynamic Security Lockdown Encounters in spacious arenas!
	MapHazards.spawn_lockdown_zone(self, Vector3(-38.0, 3.5, -44.0), Vector3(30.0, 6.8, 34.0), "CONFISCATION VAULT", [
		{"type": "striker", "pos": Vector3(-28.0, 0.2, -32.0)},
		{"type": "riot", "pos": Vector3(-32.0, 0.2, -56.0)},
	])
	MapHazards.spawn_lockdown_zone(self, Vector3(38.0, FLOOR_2_Y + 3.5, -52.0), Vector3(30.0, 6.8, 42.0), "UPPER CAFETERIA", [
		{"type": "striker", "pos": Vector3(29.0, FLOOR_2_Y + 0.2, -68.0)},
		{"type": "striker", "pos": Vector3(44.0, FLOOR_2_Y + 0.2, -34.0)},
	])


func _build_lighting_godrays_and_atmosphere() -> void:
	var accent := _accent_col()
	var secondary := _secondary_col()

	if GameManager.graphics_quality >= 1:
		var probe := ReflectionProbe.new()
		probe.size = Vector3(120.0, 34.0, 224.0)
		probe.position = Vector3(0.0, 14.0, -57.0)
		probe.intensity = 1.05
		probe.enable_shadows = false
		add_child(probe)

	# Volumetric Fresnel God-Ray Spotlights slicing down through the 29m Grand Atrium & Penthouse!
	_add_godray_shaft(Vector3(0.0, 27.2, 36.0), 26.0, 7.6, Color(0.75, 0.94, 1.0))
	_add_godray_shaft(Vector3(0.0, 27.6, -4.0), 26.5, 9.2, accent)
	_add_godray_shaft(Vector3(0.0, 27.6, -54.0), 26.5, 9.5, secondary)
	_add_godray_shaft(Vector3(-37.0, 27.0, -52.0), 19.0, 7.2, secondary)
	_add_godray_shaft(Vector3(37.0, 27.0, -52.0), 19.0, 7.2, Color(1.0, 0.72, 0.28))
	_add_godray_shaft(Vector3(0.0, 27.5, -130.0), 13.0, 11.0, Color(1.0, 0.84, 0.42))

	# Distinct Room Mood Lighting scaled to illuminate the massive 34.5m x 56m wings cleanly!
	var light_specs := [
		{"pos": Vector3(0.0, 6.2, 36.0), "col": Color(0.78, 0.92, 1.0), "e": 4.2, "r": 38.0},         # Grand Lobby
		{"pos": Vector3(-38.0, 5.8, -1.0), "col": secondary, "e": 4.6, "r": 36.0},                    # Boardroom
		{"pos": Vector3(38.0, 5.8, -1.0), "col": accent, "e": 4.8, "r": 36.0},                        # Data Center
		{"pos": Vector3(-38.0, 5.8, -46.0), "col": Color(1.0, 0.24, 0.22), "e": 4.5, "r": 38.0},      # Confiscation Vault
		{"pos": Vector3(38.0, 5.8, -50.0), "col": accent, "e": 4.2, "r": 38.0},                       # Archive Bay
		{"pos": Vector3(-38.0, FLOOR_2_Y + 5.8, -52.0), "col": secondary, "e": 4.8, "r": 42.0},       # Director's Suite
		{"pos": Vector3(38.0, FLOOR_2_Y + 5.8, -52.0), "col": Color(1.0, 0.74, 0.36), "e": 4.8, "r": 42.0}, # Cafeteria
		{"pos": Vector3(0.0, FLOOR_3_Y + 8.0, -130.0), "col": Color(1.0, 0.86, 0.55), "e": 5.8, "r": 54.0}, # Penthouse
	]
	for ls in light_specs:
		var ol := OmniLight3D.new()
		ol.position = ls["pos"]
		ol.light_color = ls["col"]
		ol.light_energy = float(ls["e"])
		ol.omni_range = float(ls["r"])
		ol.omni_attenuation = 1.2
		add_child(ol)

	if GameManager.graphics_quality >= 1:
		var dust := GPUParticles3D.new()
		dust.amount = 220
		dust.lifetime = 7.0
		dust.preprocess = 3.0
		dust.position = Vector3(0.0, 14.0, -57.0)
		var pmat := ParticleProcessMaterial.new()
		pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
		pmat.emission_box_extents = Vector3(50.0, 13.0, 96.0)
		pmat.direction = Vector3(0.0, -1.0, 0.0)
		pmat.spread = 35.0
		pmat.gravity = Vector3(0.0, -0.18, 0.0)
		pmat.initial_velocity_min = 0.25
		pmat.initial_velocity_max = 0.85
		dust.process_material = pmat
		var qm := QuadMesh.new()
		qm.size = Vector2(0.11, 0.11)
		var dmat := StandardMaterial3D.new()
		dmat.albedo_color = Color(accent.r, accent.g, accent.b, 0.48)
		dmat.emission_enabled = true
		dmat.emission = accent
		dmat.emission_energy_multiplier = 2.2
		dmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		dmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		dmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		qm.material = dmat
		dust.draw_pass_1 = qm
		add_child(dust)

	# Glass Balcony Safety Railings — CLEANLY SPLIT AROUND ALL 4 RAMPS + 2 SKY-CATWALKS!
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
		# Tier 2 front edge (z=-22.1): leaves x=+-14.5 (width 6.8m) WIDE OPEN for Tier 1->2 ramps!
		{"pos": Vector3(-36.85, FLOOR_2_Y + 0.55, -22.1), "size": Vector3(37.3, 1.0, 0.08)},
		{"pos": Vector3(36.85, FLOOR_2_Y + 0.55, -22.1), "size": Vector3(37.3, 1.0, 0.08)},
		# Tier 3 front edge (z=-104.1): leaves x=+-34.0 (ramps) AND x=+-18.5 (Sky-Catwalks) WIDE OPEN!
		{"pos": Vector3(0.0, FLOOR_3_Y + 0.55, -104.1), "size": Vector3(31.6, 1.0, 0.08)},
		{"pos": Vector3(-25.6, FLOOR_3_Y + 0.55, -104.1), "size": Vector3(8.8, 1.0, 0.08)},
		{"pos": Vector3(25.6, FLOOR_3_Y + 0.55, -104.1), "size": Vector3(8.8, 1.0, 0.08)},
		{"pos": Vector3(-46.75, FLOOR_3_Y + 0.55, -104.1), "size": Vector3(17.5, 1.0, 0.08)},
		{"pos": Vector3(46.75, FLOOR_3_Y + 0.55, -104.1), "size": Vector3(17.5, 1.0, 0.08)},
	]:
		var rp: Vector3 = rail_spec["pos"]
		var rs: Vector3 = rail_spec["size"]
		_add_decor_box(rs, rp, rail_glass)
		_add_decor_box(Vector3(rs.x, 0.08, 0.12), rp + Vector3(0, 0.52, 0), rail_top)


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
		for i in range(28):
			var bx: float = side * rng.randf_range(76.0, 165.0)
			var bz: float = rng.randf_range(-210.0, 85.0)
			var bw: float = rng.randf_range(14.0, 30.0)
			var bd: float = rng.randf_range(14.0, 30.0)
			var bh: float = rng.randf_range(85.0, 210.0)
			var bmat := ShaderMaterial.new()
			bmat.shader = _facade_shader
			bmat.set_shader_parameter("base_color", bldg_cols[i % bldg_cols.size()])
			bmat.set_shader_parameter("seed_offset", float(i) * 3.17 + side * 7.0)
			_add_decor_box(Vector3(bw, bh, bd), Vector3(bx, bh * 0.5 - 48.0, bz), bmat)
			_add_decor_box(Vector3(0.55, 8.5, 0.55), Vector3(bx, bh - 44.0, bz), beacon_col)


func _build_glass_partitions() -> void:
	var accent := _accent_col()
	var glass_specs := [
		# Lobby Entrance Breach Doors (z = +22.0)
		{"pos": Vector3(0.0, 2.4, 22.0), "size": Vector3(15.8, 4.8, 0.18), "rot": Vector3.ZERO},
		# Security Booth Glass Window
		{"pos": Vector3(-13.5, 2.45, 27.7), "size": Vector3(5.2, 2.5, 0.14), "rot": Vector3.ZERO},
		# Boardroom Panoramic Glass Wall facing Atrium (x = -21.0) + Rear Doorway to Confiscation Vault (z = -24.0)
		{"pos": Vector3(-21.0, 2.6, -1.0), "size": Vector3(0.18, 5.2, 25.8), "rot": Vector3.ZERO},
		{"pos": Vector3(-38.25, 2.3, -24.0), "size": Vector3(10.3, 4.6, 0.18), "rot": Vector3.ZERO},
		# Data Center Glass Wall facing Atrium (x = +21.0) + Rear Doorway to Archive Bay (z = -24.0)
		{"pos": Vector3(21.0, 2.6, -1.0), "size": Vector3(0.18, 5.2, 25.8), "rot": Vector3.ZERO},
		{"pos": Vector3(38.25, 2.3, -24.0), "size": Vector3(10.3, 4.6, 0.18), "rot": Vector3.ZERO},
		# Interrogation Room One-Way Observation Glass (x = -35.0, z = -71.0)
		{"pos": Vector3(-35.0, 2.6, -71.0), "size": Vector3(0.18, 5.2, 17.6), "rot": Vector3.ZERO},
		# Confiscation Vault & Archive Atrium Glass Windows
		{"pos": Vector3(-21.0, 2.6, -44.0), "size": Vector3(0.18, 5.2, 11.8), "rot": Vector3.ZERO},
		{"pos": Vector3(21.0, 2.6, -44.0), "size": Vector3(0.18, 5.2, 11.8), "rot": Vector3.ZERO},
		# Tier 2 Breakable Glass Skybridges over the 29m Atrium Void!
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.14, -36.0), "size": Vector3(21.0, 0.22, 6.4), "rot": Vector3.ZERO},
		{"pos": Vector3(0.0, FLOOR_2_Y - 0.14, -56.0), "size": Vector3(21.0, 0.22, 6.4), "rot": Vector3.ZERO},
		# Tier 2 Director's Suite & Cyber-Cafeteria Atrium Glass Walls
		{"pos": Vector3(-21.0, FLOOR_2_Y + 2.5, -45.0), "size": Vector3(0.18, 5.0, 23.8), "rot": Vector3.ZERO},
		{"pos": Vector3(21.0, FLOOR_2_Y + 2.5, -45.0), "size": Vector3(0.18, 5.0, 23.8), "rot": Vector3.ZERO},
		# Tier 3 Penthouse Arena Front Glass Wall (z = -108.0)
		{"pos": Vector3(0.0, FLOOR_3_Y + 2.5, -108.0), "size": Vector3(32.0, 5.0, 0.18), "rot": Vector3.ZERO},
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
	# Tactically spaced workstations with generous room to dash, fly & flank around every desk!
	var desk_positions := [
		Vector3(-8.5, 0.0, 14.5),
		Vector3(8.5, 0.0, 14.5),
		Vector3(-8.5, 0.0, -30.0),
		Vector3(8.5, 0.0, -30.0),
		Vector3(36.0, 0.0, -36.0),
		Vector3(36.0, 0.0, -64.0),
		Vector3(-38.0, FLOOR_2_Y, -34.0),
		Vector3(-38.0, FLOOR_2_Y, -68.0),
		Vector3(-34.0, FLOOR_3_Y, -118.0),
		Vector3(34.0, FLOOR_3_Y, -118.0),
	]
	for d_pos in desk_positions:
		var glb_file := "desk.glb" if sector_num == 1 else "kitchenCabinet.glb"
		var d_vis := PropFactory.build_decor_glb(glb_file, 0.96, 0.0)
		if d_vis != null:
			d_vis.position = d_pos
			d_vis.scale = Vector3(1.65, 1.0, 1.42)
			add_child(d_vis)
		var col_b := StaticBody3D.new()
		col_b.collision_layer = 1
		col_b.position = d_pos + Vector3(0, 0.45, 0)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(2.55, 0.9, 1.38)
		cs.shape = bs
		col_b.add_child(cs)
		add_child(col_b)
		_spawn_clutter("monitor" if sector_num == 1 else "coffee", d_pos + Vector3(-0.6, 0.95, 0.0), randf_range(-15, 15))
		_spawn_clutter("paper_stack", d_pos + Vector3(0.5, 0.95, 0.14), randf_range(0, 360))

	# Paper stacks along the giant Boardroom Conference Table
	for bz in [-6.5, -1.0, 4.5]:
		_spawn_clutter("paper_stack", Vector3(-38.25, 1.0, bz), randf_range(0, 360))

	for sx in [-51.0, 51.0]:
		var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.8, 90.0 if sx < 0 else -90.0)
		if bk != null:
			bk.position = Vector3(sx, 0.0, 39.0)
			add_child(bk)

	for p_pos in [
		Vector3(-12.5, 0.0, 31.0), Vector3(12.5, 0.0, 31.0),
		Vector3(-26.0, FLOOR_2_Y, -25.0), Vector3(26.0, FLOOR_2_Y, -25.0),
		Vector3(-16.0, FLOOR_3_Y, -146.0), Vector3(16.0, FLOOR_3_Y, -146.0),
	]:
		_spawn_clutter("plant", p_pos)


func _spawn_lobby_terminal_and_debt_holo() -> void:
	market_terminal = BlackMarketTerminal.new()
	market_terminal.position = Vector3(-11.0, 0.0, 38.0)
	market_terminal.rotation_degrees = Vector3(0, 32.0, 0)
	add_child(market_terminal)

	var holo_hub := Node3D.new()
	holo_hub.position = Vector3(11.0, 0.0, 38.0)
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
	debt_lbl.font_size = 36
	debt_lbl.outline_size = 9
	debt_lbl.modulate = Color(1.0, 0.28, 0.22)
	debt_lbl.position = Vector3(0, 2.65, 0)
	holo_hub.add_child(debt_lbl)


func _spawn_prop(p_type: String, pos: Vector3) -> void:
	var p := PropItem.new()
	p.prop_type = p_type
	p.position = pos
	add_child(p)


func _spawn_props() -> void:
	# Generous tactical prop & Forbidden Combo placement across all 7 spacious zones!
	# Strictly clear of Tier 1->2 ramps (x=+-14.5, z=0..-22) & Tier 2->3 ramps (x=+-34, z=-82..-104)!
	if sector_num == 1:
		# Zone 1: Grand Intake Lobby Starter Breach Set
		_spawn_prop("chair", Vector3(-2.5, 0.6, 35.0))
		_spawn_prop("extinguisher", Vector3(2.5, 0.6, 34.0))
		_spawn_prop("laptop", Vector3(6.2, 0.5, 36.0))
		_spawn_prop("crate", Vector3(-6.2, 0.5, 36.0))
		_spawn_prop("tv", Vector3(-24.0, 0.6, 28.0))
		_spawn_prop("water_cooler", Vector3(24.0, 0.9, 28.0))

		# Central Grand Atrium (42m wide!)
		_spawn_prop("chair", Vector3(-5.0, 0.6, 13.0))
		_spawn_prop("extinguisher", Vector3(5.0, 0.6, 13.0))
		_spawn_prop("radio", Vector3(0.0, 1.72, 8.0))
		_spawn_prop("coffee_machine", Vector3(8.5, 1.4, 14.5))
		_spawn_prop("microwave", Vector3(-5.0, 0.6, -24.0))
		_spawn_prop("metal_bin", Vector3(5.0, 0.6, -24.0))
		_spawn_prop("speaker", Vector3(0.0, 0.6, -40.0))
		_spawn_prop("sofa", Vector3(-4.5, 0.6, -58.0))
		_spawn_prop("floor_lamp", Vector3(4.5, 0.9, -58.0))

		# Zone 2: Spacious Executive Boardroom (West Front)
		_spawn_prop("chair", Vector3(-28.0, 0.6, 10.0))
		_spawn_prop("extinguisher", Vector3(-28.0, 0.6, 5.0))
		_spawn_prop("tv", Vector3(-48.0, 0.6, 10.0))
		_spawn_prop("water_cooler", Vector3(-48.0, 0.9, -12.0))
		_spawn_prop("toaster", Vector3(-28.0, 0.6, -13.0))
		_spawn_prop("laptop", Vector3(-38.25, 1.45, 2.5))
		_spawn_prop("sofa", Vector3(-49.0, 0.6, -1.0))

		# Zone 3: Spacious Cold-Aisle Data Center (East Front)
		_spawn_prop("microwave", Vector3(32.5, 0.6, 15.0))
		_spawn_prop("metal_bin", Vector3(43.5, 0.6, 15.0))
		_spawn_prop("speaker", Vector3(32.5, 0.6, -2.0))
		_spawn_prop("floor_lamp", Vector3(43.5, 0.9, -14.0))
		_spawn_prop("extinguisher", Vector3(25.0, 0.6, -14.0))
		_spawn_prop("tv", Vector3(44.0, 0.6, 5.0))

		# Zone 4 & 5: Confiscation Vault (West Rear) & Archive Logistics Bay (East Rear)
		_spawn_prop("sofa", Vector3(-35.0, 0.6, -34.0))
		_spawn_prop("tv", Vector3(-35.0, 0.6, -46.0))
		_spawn_prop("water_cooler", Vector3(-28.0, 0.9, -46.0))
		_spawn_prop("floor_lamp", Vector3(-42.0, 0.9, -70.0))
		_spawn_prop("microwave", Vector3(-28.0, 0.6, -56.0))
		_spawn_prop("crate", Vector3(32.0, 0.5, -36.0))
		_spawn_prop("chair", Vector3(42.0, 0.6, -44.0))
		_spawn_prop("extinguisher", Vector3(42.0, 0.6, -58.0))
		_spawn_prop("metal_bin", Vector3(32.0, 0.6, -68.0))

		# Zone 6: Tier 2 Director's Suite, Cyber-Cafeteria, Skybridges & High Sky-Catwalks
		_spawn_prop("ceiling_fan", Vector3(0.0, FLOOR_2_Y + 0.5, -36.0))
		_spawn_prop("toaster", Vector3(0.0, FLOOR_2_Y + 0.6, -56.0))
		_spawn_prop("coffee_machine", Vector3(0.0, FLOOR_2_Y + 0.5, -75.0))
		_spawn_prop("sofa", Vector3(-46.0, FLOOR_2_Y + 0.6, -36.0))
		_spawn_prop("tv", Vector3(-46.0, FLOOR_2_Y + 0.6, -62.0))
		_spawn_prop("water_cooler", Vector3(-31.0, FLOOR_2_Y + 0.9, -62.0))
		_spawn_prop("floor_lamp", Vector3(-29.0, FLOOR_2_Y + 0.9, -44.0))
		_spawn_prop("extinguisher", Vector3(-29.0, FLOOR_2_Y + 0.6, -48.0))
		_spawn_prop("microwave", Vector3(47.0, FLOOR_2_Y + 1.55, -38.0))
		_spawn_prop("metal_bin", Vector3(42.0, FLOOR_2_Y + 0.6, -42.0))
		_spawn_prop("speaker", Vector3(42.0, FLOOR_2_Y + 0.6, -52.0))
		_spawn_prop("toaster", Vector3(47.0, FLOOR_2_Y + 1.55, -60.0))
		_spawn_prop("water_cooler", Vector3(42.0, FLOOR_2_Y + 0.9, -64.0))
		_spawn_prop("laptop", Vector3(0.0, CATWALK_Y + 0.45, -52.0))
		_spawn_prop("radio", Vector3(-18.5, CATWALK_Y + 0.5, -74.0))
		_spawn_prop("extinguisher", Vector3(18.5, CATWALK_Y + 0.6, -74.0))

		# Zone 7: Tier 3 Grand 111m x 60m Penthouse Boss Arena
		_spawn_prop("chair", Vector3(-7.0, FLOOR_3_Y + 0.6, -106.5))
		_spawn_prop("extinguisher", Vector3(7.0, FLOOR_3_Y + 0.6, -106.5))
		_spawn_prop("radio", Vector3(0.0, FLOOR_3_Y + 0.5, -106.5))
		_spawn_prop("microwave", Vector3(-15.0, FLOOR_3_Y + 0.6, -120.0))
		_spawn_prop("metal_bin", Vector3(-10.0, FLOOR_3_Y + 0.6, -123.0))
		_spawn_prop("speaker", Vector3(-20.0, FLOOR_3_Y + 0.6, -126.0))
		_spawn_prop("tv", Vector3(15.0, FLOOR_3_Y + 0.6, -120.0))
		_spawn_prop("water_cooler", Vector3(10.0, FLOOR_3_Y + 0.9, -123.0))
		_spawn_prop("toaster", Vector3(20.0, FLOOR_3_Y + 0.6, -126.0))
		_spawn_prop("sofa", Vector3(-42.0, FLOOR_3_Y + 0.6, -134.0))
		_spawn_prop("floor_lamp", Vector3(42.0, FLOOR_3_Y + 0.9, -134.0))
		_spawn_prop("tv", Vector3(-14.0, FLOOR_3_Y + 0.6, -140.0))
		_spawn_prop("water_cooler", Vector3(14.0, FLOOR_3_Y + 0.9, -140.0))
	else:
		# === SECTOR 2: INDUSTRIAL CULINARY & PROCESSING COMPLEX ===
		_spawn_prop("blender", Vector3(-2.5, 0.6, 35.0))
		_spawn_prop("metal_bin", Vector3(2.5, 0.6, 34.0))
		_spawn_prop("gas_canister", Vector3(-6.2, 0.6, 36.0))
		_spawn_prop("toaster", Vector3(6.2, 0.6, 36.0))
		_spawn_prop("deep_fryer", Vector3(-24.0, 0.6, 28.0))
		_spawn_prop("water_cooler", Vector3(24.0, 0.9, 28.0))

		# Grand Atrium
		_spawn_prop("deep_fryer", Vector3(-5.0, 0.6, -24.0))
		_spawn_prop("water_cooler", Vector3(5.0, 0.9, -24.0))
		_spawn_prop("radio", Vector3(0.0, 1.72, 8.0))
		_spawn_prop("coffee_machine", Vector3(-8.5, 1.4, 14.5))
		_spawn_prop("gas_canister", Vector3(-5.0, 0.6, -54.0))
		_spawn_prop("toaster", Vector3(5.0, 0.6, -54.0))

		# West Banquet & Cold Locker + Packaging Vault
		_spawn_prop("washer", Vector3(-28.0, 0.6, 10.0))
		_spawn_prop("metal_bin", Vector3(-28.0, 0.6, 4.0))
		_spawn_prop("gas_canister", Vector3(-48.0, 0.6, 9.0))
		_spawn_prop("toaster", Vector3(-48.0, 0.6, -12.0))
		_spawn_prop("deep_fryer", Vector3(-35.0, 0.6, -34.0))
		_spawn_prop("water_cooler", Vector3(-35.0, 0.9, -44.0))
		_spawn_prop("blender", Vector3(-28.0, 0.6, -54.0))

		# East Furnace Core & Industrial Laundry
		_spawn_prop("deep_fryer", Vector3(32.5, 0.6, 15.0))
		_spawn_prop("water_cooler", Vector3(43.5, 0.9, 15.0))
		_spawn_prop("blender", Vector3(32.5, 0.6, -3.0))
		_spawn_prop("metal_bin", Vector3(43.5, 0.6, -15.0))
		_spawn_prop("washer", Vector3(36.0, 0.6, -38.0))
		_spawn_prop("gas_canister", Vector3(42.0, 0.6, -56.0))

		# Tier 2 Galley, Tasting Lounge & High Sky-Catwalks
		_spawn_prop("ceiling_fan", Vector3(0.0, FLOOR_2_Y + 0.5, -36.0))
		_spawn_prop("washer", Vector3(-44.0, FLOOR_2_Y + 0.6, -38.0))
		_spawn_prop("metal_bin", Vector3(-38.0, FLOOR_2_Y + 0.6, -42.0))
		_spawn_prop("speaker", Vector3(-30.0, FLOOR_2_Y + 0.6, -60.0))
		_spawn_prop("microwave", Vector3(-30.0, FLOOR_2_Y + 0.6, -66.0))
		_spawn_prop("deep_fryer", Vector3(47.0, FLOOR_2_Y + 1.55, -38.0))
		_spawn_prop("water_cooler", Vector3(42.0, FLOOR_2_Y + 0.9, -44.0))
		_spawn_prop("gas_canister", Vector3(42.0, FLOOR_2_Y + 0.6, -54.0))
		_spawn_prop("toaster", Vector3(47.0, FLOOR_2_Y + 1.55, -62.0))
		_spawn_prop("blender", Vector3(0.0, FLOOR_2_Y + 0.6, -75.0))
		_spawn_prop("gas_canister", Vector3(0.0, CATWALK_Y + 0.5, -52.0))
		_spawn_prop("tv", Vector3(-18.5, CATWALK_Y + 0.6, -74.0))

		# Tier 3 Grand Pyro Penthouse Arena
		_spawn_prop("deep_fryer", Vector3(-9.5, FLOOR_3_Y + 0.6, -106.5))
		_spawn_prop("water_cooler", Vector3(-5.0, FLOOR_3_Y + 0.9, -106.5))
		_spawn_prop("gas_canister", Vector3(5.0, FLOOR_3_Y + 0.6, -106.5))
		_spawn_prop("toaster", Vector3(9.5, FLOOR_3_Y + 0.6, -106.5))
		_spawn_prop("blender", Vector3(-16.0, FLOOR_3_Y + 0.6, -122.0))
		_spawn_prop("metal_bin", Vector3(-11.0, FLOOR_3_Y + 0.6, -125.0))
		_spawn_prop("washer", Vector3(-32.0, FLOOR_3_Y + 0.6, -134.0))
		_spawn_prop("microwave", Vector3(16.0, FLOOR_3_Y + 0.6, -122.0))
		_spawn_prop("speaker", Vector3(21.0, FLOOR_3_Y + 0.6, -125.0))
		_spawn_prop("extinguisher", Vector3(0.0, FLOOR_3_Y + 0.6, -106.5))
		_spawn_prop("gas_canister", Vector3(32.0, FLOOR_3_Y + 0.6, -134.0))

	if GameManager.get_mutator_id() == "volatile_warehouse":
		for vp in [
			Vector3(-9.0, 0.6, 4.0), Vector3(9.0, 0.6, 4.0),
			Vector3(-34.0, FLOOR_2_Y + 0.6, -52.0), Vector3(34.0, FLOOR_2_Y + 0.6, -52.0),
			Vector3(-10.0, FLOOR_3_Y + 0.6, -128.0), Vector3(10.0, FLOOR_3_Y + 0.6, -128.0),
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
	var jx := func() -> float: return randf_range(-2.0, 2.0) if GameManager.onboarding_completed else 0.0

	# TIER 1 (9 Tactical Units spaced cleanly across the 112m x 102m Ground Floor!)
	_spawn_hunter("striker", Vector3(-5.0 + jx.call(), 0.1, 14.0))         # Atrium Front West Striker
	_spawn_hunter("striker", Vector3(5.5 + jx.call(), 0.1, 9.0))           # Atrium Front East Striker
	_spawn_hunter("riot", Vector3(0.0 + jx.call(), 0.1, -32.0))            # Rear Atrium Riot Vanguard
	_spawn_hunter("riot", Vector3(-38.25 + jx.call(), 0.1, 5.0))           # Boardroom Riot Shield (under chandelier!)
	_spawn_hunter("striker", Vector3(-30.0 + jx.call(), 0.1, -13.0))       # Boardroom Rear Flanker
	_spawn_hunter("riot", Vector3(38.0 + jx.call(), 0.1, -4.0))            # Data Center Riot Shield (near Volatile Cores!)
	_spawn_hunter("striker", Vector3(45.0 + jx.call(), 0.1, 11.0))         # Data Center Cold-Aisle Striker
	_spawn_hunter("sniper", Vector3(-38.0 + jx.call(), 0.1, -46.0))        # Confiscation Vault Sniper
	_spawn_hunter("striker", Vector3(38.0 + jx.call(), 0.1, -50.0))        # Archive Logistics Striker

	# TIER 2 + HIGH SKY-CATWALKS (8-9 Units: Executive Suite, Cafeteria, Skybridges & Sky-Catwalks!)
	_spawn_hunter("riot", Vector3(-38.0 + jx.call(), FLOOR_2_Y + 0.1, -40.0))     # Director's Suite Riot Enforcer
	_spawn_hunter("striker", Vector3(-32.0 + jx.call(), FLOOR_2_Y + 0.1, -64.0))  # Director's Suite Pursuer
	_spawn_hunter("riot", Vector3(38.0 + jx.call(), FLOOR_2_Y + 0.1, -44.0))      # Cyber-Cafeteria Riot Enforcer
	_spawn_hunter("striker", Vector3(42.0 + jx.call(), FLOOR_2_Y + 0.1, -66.0))   # Cyber-Cafeteria Flanker
	_spawn_hunter("sniper", Vector3(0.0 + jx.call(), FLOOR_2_Y + 0.1, -74.0))     # Rear Command Bridge Sniper
	_spawn_hunter("sniper", Vector3(-18.5, CATWALK_Y + 0.2, -52.0))               # West Sky-Catwalk Overwatch Sniper
	_spawn_hunter("sniper", Vector3(18.5, CATWALK_Y + 0.2, -52.0))                # East Sky-Catwalk Overwatch Sniper
	_spawn_hunter("striker", Vector3(0.0, CATWALK_Y + 0.2, -52.0))                # High Sky-Bridge Striker Patrol
	if GameManager.get_mutator_id() == "vip_golden":
		_spawn_hunter("striker", Vector3(0.0, FLOOR_2_Y + 0.1, -36.0), true)

	# TIER 3 GRAND PENTHOUSE (5 Units: Riot Guard + Flanking Striker + 2 Wing Snipers + 2-PHASE BOSS MECH!)
	_spawn_hunter("sniper", Vector3(-28.0 + jx.call(), FLOOR_3_Y + 0.1, -134.0))
	_spawn_hunter("sniper", Vector3(28.0 + jx.call(), FLOOR_3_Y + 0.1, -134.0))
	_spawn_hunter("riot", Vector3(0.0, FLOOR_3_Y + 0.1, -114.0))
	_spawn_hunter("striker", Vector3(-16.0 + jx.call(), FLOOR_3_Y + 0.1, -124.0))
	var boss_type := "boss_shield" if sector_num == 1 else "boss_pyro"
	_spawn_hunter(boss_type, Vector3(0.0, FLOOR_3_Y + 0.1, -128.0))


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
	soul_vault.position = Vector3(0.0, FLOOR_3_Y, -146.0)
	add_child(soul_vault)

	elevator_portal = ElevatorPortal.new()
	elevator_portal.position = Vector3(0.0, FLOOR_3_Y, -160.5)
	add_child(elevator_portal)
