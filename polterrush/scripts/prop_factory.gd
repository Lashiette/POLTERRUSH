class_name PropFactory
extends RefCounted

static var _outline_shader: Shader = null
static var _cel_rim_shader: Shader = null
static var _holo_shader: Shader = null
static var _scene_cache: Dictionary = {}

const PROP_GLBS: Dictionary = {
	"chair": {"path": "res://assets/models/chairDesk.glb", "height": 1.08, "rot_y": 180.0},
	"microwave": {"path": "res://assets/models/kitchenMicrowave.glb", "height": 0.62, "rot_y": 180.0},
	"toaster": {"path": "res://assets/models/toaster.glb", "height": 0.48, "rot_y": 0.0},
	"metal_bin": {"path": "res://assets/models/trashcan.glb", "height": 0.84, "rot_y": 0.0},
	"water_cooler": {"path": "res://assets/models/kitchenFridgeLarge.glb", "height": 1.48, "rot_y": 180.0},
	"tv": {"path": "res://assets/models/televisionModern.glb", "height": 0.88, "rot_y": 180.0},
	"laptop": {"path": "res://assets/models/laptop.glb", "height": 0.42, "rot_y": 180.0},
	"sofa": {"path": "res://assets/models/loungeSofa.glb", "height": 0.98, "rot_y": 180.0},
	"speaker": {"path": "res://assets/models/speaker.glb", "height": 1.05, "rot_y": 180.0},
	"floor_lamp": {"path": "res://assets/models/lampRoundFloor.glb", "height": 1.55, "rot_y": 0.0},
	"ceiling_fan": {"path": "res://assets/models/ceilingFan.glb", "height": 0.45, "rot_y": 0.0},
	"coffee_machine": {"path": "res://assets/models/kitchenCoffeeMachine.glb", "height": 0.56, "rot_y": 180.0},
	"radio": {"path": "res://assets/models/radio.glb", "height": 0.48, "rot_y": 180.0},
	"deep_fryer": {"path": "res://assets/models/kitchenStoveElectric.glb", "height": 0.96, "rot_y": 180.0},
	"blender": {"path": "res://assets/models/kitchenBlender.glb", "height": 0.64, "rot_y": 180.0},
	"washer": {"path": "res://assets/models/washer.glb", "height": 1.05, "rot_y": 180.0},
	"crate": {"path": "res://assets/models/cardboardBoxClosed.glb", "height": 0.72, "rot_y": 0.0},
}


