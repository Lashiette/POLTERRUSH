class_name SoulVault
extends Area3D

@export var part_id: String = "left_hand"
@export var part_name: String = "PRÍZRAČNÁ RUKA (1/5 ČLOVEKA)"
@export var ability_desc: String = "Odomknuté: +60% Magnetický dosah [E] + Prízračná ruka v 1st-Person!"
@export var requires_boss_defeat: bool = true

var _claimed: bool = false
var _locked: bool = false
var _part_pivot: Node3D
var _outer_ring: MeshInstance3D
var _lock_barrier: MeshInstance3D
var _label: Label3D
var _bob_time: float = 0.0


func _ready() -> void:
	add_to_group("soul_vault")
	collision_layer = 0
	collision_mask = 8 | 32
	monitoring = true
	monitorable = false
	_locked = requires_boss_defeat and GameManager.boss_alive

	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 1.75
	cyl.height = 3.2
	col.shape = cyl
	col.position = Vector3(0, 1.6, 0)
	add_child(col)

	_build_visual()
	body_entered.connect(_on_body_entered)
	GameManager.boss_defeated.connect(_on_boss_defeated)


func _build_visual() -> void:
	var base_mat := PropFactory.make_toon_material(Color(0.10, 0.12, 0.18), 0.45, 0.30, Color.BLACK, 0.0, 0.025)
	var gold_mat := PropFactory.make_toon_material(Color(1.0, 0.84, 0.12), 0.5, 0.20, Color(1.0, 0.78, 0.08), 2.4, 0.02)

	var ped := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.28
	pm.bottom_radius = 1.52
	pm.height = 0.55
	ped.mesh = pm
	ped.material_override = base_mat
	ped.position = Vector3(0, 0.275, 0)
	add_child(ped)

	var cap := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.35
	cm.bottom_radius = 1.28
	cm.height = 0.36
	cap.mesh = cm
	cap.material_override = base_mat
	cap.position = Vector3(0, 3.15, 0)
	add_child(cap)

	# Containment Glass Tube
	var tube := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 1.05
	tm.bottom_radius = 1.05
	tm.height = 2.45
	tube.mesh = tm
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.22, 0.94, 1.0, 0.26)
	glass_mat.emission_enabled = true
	glass_mat.emission = Color(0.14, 0.88, 1.0)
	glass_mat.emission_energy_multiplier = 1.1
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.06
	tube.material_override = glass_mat
	tube.position = Vector3(0, 1.75, 0)
	add_child(tube)

	# Red Boss-Lock Forcefield around Vault (vanishes when Mini-Boss falls!)
	_lock_barrier = MeshInstance3D.new()
	var lbm := SphereMesh.new()
	lbm.radius = 2.15
	lbm.height = 4.3
	_lock_barrier.mesh = lbm
	var lbmat := StandardMaterial3D.new()
	lbmat.albedo_color = Color(1.0, 0.14, 0.14, 0.26)
	lbmat.emission_enabled = true
	lbmat.emission = Color(1.0, 0.14, 0.10)
	lbmat.emission_energy_multiplier = 2.4
	lbmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lbmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_lock_barrier.material_override = lbmat
	_lock_barrier.position = Vector3(0, 1.8, 0)
	_lock_barrier.visible = _locked
	add_child(_lock_barrier)

	# Towering Vertical Light Beacon (visible from Floor 1!)
	var beacon := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.55
	bm.bottom_radius = 0.95
	bm.height = 14.0
	beacon.mesh = bm
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.88, 0.25, 0.18)
	bmat.emission_enabled = true
	bmat.emission = Color(1.0, 0.85, 0.20)
	bmat.emission_energy_multiplier = 2.8
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bmat
	beacon.position = Vector3(0, 7.0, 0)
	add_child(beacon)

	_outer_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 1.35
	rm.outer_radius = 1.50
	_outer_ring.mesh = rm
	_outer_ring.material_override = gold_mat
	_outer_ring.position = Vector3(0, 1.75, 0)
	add_child(_outer_ring)

	_part_pivot = Node3D.new()
	_part_pivot.position = Vector3(0, 1.75, 0)
	_part_pivot.scale = Vector3.ONE * 1.9
	add_child(_part_pivot)
	if part_id == "legs":
		_part_pivot.add_child(PropFactory.build_spectral_legs())
	else:
		_part_pivot.add_child(PropFactory.build_spectral_hand())

	var vault_light := OmniLight3D.new()
	vault_light.light_color = Color(1.0, 0.88, 0.32)
	vault_light.light_energy = 6.5
	vault_light.omni_range = 18.0
	vault_light.omni_attenuation = 1.3
	vault_light.position = Vector3(0, 2.2, 0)
	add_child(vault_light)

	_label = Label3D.new()
	_label.font_size = 56
	_label.outline_size = 14
	_label.outline_modulate = Color(0.03, 0.04, 0.07)
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.position = Vector3(0, 4.2, 0)
	add_child(_label)
	_refresh_label()


