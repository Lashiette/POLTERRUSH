class_name GhostHunter
extends CharacterBody3D

@export var hunter_type: String = "sweeper" # "sweeper" or "sniper"

const GRAVITY: float = 24.0
var _is_dead: bool = false
var _visual: Node3D
var _laser_mesh: MeshInstance3D = null
var _vacuum_cone: MeshInstance3D = null

var _aim_timer: float = 0.0
var _shot_cooldown: float = 1.0
var _hit_cooldown: float = 0.0
var _anim_time: float = 0.0
var _left_leg: Node3D = null
var _right_leg: Node3D = null
var _upper_body: Node3D = null


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 16 # Layer 5: Enemies
	collision_mask = 1 | 2 | 16

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.9
	col.shape = cap
	col.position = Vector3(0, 0.95, 0)
	add_child(col)

	_visual = PropFactory.build_hunter_visual(hunter_type)
	add_child(_visual)
	_left_leg = _visual.get_node_or_null("LeftLeg")
	_right_leg = _visual.get_node_or_null("RightLeg")
	_upper_body = _visual.get_node_or_null("UpperBody")

	if hunter_type == "sniper":
		_build_laser()
	else:
		_build_vacuum_cone()


func _build_laser() -> void:
	_laser_mesh = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.025
	cm.bottom_radius = 0.025
	cm.height = 1.0
	_laser_mesh.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.08, 0.14, 0.85)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.08, 0.14)
	mat.emission_energy_multiplier = 4.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_laser_mesh.material_override = mat
	_laser_mesh.top_level = true
	_laser_mesh.visible = false
	add_child(_laser_mesh)


func _build_vacuum_cone() -> void:
	_vacuum_cone = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.12
	cm.bottom_radius = 1.35
	cm.height = 5.5
	_vacuum_cone.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.45, 0.08, 0.22)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.45, 0.08)
	mat.emission_energy_multiplier = 1.5
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_vacuum_cone.material_override = mat
	_vacuum_cone.position = Vector3(0.4, 1.05, -3.2)
	_vacuum_cone.rotation_degrees = Vector3(90, 0, 0)
	_vacuum_cone.visible = false
	add_child(_vacuum_cone)


func _physics_process(delta: float) -> void:
	if _is_dead or GameManager.is_floor_complete:
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta

	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		move_and_slide()
		return
	var player := players[0] as PlayerController
	if player == null or player.is_dead:
		if _laser_mesh != null:
			_laser_mesh.visible = false
		if _vacuum_cone != null:
			_vacuum_cone.visible = false
		return

	var to_player := player.global_position - global_position
	var flat_to := Vector3(to_player.x, 0.0, to_player.z)
	var dist := flat_to.length()

	if dist > 0.2 and dist < 28.0:
		var target_yaw := atan2(-flat_to.x, -flat_to.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * 7.0, 0.0, 1.0))

	if hunter_type == "sweeper":
		_process_sweeper(player, flat_to, dist, delta)
	else:
		_process_sniper(player, flat_to, dist, delta)

	move_and_slide()
	_animate_body(delta)


func _animate_body(delta: float) -> void:
	var hspeed := Vector2(velocity.x, velocity.z).length()
	_anim_time += delta * (10.5 if hspeed > 0.6 else 2.8)
	if _left_leg != null and _right_leg != null:
		var swing := sin(_anim_time) * clampf(hspeed / 6.0, 0.0, 1.0) * 0.62
		_left_leg.rotation.x = swing
		_right_leg.rotation.x = -swing
	if _upper_body != null:
		_upper_body.position.y = absf(sin(_anim_time)) * (0.07 if hspeed > 0.6 else 0.025)