static func _get_outline_material(width: float = 0.020, color: Color = Color(0.03, 0.04, 0.06, 1.0)) -> ShaderMaterial:
	if _outline_shader == null:
		_outline_shader = load("res://shaders/outline.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = _outline_shader
	mat.set_shader_parameter("outline_width", width)
	mat.set_shader_parameter("outline_color", color)
	return mat


static func make_hologram_material(col: Color, opacity: float = 0.78) -> ShaderMaterial:
	if _holo_shader == null:
		_holo_shader = load("res://shaders/hologram.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = _holo_shader
	mat.set_shader_parameter("holo_color", col)
	mat.set_shader_parameter("opacity", opacity)
	return mat


static func make_toon_material(
	albedo: Color,
	metallic: float = 0.12,
	roughness: float = 0.34,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	outline_width: float = 0.020,
	rim_color: Color = Color(0.22, 0.92, 1.0),
	rim_strength: float = 0.62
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
	_holo_shader = null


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
					dup.emission_energy_multiplier = 0.24
					dup.roughness = minf(dup.roughness, 0.42)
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

	if PROP_GLBS.has(prop_type):
		var cfg: Dictionary = PROP_GLBS[prop_type]
		var glb := instantiate_glb_fitted(String(cfg["path"]), float(cfg["height"]), true, float(cfg["rot_y"]), accent)
		if glb != null:
			root.add_child(glb)
			if prop_type == "deep_fryer":
				var oil_mat := make_toon_material(Color(1.0, 0.55, 0.08), 0.1, 0.2, Color(1.0, 0.45, 0.05), 2.4, 0.0)
				_add_box(root, Vector3(0.62, 0.06, 0.52), Vector3(0, 0.48, 0), oil_mat)
			elif prop_type == "water_cooler":
				var cool_mat := make_toon_material(Color(0.14, 0.90, 1.0), 0.2, 0.1, Color(0.14, 0.90, 1.0), 2.0, 0.0)
				_add_box(root, Vector3(0.55, 0.12, 0.08), Vector3(0, 0.25, -0.34), cool_mat)
			return root

	var dark_mat := make_toon_material(Color(0.10, 0.12, 0.16), 0.35, 0.35, Color.BLACK, 0.0, 0.018)
	var chrome_mat := make_toon_material(Color(0.88, 0.92, 0.98), 0.82, 0.16, Color.BLACK, 0.0, 0.018)

	if prop_type == "extinguisher":
		var red := make_toon_material(Color(0.98, 0.10, 0.14), 0.35, 0.24, Color(0.98, 0.10, 0.12), 0.40, 0.020, Color(1.0, 0.5, 0.3), 1.0)
		var label := make_toon_material(Color(0.98, 0.98, 1.0), 0.0, 0.4, Color.WHITE, 0.20, 0.0)
		var band := make_toon_material(Color(1.0, 0.85, 0.1), 0.0, 0.35, Color(1.0, 0.82, 0.05), 0.5, 0.0)
		_add_cyl(root, 0.22, 0.82, Vector3(0, 0, 0), red)
		_add_sphere(root, 0.22, Vector3(0, 0.39, 0), red)
		_add_cyl(root, 0.226, 0.24, Vector3(0, 0.05, 0), label)
		_add_cyl(root, 0.228, 0.06, Vector3(0, 0.23, 0), band)
		_add_cyl(root, 0.06, 0.18, Vector3(0, 0.58, 0), chrome_mat)
		_add_box(root, Vector3(0.28, 0.05, 0.06), Vector3(0.14, 0.68, 0), dark_mat, Vector3(0, 0, -22))
		_add_cyl(root, 0.05, 0.42, Vector3(-0.24, 0.28, -0.05), dark_mat, Vector3(0, 0, 26))
		_add_cyl(root, 0.10, 0.18, Vector3(-0.34, 0.08, -0.08), dark_mat, Vector3(0, 0, 26))
	elif prop_type == "gas_canister":
		var orange := make_toon_material(Color(1.0, 0.32, 0.05), 0.35, 0.25, Color(1.0, 0.28, 0.04), 0.65, 0.022, Color(1.0, 0.75, 0.2), 1.2)
		var hazard := make_toon_material(Color(1.0, 0.88, 0.10), 0.1, 0.3, Color(1.0, 0.85, 0.10), 0.9, 0.0)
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
	return instantiate_glb_fitted("res://assets/models/" + glb_name, target_height, false, rot_y_deg)


static func build_ghost_orb() -> Node3D:
	# Sleek crystalline Poltergeist Energy Core (NO goofy emoji eyes!)
	var root := Node3D.new()
	var core_mat := make_hologram_material(Color(0.14, 0.96, 1.0), 0.95)
	_add_sphere(root, 0.28, Vector3.ZERO, core_mat)
	var ring_mat := make_toon_material(Color(0.14, 0.96, 1.0), 0.2, 0.1, Color(0.14, 0.96, 1.0), 3.2, 0.0)
	for rot in [Vector3(45, 0, 20), Vector3(-45, 30, 0)]:
		var mi := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.38
		tm.outer_radius = 0.42
		mi.mesh = tm
		mi.material_override = ring_mat
		mi.rotation_degrees = rot
		root.add_child(mi)
	return root


static func _get_relative_basis(node: Node3D, ancestor: Node) -> Basis:
	var b := Basis.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			b = (cur as Node3D).transform.basis * b
		cur = cur.get_parent()
	return b.orthonormalized()


static func pose_human_skeleton(root_node: Node, style: String = "relaxed") -> void:
	# Eliminates Suit.glb's static T-pose using exact relative-basis + child-bone vector alignment!
	# Works identically before AND after entering the SceneTree (even on Blender Z-up armatures)!
	var skel: Skeleton3D = null
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is Skeleton3D:
			skel = c as Skeleton3D
			break
		for ch in c.get_children():
			stack.append(ch)
	if skel == null:
		return

	skel.reset_bone_poses()
	var skel_inv := _get_relative_basis(skel, root_node).inverse()

	# Directions in root_node Y-up space (+Y=Up, -Y=Down, +Z=Front, +X=Left, -X=Right)
	if style == "shocked":
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.32, -0.58, 0.74))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.18,  0.32, 0.93))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.32, -0.58, 0.74))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.18,  0.32, 0.93))
	elif style == "tired_desk":
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.16, -0.94, 0.28))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.06, -0.48, 0.86))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.16, -0.94, 0.28))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.06, -0.48, 0.86))
	else:
		# Clean heroic relaxed standing pose (arms resting naturally down along sides!)
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.16, -0.98, 0.04))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.08, -0.96, 0.24))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.16, -0.98, 0.04))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.08, -0.96, 0.24))


