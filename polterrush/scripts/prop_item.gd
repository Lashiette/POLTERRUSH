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
var _is_combo_glow: bool = false
var _spark_timer: float = 0.0


func _ready() -> void:
	add_to_group("props")
	collision_layer = 4 # Layer 3: Props
	collision_mask = 1 | 2 | 4 | 16 | 64 # Environment, Glass, Props, Enemies, Outer Window Bounds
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
			shape.size = Vector3(0.78, 1.48, 0.78)
		"extinguisher", "gas_canister":
			shape.size = Vector3(0.56, 0.98, 0.56)
		"chair":
			shape.size = Vector3(0.84, 1.08, 0.84)
		"deep_fryer":
			shape.size = Vector3(0.88, 0.96, 0.88)
		"microwave":
			shape.size = Vector3(0.86, 0.62, 0.66)
		"toaster", "blender", "coffee_machine", "radio":
			shape.size = Vector3(0.64, 0.58, 0.54)
		"tv":
			shape.size = Vector3(1.20, 0.88, 0.42)
		"laptop":
			shape.size = Vector3(0.58, 0.42, 0.50)
		"sofa":
			shape.size = Vector3(1.55, 0.98, 0.96)
		"speaker":
			shape.size = Vector3(0.68, 1.05, 0.68)
		"floor_lamp":
			shape.size = Vector3(0.62, 1.55, 0.62)
		"ceiling_fan":
			shape.size = Vector3(0.95, 0.48, 0.95)
		"washer":
			shape.size = Vector3(0.92, 1.05, 0.92)
		"crate":
			shape.size = Vector3(0.76, 0.72, 0.76)
		_:
			shape.size = Vector3(0.74, 0.84, 0.74)
	col.shape = shape
	add_child(col)

	_visual = PropFactory.build_prop_visual(prop_type)
	add_child(_visual)

	_highlight_ring = MeshInstance3D.new()
	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.56
	ring_mesh.outer_radius = 0.68
	_highlight_ring.mesh = ring_mesh
	var ring_mat := StandardMaterial3D.new()
	ring_mat.albedo_color = Color(0.12, 0.96, 1.0)
	ring_mat.emission_enabled = true
	ring_mat.emission = Color(0.12, 0.96, 1.0)
	ring_mat.emission_energy_multiplier = 3.2
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_highlight_ring.material_override = ring_mat
	_highlight_ring.position = Vector3(0, -0.22, 0)
	_highlight_ring.visible = false
	add_child(_highlight_ring)


func set_highlighted(enabled: bool, color: Color = Color(0.12, 0.96, 1.0)) -> void:
	_is_highlighted = enabled
	_refresh_ring(color)


func set_combo_partner_glow(enabled: bool) -> void:
	_is_combo_glow = enabled
	if not _is_highlighted:
		_refresh_ring(Color(1.0, 0.86, 0.12))


func _refresh_ring(color: Color) -> void:
	if _highlight_ring == null:
		return
	var show := _is_highlighted or _is_combo_glow
	_highlight_ring.visible = show
	if show:
		var use_col := color if _is_highlighted else Color(1.0, 0.86, 0.12)
		_highlight_ring.scale = Vector3.ONE * (1.25 if _is_combo_glow else 1.0)
		var mat := _highlight_ring.material_override as StandardMaterial3D
		if mat != null:
			mat.albedo_color = use_col
			mat.emission = use_col


func launch_as_projectile(velocity: Vector3, combo_id: String = "", combo_name: String = "") -> void:
	is_lethal_projectile = true
	projectile_timer = 2.8
	armed_combo_id = combo_id
	armed_combo_name = combo_name
	collision_layer = 4 | 32 # Props + Projectiles
	linear_velocity = velocity
	angular_velocity = Vector3(randf_range(-10.0, 10.0), randf_range(-10.0, 10.0), randf_range(-10.0, 10.0))


func _physics_process(delta: float) -> void:
	if (_is_highlighted or _is_combo_glow) and _highlight_ring != null:
		_highlight_ring.rotate_y(delta * (6.2 if _is_combo_glow else 4.5))

	if is_lethal_projectile:
		projectile_timer -= delta
		if not armed_combo_id.is_empty():
			_spark_timer -= delta
			if _spark_timer <= 0.0:
				_spark_timer = 0.09
				var c := _get_combo_color(armed_combo_id)
				var root := get_tree().current_scene
				if root != null:
					FxSpawner.spawn_puff(root, global_position, c, 2, 0.42)
		if projectile_timer <= 0.0 or linear_velocity.length() < 3.5:
			is_lethal_projectile = false
			armed_combo_id = ""
			collision_layer = 4


