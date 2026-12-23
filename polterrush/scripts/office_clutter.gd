class_name OfficeClutter
extends Area3D

@export var clutter_type: String = "paper_stack" # "paper_stack", "monitor", "plant", "coffee"

var _destroyed: bool = false


func _ready() -> void:
	add_to_group("clutter")
	collision_layer = 0
	collision_mask = 8 | 32 # Triggered by Player or flying Projectiles!
	monitoring = true
	monitorable = false

	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 1.65 if clutter_type == "paper_stack" else 1.25
	col.shape = sp
	add_child(col)

	_build_visual()
	body_entered.connect(_on_body_entered)


func _build_visual() -> void:
	match clutter_type:
		"paper_stack":
			var white := PropFactory.make_toon_material(Color(0.98, 0.98, 1.0), 0.0, 0.7, Color.BLACK, 0.0, 0.014, Color(0.8, 0.95, 1.0), 0.2)
			var folder := PropFactory.make_toon_material(Color(1.0, 0.72, 0.14), 0.0, 0.6, Color.BLACK, 0.0, 0.015)
			_add_box(Vector3(0.36, 0.14, 0.44), Vector3(0, 0.07, 0), white, Vector3(0, 8, 0))
			_add_box(Vector3(0.38, 0.04, 0.46), Vector3(0.03, 0.16, -0.02), folder, Vector3(0, -14, 0))
		"monitor":
			var dark := PropFactory.make_toon_material(Color(0.10, 0.12, 0.16), 0.2, 0.4, Color.BLACK, 0.0, 0.018)
			var screen := PropFactory.make_toon_material(Color(0.14, 0.78, 0.98), 0.0, 0.15, Color(0.12, 0.75, 1.0), 1.4, 0.0)
			_add_box(Vector3(0.76, 0.46, 0.07), Vector3(0, 0.36, 0), dark)
			_add_box(Vector3(0.68, 0.38, 0.02), Vector3(0, 0.36, -0.036), screen)
			_add_box(Vector3(0.10, 0.16, 0.08), Vector3(0, 0.09, 0.02), dark)
			_add_box(Vector3(0.36, 0.03, 0.22), Vector3(0, 0.015, 0.02), dark)
		"plant":
			var pot := PropFactory.make_toon_material(Color(0.84, 0.38, 0.18), 0.0, 0.65, Color.BLACK, 0.0, 0.018)
			var leaf := PropFactory.make_toon_material(Color(0.14, 0.78, 0.32), 0.0, 0.45, Color(0.06, 0.45, 0.14), 0.15, 0.018, Color(0.55, 1.0, 0.45), 0.7)
			_add_cyl(0.24, 0.42, Vector3(0, 0.21, 0), pot)
			_add_box(Vector3(0.16, 0.52, 0.16), Vector3(0, 0.56, 0), leaf, Vector3(12, 0, 14))
			_add_box(Vector3(0.16, 0.48, 0.16), Vector3(0.12, 0.52, -0.08), leaf, Vector3(-16, 35, -18))
			_add_box(Vector3(0.16, 0.46, 0.16), Vector3(-0.12, 0.50, 0.08), leaf, Vector3(18, -25, 22))
		"coffee":
			var cup := PropFactory.make_toon_material(Color(0.98, 0.96, 0.92), 0.0, 0.35, Color.BLACK, 0.0, 0.012)
			var lid := PropFactory.make_toon_material(Color(0.95, 0.24, 0.12), 0.0, 0.4, Color.BLACK, 0.0, 0.012)
			_add_cyl(0.08, 0.18, Vector3(0, 0.09, 0), cup)
			_add_cyl(0.09, 0.04, Vector3(0, 0.19, 0), lid)


func _add_box(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	add_child(mi)


func _add_cyl(radius: float, height: float, pos: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius * 0.8
	cm.height = height
	cm.radial_segments = 10
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)


func _on_body_entered(body: Node3D) -> void:
	if _destroyed:
		return
	var vel := Vector3.UP * 4.0
	if body is CharacterBody3D:
		if body.velocity.length() < 6.0:
			return
		vel = body.velocity
	elif body is RigidBody3D:
		if body.linear_velocity.length() < 5.0:
			return
		vel = body.linear_velocity

	_destroyed = true
	var root := get_tree().current_scene
	match clutter_type:
		"paper_stack":
			AudioFX.play_sfx("whoosh", 0.22, -6.0)
			FxSpawner.spawn_paper_burst(root, global_position + Vector3(0, 0.2, 0), 18, vel)
			GameManager.add_damage(120, "Tajné firemné zložky")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.5, 0), "-$120", Color(0.95, 0.96, 1.0), 48)
		"monitor":
			AudioFX.play_sfx("glass", 0.16, -2.0)
			FxSpawner.spawn_puff(root, global_position + Vector3(0, 0.3, 0), Color(0.15, 0.85, 1.0), 5, 0.65)
			GameManager.add_damage(420, "4K Kancelársky monitor")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.6, 0), "ZZT! -$420", Color(0.2, 0.92, 1.0), 62)
		"plant":
			AudioFX.play_sfx("bonk", 0.20, -4.0)
			FxSpawner.spawn_puff(root, global_position + Vector3(0, 0.4, 0), Color(0.22, 0.85, 0.35), 6, 0.7)
			GameManager.add_damage(260, "Šéfova palma")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.6, 0), "-$260", Color(0.35, 1.0, 0.45), 56)
		"coffee":
			AudioFX.play_sfx("bonk", 0.25, -5.0)
			FxSpawner.spawn_puff(root, global_position + Vector3(0, 0.2, 0), Color(0.45, 0.25, 0.12), 4, 0.5)
			GameManager.add_damage(18, "Šéfova káva (latte)")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.4, 0), "KÁVA! -$18", Color(1.0, 0.78, 0.3), 54)

	queue_free()
