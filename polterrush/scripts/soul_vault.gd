class_name SoulVault
extends Area3D

@export var part_id: String = "left_hand"
@export var part_name: String = "PRÍZRAČNÁ RUKA (1/5 ČLOVEKA)"
@export var ability_desc: String = "Odomknuté: +60% Magnetický dosah [E] + Prízračná ruka v 1st-Person!"

var _claimed: bool = false
var _part_pivot: Node3D
var _outer_ring: MeshInstance3D
var _bob_time: float = 0.0


func _ready() -> void:
	add_to_group("soul_vault")
	collision_layer = 0
	collision_mask = 8 | 32 # Player OR flying projectile can shatter the vault!
	monitoring = true
	monitorable = false

	var col := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 1.65
	cyl.height = 3.2
	col.shape = cyl
	col.position = Vector3(0, 1.6, 0)
	add_child(col)

	_build_visual()
	body_entered.connect(_on_body_entered)


func _build_visual() -> void:
	var base_mat := PropFactory.make_toon_material(Color(0.12, 0.14, 0.20), 0.4, 0.35, Color.BLACK, 0.0, 0.025)
	var gold_mat := PropFactory.make_toon_material(Color(1.0, 0.84, 0.12), 0.5, 0.22, Color(1.0, 0.78, 0.08), 2.2, 0.02)

	# Heavy Containment Pedestal + Top Cap
	var ped := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.25
	pm.bottom_radius = 1.48
	pm.height = 0.55
	ped.mesh = pm
	ped.material_override = base_mat
	ped.position = Vector3(0, 0.275, 0)
	add_child(ped)

	var cap := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 1.32
	cm.bottom_radius = 1.25
	cm.height = 0.36
	cap.mesh = cm
	cap.material_override = base_mat
	cap.position = Vector3(0, 3.15, 0)
	add_child(cap)

	# Glowing Containment Glass Tube
	var tube := MeshInstance3D.new()
	var tm := CylinderMesh.new()
	tm.top_radius = 1.05
	tm.bottom_radius = 1.05
	tm.height = 2.45
	tube.mesh = tm
	var glass_mat := StandardMaterial3D.new()
	glass_mat.albedo_color = Color(0.25, 0.94, 1.0, 0.26)
	glass_mat.emission_enabled = true
	glass_mat.emission = Color(0.15, 0.88, 1.0)
	glass_mat.emission_energy_multiplier = 0.9
	glass_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass_mat.roughness = 0.06
	tube.material_override = glass_mat
	tube.position = Vector3(0, 1.75, 0)
	add_child(tube)

	# Towering Vertical Light Beacon (visible from Floor 1 spawn!)
	var beacon := MeshInstance3D.new()
	var bm := CylinderMesh.new()
	bm.top_radius = 0.55
	bm.bottom_radius = 0.95
	bm.height = 14.0
	beacon.mesh = bm
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(1.0, 0.88, 0.25, 0.16)
	bmat.emission_enabled = true
	bmat.emission = Color(1.0, 0.85, 0.20)
	bmat.emission_energy_multiplier = 2.4
	bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	beacon.material_override = bmat
	beacon.position = Vector3(0, 7.0, 0)
	add_child(beacon)

	# Orbiting Golden Halo Ring
	_outer_ring = MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 1.35
	rm.outer_radius = 1.50
	_outer_ring.mesh = rm
	_outer_ring.material_override = gold_mat
	_outer_ring.position = Vector3(0, 1.75, 0)
	add_child(_outer_ring)

	# Floating Spectral Human Hand inside the Vault!
	_part_pivot = Node3D.new()
	_part_pivot.position = Vector3(0, 1.75, 0)
	_part_pivot.scale = Vector3.ONE * 1.9
	add_child(_part_pivot)
	_part_pivot.add_child(PropFactory.build_spectral_hand())

	# Real physical light illuminating the 3rd-Floor Penthouse & SSR floor reflections!
	var vault_light := OmniLight3D.new()
	vault_light.light_color = Color(1.0, 0.88, 0.35)
	vault_light.light_energy = 5.5
	vault_light.omni_range = 16.0
	vault_light.omni_attenuation = 1.4
	vault_light.position = Vector3(0, 2.1, 0)
	add_child(vault_light)

	# Bright 3D Floating Label visible across the Atrium
	var lbl := Label3D.new()
	lbl.text = "✋ TVOJA DUŠA: RUKA (1/5)\nROZBI VITRÍNU!"
	lbl.font_size = 74
	lbl.outline_size = 18
	lbl.modulate = Color(1.0, 0.92, 0.22)
	lbl.outline_modulate = Color(0.04, 0.05, 0.08)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0, 4.1, 0)
	add_child(lbl)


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
	claim_vault()


func claim_vault() -> void:
	if _claimed:
		return
	_claimed = true
	AudioFX.play_sfx("glass", 0.05, 2.5)
	AudioFX.play_sfx("combo", 0.0, 3.5)
	AudioFX.play_sfx("ding", 0.0, 1.5)

	var root := get_tree().current_scene
	if root != null:
		FxSpawner.spawn_puff(root, global_position + Vector3(0, 1.8, 0), Color(1.0, 0.88, 0.22), 14, 1.8)
		FxSpawner.spawn_puff(root, global_position + Vector3(0, 1.8, 0), Color(0.15, 0.96, 1.0), 12, 1.5)
		ComicPopup.spawn(root, global_position + Vector3(0, 2.8, 0), "✋ RUKA ZÍSKANÁ! (1/5 ČLOVEKA)", Color(1.0, 0.92, 0.22), 124)

	GameManager.claim_soul_part(part_id, part_name, ability_desc, global_position)
	queue_free()
