class_name FxSpawner
extends RefCounted

# Static resource cache: eliminates per-explosion mesh & material allocation stutters!
static var _paper_mat: StandardMaterial3D = null
static var _paper_mesh: BoxMesh = null
static var _puff_mesh: SphereMesh = null
static var _core_mesh: SphereMesh = null
static var _ring_mesh: TorusMesh = null
static var _smoke_mesh: SphereMesh = null
static var _metal_mat: StandardMaterial3D = null
static var _spark_mat: StandardMaterial3D = null
static var _cyan_arc_mat: StandardMaterial3D = null


static func clear_cache() -> void:
	_paper_mat = null
	_paper_mesh = null
	_puff_mesh = null
	_core_mesh = null
	_ring_mesh = null
	_smoke_mesh = null
	_metal_mat = null
	_spark_mat = null
	_cyan_arc_mat = null


static func _ensure_fx_cache() -> void:
	if _paper_mat == null:
		_paper_mat = StandardMaterial3D.new()
		_paper_mat.albedo_color = Color(0.98, 0.98, 1.0)
		_paper_mat.roughness = 0.85
		_paper_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if _paper_mesh == null:
		_paper_mesh = BoxMesh.new()
		_paper_mesh.size = Vector3(0.24, 0.012, 0.32)
	if _puff_mesh == null:
		_puff_mesh = SphereMesh.new()
		_puff_mesh.radius = 0.25
		_puff_mesh.height = 0.5
		_puff_mesh.radial_segments = 8
		_puff_mesh.rings = 6
	if _core_mesh == null:
		_core_mesh = SphereMesh.new()
		_core_mesh.radius = 0.5
		_core_mesh.height = 1.0
		_core_mesh.radial_segments = 12
		_core_mesh.rings = 8
	if _ring_mesh == null:
		_ring_mesh = TorusMesh.new()
		_ring_mesh.inner_radius = 0.72
		_ring_mesh.outer_radius = 1.0
		_ring_mesh.rings = 16
	if _smoke_mesh == null:
		_smoke_mesh = SphereMesh.new()
		_smoke_mesh.radius = 0.38
		_smoke_mesh.height = 0.76
		_smoke_mesh.radial_segments = 8
		_smoke_mesh.rings = 6
	if _metal_mat == null:
		_metal_mat = StandardMaterial3D.new()
		_metal_mat.albedo_color = Color(0.15, 0.18, 0.24)
		_metal_mat.metallic = 0.88
		_metal_mat.roughness = 0.20
	if _spark_mat == null:
		_spark_mat = StandardMaterial3D.new()
		_spark_mat.albedo_color = Color(1.0, 0.82, 0.18)
		_spark_mat.emission_enabled = true
		_spark_mat.emission = Color(1.0, 0.64, 0.10)
		_spark_mat.emission_energy_multiplier = 5.2
		_spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if _cyan_arc_mat == null:
		_cyan_arc_mat = StandardMaterial3D.new()
		_cyan_arc_mat.albedo_color = Color(0.16, 0.95, 1.0)
		_cyan_arc_mat.emission_enabled = true
		_cyan_arc_mat.emission = Color(0.16, 0.95, 1.0)
		_cyan_arc_mat.emission_energy_multiplier = 4.6
		_cyan_arc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


static func spawn_paper_burst(parent: Node, world_pos: Vector3, count: int = 16, wind_dir: Vector3 = Vector3.UP) -> void:
	if parent == null:
		return
	_ensure_fx_cache()

	for i in range(count):
		var sheet := RigidBody3D.new()
		sheet.collision_layer = 0
		sheet.collision_mask = 1
		sheet.gravity_scale = 0.28
		sheet.linear_damp = 1.6
		sheet.angular_damp = 0.4
		var mi := MeshInstance3D.new()
		mi.mesh = _paper_mesh
		mi.material_override = _paper_mat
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
	_ensure_fx_cache()

	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = _puff_mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color.r, color.g, color.b, 0.85)
		mat.emission_enabled = true
		mat.emission = color
		mat.emission_energy_multiplier = 2.0
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		parent.add_child(mi)
		mi.global_position = world_pos + Vector3(randf_range(-0.35, 0.35), randf_range(-0.2, 0.35), randf_range(-0.35, 0.35))
		mi.scale = Vector3.ONE * 0.35
		var target_pos := mi.global_position + Vector3(randf_range(-1.5, 1.5), randf_range(0.4, 1.8), randf_range(-1.5, 1.5))
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "global_position", target_pos, 0.38).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "scale", Vector3.ONE * max_scale, 0.38)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.38)
		tw.chain().tween_callback(mi.queue_free)


static func spawn_zip_trail(parent: Node, from_pos: Vector3, to_pos: Vector3, color: Color = Color(0.12, 0.96, 1.0)) -> void:
	if parent == null:
		return
	var dist := from_pos.distance_to(to_pos)
	if dist < 0.2:
		return
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.08
	cm.bottom_radius = 0.18
	cm.height = dist
	mi.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, 0.82)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 4.4
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mi.material_override = mat
	parent.add_child(mi)
	mi.global_position = (from_pos + to_pos) * 0.5
	mi.look_at(to_pos, Vector3.UP)
	mi.rotate_object_local(Vector3.RIGHT, PI * 0.5)
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale:x", 0.04, 0.22)
	tw.tween_property(mi, "scale:z", 0.04, 0.22)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.22)
	tw.chain().tween_callback(mi.queue_free)


