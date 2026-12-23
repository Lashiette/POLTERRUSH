class_name PropFactory
extends RefCounted

static var _outline_shader: Shader = null
static var _cel_rim_shader: Shader = null


static func _get_outline_material(width: float = 0.026, color: Color = Color(0.04, 0.04, 0.07, 1.0)) -> ShaderMaterial:
	if _outline_shader == null:
		_outline_shader = load("res://shaders/outline.gdshader")
	var mat := ShaderMaterial.new()
	mat.shader = _outline_shader
	mat.set_shader_parameter("outline_width", width)
	mat.set_shader_parameter("outline_color", color)
	return mat


static func make_toon_material(
	albedo: Color,
	metallic: float = 0.08,
	roughness: float = 0.45,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	outline_width: float = 0.025,
	rim_color: Color = Color(0.35, 0.92, 1.0),
	rim_strength: float = 0.55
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
	mesh.radial_segments = 14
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
	var dark_mat := make_toon_material(Color(0.11, 0.13, 0.17), 0.2, 0.45, Color.BLACK, 0.0, 0.022, Color(0.4, 0.85, 1.0), 0.35)
	var chrome_mat := make_toon_material(Color(0.86, 0.90, 0.96), 0.72, 0.20, Color.BLACK, 0.0, 0.022, Color(0.8, 0.95, 1.0), 0.65)

	match prop_type:
		"chair":
			var yellow := make_toon_material(Color(1.0, 0.80, 0.06), 0.05, 0.40, Color(1.0, 0.65, 0.0), 0.15, 0.026, Color(1.0, 0.95, 0.55), 0.85)
			var cushion := make_toon_material(Color(0.18, 0.20, 0.26), 0.0, 0.65, Color.BLACK, 0.0, 0.02)
			# Seat + Ergonomic Backrest + Racing Stripe
			_add_box(root, Vector3(0.76, 0.14, 0.74), Vector3(0, 0.12, 0), yellow)
			_add_box(root, Vector3(0.56, 0.06, 0.56), Vector3(0, 0.20, -0.02), cushion)
			_add_box(root, Vector3(0.70, 0.84, 0.14), Vector3(0, 0.58, 0.30), yellow, Vector3(-8, 0, 0))
			_add_box(root, Vector3(0.22, 0.66, 0.16), Vector3(0, 0.60, 0.29), dark_mat, Vector3(-8, 0, 0))
			# Headrest
			_add_box(root, Vector3(0.44, 0.22, 0.14), Vector3(0, 1.06, 0.34), yellow)
			# Armrests
			_add_box(root, Vector3(0.09, 0.26, 0.54), Vector3(-0.38, 0.30, 0.02), dark_mat)
			_add_box(root, Vector3(0.09, 0.26, 0.54), Vector3(0.38, 0.30, 0.02), dark_mat)
			# Hydraulic cylinder + 5-star caster wheels
			_add_cyl(root, 0.06, 0.42, Vector3(0, -0.14, 0), chrome_mat)
			for i in range(5):
				var ang := (TAU / 5.0) * float(i)
				var leg_pos := Vector3(cos(ang) * 0.21, -0.34, sin(ang) * 0.21)
				_add_box(root, Vector3(0.42, 0.055, 0.075), leg_pos, dark_mat, Vector3(0, -rad_to_deg(ang), 0))
				_add_sphere(root, 0.065, Vector3(cos(ang) * 0.38, -0.40, sin(ang) * 0.38), dark_mat)

		"extinguisher":
			var red := make_toon_material(Color(0.96, 0.10, 0.12), 0.25, 0.28, Color(0.95, 0.1, 0.08), 0.18, 0.026, Color(1.0, 0.55, 0.35), 0.9)
			var label := make_toon_material(Color(0.98, 0.98, 1.0), 0.0, 0.45, Color.WHITE, 0.12, 0.0)
			var yellow_band := make_toon_material(Color(1.0, 0.84, 0.08), 0.0, 0.4, Color.BLACK, 0.0, 0.0)
			_add_cyl(root, 0.22, 0.84, Vector3(0, 0.0, 0), red)
			_add_sphere(root, 0.22, Vector3(0, 0.40, 0), red)
			_add_cyl(root, 0.225, 0.24, Vector3(0, 0.05, 0), label)
			_add_cyl(root, 0.227, 0.06, Vector3(0, 0.22, 0), yellow_band)
			_add_cyl(root, 0.06, 0.18, Vector3(0, 0.58, 0), chrome_mat)
			_add_box(root, Vector3(0.28, 0.05, 0.06), Vector3(0.14, 0.68, 0), dark_mat, Vector3(0, 0, -22))
			_add_cyl(root, 0.05, 0.42, Vector3(-0.24, 0.28, -0.05), dark_mat, Vector3(0, 0, 26))
			_add_cyl(root, 0.10, 0.18, Vector3(-0.34, 0.08, -0.08), dark_mat, Vector3(0, 0, 26))

		"microwave":
			var blue := make_toon_material(Color(0.14, 0.54, 1.0), 0.32, 0.26, Color(0.08, 0.38, 0.95), 0.15, 0.026, Color(0.45, 0.95, 1.0), 0.95)
			var glass := make_toon_material(Color(0.06, 0.09, 0.14), 0.2, 0.12, Color(0.1, 0.45, 0.35), 0.35, 0.015)
			var led := make_toon_material(Color(0.12, 1.0, 0.48), 0.0, 0.2, Color(0.12, 1.0, 0.48), 2.8, 0.0)
			_add_box(root, Vector3(0.90, 0.56, 0.62), Vector3(0, 0, 0), blue)
			_add_box(root, Vector3(0.56, 0.40, 0.05), Vector3(-0.11, 0.0, -0.30), glass)
			_add_box(root, Vector3(0.06, 0.34, 0.06), Vector3(0.19, 0.0, -0.32), chrome_mat)
			_add_box(root, Vector3(0.18, 0.10, 0.04), Vector3(0.32, 0.15, -0.30), led)
			_add_cyl(root, 0.05, 0.05, Vector3(0.32, -0.04, -0.31), chrome_mat, Vector3(90, 0, 0))
			_add_cyl(root, 0.05, 0.05, Vector3(0.32, -0.17, -0.31), chrome_mat, Vector3(90, 0, 0))

		"metal_bin":
			var steel := make_toon_material(Color(0.78, 0.84, 0.92), 0.82, 0.18, Color(0.35, 0.45, 0.6), 0.12, 0.026, Color(0.85, 0.96, 1.0), 1.0)
			var band := make_toon_material(Color(0.95, 0.97, 1.0), 0.9, 0.12, Color.BLACK, 0.0, 0.02)
			_add_cyl(root, 0.34, 0.78, Vector3(0, 0, 0), steel)
			_add_cyl(root, 0.38, 0.08, Vector3(0, 0.39, 0), band)
			_add_cyl(root, 0.36, 0.05, Vector3(0, -0.25, 0), band)
			_add_cyl(root, 0.30, 0.05, Vector3(0, 0.37, 0), dark_mat)
			_add_box(root, Vector3(0.80, 0.09, 0.12), Vector3(0, 0.16, 0), band)

		"toaster":
			var teal := make_toon_material(Color(0.06, 0.88, 0.76), 0.45, 0.22, Color(0.05, 0.65, 0.55), 0.18, 0.026, Color(0.5, 1.0, 0.9), 0.95)
			var toast := make_toon_material(Color(0.90, 0.56, 0.18), 0.0, 0.72, Color.BLACK, 0.0, 0.018)
			_add_box(root, Vector3(0.66, 0.44, 0.44), Vector3(0, -0.04, 0), teal)
			_add_box(root, Vector3(0.50, 0.05, 0.08), Vector3(0, 0.18, -0.10), dark_mat)
			_add_box(root, Vector3(0.50, 0.05, 0.08), Vector3(0, 0.18, 0.10), dark_mat)
			_add_box(root, Vector3(0.40, 0.28, 0.055), Vector3(0, 0.28, -0.10), toast)
			_add_box(root, Vector3(0.40, 0.28, 0.055), Vector3(0, 0.28, 0.10), toast)
			_add_box(root, Vector3(0.14, 0.07, 0.12), Vector3(0.36, 0.02, 0), chrome_mat)

		"water_cooler":
			var body_mat := make_toon_material(Color(0.95, 0.97, 1.0), 0.08, 0.32, Color.BLACK, 0.0, 0.024, Color(0.5, 0.9, 1.0), 0.5)
			var water_mat := make_toon_material(Color(0.15, 0.84, 1.0), 0.15, 0.10, Color(0.12, 0.76, 1.0), 0.85, 0.024, Color(0.7, 1.0, 1.0), 1.1)
			var red_tap := make_toon_material(Color(0.98, 0.18, 0.18), 0.0, 0.3, Color(1.0, 0.2, 0.2), 0.4, 0.0)
			var blue_tap := make_toon_material(Color(0.10, 0.52, 1.0), 0.0, 0.3, Color(0.1, 0.5, 1.0), 0.4, 0.0)
			_add_box(root, Vector3(0.64, 0.94, 0.64), Vector3(0, -0.22, 0), body_mat)
			_add_box(root, Vector3(0.48, 0.30, 0.10), Vector3(0, 0.02, -0.30), dark_mat)
			_add_cyl(root, 0.29, 0.72, Vector3(0, 0.58, 0), water_mat)
			_add_cyl(root, 0.18, 0.14, Vector3(0, 0.22, 0), chrome_mat)
			_add_box(root, Vector3(0.08, 0.10, 0.12), Vector3(-0.12, 0.08, -0.35), red_tap)
			_add_box(root, Vector3(0.08, 0.10, 0.12), Vector3(0.12, 0.08, -0.35), blue_tap)

		_:
			_add_box(root, Vector3(0.7, 0.7, 0.7), Vector3.ZERO, make_toon_material(Color(1.0, 0.5, 0.1)))

	return root


static func build_ghost_orb() -> Node3D:
	var root := Node3D.new()
	var core := make_toon_material(Color(0.12, 0.96, 1.0), 0.0, 0.1, Color(0.12, 0.96, 1.0), 2.8, 0.03, Color(0.8, 1.0, 1.0), 1.5)
	_add_sphere(root, 0.34, Vector3.ZERO, core)
	var eye_mat := make_toon_material(Color(0.03, 0.03, 0.05), 0.0, 0.2, Color.BLACK, 0.0, 0.0, Color.BLACK, 0.0)
	_add_sphere(root, 0.075, Vector3(-0.12, 0.06, -0.29), eye_mat)
	_add_sphere(root, 0.075, Vector3(0.12, 0.06, -0.29), eye_mat)
	return root


static func build_spectral_hand() -> Node3D:
	var root := Node3D.new()
	var glow := make_toon_material(Color(0.25, 0.96, 1.0), 0.1, 0.18, Color(0.18, 0.90, 1.0), 2.6, 0.022, Color(1.0, 0.92, 0.35), 1.4)
	var core_gold := make_toon_material(Color(1.0, 0.88, 0.25), 0.2, 0.2, Color(1.0, 0.82, 0.15), 2.4, 0.015)

	# Wrist + Palm + Glowing Soul Heart mark
	_add_cyl(root, 0.11, 0.24, Vector3(0, -0.26, 0), glow)
	_add_box(root, Vector3(0.34, 0.34, 0.11), Vector3(0, 0.0, 0), glow)
	_add_sphere(root, 0.09, Vector3(0, 0.0, -0.05), core_gold)

	# 4 Fingers + Thumb
	var finger_specs := [
		{"x": -0.13, "h": 0.28, "y": 0.28},
		{"x": -0.045, "h": 0.34, "y": 0.31},
		{"x": 0.045, "h": 0.31, "y": 0.295},
		{"x": 0.13, "h": 0.24, "y": 0.26},
	]
	for fs in finger_specs:
		_add_box(root, Vector3(0.068, float(fs["h"]), 0.072), Vector3(float(fs["x"]), float(fs["y"]), 0.0), glow)
	# Thumb angled outward
	_add_box(root, Vector3(0.075, 0.22, 0.075), Vector3(-0.22, 0.03, -0.02), glow, Vector3(0, 0, 38))
	return root


static func build_hunter_visual(hunter_type: String) -> Node3D:
	var root := Node3D.new()
	var suit := make_toon_material(Color(0.11, 0.12, 0.16), 0.18, 0.40, Color.BLACK, 0.0, 0.024, Color(1.0, 0.45, 0.15), 0.85)
	var accent_color := Color(1.0, 0.42, 0.06) if hunter_type == "sweeper" else Color(1.0, 0.10, 0.24)
	var accent := make_toon_material(accent_color, 0.28, 0.24, accent_color, 1.2, 0.022, Color(1.0, 0.88, 0.38), 1.1)
	var visor := make_toon_material(Color(1.0, 0.92, 0.16), 0.1, 0.10, Color(1.0, 0.72, 0.06), 2.8, 0.0)
	var chrome := make_toon_material(Color(0.84, 0.88, 0.94), 0.8, 0.18, Color.BLACK, 0.0, 0.02)

	# Animated Left & Right Leg Pivots (smooth capsule limbs!)
	for side_info in [{"name": "LeftLeg", "x": -0.19}, {"name": "RightLeg", "x": 0.19}]:
		var leg_piv := Node3D.new()
		leg_piv.name = String(side_info["name"])
		leg_piv.position = Vector3(float(side_info["x"]), 0.76, 0.0)
		root.add_child(leg_piv)
		var lmesh := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.13
		cap.height = 0.76
		lmesh.mesh = cap
		lmesh.material_override = suit
		lmesh.position = Vector3(0, -0.36, 0)
		leg_piv.add_child(lmesh)
		_add_box(leg_piv, Vector3(0.24, 0.14, 0.34), Vector3(0, -0.70, -0.05), accent) # Tactical boot

	# Upper Body Pivot (for breathing / stride sway!)
	var upper := Node3D.new()
	upper.name = "UpperBody"
	root.add_child(upper)

	# Sculpted Tactical Torso, Harness & Belt
	_add_box(upper, Vector3(0.66, 0.76, 0.40), Vector3(0, 1.14, 0), suit)
	_add_box(upper, Vector3(0.70, 0.14, 0.44), Vector3(0, 0.80, 0), chrome) # Utility belt
	_add_box(upper, Vector3(0.48, 0.34, 0.45), Vector3(0, 1.18, -0.02), accent) # Chest core plate
	_add_box(upper, Vector3(0.92, 0.20, 0.46), Vector3(0, 1.48, 0), accent) # Shoulder armor

	# Stylized Helmet & Glowing Tactical Visor
	_add_sphere(upper, 0.26, Vector3(0, 1.78, 0), suit)
	_add_box(upper, Vector3(0.40, 0.15, 0.16), Vector3(0, 1.80, -0.20), visor)
	_add_cyl(upper, 0.025, 0.28, Vector3(-0.22, 1.98, 0.05), chrome) # Radio antenna

	# Arms & Agency Ghost-Buster Gear
	_add_cyl(upper, 0.10, 0.56, Vector3(-0.42, 1.18, -0.10), suit, Vector3(32, 0, 12))
	_add_cyl(upper, 0.10, 0.56, Vector3(0.42, 1.18, -0.18), suit, Vector3(58, 0, -8))

	if hunter_type == "sweeper":
		_add_cyl(upper, 0.21, 0.68, Vector3(0, 1.18, 0.34), accent)
		_add_cyl(upper, 0.16, 0.12, Vector3(0, 1.54, 0.34), visor) # Glowing tank top
		_add_cyl(upper, 0.10, 1.05, Vector3(0.44, 1.05, -0.42), chrome, Vector3(90, 0, 0))
		_add_cyl(upper, 0.21, 0.20, Vector3(0.44, 1.05, -0.96), visor, Vector3(90, 0, 0))
	else:
		_add_box(upper, Vector3(0.36, 0.54, 0.26), Vector3(0, 1.18, 0.30), accent)
		_add_box(upper, Vector3(0.11, 0.15, 1.30), Vector3(0.42, 1.18, -0.50), chrome)
		_add_box(upper, Vector3(0.14, 0.08, 0.55), Vector3(0.42, 1.24, -0.45), accent)
		_add_box(upper, Vector3(0.07, 0.07, 0.32), Vector3(0.42, 1.32, -0.35), visor)

	return root