static func animate_human_pose(root_node: Node, style: String, t: float, head_yaw_deg: float = 0.0) -> void:
	# Real-time procedural human acting on Suit.glb (typing, head turn, shocked recoil, soul extraction)!
	var skel: Skeleton3D = null
	var stack: Array[Node] = [root_node]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is Skeleton3D:
			skel = c as Skeleton3D
			break
		for ch in c.get_children():
			stack.append(ch)
	if skel == null:
		return

	skel.reset_bone_poses()
	var skel_inv := _get_relative_basis(skel, root_node).inverse()
	var breath := sin(t * 2.6) * 0.035

	# Clean horizontal head look / turn around Head bone's local spine axis (+Y)!
	var head_idx := skel.find_bone("Head")
	if head_idx >= 0 and absf(head_yaw_deg) > 0.5:
		var rest_q := skel.get_bone_rest(head_idx).basis.get_rotation_quaternion()
		var q_turn := Quaternion(Vector3.UP, deg_to_rad(head_yaw_deg))
		skel.set_bone_pose_rotation(head_idx, (rest_q * q_turn).normalized())
		skel.force_update_all_bone_transforms()

	if style == "typing":
		# Active rhythmic keyboard typing + breathing!
		var tl := sin(t * 11.0) * 0.14
		var tr := sin(t * 11.0 + PI) * 0.14
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.18, -0.84 + breath, 0.48))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(-0.14, -0.18 + tl, 0.96))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.18, -0.84 + breath, 0.48))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(0.14, -0.18 + tr, 0.96))
	elif style == "alert_stand":
		# Tense standing disbelief looking at the red debt terminal
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.22, -0.92 + breath, 0.25))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.12, -0.58 + breath, 0.78))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.20, -0.96 + breath, 0.12))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.12, -0.88, 0.42))
	elif style == "shocked_recoil":
		# Hands thrown up defensively trembling in front of breaching B.O.O. robots!
		var trem := sin(t * 20.0) * 0.05
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.36, -0.45 + trem, 0.80))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.18,  0.52 - trem, 0.82))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.36, -0.45 - trem, 0.80))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.18,  0.52 + trem, 0.82))
	elif style == "soul_ripped":
		# Suspended mid-air as the B.O.O. extraction beam tears his soul out of his chest!
		var pulse := sin(t * 16.0) * 0.08
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.76, -0.48 + pulse, -0.35))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.84, -0.35, -0.42))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.76, -0.48 - pulse, -0.35))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.84, -0.35, -0.42))
	else:
		_aim_bone_dir(skel, "UpperArm.L", "LowerArm.L", skel_inv * Vector3(0.16, -0.98, 0.04))
		_aim_bone_dir(skel, "LowerArm.L", "Hand.L",     skel_inv * Vector3(0.08, -0.96, 0.24))
		_aim_bone_dir(skel, "UpperArm.R", "LowerArm.R", skel_inv * Vector3(-0.16, -0.98, 0.04))
		_aim_bone_dir(skel, "LowerArm.R", "Hand.R",     skel_inv * Vector3(-0.08, -0.96, 0.24))


