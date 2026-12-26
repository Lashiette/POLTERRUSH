class_name BreakableGlass
extends StaticBody3D

static var _rain_shader: Shader = null

@export var pane_size: Vector3 = Vector3(4.0, 3.2, 0.14)
@export var is_exterior_window: bool = false
@export var accent_color: Color = Color(0.10, 0.92, 1.0)
var _broken: bool = false


static func clear_cache() -> void:
	_rain_shader = null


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
	if is_exterior_window:
		if _rain_shader == null:
			_rain_shader = load("res://shaders/rain_window.gdshader")
		var rain_mat := ShaderMaterial.new()
		rain_mat.shader = _rain_shader
		rain_mat.set_shader_parameter("rain_color", accent_color)
		mi.material_override = rain_mat
	else:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.55, 0.88, 1.0, 0.28)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.roughness = 0.06
		mat.metallic = 0.30
		mat.emission_enabled = true
		mat.emission = accent_color
		mat.emission_energy_multiplier = 0.22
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
	AudioFX.play_sfx("glass", 0.12, 2.2 if is_exterior_window else 1.2)
	var dmg_val := 2200 if is_exterior_window else 850
	var dmg_label := "Panoramatické okno mrakodrapu" if is_exterior_window else "Sklenená kancelárska stena"
	GameManager.add_damage(dmg_val, dmg_label)
	if GameManager.has_perk("glass_vampire"):
		for p in get_tree().get_nodes_in_group("player"):
			if is_instance_valid(p) and p.has_method("on_glass_vampire_trigger"):
				p.on_glass_vampire_trigger()

	var root := get_tree().current_scene
	if root != null:
		var pop_txt := "WINDOW BREACH! -$2,200" if is_exterior_window else "CRASH! -$850"
		ComicPopup.spawn(root, hit_pos + Vector3(0, 0.6, 0), pop_txt, Color(0.45, 0.94, 1.0), 82 if is_exterior_window else 64)
		var shard_mat := StandardMaterial3D.new()
		shard_mat.albedo_color = Color(0.68, 0.95, 1.0, 0.72)
		shard_mat.emission_enabled = true
		shard_mat.emission = accent_color
		shard_mat.emission_energy_multiplier = 0.65
		shard_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		shard_mat.roughness = 0.06
		var dir := impulse_dir.normalized() if impulse_dir.length() > 0.1 else Vector3(0, 0.2, -1)
		var shard_count := 16 if is_exterior_window else 12

		for i in range(shard_count):
			var shard := RigidBody3D.new()
			shard.collision_layer = 0
			shard.collision_mask = 1
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(randf_range(0.22, 0.68), randf_range(0.22, 0.72), 0.05)
			mi.mesh = bm
			mi.material_override = shard_mat
			shard.add_child(mi)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = bm.size
			cs.shape = bs
			shard.add_child(cs)
			root.add_child(shard)
			var local_off := Vector3(
				randf_range(-pane_size.x * 0.38, pane_size.x * 0.38),
				randf_range(-pane_size.y * 0.38, pane_size.y * 0.38),
				randf_range(-pane_size.z * 0.35, pane_size.z * 0.35)
			)
			shard.global_position = to_global(local_off)
			var spread := Vector3(randf_range(-4.5, 4.5), randf_range(1.2, 6.8), randf_range(-4.5, 4.5))
			shard.linear_velocity = dir * randf_range(10.0, 20.0) + spread
			shard.angular_velocity = Vector3(randf_range(-16, 16), randf_range(-16, 16), randf_range(-16, 16))
			var tw := shard.create_tween()
			tw.tween_interval(2.0)
			tw.tween_callback(shard.queue_free)

	queue_free()
