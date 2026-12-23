class_name FxSpawner
extends RefCounted


static func spawn_paper_burst(parent: Node, world_pos: Vector3, count: int = 16, wind_dir: Vector3 = Vector3.UP) -> void:
	if parent == null:
		return
	var paper_mat := StandardMaterial3D.new()
	paper_mat.albedo_color = Color(0.98, 0.98, 1.0)
	paper_mat.roughness = 0.85
	paper_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.24, 0.012, 0.32)

	for i in range(count):
		var sheet := RigidBody3D.new()
		sheet.collision_layer = 0
		sheet.collision_mask = 1
		sheet.gravity_scale = 0.28 # Fluttering light paper!
		sheet.linear_damp = 1.6
		sheet.angular_damp = 0.4
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = paper_mat
		sheet.add_child(mi)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.24, 0.03, 0.32)
		cs.shape = bs
		sheet.add_child(cs)
		parent.add_child(sheet)
		sheet.global_position = world_pos + Vector3(randf_range(-0.35, 0.35), randf_range(0.05, 0.35), randf_range(-0.35, 0.35))
		var spread := Vector3(randf_range(-4.5, 4.5), randf_range(2.8, 7.5), randf_range(-4.5, 4.5))
		sheet.linear_velocity = wind_dir.normalized() * randf_range(3.0, 9.0) + spread
		sheet.angular_velocity = Vector3(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))
		var tw := sheet.create_tween()
		tw.tween_interval(2.6)
		tw.tween_callback(sheet.queue_free)


static func spawn_puff(parent: Node, world_pos: Vector3, color: Color, count: int = 5, max_scale: float = 0.7) -> void:
	if parent == null:
		return
	var mesh := SphereMesh.new()
	mesh.radius = 0.25
	mesh.height = 0.5
	mesh.radial_segments = 8
	mesh.rings = 6

	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color.r, color.g, color.b, 0.85)
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 1.8
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		parent.add_child(mi)
		mi.global_position = world_pos + Vector3(randf_range(-0.35, 0.35), randf_range(-0.2, 0.35), randf_range(-0.35, 0.35))
		mi.scale = Vector3.ONE * 0.35
		var target_pos := mi.global_position + Vector3(randf_range(-1.4, 1.4), randf_range(0.4, 1.6), randf_range(-1.4, 1.4))
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "global_position", target_pos, 0.35).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "scale", Vector3.ONE * max_scale, 0.35)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.35)
		tw.chain().tween_callback(mi.queue_free)


static func spawn_zip_trail(parent: Node, from_pos: Vector3, to_pos: Vector3, color: Color = Color(0.12, 0.96, 1.0)) -> void:
	if parent == null:
		return
	var dist := from_pos.distance_to(to_pos)
	if dist < 0.2:
		return
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.09
	cm.bottom_radius = 0.22
	cm.height = dist
	mi.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, 0.78)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 4.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	parent.add_child(mi)
	mi.global_position = (from_pos + to_pos) * 0.5
	mi.look_at(to_pos, Vector3.UP)
	mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale:x", 0.05, 0.26)
	tw.tween_property(mi, "scale:z", 0.05, 0.26)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.26)
	tw.chain().tween_callback(mi.queue_free)


static func spawn_robot_explosion(parent: Node, center: Vector3, launch_dir: Vector3, is_boss: bool = false) -> void:
	# Explosive burst of flying dark steel armor plates + glowing electric coolant sparks!
	if parent == null:
		return
	spawn_puff(parent, center, Color(0.14, 0.94, 1.0), 10 if is_boss else 6, 1.4 if is_boss else 0.9)
	spawn_puff(parent, center, Color(1.0, 0.48, 0.08), 8 if is_boss else 5, 1.2 if is_boss else 0.8)

	var metal_mat := StandardMaterial3D.new()
	metal_mat.albedo_color = Color(0.16, 0.19, 0.25)
	metal_mat.metallic = 0.85
	metal_mat.roughness = 0.22

	var spark_mat := StandardMaterial3D.new()
	spark_mat.albedo_color = Color(1.0, 0.82, 0.20)
	spark_mat.emission_enabled = true
	spark_mat.emission = Color(1.0, 0.72, 0.14)
	spark_mat.emission_energy_multiplier = 4.5
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var piece_count := 16 if is_boss else 10
	var dir := launch_dir.normalized() if launch_dir.length() > 0.1 else Vector3.UP
	for i in range(piece_count):
		var rb := RigidBody3D.new()
		rb.collision_layer = 0
		rb.collision_mask = 1
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var is_spark := (i % 2 == 0)
		bm.size = Vector3(0.08, 0.08, 0.34) if is_spark else Vector3(randf_range(0.18, 0.38), randf_range(0.08, 0.20), randf_range(0.18, 0.36))
		mi.mesh = bm
		mi.material_override = spark_mat if is_spark else metal_mat
		rb.add_child(mi)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = bm.size
		cs.shape = bs
		rb.add_child(cs)
		parent.add_child(rb)
		rb.global_position = center + Vector3(randf_range(-0.4, 0.4), randf_range(-0.2, 0.6), randf_range(-0.4, 0.4))
		rb.linear_velocity = dir * randf_range(6.0, 16.0) + Vector3(randf_range(-8.0, 8.0), randf_range(3.0, 11.0), randf_range(-8.0, 8.0))
		rb.angular_velocity = Vector3(randf_range(-18, 18), randf_range(-18, 18), randf_range(-18, 18))
		var tw := rb.create_tween()
		tw.tween_interval(2.4)
		tw.tween_callback(rb.queue_free)