static func _aim_bone_dir(skel: Skeleton3D, bone_name: String, child_name: String, target_skel_dir: Vector3) -> void:
	var idx := skel.find_bone(bone_name)
	var cidx := skel.find_bone(child_name)
	if idx < 0 or cidx < 0:
		return
	var parent_idx := skel.get_bone_parent(idx)
	var parent_g_rot := Quaternion.IDENTITY
	if parent_idx >= 0:
		parent_g_rot = skel.get_bone_global_pose(parent_idx).basis.orthonormalized().get_rotation_quaternion()
	var cur_g_pose := skel.get_bone_global_pose(idx)
	var child_g_pose := skel.get_bone_global_pose(cidx)
	var cur_dir := (child_g_pose.origin - cur_g_pose.origin).normalized()
	if cur_dir.length_squared() < 0.0001:
		return
	var want_dir := target_skel_dir.normalized()
	var delta := Quaternion(cur_dir, want_dir)
	var cur_g_rot := cur_g_pose.basis.orthonormalized().get_rotation_quaternion()
	var desired_g_rot := delta * cur_g_rot
	var local_q := parent_g_rot.inverse() * desired_g_rot
	skel.set_bone_pose_rotation(idx, local_q.normalized())
	skel.force_update_all_bone_transforms()


static func build_humanity_hologram(has_arm: bool, has_legs: bool) -> Node3D:
	# REAL 1.85m Adult Humanoid Silhouette (Quaternius Suit.glb) in Natural Relaxed Standing Pose!
	var root := Node3D.new()
	var ps := _load_packed("res://assets/models/robots/Suit.glb")
	if ps == null:
		return build_ghost_orb()

	var inst := ps.instantiate() as Node3D
	root.add_child(inst)
	# Apply pose once inst + all Skeleton3D children are fully ready in SceneTree!
	inst.ready.connect(func() -> void:
		pose_human_skeleton(inst, "relaxed")
	, CONNECT_ONE_SHOT)
	pose_human_skeleton(inst, "relaxed")

	var mat_missing := make_hologram_material(Color(1.0, 0.16, 0.22), 0.36)
	var mat_claimed := make_hologram_material(Color(0.14, 0.96, 1.0), 0.95)

	var stack: Array[Node] = [inst]
	while not stack.is_empty():
		var cur: Node = stack.pop_back()
		if cur is MeshInstance3D:
			var mi := cur as MeshInstance3D
			var n := mi.name.to_lower()
			var unlocked := false
			if has_arm and n.contains("body"):
				unlocked = true
			if has_legs and (n.contains("leg") or n.contains("feet")):
				unlocked = true
			mi.material_override = mat_claimed if unlocked else mat_missing
		for ch in cur.get_children():
			stack.append(ch)
	return root