func _get_combo_color(cid: String) -> Color:
	match cid:
		"plasma_microwave", "sonic_plasma":
			return Color(0.78, 0.22, 1.0)
		"grease_fireball":
			return Color(1.0, 0.36, 0.05)
		"rocket_torpedo":
			return Color(1.0, 0.20, 0.14)
		"metal_beyblade":
			return Color(0.28, 1.0, 0.58)
		"flashbang_smoke":
			return Color(1.0, 0.92, 0.35)
		"centrifuge_cannon":
			return Color(0.55, 0.85, 1.0)
		"tv_shortcircuit", "electro_shock":
			return Color(0.15, 0.95, 1.0)
		_:
			return Color(0.15, 0.95, 1.0)


func _on_body_entered(body: Node) -> void:
	if not is_lethal_projectile:
		return

	var speed := linear_velocity.length()
	var speed_kmh := speed * 3.6
	var data := ComboSystem.get_prop(prop_type)

	if body.has_method("shatter") and speed > 7.5:
		body.shatter(global_position, linear_velocity.normalized())
		if not armed_combo_id.is_empty() or prop_type == "gas_canister" or GameManager.has_perk("volatile_props"):
			detonate_combo(global_position)
		return

	if body.has_method("take_lethal_hit") and speed > 5.5:
		if not armed_combo_id.is_empty() or prop_type == "gas_canister" or GameManager.has_perk("volatile_props"):
			detonate_combo(body.global_position)
		else:
			# Thrown [EMP] props (Laptop, TV, Radio, Floor Lamp, Microwave) shatter Riot/Boss Shields on direct hit!
			if String(data.get("role", "")) == "EMP" and body.has_method("shatter_shield"):
				body.shatter_shield(3.5)
			AudioFX.play_sfx(String(data["sfx"]))
			ComicPopup.spawn(get_tree().current_scene, body.global_position + Vector3(0, 1.4, 0), String(data["onomatopoeia"]), data["color"], 64)
			body.take_lethal_hit(linear_velocity.normalized() * maxf(speed * 0.9, 18.0), String(data["name"]), speed_kmh, String(data.get("role", "")) == "EMP", global_position)
			shatter_prop()
		return

	if (not armed_combo_id.is_empty() or prop_type == "gas_canister" or GameManager.has_perk("volatile_props")) and speed > 7.5:
		detonate_combo(global_position)


func detonate_combo(center: Vector3) -> void:
	var cid := armed_combo_id if not armed_combo_id.is_empty() else "gas_bomb"
	var cname := armed_combo_name if not armed_combo_name.is_empty() else "Plynová bomba"
	armed_combo_id = ""

	var perk_mult := 1.45 if GameManager.has_perk("chain_blast") else 1.0
	var base_radius := 13.5 if cid in ["electro_shock", "grease_fireball", "sonic_plasma", "tv_shortcircuit"] else 11.8
	var radius := base_radius * perk_mult
	var blast_color := _get_combo_color(cid)
	var blast_sfx := "zap" if cid in ["electro_shock", "tv_shortcircuit", "metal_beyblade"] else "robot_explode"
	var blast_text := "BOOM!"
	match cid:
		"plasma_microwave": blast_text = "DING! KABOOM!"
		"electro_shock": blast_text = "ZAP! 10,000V!"
		"sonic_plasma": blast_text = "SONIC BOOM!"
		"tv_shortcircuit": blast_text = "SHORT CIRCUIT!"
		"flashbang_smoke": blast_text = "FLASHBANG!"
		"grease_fireball": blast_text = "INFERNO!"
		"rocket_torpedo": blast_text = "TORPEDO!"
		"metal_beyblade": blast_text = "BEYBLADE!"
		"centrifuge_cannon": blast_text = "CENTRIFUGE!"

	AudioFX.play_sfx("ding", 0.04, 2.0)
	AudioFX.play_sfx(blast_sfx, 0.06, 3.4)
	var root := get_tree().current_scene
	ComicPopup.spawn(root, center + Vector3(0, 1.8, 0), blast_text, blast_color, 126)
	FxSpawner.spawn_shockwave_ring(root, center + Vector3(0, 0.5, 0), radius * 0.92, blast_color)
	FxSpawner.spawn_robot_explosion(root, center, Vector3.UP, false)
	_spawn_blast_sphere(center, radius * 0.68, blast_color)
	GameManager.add_damage(5400, "ZAKÁZANÉ KOMBO: " + cname)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var dist: float = enemy.global_position.distance_to(center)
		if dist <= radius and enemy.has_method("take_lethal_hit"):
			var dir: Vector3 = (enemy.global_position - center).normalized() + Vector3(0, 0.65, 0)
			enemy.take_lethal_hit(dir.normalized() * 28.0, cname, 132.0, true, center)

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
	mat.emission_energy_multiplier = 4.2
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
		FxSpawner.spawn_puff(root, global_position, data["color"], 5, 0.75)
	queue_free()
