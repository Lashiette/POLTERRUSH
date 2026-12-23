class_name ElevatorPortal
extends Area3D

var _is_open: bool = false
var _triggered: bool = false
var _left_door: MeshInstance3D
var _right_door: MeshInstance3D
var _portal_light: OmniLight3D
var _sign_lbl: Label3D


func _ready() -> void:
	add_to_group("elevator_portal")
	collision_layer = 0
	collision_mask = 8 # Player
	monitoring = false
	monitorable = false
	visible = true

	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(4.2, 4.0, 3.0)
	col.shape = bs
	col.position = Vector3(0, 2.0, -0.8)
	add_child(col)

	_build_visual()
	body_entered.connect(_on_body_entered)
	GameManager.vault_claimed.connect(_on_vault_claimed)


func _build_visual() -> void:
	var frame_mat := PropFactory.make_toon_material(Color(0.10, 0.12, 0.17), 0.45, 0.30, Color.BLACK, 0.0, 0.02)
	var door_mat := PropFactory.make_toon_material(Color(0.18, 0.22, 0.30), 0.65, 0.24, Color.BLACK, 0.0, 0.015)
	var neon_mat := StandardMaterial3D.new()
	neon_mat.albedo_color = Color(0.12, 0.96, 1.0)
	neon_mat.emission_enabled = true
	neon_mat.emission = Color(0.12, 0.96, 1.0)
	neon_mat.emission_energy_multiplier = 3.2
	neon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Outer steel frame + glowing neon arch
	for side_x in [-2.4, 2.4]:
		_add_box(Vector3(0.45, 4.4, 0.6), Vector3(side_x, 2.2, 0), frame_mat)
	_add_box(Vector3(5.3, 0.45, 0.6), Vector3(0, 4.4, 0), frame_mat)
	_add_box(Vector3(4.9, 0.16, 0.65), Vector3(0, 4.15, 0), neon_mat)

	# Glowing interior cabin recess
	var glow_bg := StandardMaterial3D.new()
	glow_bg.albedo_color = Color(1.0, 0.85, 0.42)
	glow_bg.emission_enabled = true
	glow_bg.emission = Color(1.0, 0.80, 0.32)
	glow_bg.emission_energy_multiplier = 1.8
	glow_bg.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_box(Vector3(4.3, 4.0, 0.2), Vector3(0, 2.0, -1.6), glow_bg)

	# Sliding Double Doors
	_left_door = _add_box(Vector3(2.15, 4.0, 0.22), Vector3(-1.08, 2.0, 0), door_mat)
	_right_door = _add_box(Vector3(2.15, 4.0, 0.22), Vector3(1.08, 2.0, 0), door_mat)

	_portal_light = OmniLight3D.new()
	_portal_light.light_color = Color(1.0, 0.86, 0.35)
	_portal_light.light_energy = 0.0
	_portal_light.omni_range = 14.0
	_portal_light.position = Vector3(0, 2.4, -0.5)
	add_child(_portal_light)

	_sign_lbl = Label3D.new()
	_sign_lbl.text = "🔒 VÝŤAH → SEKTOR 2 (ZÍSKAJ DUŠU!)"
	_sign_lbl.font_size = 64
	_sign_lbl.outline_size = 16
	_sign_lbl.modulate = Color(0.65, 0.72, 0.82)
	_sign_lbl.position = Vector3(0, 5.1, 0.2)
	add_child(_sign_lbl)


func _add_box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _on_vault_claimed(_pid: String, _pname: String, _desc: String) -> void:
	if _is_open or GameManager.current_sector >= 2:
		return
	_is_open = true
	monitoring = true
	AudioFX.play_sfx("elevator_ding", 0.0, 3.0)
	_sign_lbl.text = "▲ VÝŤAH OTVORENÝ! VSTOUP → SEKTOR 2 (KUCHYŇA) ▲"
	_sign_lbl.modulate = Color(0.15, 0.98, 1.0)
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_left_door, "position:x", -3.05, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_right_door, "position:x", 3.05, 0.75).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_property(_portal_light, "light_energy", 6.0, 0.75)


func is_portal_open() -> bool:
	return _is_open


func _on_body_entered(body: Node3D) -> void:
	if not _is_open or _triggered:
		return
	if body.is_in_group("player"):
		_triggered = true
		GameManager.trigger_elevator_transition()