func _refresh_label() -> void:
	if _label == null:
		return
	if _locked:
		_label.text = "SOUL VAULT [LOCKED]\nELIMINUJ SEKTOROVEHO MECHA"
		_label.modulate = Color(1.0, 0.28, 0.22)
	else:
		_label.text = "%s\nROZBI VITRINU" % part_name
		_label.modulate = Color(1.0, 0.92, 0.22)


func _on_boss_defeated() -> void:
	if not _locked:
		return
	_locked = false
	if _lock_barrier != null:
		_lock_barrier.visible = false
	AudioFX.play_sfx("glass", 0.05, 2.0)
	FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 2.0, 0), Color(1.0, 0.88, 0.2), 10, 1.5)
	_refresh_label()


func _process(delta: float) -> void:
	if _claimed:
		return
	_bob_time += delta
	if _part_pivot != null:
		_part_pivot.rotate_y(delta * 1.9)
		_part_pivot.position.y = 1.75 + sin(_bob_time * 3.0) * 0.16
	if _outer_ring != null:
		_outer_ring.rotate_x(delta * 1.4)
		_outer_ring.rotate_z(delta * 1.1)


func _on_body_entered(_body: Node3D) -> void:
	if _locked:
		AudioFX.play_sfx("shield", 0.1, 1.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 3.0, 0), "LOCKED // ELIMINUJ MECHA", Color(1.0, 0.28, 0.22), 78)
		return
	claim_vault()


func claim_vault() -> void:
	if _claimed or _locked:
		return
	_claimed = true
	AudioFX.play_sfx("glass", 0.05, 2.5)
	AudioFX.play_sfx("combo", 0.0, 3.5)
	AudioFX.play_sfx("elevator_ding", 0.0, 3.0)

	var root := get_tree().current_scene
	if root != null:
		# Dramatic Triple-Ring Body-Part Reclamation Burst!
		FxSpawner.spawn_shockwave_ring(root, global_position + Vector3(0, 0.8, 0), 14.0, Color(1.0, 0.86, 0.14))
		FxSpawner.spawn_shockwave_ring(root, global_position + Vector3(0, 2.2, 0), 11.0, Color(0.14, 0.96, 1.0))
		FxSpawner.spawn_shockwave_ring(root, global_position + Vector3(0, 3.6, 0), 8.5, Color(1.0, 1.0, 1.0))
		FxSpawner.spawn_puff(root, global_position + Vector3(0, 1.8, 0), Color(1.0, 0.88, 0.22), 18, 2.2)
		FxSpawner.spawn_puff(root, global_position + Vector3(0, 1.8, 0), Color(0.15, 0.96, 1.0), 16, 1.9)
		ComicPopup.spawn(root, global_position + Vector3(0, 3.1, 0), "RECLAIMED: %s" % part_name, Color(1.0, 0.92, 0.22), 120)

	GameManager.claim_soul_part(part_id, part_name, ability_desc, global_position)
	queue_free()
