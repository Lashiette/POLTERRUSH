class_name OfficeClutter
extends Area3D

@export var clutter_type: String = "paper_stack" # "paper_stack", "monitor", "plant", "coffee"

var _destroyed: bool = false


func _ready() -> void:
	add_to_group("clutter")
	collision_layer = 0
	collision_mask = 8 | 32
	monitoring = true
	monitorable = false

	var col := CollisionShape3D.new()
	var sp := SphereShape3D.new()
	sp.radius = 1.65 if clutter_type == "paper_stack" else 1.30
	col.shape = sp
	add_child(col)

	_build_visual()
	body_entered.connect(_on_body_entered)


func _build_visual() -> void:
	match clutter_type:
		"monitor":
			var m := PropFactory.build_decor_glb("computerScreen.glb", 0.56, 180.0)
			if m != null:
				add_child(m)
				return
		"plant":
			var p := PropFactory.build_decor_glb("pottedPlant.glb", 1.15, randf_range(0, 360))
			if p != null:
				add_child(p)
				return
		"coffee":
			var c := PropFactory.build_decor_glb("kitchenCoffeeMachine.glb", 0.42, randf_range(0, 360))
			if c != null:
				add_child(c)
				return
		"paper_stack":
			var white := PropFactory.make_toon_material(Color(0.95, 0.97, 1.0), 0.0, 0.65, Color.BLACK, 0.0, 0.014)
			var folder := PropFactory.make_toon_material(Color(1.0, 0.72, 0.14), 0.0, 0.55, Color(1.0, 0.65, 0.1), 0.25, 0.015)
			_add_box(Vector3(0.38, 0.14, 0.46), Vector3(0, 0.07, 0), white, Vector3(0, 8, 0))
			_add_box(Vector3(0.40, 0.04, 0.48), Vector3(0.03, 0.16, -0.02), folder, Vector3(0, -14, 0))


func _add_box(size: Vector3, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation_degrees = rot_deg
	add_child(mi)


func _on_body_entered(body: Node3D) -> void:
	if _destroyed:
		return
	var vel := Vector3.UP * 4.0
	if body is CharacterBody3D:
		if body.velocity.length() < 5.5:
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
			GameManager.add_damage(450, "4K Kancelársky monitor")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.6, 0), "ZZT! -$450", Color(0.2, 0.92, 1.0), 62)
		"plant":
			AudioFX.play_sfx("bonk", 0.20, -4.0)
			FxSpawner.spawn_puff(root, global_position + Vector3(0, 0.4, 0), Color(0.22, 0.85, 0.35), 6, 0.7)
			GameManager.add_damage(260, "Šéfova palma")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.6, 0), "-$260", Color(0.35, 1.0, 0.45), 56)
		"coffee":
			AudioFX.play_sfx("bonk", 0.25, -5.0)
			FxSpawner.spawn_puff(root, global_position + Vector3(0, 0.2, 0), Color(0.55, 0.30, 0.12), 4, 0.5)
			GameManager.add_damage(320, "Kávovar šéfa")
			ComicPopup.spawn(root, global_position + Vector3(0, 0.4, 0), "KÁVA! -$320", Color(1.0, 0.78, 0.3), 56)

	queue_free()