static func build_spectral_hand() -> Node3D:
	# Sleek Articulated Cyber-Spectral Left Forearm & Casting Hand (Dishonored / Ghostrunner style!)
	var root := Node3D.new()
	var glow := make_hologram_material(Color(0.14, 0.96, 1.0), 0.78)
	var cuff_mat := make_toon_material(Color(0.08, 0.10, 0.15), 0.75, 0.22, Color(0.14, 0.96, 1.0), 0.65, 0.0)
	var core_gold := make_toon_material(Color(1.0, 0.86, 0.20), 0.25, 0.18, Color(1.0, 0.80, 0.12), 2.4, 0.0)

	# Sleek tapered spectral forearm extending off-screen bottom-left
	_add_cyl(root, 0.072, 0.42, Vector3(0.0, -0.34, 0.06), glow, Vector3(14, 0, 0))
	# Tech energy wrist cuff + pulsing golden conduit strip
	_add_cyl(root, 0.092, 0.075, Vector3(0.0, -0.17, 0.02), cuff_mat, Vector3(8, 0, 0))
	_add_box(root, Vector3(0.04, 0.055, 0.19), Vector3(0.0, -0.17, 0.02), core_gold, Vector3(8, 0, 0))

	# Sculpted palm (sleeker, slightly curved inward toward crosshair)
	_add_box(root, Vector3(0.24, 0.26, 0.075), Vector3(0.0, 0.0, 0.0), glow, Vector3(-6, 0, 0))
	# Telekinetic golden palm core jewel
	_add_sphere(root, 0.052, Vector3(0.0, 0.01, -0.042), core_gold)

	# 4 Articulated 2-segment naturally curved fingers!
	var fingers := [
		{"x": -0.095, "len1": 0.14, "len2": 0.11, "splay": 7.0, "curl": 18.0},
		{"x": -0.032, "len1": 0.17, "len2": 0.13, "splay": 2.0, "curl": 14.0},
		{"x":  0.032, "len1": 0.16, "len2": 0.12, "splay": -2.0, "curl": 16.0},
		{"x":  0.092, "len1": 0.13, "len2": 0.10, "splay": -7.0, "curl": 22.0},
	]
	for f in fingers:
		var fx: float = float(f["x"])
		var l1: float = float(f["len1"])
		var l2: float = float(f["len2"])
		var sp: float = float(f["splay"])
		var cr: float = float(f["curl"])
		_add_box(root, Vector3(0.046, l1, 0.048), Vector3(fx, 0.13 + l1 * 0.45, -0.015), glow, Vector3(cr, 0.0, sp))
		_add_box(root, Vector3(0.038, l2, 0.040), Vector3(fx * 1.03, 0.13 + l1 + l2 * 0.36, -0.055), glow, Vector3(cr + 22.0, 0.0, sp))

	# Natural opposed right-side thumb (for Left Hand!) curving toward palm center
	_add_box(root, Vector3(0.052, 0.14, 0.052), Vector3(0.145, 0.01, -0.035), glow, Vector3(14.0, -18.0, -34.0))
	_add_box(root, Vector3(0.042, 0.11, 0.042), Vector3(0.195, 0.10, -0.068), glow, Vector3(24.0, -24.0, -18.0))
	return root


static func build_spectral_legs() -> Node3D:
	var root := Node3D.new()
	var glow := make_hologram_material(Color(0.16, 0.96, 1.0), 0.95)
	var boot := make_toon_material(Color(1.0, 0.86, 0.16), 0.2, 0.2, Color(1.0, 0.82, 0.12), 2.6, 0.0)
	_add_box(root, Vector3(0.46, 0.16, 0.22), Vector3(0, 0.36, 0), glow)
	for sx in [-0.15, 0.15]:
		_add_cyl(root, 0.085, 0.62, Vector3(sx, 0.02, 0), glow)
		_add_box(root, Vector3(0.18, 0.14, 0.30), Vector3(sx, -0.32, -0.06), boot)
	return root


static func build_hijack_gun_viewmodel() -> Node3D:
	# First-Person Armored Cyberpunk Robot Right Forearm + Heavy Plasma Blaster + Muzzle Flash!
	var root := Node3D.new()
	var dark_armor := make_toon_material(Color(0.11, 0.13, 0.18), 0.72, 0.24, Color.BLACK, 0.0, 0.012)
	var steel := make_toon_material(Color(0.28, 0.32, 0.40), 0.85, 0.20, Color.BLACK, 0.0, 0.010)
	var crimson_coil := make_toon_material(Color(1.0, 0.18, 0.14), 0.2, 0.15, Color(1.0, 0.22, 0.14), 3.6, 0.0)

	# Armored robot forearm mounting sleeve
	_add_box(root, Vector3(0.18, 0.18, 0.56), Vector3(0.02, -0.09, 0.36), dark_armor)
	_add_box(root, Vector3(0.21, 0.06, 0.32), Vector3(0.02, 0.02, 0.30), steel)
	_add_box(root, Vector3(0.04, 0.04, 0.40), Vector3(-0.08, -0.04, 0.28), crimson_coil)

	var ps := _load_packed("res://assets/models/blasters/blaster-m.glb")
	if ps != null:
		var bl := ps.instantiate() as Node3D
		bl.scale = Vector3.ONE * 1.38
		bl.position = Vector3(0.0, 0.02, -0.10)
		bl.rotation_degrees = Vector3(0, 180, 0)
		root.add_child(bl)
	else:
		_add_box(root, Vector3(0.16, 0.20, 0.68), Vector3(0, 0.02, -0.18), steel)

	# Glowing plasma energy rail along top of barrel
	_add_box(root, Vector3(0.055, 0.032, 0.44), Vector3(0.0, 0.13, -0.22), crimson_coil)

	# Muzzle Flash node (toggled on every plasma shot!)
	var mf := Node3D.new()
	mf.name = "MuzzleFlash"
	mf.position = Vector3(0.0, 0.04, -0.62)
	mf.visible = false
	var mf_mat := StandardMaterial3D.new()
	mf_mat.albedo_color = Color(1.0, 0.85, 0.45, 0.92)
	mf_mat.emission_enabled = true
	mf_mat.emission = Color(1.0, 0.36, 0.12)
	mf_mat.emission_energy_multiplier = 6.5
	mf_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mf_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_box(mf, Vector3(0.32, 0.05, 0.05), Vector3.ZERO, mf_mat, Vector3(0, 0, 25))
	_add_box(mf, Vector3(0.05, 0.32, 0.05), Vector3.ZERO, mf_mat, Vector3(0, 0, 25))
	_add_sphere(mf, 0.09, Vector3.ZERO, mf_mat)
	var ml := OmniLight3D.new()
	ml.light_color = Color(1.0, 0.35, 0.14)
	ml.light_energy = 7.0
	ml.omni_range = 8.0
	mf.add_child(ml)
	root.add_child(mf)
	return root


