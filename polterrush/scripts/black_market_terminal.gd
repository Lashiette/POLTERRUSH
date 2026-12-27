class_name BlackMarketTerminal
extends Area3D

var _player_near: bool = false
var _holo_ring: MeshInstance3D
var _prompt_lbl: Label3D


func _ready() -> void:
	add_to_group("market_terminal")
	collision_layer = 0
	collision_mask = 8 # Player
	monitoring = true
	monitorable = false

	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 5.2
	col.shape = sp
	col.position = Vector3(0, 1.4, 0)
	add_child(col)

	_build_visual()
	body_entered.connect(func(b: Node3D):
		if b.is_in_group("player"):
			_player_near = true
			_prompt_lbl.modulate = Color(1.0, 0.92, 0.22)
	)
	body_exited.connect(func(b: Node3D):
		if b.is_in_group("player"):
			_player_near = false
			_prompt_lbl.modulate = Color(0.85, 0.72, 0.25)
	)


func is_player_near() -> bool:
	return _player_near


func _build_visual() -> void:
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.07, 0.08, 0.12)
	body_mat.metallic = 0.82
	body_mat.roughness = 0.24

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(1.0, 0.84, 0.14)
	gold_mat.emission_enabled = true
	gold_mat.emission = Color(1.0, 0.82, 0.10)
	gold_mat.emission_energy_multiplier = 3.0
	gold_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.06, 0.14, 0.18)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(0.14, 0.92, 1.0)
	screen_mat.emission_energy_multiplier = 1.6
	screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Sleek Cyberpunk Vending Kiosk Chassis
	_add_box(Vector3(1.65, 2.55, 0.95), Vector3(0, 1.275, 0), body_mat)
	_add_box(Vector3(1.75, 0.12, 1.05), Vector3(0, 2.58, 0), gold_mat)
	_add_box(Vector3(1.32, 1.10, 0.08), Vector3(0, 1.65, 0.48), screen_mat)
	_add_box(Vector3(1.38, 0.06, 0.12), Vector3(0, 1.05, 0.48), gold_mat)

	# Glowing floor interaction ring
	_holo_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.55
	tm.outer_radius = 1.68
	_holo_ring.mesh = tm
	_holo_ring.material_override = gold_mat
	_holo_ring.position = Vector3(0, 0.06, 0.9)
	add_child(_holo_ring)

	var kl := OmniLight3D.new()
	kl.light_color = Color(1.0, 0.82, 0.18)
	kl.light_energy = 3.8
	kl.omni_range = 9.0
	kl.position = Vector3(0, 2.1, 1.2)
	add_child(kl)

	var screen_txt := Label3D.new()
	screen_txt.text = "B.O.O. BLACK MARKET\n--------------------\nUPGRADES  |  POWERS\nAURA SKINS  |  PERKS"
	screen_txt.font_size = 26
	screen_txt.outline_size = 6
	screen_txt.modulate = Color(0.95, 0.98, 1.0)
	screen_txt.position = Vector3(0, 1.68, 0.54)
	add_child(screen_txt)

	_prompt_lbl = Label3D.new()
	_prompt_lbl.text = "[B] OPEN BLACK MARKET"
	_prompt_lbl.font_size = 44
	_prompt_lbl.outline_size = 12
	_prompt_lbl.modulate = Color(0.95, 0.82, 0.25)
	_prompt_lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_prompt_lbl.position = Vector3(0, 3.15, 0)
	add_child(_prompt_lbl)


func _add_box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _process(delta: float) -> void:
	if _holo_ring != null:
		_holo_ring.rotate_y(delta * 1.8)