static func spawn_plasma_impact(parent: Node, hit_pos: Vector3) -> void:
	# Juicy crimson-orange plasma impact burst + momentary flash light!
	if parent == null:
		return
	_spawn_flash_light(parent, hit_pos, Color(1.0, 0.26, 0.14), 7.5, 9.0, 0.16)
	spawn_puff(parent, hit_pos, Color(1.0, 0.34, 0.12), 5, 0.85)
	spawn_puff(parent, hit_pos, Color(1.0, 0.90, 0.45), 3, 0.48)


static func spawn_shockwave_ring(parent: Node, center: Vector3, max_radius: float, col: Color) -> void:
	# Public expanding 3D shockwave ring for EMP, Flashbang, Bass Yeet, Air Slam, and Tornado!
	if parent == null:
		return
	_ensure_fx_cache()
	_spawn_flash_light(parent, center + Vector3(0, 0.4, 0), col, 10.0, max_radius * 2.2, 0.32)
	var ring := MeshInstance3D.new()
	ring.mesh = _ring_mesh
	var mr := StandardMaterial3D.new()
	mr.albedo_color = Color(col.r, col.g, col.b, 0.92)
	mr.emission_enabled = true
	mr.emission = col
	mr.emission_energy_multiplier = 4.8
	mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = mr
	parent.add_child(ring)
	ring.global_position = center
	ring.scale = Vector3(0.4, 0.25, 0.4)
	var twr := ring.create_tween()
	twr.set_parallel(true)
	twr.tween_property(ring, "scale", Vector3(max_radius, 0.16, max_radius), 0.38).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	twr.tween_property(mr, "albedo_color:a", 0.0, 0.40)
	twr.chain().tween_callback(ring.queue_free)


static func _spawn_flash_light(parent: Node, pos: Vector3, col: Color, energy: float, radius: float, duration: float) -> void:
	var ol := OmniLight3D.new()
	ol.light_color = col
	ol.light_energy = energy
	ol.omni_range = radius
	ol.omni_attenuation = 1.2
	parent.add_child(ol)
	ol.global_position = pos
	var tw := ol.create_tween()
	tw.tween_property(ol, "light_energy", 0.0, duration).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_callback(ol.queue_free)


static func _spawn_fireball_core(parent: Node, center: Vector3, max_radius: float, col_inner: Color, col_outer: Color) -> void:
	_ensure_fx_cache()
	# 1) Incandescent inner white-gold plasma core
	var core := MeshInstance3D.new()
	core.mesh = _core_mesh
	var m1 := StandardMaterial3D.new()
	m1.albedo_color = Color(col_inner.r, col_inner.g, col_inner.b, 0.95)
	m1.emission_enabled = true
	m1.emission = col_inner
	m1.emission_energy_multiplier = 6.5
	m1.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m1.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	core.material_override = m1
	parent.add_child(core)
	core.global_position = center
	core.scale = Vector3.ONE * 0.35
	var tw1 := core.create_tween()
	tw1.set_parallel(true)
	tw1.tween_property(core, "scale", Vector3.ONE * (max_radius * 0.72), 0.24).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw1.tween_property(m1, "albedo_color:a", 0.0, 0.28)
	tw1.chain().tween_callback(core.queue_free)

	# 2) Outer fiery crimson-orange plasma fireball
	var outer := MeshInstance3D.new()
	outer.mesh = _core_mesh
	var m2 := StandardMaterial3D.new()
	m2.albedo_color = Color(col_outer.r, col_outer.g, col_outer.b, 0.78)
	m2.emission_enabled = true
	m2.emission = col_outer
	m2.emission_energy_multiplier = 4.2
	m2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	outer.material_override = m2
	parent.add_child(outer)
	outer.global_position = center
	outer.scale = Vector3.ONE * 0.55
	var tw2 := outer.create_tween()
	tw2.set_parallel(true)
	tw2.tween_property(outer, "scale", Vector3.ONE * max_radius, 0.42).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw2.tween_property(m2, "albedo_color:a", 0.0, 0.44)
	tw2.chain().tween_callback(outer.queue_free)

	# 3) Horizontal 3D Shockwave Ring!
	var ring := MeshInstance3D.new()
	ring.mesh = _ring_mesh
	var mr := StandardMaterial3D.new()
	mr.albedo_color = Color(col_outer.r, col_outer.g, col_outer.b, 0.90)
	mr.emission_enabled = true
	mr.emission = col_outer
	mr.emission_energy_multiplier = 5.0
	mr.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mr.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring.material_override = mr
	parent.add_child(ring)
	ring.global_position = center
	ring.scale = Vector3(0.4, 0.25, 0.4)
	var twr := ring.create_tween()
	twr.set_parallel(true)
	twr.tween_property(ring, "scale", Vector3(max_radius * 1.45, 0.14, max_radius * 1.45), 0.40).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	twr.tween_property(mr, "albedo_color:a", 0.0, 0.42)
	twr.chain().tween_callback(ring.queue_free)