static func build_hijack_left_arm() -> Node3D:
	# First-Person Armored Cyberpunk Robot Left Stabilizer Forearm + Neural Telemetry Strip!
	var root := Node3D.new()
	var dark_armor := make_toon_material(Color(0.11, 0.13, 0.18), 0.72, 0.24, Color.BLACK, 0.0, 0.012)
	var steel := make_toon_material(Color(0.28, 0.32, 0.40), 0.85, 0.20, Color.BLACK, 0.0, 0.010)
	var holo_strip := make_toon_material(Color(1.0, 0.24, 0.18), 0.1, 0.15, Color(1.0, 0.24, 0.18), 3.4, 0.0)
	var cyan_led := make_toon_material(Color(0.14, 0.96, 1.0), 0.1, 0.15, Color(0.14, 0.96, 1.0), 3.2, 0.0)

	_add_box(root, Vector3(0.18, 0.18, 0.56), Vector3(0.0, -0.06, 0.20), dark_armor, Vector3(12, -24, 8))
	_add_box(root, Vector3(0.21, 0.07, 0.24), Vector3(0.04, 0.02, 0.02), steel, Vector3(12, -24, 8))
	# Mechanical claw fingers
	for fx in [-0.05, 0.0, 0.05]:
		_add_box(root, Vector3(0.036, 0.036, 0.16), Vector3(fx + 0.08, -0.02, -0.14), steel, Vector3(18, -28, 0))
	# Glowing neural link telemetry bar on wrist
	_add_box(root, Vector3(0.08, 0.022, 0.20), Vector3(0.04, 0.06, 0.14), holo_strip, Vector3(12, -24, 8))
	_add_box(root, Vector3(0.04, 0.024, 0.05), Vector3(0.09, 0.05, 0.05), cyan_led, Vector3(12, -24, 8))
	return root


