class_name PropFactory
extends RefCounted

static var _outline_shader: Shader = null
static var _cel_rim_shader: Shader = null
static var _scene_cache: Dictionary = {}

const PROP_GLBS: Dictionary = {
	"chair": {"path": "res://assets/models/chairDesk.glb", "height": 1.08, "rot_y": 180.0},
	"microwave": {"path": "res://assets/models/kitchenMicrowave.glb", "height": 0.62, "rot_y": 180.0},
	"toaster": {"path": "res://assets/models/toaster.glb", "height": 0.48, "rot_y": 0.0},
	"metal_bin": {"path": "res://assets/models/trashcan.glb", "height": 0.84, "rot_y": 0.0},
	"water_cooler": {"path": "res://assets/models/kitchenFridgeLarge.glb", "height": 1.48, "rot_y": 180.0},
	"deep_fryer": {"path": "res://assets/models/kitchenStoveElectric.glb", "height": 0.96, "rot_y": 180.0},
	"blender": {"path": "res://assets/models/kitchenBlender.glb", "height": 0.64, "rot_y": 180.0},
}


static func _get_outline_material(width: float = 0.022, color: Color = Color(0.03, 0.04, 0.06, 1.0)) -> ShaderMaterial:
	if _outline_shader == null:
		_outline_shader = load("res://shaders/outline.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = _outline_shader
	mat.set_shader_parameter("outline_width", width)
	mat.set_shader_parameter("outline_color", color)
	return mat


static func make_toon_material(
	albedo: Color,
	metallic: float = 0.10,
	roughness: float = 0.36,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	outline_width: float = 0.022,
	rim_color: Color = Color(0.25, 0.94, 1.0),
	rim_strength: float = 0.65
) -> Material:
	if _cel_rim_shader == null:
		_cel_rim_shader = load("res://shaders/cel_rim.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = _cel_rim_shader
	mat.set_shader_parameter("albedo_color", albedo)
	mat.set_shader_parameter("rim_color", rim_color)
	mat.set_shader_parameter("rim_strength", rim_strength)
	mat.set_shader_parameter("rim_power", 3.0)
	mat.set_shader_parameter("emission_color", emission)
	mat.set_shader_parameter("emission_strength", emission_energy)
	mat.set_shader_parameter("metallic_val", metallic)
	mat.set_shader_parameter("roughness_val", roughness)
	if outline_width > 0.0:
		mat.next_pass = _get_outline_material(outline_width)
	return mat


static func _load_packed(path: String) -> PackedScene:
	if not _scene_cache.has(path):
		if ResourceLoader.exists(path):
			_scene_cache[path] = load(path)
		else:
			_scene_cache[path] = null
	return _scene_cache[path] as PackedScene


static func clear_cache() -> void:
	_scene_cache.clear()
	_outline_shader = null
	_cel_rim_shader = null


static func _calc_mesh_aabb(node: Node) -> AABB:
	var result := AABB()
	var first := true
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh != null:
			var mi := cur as MeshInstance3D
			var b: AABB = mi.mesh.get_aabb()
			if first:
				result = b
				first = false
			else:
				result = result.merge(b)
		for ch in cur.get_children():
			stack.append(ch)
	return result


static func instantiate_glb_fitted(path: String, target_height: float, center_y: bool = true, rot_y_deg: float = 0.0, tint_glow: Color = Color.BLACK) -> Node3D:
	var ps := _load_packed(path)
	if ps == null:
		return null
	var wrapper := Node3D.new()
	var inst := ps.instantiate() as Node3D
	if inst == null:
		return null

	var aabb := _calc_mesh_aabb(inst)
	var h := maxf(aabb.size.y, 0.05)
	var s := target_height / h
	var center := aabb.position + aabb.size * 0.5
	var y_off := -center.y if center_y else -aabb.position.y

	var inner := Node3D.new()
	inner.rotation_degrees = Vector3(0.0, rot_y_deg, 0.0)
	inst.scale = Vector3.ONE * s
	inst.position = Vector3(-center.x * s, y_off * s, -center.z * s)
	inner.add_child(inst)
	wrapper.add_child(inner)

	if tint_glow != Color.BLACK:
		_apply_subtle_glow(inst, tint_glow)
	return wrapper


static func _apply_subtle_glow(node: Node, glow_col: Color) -> void:
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D and cur.mesh != null:
			var mi := cur as MeshInstance3D
			for surf in range(mi.mesh.get_surface_count()):
				var m: Material = mi.get_active_material(surf)
				if m is StandardMaterial3D:
					var dup := m.duplicate() as StandardMaterial3D
					dup.emission_enabled = true
					dup.emission = glow_col
					dup.emission_energy_multiplier = 0.32
					dup.roughness = minf(dup.roughness, 0.45)
					mi.set_surface_override_material(surf, dup)
		for ch in cur.get_children():
			stack.append(ch)


static func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _add_cyl(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 16
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


static func _add_sphere(parent: Node3D, radius: float, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


static func build_prop_visual(prop_type: String) -> Node3D:
	var root := Node3D.new()
	root.name = "Visual_" + prop_type
	var pdata := ComboSystem.get_prop(prop_type)
	var accent: Color = pdata["color"]

	# Use real sculpted CC0 Kenney GLB models for furniture & kitchen props!
	if PROP_GLBS.has(prop_type):
		var cfg: Dictionary = PROP_GLBS[prop_type]
		var glb := instantiate_glb_fitted(String(cfg["path"]), float(cfg["height"]), true, float(cfg["rot_y"]), accent)
		if glb != null:
			root.add_child(glb)
			# Add iconic subtle neon base-glow accent for instant visibility in Neon-Noir lighting!
			if prop_type == "deep_fryer":
				var oil_mat := make_toon_material(Color(1.0, 0.55, 0.08), 0.1, 0.2, Color(1.0, 0.45, 0.05), 2.4, 0.0)
				_add_box(root, Vector3(0.62, 0.06, 0.52), Vector3(0, 0.48, 0), oil_mat)
			elif prop_type == "water_cooler":
				var cool_mat := make_toon_material(Color(0.14, 0.90, 1.0), 0.2, 0.1, Color(0.14, 0.90, 1.0), 2.2, 0.0)
				_add_box(root, Vector3(0.55, 0.12, 0.08), Vector3(0, 0.25, -0.34), cool_mat)
			return root

	# Stylized high-detail canisters for Fire Extinguisher & Gas Bomb
	var dark_mat := make_toon_material(Color(0.10, 0.12, 0.16), 0.35, 0.35, Color.BLACK, 0.0, 0.018)
	var chrome_mat := make_toon_material(Color(0.88, 0.92, 0.98), 0.82, 0.16, Color.BLACK, 0.0, 0.018)

	if prop_type == "extinguisher":
		var red := make_toon_material(Color(0.98, 0.10, 0.14), 0.35, 0.24, Color(0.98, 0.10, 0.12), 0.45, 0.022, Color(1.0, 0.5, 0.3), 1.0)
		var label := make_toon_material(Color(0.98, 0.98, 1.0), 0.0, 0.4, Color.WHITE, 0.25, 0.0)
		var band := make_toon_material(Color(1.0, 0.85, 0.1), 0.0, 0.35, Color(1.0, 0.82, 0.05), 0.6, 0.0)
		_add_cyl(root, 0.22, 0.82, Vector3(0, 0, 0), red)
		_add_sphere(root, 0.22, Vector3(0, 0.39, 0), red)
		_add_cyl(root, 0.226, 0.24, Vector3(0, 0.05, 0), label)
		_add_cyl(root, 0.228, 0.06, Vector3(0, 0.23, 0), band)
		_add_cyl(root, 0.06, 0.18, Vector3(0, 0.58, 0), chrome_mat)
		_add_box(root, Vector3(0.28, 0.05, 0.06), Vector3(0.14, 0.68, 0), dark_mat, Vector3(0, 0, -22))
		_add_cyl(root, 0.05, 0.42, Vector3(-0.24, 0.28, -0.05), dark_mat, Vector3(0, 0, 26))
		_add_cyl(root, 0.10, 0.18, Vector3(-0.34, 0.08, -0.08), dark_mat, Vector3(0, 0, 26))
	elif prop_type == "gas_canister":
		var orange := make_toon_material(Color(1.0, 0.32, 0.05), 0.35, 0.25, Color(1.0, 0.28, 0.04), 0.75, 0.024, Color(1.0, 0.75, 0.2), 1.2)
		var hazard := make_toon_material(Color(1.0, 0.88, 0.10), 0.1, 0.3, Color(1.0, 0.85, 0.10), 1.0, 0.0)
		_add_cyl(root, 0.29, 0.92, Vector3(0, 0, 0), orange)
		_add_sphere(root, 0.29, Vector3(0, 0.44, 0), orange)
		_add_cyl(root, 0.30, 0.12, Vector3(0, 0.16, 0), hazard)
		_add_cyl(root, 0.30, 0.08, Vector3(0, -0.18, 0), dark_mat)
		_add_cyl(root, 0.08, 0.20, Vector3(0, 0.68, 0), chrome_mat)
		_add_cyl(root, 0.16, 0.05, Vector3(0, 0.78, 0), dark_mat)
	else:
		_add_box(root, Vector3(0.7, 0.7, 0.7), Vector3.ZERO, make_toon_material(accent))

	return root


static func build_decor_glb(glb_name: String, target_height: float, rot_y_deg: float = 0.0) -> Node3D:
	var path := "res://assets/models/" + glb_name
	return instantiate_glb_fitted(path, target_height, false, rot_y_deg)


static func build_ghost_orb() -> Node3D:
	var root := Node3D.new()
	var core := make_toon_material(Color(0.12, 0.96, 1.0), 0.0, 0.1, Color(0.12, 0.96, 1.0), 3.0, 0.028, Color(0.8, 1.0, 1.0), 1.6)
	_add_sphere(root, 0.34, Vector3.ZERO, core)
	var eye_mat := make_toon_material(Color(0.03, 0.03, 0.05), 0.0, 0.2, Color.BLACK, 0.0, 0.0, Color.BLACK, 0.0)
	_add_sphere(root, 0.075, Vector3(-0.12, 0.06, -0.29), eye_mat)
	_add_sphere(root, 0.075, Vector3(0.12, 0.06, -0.29), eye_mat)
	return root


static func build_spectral_hand() -> Node3D:
	var root := Node3D.new()
	var glow := make_toon_material(Color(0.22, 0.96, 1.0), 0.15, 0.16, Color(0.16, 0.90, 1.0), 2.8, 0.02, Color(1.0, 0.92, 0.35), 1.4)
	var core_gold := make_toon_material(Color(1.0, 0.88, 0.22), 0.2, 0.2, Color(1.0, 0.82, 0.12), 2.6, 0.015)

	_add_cyl(root, 0.11, 0.24, Vector3(0, -0.26, 0), glow)
	_add_box(root, Vector3(0.34, 0.34, 0.11), Vector3(0, 0.0, 0), glow)
	_add_sphere(root, 0.09, Vector3(0, 0.0, -0.05), core_gold)

	for fs in [{"x": -0.13, "h": 0.28, "y": 0.28}, {"x": -0.045, "h": 0.34, "y": 0.31}, {"x": 0.045, "h": 0.31, "y": 0.295}, {"x": 0.13, "h": 0.24, "y": 0.26}]:
		_add_box(root, Vector3(0.068, float(fs["h"]), 0.072), Vector3(float(fs["x"]), float(fs["y"]), 0.0), glow)
	_add_box(root, Vector3(0.075, 0.22, 0.075), Vector3(-0.22, 0.03, -0.02), glow, Vector3(0, 0, 38))
	return root


static func build_spectral_legs() -> Node3D:
	var root := Node3D.new()
	var glow := make_toon_material(Color(0.22, 0.96, 1.0), 0.15, 0.16, Color(0.16, 0.90, 1.0), 2.8, 0.02, Color(1.0, 0.92, 0.35), 1.4)
	var boot := make_toon_material(Color(1.0, 0.86, 0.16), 0.2, 0.2, Color(1.0, 0.82, 0.12), 2.4, 0.018)
	# Pelvis + twin athletic glowing legs with energy boots!
	_add_box(root, Vector3(0.46, 0.16, 0.22), Vector3(0, 0.36, 0), glow)
	for sx in [-0.15, 0.15]:
		_add_cyl(root, 0.085, 0.62, Vector3(sx, 0.02, 0), glow)
		_add_box(root, Vector3(0.18, 0.14, 0.30), Vector3(sx, -0.32, -0.06), boot)
	return root


static func build_hunter_visual(hunter_type: String) -> Node3D:
	# REAL Sculpted Rigged & Animated CC0 Kenney 3D Characters + Sci-Fi Blasters!
	var root := Node3D.new()
	root.name = "HunterVisual_" + hunter_type

	var char_path := "res://assets/models/characters/character-male-a.glb"
	var blaster_path := "res://assets/models/blasters/blaster-e.glb"
	var char_scale := 2.75
	var glow_tint := Color(1.0, 0.45, 0.10)

	match hunter_type:
		"sweeper":
			char_path = "res://assets/models/characters/character-male-a.glb"
			blaster_path = "res://assets/models/blasters/blaster-e.glb"
			char_scale = 2.75
			glow_tint = Color(1.0, 0.45, 0.08)
		"sniper":
			char_path = "res://assets/models/characters/character-female-a.glb"
			blaster_path = "res://assets/models/blasters/blaster-h.glb"
			char_scale = 2.70
			glow_tint = Color(1.0, 0.12, 0.28)
		"boss_shield":
			char_path = "res://assets/models/characters/character-male-d.glb"
			blaster_path = "res://assets/models/blasters/blaster-m.glb"
			char_scale = 3.75 # Towering 2.5m Boss!
			glow_tint = Color(1.0, 0.55, 0.05)
		"boss_pyro":
			char_path = "res://assets/models/characters/character-male-f.glb"
			blaster_path = "res://assets/models/blasters/blaster-m.glb"
			char_scale = 3.85 # Towering 2.6m Pyro Chef Boss!
			glow_tint = Color(1.0, 0.24, 0.04)

	var ps := _load_packed(char_path)
	if ps != null:
		var ch := ps.instantiate() as Node3D
		ch.name = "CharacterRig"
		ch.scale = Vector3.ONE * char_scale
		ch.rotation_degrees = Vector3(0.0, 180.0, 0.0) # Face -Z (forward)!
		root.add_child(ch)

		# Glowing Agency Visor Halo & Neon Blaster Weapon!
		var visor_mat := make_toon_material(glow_tint, 0.1, 0.1, glow_tint, 3.2, 0.0)
		var is_boss := hunter_type.begins_with("boss")
		var head_y := 2.38 if is_boss else 1.72
		var weap_y := 1.48 if is_boss else 1.06
		var weap_x := 0.58 if is_boss else 0.42

		_add_box(root, Vector3(0.46 if is_boss else 0.34, 0.12, 0.16), Vector3(0.0, head_y, -0.34 if is_boss else -0.24), visor_mat)

		var bps := _load_packed(blaster_path)
		if bps != null:
			var bl := bps.instantiate() as Node3D
			bl.scale = Vector3.ONE * (1.25 if is_boss else 0.92)
			bl.position = Vector3(weap_x, weap_y, -0.45)
			bl.rotation_degrees = Vector3(0.0, 180.0, 0.0)
			root.add_child(bl)

		# Boss-specific signature visual hardware!
		if hunter_type == "boss_shield":
			var shield := MeshInstance3D.new()
			shield.name = "UVShieldMesh"
			var sm := BoxMesh.new()
			sm.size = Vector3(2.4, 2.5, 0.14)
			shield.mesh = sm
			var sh_mat := StandardMaterial3D.new()
			sh_mat.albedo_color = Color(1.0, 0.42, 0.06, 0.42)
			sh_mat.emission_enabled = true
			sh_mat.emission = Color(1.0, 0.40, 0.04)
			sh_mat.emission_energy_multiplier = 2.6
			sh_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			sh_mat.roughness = 0.08
			shield.material_override = sh_mat
			shield.position = Vector3(0.0, 1.35, -1.15)
			root.add_child(shield)
		elif hunter_type == "boss_pyro":
			var tank_mat := make_toon_material(Color(1.0, 0.22, 0.04), 0.3, 0.25, Color(1.0, 0.28, 0.05), 2.4, 0.025)
			_add_cyl(root, 0.38, 1.25, Vector3(0.0, 1.55, 0.58), tank_mat)

	return root
