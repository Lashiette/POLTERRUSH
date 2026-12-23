class_name PropItem
extends RigidBody3D

@export var prop_type: String = "chair"

var is_lethal_projectile: bool = false
var projectile_timer: float = 0.0
var armed_combo_id: String = ""
var armed_combo_name: String = ""
var durability: int = 2
var _visual: Node3D = null
var _highlight_ring: MeshInstance3D = null
var _is_highlighted: bool = false
var _spark_timer: float = 0.0


func _ready() -> void:
	add_to_group("props")
	collision_layer = 4 # Layer 3: Props
	collision_mask = 1 | 2 | 4 | 16 # Environment, Glass, Props, Enemies
	contact_monitor = true
	max_contacts_reported = 6
	continuous_cd = true
	mass = 2.5
	linear_damp = 0.35
	angular_damp = 0.6

	var data := ComboSystem.get_prop(prop_type)
	durability = int(data["durability"])

	if get_child_count() == 0:
		_build_collider_and_visual()
	body_entered.connect(_on_body_entered)


func _build_collider_and_visual() -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	match prop_type:
		"water_cooler":
			shape.size = Vector3(0.70, 1.55, 0.70)
		"extinguisher":
			shape.size = Vector3(0.50, 0.96, 0.50)
		"chair":
			shape.size = Vector3(0.80, 1.05, 0.80)
		"microwave":
			shape.size = Vector3(0.90, 0.60, 0.66)
		"toaster":
			shape.size = Vector3(0.68, 0.55, 0.48)
		_:
			shape.size = Vector3(0.75, 0.85, 0.75)
	col.shape = shape
	add_child(col)

	_visual = PropFactory.build_prop_visual(prop_type)
	add_child(_visual)

	_highlight_ring = MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.55
	ring_mesh.outer_radius = 0.66
	_highlight_ring.mesh = ring_mesh
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.12, 0.96, 1.0)
	ring_mat.emission_enabled = true
	ring_mat.emission = Color(0.12, 0.96, 1.0)
	ring_mat.emission_energy_multiplier = 3.0
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_ring.material_override = ring_mat
	_highlight_ring.position = Vector3(0, -0.25, 0)
	_highlight_ring.visible = false
	add_child(_highlight_ring)


func set_highlighted(enabled: bool, color: Color = Color(0.12, 0.96, 1.0)) -> void:
	_is_highlighted = enabled
	if _highlight_ring != null:
		_highlight_ring.visible = enabled
		var mat := _highlight_ring.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color = color
			mat.emission = color


func launch_as_projectile(velocity: Vector3, combo_id: String = "", combo_name: String = "") -> void:
	is_lethal_projectile = true
	projectile_timer = 2.6
	armed_combo_id = combo_id
	armed_combo_name = combo_name
	collision_layer = 4 | 32 # Props + Projectiles
	linear_velocity = velocity
	angular_velocity = Vector3(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))


func _physics_process(delta: float) -> void:
	if _is_highlighted and _highlight_ring != null:
		_highlight_ring.rotate_y(delta * 4.5)

	if is_lethal_projectile:
		projectile_timer -= delta
		if not armed_combo_id.is_empty():
			_spark_timer -= delta
			if _spark_timer <= 0.0:
				_spark_timer = 0.14
				var c := Color(0.85, 0.25, 1.0) if armed_combo_id == "plasma_microwave" else Color(0.15, 0.95, 1.0)
				ComicPopup.spawn(get_tree().current_scene, global_position, "⚡", c, 54)
		if projectile_timer <= 0.0 or linear_velocity.length() < 3.5:
			is_lethal_projectile = false
			armed_combo_id = ""
			collision_layer = 4