static func build_hunter_visual(hunter_type: String) -> Node3D:
	# REAL ADULT/MECH-PROPORTIONED CC0 CYBERPUNK SECURITY ROBOTS & MECHS (Quaternius)!
	# Verified true skinned world heights:
	#   Enemy_2Legs_Gun.glb = 0.91m -> x2.45 = 2.23m tall adult security droid
	#   Enemy_Large_Gun.glb = 1.24m -> x2.15 = 2.66m tall heavy enforcer mech
	#   George.glb          = 6.46m -> x0.56 = 3.62m tall UV Shield Boss Mech
	#   Stan.glb            = 6.40m -> x0.58 = 3.71m tall Pyro Boss Mech
	var root := Node3D.new()
	root.name = "RobotVisual_" + hunter_type

	var glb_path := "res://assets/models/robots/Enemy_2Legs_Gun.glb"
	var model_scale := 2.45
	var y_offset := 0.0
	var rot_y := 180.0
	var visor_y := 1.78

	match hunter_type:
		"sweeper", "striker":
			glb_path = "res://assets/models/robots/Enemy_2Legs_Gun.glb"
			model_scale = 2.45
			y_offset = 0.0
			rot_y = 180.0
			visor_y = 1.72
		"sniper":
			glb_path = "res://assets/models/robots/Enemy_Large_Gun.glb"
			model_scale = 2.15
			y_offset = 0.0
			rot_y = 180.0
			visor_y = 2.15
		"riot":
			glb_path = "res://assets/models/robots/Enemy_Large_Gun.glb"
			model_scale = 2.25
			y_offset = 0.0
			rot_y = 180.0
			visor_y = 2.25
		"boss_shield":
			glb_path = "res://assets/models/robots/George.glb"
			model_scale = 0.56
			y_offset = 0.0
			rot_y = 180.0
			visor_y = 3.05
		"boss_pyro":
			glb_path = "res://assets/models/robots/Stan.glb"
			model_scale = 0.58
			y_offset = 0.0
			rot_y = 180.0
			visor_y = 3.10

	var ps := _load_packed(glb_path)
	if ps != null:
		var rig := ps.instantiate() as Node3D
		rig.name = "RobotRig"
		rig.scale = Vector3.ONE * model_scale
		rig.position = Vector3(0.0, y_offset, 0.0)
		rig.rotation_degrees = Vector3(0.0, rot_y, 0.0)
		root.add_child(rig)

		# Subtle crimson threat light + tactical optical beacon so robots pop unmistakably in Neon-Noir lighting!
		var beacon_col := Color(1.0, 0.44, 0.06) if (hunter_type.begins_with("boss") or hunter_type == "riot") else Color(1.0, 0.14, 0.18)
		var threat_light := OmniLight3D.new()
		threat_light.light_color = beacon_col
		threat_light.light_energy = 2.6 if hunter_type.begins_with("boss") else 1.6
		threat_light.omni_range = 6.5 if hunter_type.begins_with("boss") else 4.8
		threat_light.position = Vector3(0.0, visor_y, -0.55)
		root.add_child(threat_light)

		# Riot Enforcer / Boss-specific glowing hardware (Holographic Energy Shield / Explosive Pyro Reactor)
		if hunter_type == "riot":
			var rshield := MeshInstance3D.new()
			rshield.name = "RiotShieldMesh"
			var rsm := BoxMesh.new()
			rsm.size = Vector3(2.05, 2.25, 0.08)
			rshield.mesh = rsm
			rshield.material_override = make_hologram_material(Color(1.0, 0.46, 0.08), 0.30)
			rshield.position = Vector3(0.0, 1.35, -1.18)
			root.add_child(rshield)
			var rail_m := make_toon_material(Color(0.10, 0.12, 0.16), 0.65, 0.25, Color(1.0, 0.46, 0.08), 0.55, 0.0)
			for ry in [-1.14, 1.14]:
				_add_box(rshield, Vector3(2.10, 0.09, 0.14), Vector3(0.0, ry, 0.0), rail_m)
		elif hunter_type == "boss_shield":
			var shield := MeshInstance3D.new()
			shield.name = "UVShieldMesh"
			var sm := BoxMesh.new()
			sm.size = Vector3(2.8, 2.7, 0.08)
			shield.mesh = sm
			shield.material_override = make_hologram_material(Color(1.0, 0.42, 0.08), 0.24)
			shield.position = Vector3(0.0, 1.75, -1.65)
			root.add_child(shield)
			var rail_mat := make_toon_material(Color(0.10, 0.12, 0.16), 0.65, 0.25, Color(1.0, 0.42, 0.08), 0.45, 0.0)
			for ry in [-1.36, 1.36]:
				_add_box(shield, Vector3(2.86, 0.10, 0.16), Vector3(0.0, ry, 0.0), rail_mat)
		elif hunter_type == "boss_pyro":
			var tank_mat := make_toon_material(Color(1.0, 0.22, 0.04), 0.3, 0.25, Color(1.0, 0.28, 0.05), 2.8, 0.022)
			_add_cyl(root, 0.48, 1.55, Vector3(0.0, 2.05, 0.95), tank_mat)

	return root