func _process_sweeper(player: PlayerController, flat_to: Vector3, dist: float, delta: float) -> void:
	var has_los := _has_line_of_sight(player)
	if dist < 20.0 and dist > 2.2 and has_los:
		var dir := flat_to.normalized()
		velocity.x = lerpf(velocity.x, dir.x * 5.8, clampf(delta * 6.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, dir.z * 5.8, clampf(delta * 6.0, 0.0, 1.0))
	else:
		velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	if dist < 8.5 and has_los:
		_vacuum_cone.visible = true
		var pull_dir := (global_position - player.global_position).normalized()
		player.apply_vacuum_pull(pull_dir * 16.0, delta)
		if dist < 1.55 and _hit_cooldown <= 0.0:
			_hit_cooldown = 1.0
			player.take_enemy_hit("Vysatý Vysávačom B.O.O.", -pull_dir)
	else:
		_vacuum_cone.visible = false


func _process_sniper(player: PlayerController, flat_to: Vector3, dist: float, delta: float) -> void:
	velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	if _shot_cooldown > 0.0:
		_shot_cooldown -= delta
		_laser_mesh.visible = false
		return

	var has_los := _has_line_of_sight(player)
	if dist < 24.0 and has_los:
		_aim_timer += delta
		var start := global_position + Vector3(0, 1.25, 0)
		var end := player.global_position + Vector3(0, 0.85, 0)
		_update_laser_transform(start, end)
		_laser_mesh.visible = true

		# Pulse laser thickness as shot nears
		var pulse := 1.0 + (_aim_timer / 1.35) * 1.8
		_laser_mesh.scale = Vector3(pulse, start.distance_to(end), pulse)

		if _aim_timer >= 1.35:
			_aim_timer = 0.0
			_shot_cooldown = 1.85
			_laser_mesh.visible = false
			AudioFX.play_sfx("zap", 0.12, -2.0)
			if _has_line_of_sight(player):
				player.take_enemy_hit("Zasiahnutý Taser Ostreľovačom", flat_to.normalized())
	else:
		_aim_timer = maxf(0.0, _aim_timer - delta * 2.0)
		_laser_mesh.visible = false


func _update_laser_transform(start: Vector3, end: Vector3) -> void:
	var mid := (start + end) * 0.5
	_laser_mesh.global_position = mid
	if start.distance_to(end) > 0.05:
		_laser_mesh.look_at(end, Vector3.UP)
		_laser_mesh.rotate_object_local(Vector3.RIGHT, PI * 0.5)


func _has_line_of_sight(player: PlayerController) -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0, 1.35, 0)
	var to := player.global_position + Vector3(0, 0.9, 0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1) # Only solid walls block sight (can see through glass!)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func take_lethal_hit(knock_vel: Vector3, weapon_desc: String, speed_kmh: float, is_forbidden_combo: bool = false) -> void:
	if _is_dead:
		return
	_is_dead = true
	if _laser_mesh != null:
		_laser_mesh.visible = false
	if _vacuum_cone != null:
		_vacuum_cone.visible = false

	var label := "Vysávač B.O.O." if hunter_type == "sweeper" else "Taser Ostreľovač"
	GameManager.register_kill(label, weapon_desc, global_position, speed_kmh, is_forbidden_combo)
	_spawn_flying_corpse(knock_vel)
	queue_free()


func _spawn_flying_corpse(knock_vel: Vector3) -> void:
	var root := get_tree().current_scene
	if root == null:
		return
	var corpse := RigidBody3D.new()
	corpse.collision_layer = 32
	corpse.collision_mask = 1 | 2
	corpse.mass = 1.6
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.6
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	corpse.add_child(col)
	corpse.add_child(PropFactory.build_hunter_visual(hunter_type))
	root.add_child(corpse)
	corpse.global_position = global_position + Vector3(0, 0.25, 0)
	corpse.rotation = rotation
	corpse.linear_velocity = knock_vel
	corpse.angular_velocity = Vector3(randf_range(-16, 16), randf_range(-16, 16), randf_range(-16, 16))
	var tw := corpse.create_tween()
	tw.tween_interval(4.5)
	tw.tween_callback(corpse.queue_free)