static func _spawn_smoke_billow(parent: Node, center: Vector3, count: int, max_scale: float) -> void:
	_ensure_fx_cache()
	for i in range(count):
		var mi := MeshInstance3D.new()
		mi.mesh = _smoke_mesh
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.08, 0.09, 0.12, 0.72)
		mat.roughness = 0.95
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mi.material_override = mat
		parent.add_child(mi)
		mi.global_position = center + Vector3(randf_range(-0.7, 0.7), randf_range(-0.2, 0.7), randf_range(-0.7, 0.7))
		mi.scale = Vector3.ONE * 0.65
		var target := mi.global_position + Vector3(randf_range(-2.2, 2.2), randf_range(1.6, 3.8), randf_range(-2.2, 2.2))
		var tw := mi.create_tween()
		tw.set_parallel(true)
		tw.tween_property(mi, "global_position", target, 0.95).set_ease(Tween.EASE_OUT)
		tw.tween_property(mi, "scale", Vector3.ONE * max_scale, 0.95)
		tw.tween_property(mat, "albedo_color:a", 0.0, 0.95)
		tw.chain().tween_callback(mi.queue_free)


static func spawn_robot_explosion(parent: Node, center: Vector3, launch_dir: Vector3, is_boss: bool = false) -> void:
	# FULL CYBERPUNK ROBOT DETONATION: Fireball Core + Shockwave Ring + Dynamic Room Flash Light + Billowing Smoke + Flying Armor & Sparks!
	if parent == null:
		return

	var radius := 6.8 if is_boss else 4.2
	_spawn_flash_light(parent, center + Vector3(0, 0.5, 0), Color(1.0, 0.52, 0.12), 18.0 if is_boss else 11.5, 24.0 if is_boss else 16.0, 0.48 if is_boss else 0.34)
	_spawn_fireball_core(parent, center, radius, Color(1.0, 0.96, 0.72), Color(1.0, 0.36, 0.06))
	_spawn_smoke_billow(parent, center + Vector3(0, 0.4, 0), 8 if is_boss else 5, 2.4 if is_boss else 1.6)
	spawn_puff(parent, center, Color(0.14, 0.94, 1.0), 8 if is_boss else 5, 1.6 if is_boss else 1.0)
	spawn_puff(parent, center, Color(1.0, 0.56, 0.08), 8 if is_boss else 5, 1.5 if is_boss else 1.0)

	# Multi-stage chain explosions for Mech Bosses!
	if is_boss:
		for delay_idx in [1, 2]:
			var off := Vector3(randf_range(-1.6, 1.6), randf_range(0.4, 2.0), randf_range(-1.6, 1.6))
			var tw_chain := parent.create_tween()
			tw_chain.tween_interval(float(delay_idx) * 0.13)
			tw_chain.tween_callback(func():
				if is_instance_valid(parent):
					_spawn_fireball_core(parent, center + off, 5.2, Color(1.0, 0.94, 0.65), Color(1.0, 0.24, 0.06))
					_spawn_flash_light(parent, center + off, Color(1.0, 0.42, 0.10), 15.0, 22.0, 0.35)
					_spawn_smoke_billow(parent, center + off, 4, 2.2)
			)

	_ensure_fx_cache()
	var piece_count := 20 if is_boss else 12
	var dir := launch_dir.normalized() if launch_dir.length() > 0.1 else Vector3.UP
	for i in range(piece_count):
		var rb := RigidBody3D.new()
		rb.collision_layer = 0
		rb.collision_mask = 1
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		var kind := i % 3
		if kind == 0:
			bm.size = Vector3(0.08, 0.08, 0.44)
			mi.material_override = _spark_mat
		elif kind == 1:
			bm.size = Vector3(0.07, 0.07, 0.36)
			mi.material_override = _cyan_arc_mat
		else:
			bm.size = Vector3(randf_range(0.22, 0.48), randf_range(0.08, 0.22), randf_range(0.22, 0.44))
			mi.material_override = _metal_mat
		mi.mesh = bm
		rb.add_child(mi)
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = bm.size
		cs.shape = bs
		rb.add_child(cs)
		parent.add_child(rb)
		rb.global_position = center + Vector3(randf_range(-0.5, 0.5), randf_range(-0.2, 0.8), randf_range(-0.5, 0.5))
		rb.linear_velocity = dir * randf_range(7.0, 18.0) + Vector3(randf_range(-10.0, 10.0), randf_range(4.0, 13.0), randf_range(-10.0, 10.0))
		rb.angular_velocity = Vector3(randf_range(-20, 20), randf_range(-20, 20), randf_range(-20, 20))
		var tw := rb.create_tween()
		tw.tween_interval(2.6)
		tw.tween_callback(rb.queue_free)
