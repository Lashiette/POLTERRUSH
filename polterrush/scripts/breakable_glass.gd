class_name BreakableGlass
extends StaticBody3D

@export var pane_size: Vector3 = Vector3(4.0, 3.2, 0.14)
var _broken: bool = false


func _ready() -> void:
	add_to_group("glass")
	collision_layer = 2 # Layer 2: Glass
	collision_mask = 1 | 4 | 8 | 32
	_build_mesh()


func _build_mesh() -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = pane_size
	col.shape = shape
	add_child(col)

	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = pane_size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.88, 1.0, 0.34)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.roughness = 0.08
	mat.metallic = 0.25
	mat.emission_enabled = true
	mat.emission = Color(0.25, 0.78, 1.0)
	mat.emission_energy_multiplier = 0.25
	mi.material_override = mat
	add_child(mi)

	# Crisp dark architectural frame top & bottom
	var frame_mat := PropFactory.make_toon_material(Color(0.16, 0.18, 0.22), 0.2, 0.5, Color.BLACK, 0.0, 0.0)
	for y_off in [-pane_size.y * 0.5 + 0.06, pane_size.y * 0.5 - 0.06]:
		var f := MeshInstance3D.new()
		var fmesh := BoxMesh.new()
		fmesh.size = Vector3(pane_size.x + 0.04, 0.12, pane_size.z + 0.06)
		f.mesh = fmesh
		f.material_override = frame_mat
		f.position = Vector3(0, y_off, 0)
		add_child(f)


func shatter(hit_pos: Vector3, impulse_dir: Vector3) -> void:
	if _broken:
		return
	_broken = true
	AudioFX.play_sfx("glass", 0.14, 1.0)
	GameManager.add_damage(850, "Sklenená kancelárska stena")

	var root := get_tree().current_scene
	if root != null:
		ComicPopup.spawn(root, global_position + Vector3(0, 0.5, 0), "CRASH! -$850", Color(0.55, 0.92, 1.0), 68)
		var shard_mat := StandardMaterial3D.new()
		shard_mat.albedo_color = Color(0.65, 0.94, 1.0, 0.65)
		shard_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shard_mat.roughness = 0.1
		var dir := impulse_dir.normalized() if impulse_dir.length() > 0.1 else Vector3(0, 0.2, -1)

		for i in range(9):
			var shard := RigidBody3D.new()
			shard.collision_layer = 0
			shard.collision_mask = 1
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(randf_range(0.25, 0.65), randf_range(0.25, 0.65), 0.06)
			mi.mesh = bm
			mi.material_override = shard_mat
			shard.add_child(mi)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = bm.size
			cs.shape = bs
			shard.add_child(cs)
			root.add_child(shard)
			shard.global_position = global_position + Vector3(randf_range(-pane_size.x * 0.35, pane_size.x * 0.35), randf_range(-pane_size.y * 0.35, pane_size.y * 0.35), 0.0)
			var spread := Vector3(randf_range(-3.5, 3.5), randf_range(1.5, 6.0), randf_range(-3.5, 3.5))
			shard.linear_velocity = dir * randf_range(8.0, 16.0) + spread
			shard.angular_velocity = Vector3(randf_range(-14, 14), randf_range(-14, 14), randf_range(-14, 14))
			var tw := shard.create_tween()
			tw.tween_interval(1.5)
			tw.tween_callback(shard.queue_free)

	queue_free()