func _on_body_entered(body: Node) -> void:
	if not is_lethal_projectile:
		return

	var speed := linear_velocity.length()
	var speed_kmh := speed * 3.6
	var data := ComboSystem.get_prop(prop_type)

	if body.has_method("shatter") and speed > 8.0:
		body.shatter(global_position, linear_velocity.normalized())
		if not armed_combo_id.is_empty():
			detonate_combo(global_position)
		return

	if body.has_method("take_lethal_hit") and speed > 6.0:
		if not armed_combo_id.is_empty():
			detonate_combo(body.global_position)
		else:
			AudioFX.play_sfx(String(data["sfx"]))
			ComicPopup.spawn(get_tree().current_scene, body.global_position + Vector3(0, 1.2, 0), String(data["onomatopoeia"]), data["color"], 92)
			body.take_lethal_hit(linear_velocity.normalized() * maxf(speed * 0.9, 18.0), String(data["name"]), speed_kmh, false)
			shatter_prop()
		return

	if not armed_combo_id.is_empty() and speed > 8.0:
		detonate_combo(global_position)


func detonate_combo(center: Vector3) -> void:
	if armed_combo_id.is_empty():
		return
	var cid := armed_combo_id
	var cname := armed_combo_name
	armed_combo_id = ""
	var radius := 10.5 if cid == "electro_shock" else 9.0
	var blast_color := Color(0.78, 0.22, 1.0) if cid == "plasma_microwave" else Color(0.15, 0.95, 1.0)
	var blast_sfx := "explosion" if cid == "plasma_microwave" else "zap"
	var blast_text := "DING! KABOOM!" if cid == "plasma_microwave" else "ZAP! 10,000V!"

	AudioFX.play_sfx("ding", 0.04, 2.0)
	AudioFX.play_sfx(blast_sfx, 0.08, 3.0)
	ComicPopup.spawn(get_tree().current_scene, center + Vector3(0, 1.5, 0), blast_text, blast_color, 118)
	_spawn_blast_sphere(center, radius * 0.65, blast_color)
	GameManager.add_damage(3200, "ZAKÁZANÉ KOMBO: " + cname)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var dist: float = enemy.global_position.distance_to(center)
		if dist <= radius and enemy.has_method("take_lethal_hit"):
			var dir: Vector3 = (enemy.global_position - center).normalized() + Vector3(0, 0.65, 0)
			enemy.take_lethal_hit(dir.normalized() * 28.0, cname, 128.0, true)

	for glass in get_tree().get_nodes_in_group("glass"):
		if is_instance_valid(glass) and glass.global_position.distance_to(center) <= radius:
			if glass.has_method("shatter"):
				glass.shatter(center, (glass.global_position - center).normalized())

	shatter_prop()


func _spawn_blast_sphere(center: Vector3, max_radius: float, color: Color) -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	mi.mesh = sm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color.r, color.g, color.b, 0.55)
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 4.0
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	root.add_child(mi)
	mi.global_position = center
	mi.scale = Vector3.ONE * 0.3
	var tw := root.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * max_radius, 0.28).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.28)
	tw.chain().tween_callback(mi.queue_free)


func shatter_prop() -> void:
	var data := ComboSystem.get_prop(prop_type)
	GameManager.add_damage(int(data["value"]), String(data["name"]))
	var root := get_tree().current_scene
	if root != null:
		ComicPopup.spawn(root, global_position + Vector3(0, 0.6, 0), "-$%d" % int(data["value"]), Color(1.0, 0.92, 0.2), 64)
		for i in range(5):
			var shard := RigidBody3D.new()
			shard.collision_layer = 0
			shard.collision_mask = 1
			var mi := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3.ONE * randf_range(0.14, 0.28)
			mi.mesh = bm
			mi.material_override = PropFactory.make_toon_material(data["color"], 0.1, 0.5, Color.BLACK, 0.0, 0.015)
			shard.add_child(mi)
			var cs := CollisionShape3D.new()
			var bs := BoxShape3D.new()
			bs.size = bm.size
			cs.shape = bs
			shard.add_child(cs)
			root.add_child(shard)
			shard.global_position = global_position + Vector3(randf_range(-0.3, 0.3), randf_range(0.0, 0.4), randf_range(-0.3, 0.3))
			shard.linear_velocity = Vector3(randf_range(-7.0, 7.0), randf_range(3.0, 8.5), randf_range(-7.0, 7.0))
			shard.angular_velocity = Vector3(randf_range(-12, 12), randf_range(-12, 12), randf_range(-12, 12))
			var tw := shard.create_tween()
			tw.tween_interval(1.6)
			tw.tween_callback(shard.queue_free)
	queue_free()
