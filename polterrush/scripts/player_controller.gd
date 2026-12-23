class_name PlayerController
extends CharacterBody3D

signal state_changed(info: Dictionary)
signal impact_flash(color: Color)

const GRAVITY: float = 23.0
const MOUSE_SENS: float = 0.0024
const BASE_FOV: float = 80.0
const MAX_FOV: float = 106.0

var is_third_person: bool = false
var possessed_prop_type: String = "" # Empty = Naked Ghost
var fused_prop_type: String = ""
var active_combo: Dictionary = {}
var prop_durability: int = 0

var is_slowmo_holding: bool = false
var slowmo_energy: float = 1.6
var max_slowmo_energy: float = 1.6
var rescue_slowmo_timer: float = 0.0

# Limited Ectoplasm Ghost Flight (Hold Space in mid-air!)
var flight_energy: float = 2.4
var max_flight_energy: float = 2.4
var is_flying: bool = false
var _air_jumps_left: int = 0 # Unlocked by Sector 2 LEGS!

var is_overload: bool = false
var overload_timer: float = 0.0
var beyblade_timer: float = 0.0
var dash_timer: float = 0.0
var action_cooldown: float = 0.0
var invuln_timer: float = 0.0
var is_dead: bool = false

# Smooth Ghostrunner Zip-Dash state
var _zip_active: bool = false
var _zip_start: Vector3 = Vector3.ZERO
var _zip_end: Vector3 = Vector3.ZERO
var _zip_elapsed: float = 0.0
const ZIP_DURATION: float = 0.13
var _zip_pending_prop_type: String = ""
var _zip_exit_vel: Vector3 = Vector3.ZERO

var _hitstop_timer: float = 0.0
var _kill_cam_timer: float = 0.0
var _kill_cam_target: Vector3 = Vector3.ZERO
var _targeted_prop: PropItem = null
var _snap_prop: PropItem = null
var _visible_props: Array[PropItem] = []

var _yaw: float = 0.0
var _pitch: float = 0.0
var _screen_shake: float = 0.0
var _view_bob_time: float = 0.0
var _viewmodel_kick: float = 0.0
var _hiss_sfx_timer: float = 0.0
var _fx_timer: float = 0.0

var _head: Node3D
var _camera: Camera3D
var _spring_arm: SpringArm3D
var _tp_camera: Camera3D
var _kill_cam: Camera3D

var _fps_main_holder: Node3D
var _fps_fused_holder: Node3D
var _fps_spectral_hand: Node3D
var _fps_aura_ring: MeshInstance3D
var _tp_body_holder: Node3D
var _tp_fused_holder: Node3D
var _overload_orbit: Node3D
var _tether_mesh: MeshInstance3D


func _ready() -> void:
	add_to_group("player")
	collision_layer = 8 # Layer 4: Player
	collision_mask = 1 | 2 # Environment + Glass

	_refresh_perk_stats()
	_build_rig()
	_rebuild_visuals()
	GameManager.kill_cam_requested.connect(_on_kill_cam_requested)
	GameManager.vault_claimed.connect(_on_vault_claimed)
	call_deferred("_capture_mouse")
	_emit_state()


func _refresh_perk_stats() -> void:
	max_slowmo_energy = 2.6 if GameManager.has_perk("phase_ghost") else 1.6
	max_flight_energy = 3.6 if GameManager.has_perk("phase_ghost") else 2.4
	slowmo_energy = max_slowmo_energy
	flight_energy = max_flight_energy


func _on_vault_claimed(_pid: String, _pname: String, _desc: String) -> void:
	_update_active_camera()
	_emit_state()


func _capture_mouse() -> void:
	if not is_dead and not GameManager.is_floor_complete and not get_tree().paused:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_IN:
		call_deferred("_capture_mouse")


func _build_rig() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.46
	cap.height = 1.42
	col.shape = cap
	col.position = Vector3(0, 0.72, 0)
	add_child(col)

	_head = Node3D.new()
	_head.position = Vector3(0, 1.12, 0)
	add_child(_head)

	_camera = Camera3D.new()
	_camera.fov = BASE_FOV
	_camera.near = 0.06
	_camera.far = 360.0
	_camera.current = true
	_head.add_child(_camera)

	_fps_main_holder = Node3D.new()
	_fps_main_holder.position = Vector3(-0.46, -0.44, -0.78)
	_fps_main_holder.scale = Vector3.ONE * 0.50
	_camera.add_child(_fps_main_holder)

	_fps_fused_holder = Node3D.new()
	_fps_fused_holder.position = Vector3(0.50, -0.40, -0.78)
	_fps_fused_holder.scale = Vector3.ONE * 0.46
	_camera.add_child(_fps_fused_holder)

	_fps_spectral_hand = PropFactory.build_spectral_hand()
	_fps_spectral_hand.position = Vector3(-0.32, -0.34, -0.62)
	_fps_spectral_hand.rotation_degrees = Vector3(-28.0, 22.0, -14.0)
	_fps_spectral_hand.scale = Vector3.ONE * 0.52
	_fps_spectral_hand.visible = GameManager.has_soul_part("left_hand")
	_camera.add_child(_fps_spectral_hand)

	_fps_aura_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.46
	tm.outer_radius = 0.52
	_fps_aura_ring.mesh = tm
	var aura_mat := StandardMaterial3D.new()
	aura_mat.albedo_color = Color(0.12, 0.96, 1.0, 0.85)
	aura_mat.emission_enabled = true
	aura_mat.emission = Color(0.12, 0.96, 1.0)
	aura_mat.emission_energy_multiplier = 3.2
	aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fps_aura_ring.material_override = aura_mat
	_fps_aura_ring.position = Vector3(-0.46, -0.48, -0.78)
	_fps_aura_ring.scale = Vector3.ONE * 0.55
	_camera.add_child(_fps_aura_ring)

	_spring_arm = SpringArm3D.new()
	_spring_arm.spring_length = 4.9
	_spring_arm.collision_mask = 1
	_spring_arm.position = Vector3(0, 0.65, 0)
	_head.add_child(_spring_arm)

	_tp_camera = Camera3D.new()
	_tp_camera.fov = 86.0
	_tp_camera.near = 0.1
	_tp_camera.far = 360.0
	_spring_arm.add_child(_tp_camera)

	_tp_body_holder = Node3D.new()
	_tp_body_holder.position = Vector3(0, 0.72, 0)
	add_child(_tp_body_holder)

	_tp_fused_holder = Node3D.new()
	_tp_fused_holder.position = Vector3(0.84, 0.95, -0.1)
	_tp_fused_holder.scale = Vector3.ONE * 0.76
	add_child(_tp_fused_holder)

	_overload_orbit = Node3D.new()
	_overload_orbit.position = Vector3(0, 0.95, 0)
	_overload_orbit.visible = false
	add_child(_overload_orbit)

	var orbit_types := ["chair", "microwave", "extinguisher", "toaster", "blender"]
	for i in range(orbit_types.size()):
		var angle := (TAU / float(orbit_types.size())) * float(i)
		var v := PropFactory.build_prop_visual(orbit_types[i])
		v.position = Vector3(cos(angle) * 1.48, sin(angle * 2.0) * 0.25, sin(angle) * 1.48)
		v.scale = Vector3.ONE * 0.74
		_overload_orbit.add_child(v)

	_tether_mesh = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.045
	cm.bottom_radius = 0.085
	cm.height = 1.0
	_tether_mesh.mesh = cm
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.12, 0.96, 1.0, 0.85)
	tmat.emission_enabled = true
	tmat.emission = Color(0.12, 0.96, 1.0)
	tmat.emission_energy_multiplier = 4.2
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tether_mesh.material_override = tmat
	_tether_mesh.top_level = true
	_tether_mesh.visible = false
	add_child(_tether_mesh)

	_kill_cam = Camera3D.new()
	_kill_cam.fov = 60.0
	_kill_cam.top_level = true
	add_child(_kill_cam)


func _input(event: InputEvent) -> void:
	if is_dead or GameManager.is_floor_complete or get_tree().paused:
		return

	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := MOUSE_SENS * GameManager.mouse_sensitivity
		_yaw -= event.relative.x * sens
		_pitch = clampf(_pitch - event.relative.y * sens, deg_to_rad(-78.0), deg_to_rad(78.0))
		rotation.y = _yaw
		_head.rotation.x = _pitch
		return

	if event.is_action_pressed("toggle_camera"):
		is_third_person = not is_third_person
		_update_active_camera()
		_emit_state()

	if event.is_action_pressed("magnet_snap"):
		_try_magnet_snap()

	if event.is_action_pressed("throw_prop"):
		_throw_current_prop()

	if event.is_action_pressed("primary_action"):
		_trigger_primary_action()

	if event.is_action_pressed("eject_slowmo"):
		if slowmo_energy > 0.12 and not _zip_active:
			is_slowmo_holding = true
			AudioFX.play_sfx("whoosh", 0.05, -2.0)

	if event.is_action_released("eject_slowmo"):
		if is_slowmo_holding:
			is_slowmo_holding = false
			_execute_zip_possess()


func _physics_process(delta: float) -> void:
	if is_dead or GameManager.is_floor_complete:
		_tether_mesh.visible = false
		return

	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)

	if action_cooldown > 0.0:
		action_cooldown -= unscaled_delta
	if dash_timer > 0.0:
		dash_timer -= delta
	if beyblade_timer > 0.0:
		beyblade_timer -= delta
		_tp_body_holder.rotate_y(delta * 26.0)
	if invuln_timer > 0.0:
		invuln_timer -= unscaled_delta
	if rescue_slowmo_timer > 0.0:
		rescue_slowmo_timer -= unscaled_delta
	if _viewmodel_kick > 0.0:
		_viewmodel_kick = maxf(0.0, _viewmodel_kick - unscaled_delta * 5.0)

	if not is_overload and GameManager.consume_overload():
		_start_overload()

	if is_overload:
		overload_timer -= unscaled_delta
		_overload_orbit.rotate_y(delta * 5.6)
		if overload_timer <= 0.0:
			_end_overload()

	if _zip_active:
		_tether_mesh.visible = false
		Engine.time_scale = 1.0
		AudioFX.set_slowmo_intensity(0.0)
		_zip_elapsed += unscaled_delta
		var t := clampf(_zip_elapsed / ZIP_DURATION, 0.0, 1.0)
		var eased := 1.0 - pow(1.0 - t, 3.0)
		global_position = _zip_start.lerp(_zip_end, eased)
		if t >= 1.0:
			_finish_zip_possess()
		_update_camera_juice(delta, unscaled_delta)
		return

	if _hitstop_timer > 0.0:
		_hitstop_timer -= unscaled_delta
		Engine.time_scale = 0.06
	elif _kill_cam_timer > 0.0:
		_kill_cam_timer -= unscaled_delta
		Engine.time_scale = 0.22
		AudioFX.set_slowmo_intensity(0.85)
		_update_kill_cam(unscaled_delta)
		if _kill_cam_timer <= 0.0:
			_update_active_camera()
	elif is_slowmo_holding or rescue_slowmo_timer > 0.0:
		if is_slowmo_holding:
			slowmo_energy = maxf(0.0, slowmo_energy - unscaled_delta)
			if slowmo_energy <= 0.0:
				is_slowmo_holding = false
				_execute_zip_possess()
		Engine.time_scale = 0.20
		AudioFX.set_slowmo_intensity(0.95)
	else:
		slowmo_energy = minf(max_slowmo_energy, slowmo_energy + unscaled_delta * 0.72)
		Engine.time_scale = lerpf(Engine.time_scale, 1.0, clampf(unscaled_delta * 16.0, 0.0, 1.0))
		AudioFX.set_slowmo_intensity(0.0)

	# Continuous extinguisher / Turbo Drift thrust
	if Input.is_action_pressed("primary_action") and (possessed_prop_type == "extinguisher" or active_combo.get("id", "") == "turbo_drift"):
		var forward := -_camera.global_transform.basis.z
		var thrust := 36.0 if active_combo.get("id", "") == "turbo_drift" else 24.0
		velocity += forward * thrust * delta
		velocity.y = clampf(velocity.y, -15.0, 12.0)
		dash_timer = maxf(dash_timer, 0.28)
		_viewmodel_kick = maxf(_viewmodel_kick, 0.25)
		_hiss_sfx_timer -= unscaled_delta
		if _hiss_sfx_timer <= 0.0:
			_hiss_sfx_timer = 0.16
			AudioFX.play_sfx("hiss", 0.12, -3.0)
		_fx_timer -= unscaled_delta
		if _fx_timer <= 0.0:
			_fx_timer = 0.06
			var foam_col := Color(1.0, 0.55, 0.12) if active_combo.get("id", "") == "turbo_drift" else Color(0.95, 0.98, 1.0)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.65, 0) - forward * 0.85, foam_col, 2, 0.65)

	_move_player(delta, unscaled_delta)
	_check_high_speed_impacts()
	_scan_target_props()
	_update_tether_beam()
	_update_camera_juice(delta, unscaled_delta)


func _move_player(delta: float, unscaled_delta: float) -> void:
	var input_vec := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var wish_dir := (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	var max_speed := 15.0
	var accel := 16.0
	var jump_vel := 9.4
	if is_overload:
		max_speed = 23.5
		accel = 18.0
		jump_vel = 11.0
	elif not possessed_prop_type.is_empty():
		var data := ComboSystem.get_prop(possessed_prop_type)
		max_speed = float(data["speed"])
		accel = float(data["accel"])
		jump_vel = float(data["jump"])
		if active_combo.get("id", "") == "turbo_drift":
			max_speed = 24.5
			accel = 13.0
	else:
		max_speed = 17.5
		accel = 22.0
		jump_vel = 10.6

	is_flying = false
	if is_on_floor():
		flight_energy = minf(max_flight_energy, flight_energy + unscaled_delta * 1.9)
		_air_jumps_left = 1 if GameManager.has_soul_part("legs") else 0
		if Input.is_action_just_pressed("jump"):
			velocity.y = jump_vel
			AudioFX.play_sfx("whoosh", 0.12, -6.0)
	else:
		# Double-Jump unlocked after reclaiming Sector 2 LEGS!
		if Input.is_action_just_pressed("jump") and _air_jumps_left > 0:
			_air_jumps_left -= 1
			velocity.y = jump_vel * 1.05
			AudioFX.play_sfx("whoosh", 0.1, -3.0)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position, Color(0.15, 0.96, 1.0), 4, 0.65)
		# LIMITED GHOST FLIGHT: Hold Space in mid-air to hover & fly through the 3-story atrium!
		elif Input.is_action_pressed("jump") and flight_energy > 0.05:
			is_flying = true
			flight_energy = maxf(0.0, flight_energy - unscaled_delta)
			var lift_speed := 7.6 if GameManager.has_perk("phase_ghost") else 6.4
			velocity.y = lerpf(velocity.y, lift_speed, clampf(delta * 7.5, 0.0, 1.0))
			_fx_timer -= unscaled_delta
			if _fx_timer <= 0.0:
				_fx_timer = 0.09
				FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.25, 0), Color(0.14, 0.95, 1.0), 2, 0.55)
		else:
			# Wall-Run friction when Sector 2 LEGS are unlocked!
			var wall_run := is_on_wall() and GameManager.has_soul_part("legs") and wish_dir.length() > 0.1
			var grav_mult := 0.22 if wall_run else (0.58 if possessed_prop_type.is_empty() else 1.0)
			velocity.y -= GRAVITY * grav_mult * delta

	var horiz := Vector3(velocity.x, 0.0, velocity.z)
	if wish_dir.length() > 0.01:
		var target_h := wish_dir * (max_speed * 1.08 if is_flying else max_speed)
		var blend := accel * delta if (is_on_floor() or is_flying) else accel * 0.52 * delta
		if horiz.length() > max_speed and horiz.normalized().dot(wish_dir) > 0.4:
			blend *= 0.2
		horiz = horiz.lerp(target_h, clampf(blend, 0.0, 1.0))
	else:
		var drag := (5.0 if possessed_prop_type == "chair" else 10.5) if is_on_floor() else (3.5 if is_flying else 1.6)
		horiz = horiz.lerp(Vector3.ZERO, clampf(drag * delta, 0.0, 1.0))

	velocity.x = horiz.x
	velocity.z = horiz.z
	move_and_slide()

	var speed := velocity.length()
	if (not possessed_prop_type.is_empty() or is_overload) and (speed > 11.5 or dash_timer > 0.0 or is_overload or beyblade_timer > 0.0):
		for i in range(get_slide_collision_count()):
			var col := get_slide_collision(i)
			var collider := col.get_collider()
			if collider != null and collider.has_method("shatter"):
				collider.shatter(global_position, velocity.normalized())
				_trigger_impact_juice(Color(0.3, 0.92, 1.0), 0.28, 0.03)


func _check_high_speed_impacts() -> void:
	var speed := velocity.length()
	var can_ram := is_overload or beyblade_timer > 0.0 or (not possessed_prop_type.is_empty() and (speed > 12.2 or dash_timer > 0.0))
	if not can_ram:
		return

	var hit_radius := 3.8 if beyblade_timer > 0.0 else (2.5 if is_overload else 1.6)
	var center := global_position + Vector3(0, 0.85, 0)

	for glass in get_tree().get_nodes_in_group("glass"):
		if is_instance_valid(glass) and glass.global_position.distance_to(center) <= hit_radius + 0.85:
			if glass.has_method("shatter"):
				glass.shatter(center, velocity.normalized())
				_trigger_impact_juice(Color(0.3, 0.92, 1.0), 0.25, 0.025)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		if enemy.global_position.distance_to(center) <= hit_radius + 0.7 and enemy.has_method("take_lethal_hit"):
			var speed_kmh := maxf(speed * 3.6, 58.0)
			var w_name := "KOVOVÝ BEYBLADE" if beyblade_timer > 0.0 else ("POLTER-OVERLOAD GOLEM" if is_overload else String(ComboSystem.get_prop(possessed_prop_type)["name"]))
			var is_combo := not active_combo.is_empty() or is_overload or beyblade_timer > 0.0
			if not active_combo.is_empty():
				w_name = String(active_combo["name"])
			var popup_txt := "SHRED! 🌪️" if beyblade_timer > 0.0 else ("OVERLOAD SMASH!" if is_overload else String(ComboSystem.get_prop(possessed_prop_type)["onomatopoeia"]))
			var popup_col: Color = Color(0.28, 1.0, 0.58) if beyblade_timer > 0.0 else (Color(0.15, 0.95, 1.0) if is_overload else ComboSystem.get_prop(possessed_prop_type)["color"])
			AudioFX.play_sfx("bonk", 0.08, 2.0)
			ComicPopup.spawn(get_tree().current_scene, enemy.global_position + Vector3(0, 1.6, 0), popup_txt, popup_col, 98)
			FxSpawner.spawn_puff(get_tree().current_scene, enemy.global_position + Vector3(0, 1.1, 0), popup_col, 6, 0.9)
			var knock := (velocity.normalized() + Vector3(0, 0.48, 0)).normalized() * maxf(speed * 1.2, 24.0)
			enemy.take_lethal_hit(knock, w_name, speed_kmh, is_combo, global_position)
			_trigger_impact_juice(popup_col, 0.40, 0.055)
			slowmo_energy = max_slowmo_energy
			flight_energy = max_flight_energy


func _has_prop_los(prop: PropItem) -> bool:
	var space := get_world_3d().direct_space_state
	var from := _get_current_view_camera().global_position
	var to := prop.global_position + Vector3(0, 0.2, 0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func _scan_target_props() -> void:
	_visible_props.clear()
	var prev_target := _targeted_prop
	var best_eject: PropItem = null
	var best_eject_score: float = -1.0
	var best_snap: PropItem = null
	var best_snap_dist: float = 20.0 if GameManager.has_soul_part("left_hand") else 13.0

	var cam := _get_current_view_camera()
	var cam_pos := cam.global_position
	var cam_fwd := -cam.global_transform.basis.z

	for node in get_tree().get_nodes_in_group("props"):
		var prop := node as PropItem
		if prop == null or not is_instance_valid(prop):
			continue
		prop.set_highlighted(false)
		var to_prop := prop.global_position - cam_pos
		var dist := to_prop.length()
		if dist > 30.0 or dist < 0.35:
			continue
		var dot := cam_fwd.dot(to_prop / dist)
		if dot <= 0.25:
			continue
		if not _has_prop_los(prop):
			continue

		_visible_props.append(prop)

		# Always highlight nearby props that form a Forbidden Combo in gold so players spot combos easily!
		if not possessed_prop_type.is_empty() and dist < 16.0:
			if not ComboSystem.check_forbidden_combo(possessed_prop_type, prop.prop_type).is_empty():
				prop.set_highlighted(true, Color(1.0, 0.84, 0.08))

		var min_cone := 0.55 if dist < 4.5 else (0.76 if is_slowmo_holding else 0.84)
		if dot > min_cone:
			var score := dot * 2.4 - (dist / 30.0) * 0.40
			if is_slowmo_holding and prop == prev_target:
				score += 0.35
			if score > best_eject_score:
				best_eject_score = score
				best_eject = prop

		if dist < best_snap_dist and dot > (0.50 if dist < 4.5 else 0.78):
			best_snap_dist = dist
			best_snap = prop

	_targeted_prop = best_eject
	_snap_prop = best_snap

	if _targeted_prop != null:
		var col := Color(0.12, 0.96, 1.0)
		if not possessed_prop_type.is_empty():
			var potential := ComboSystem.check_forbidden_combo(possessed_prop_type, _targeted_prop.prop_type)
			if not potential.is_empty():
				col = Color(1.0, 0.84, 0.08)
		_targeted_prop.set_highlighted(true, col)


func _update_tether_beam() -> void:
	if (is_slowmo_holding or rescue_slowmo_timer > 0.0) and _targeted_prop != null and is_instance_valid(_targeted_prop):
		var start := global_position + Vector3(0, 0.88, 0)
		var end := _targeted_prop.global_position + Vector3(0, 0.15, 0)
		var dist := start.distance_to(end)
		if dist > 0.25:
			_tether_mesh.visible = true
			_tether_mesh.global_position = (start + end) * 0.5
			_tether_mesh.look_at(end, Vector3.UP)
			_tether_mesh.rotate_object_local(Vector3.RIGHT, PI * 0.5)
			_tether_mesh.scale = Vector3(1.0, dist, 1.0)
			return
	_tether_mesh.visible = false


func _try_magnet_snap() -> void:
	if possessed_prop_type.is_empty():
		if _targeted_prop != null and is_instance_valid(_targeted_prop):
			_begin_zip_into(_targeted_prop, false)
		return

	var target := _snap_prop if _snap_prop != null else _targeted_prop
	if target == null or not is_instance_valid(target):
		return
	var max_reach := 21.0 if GameManager.has_soul_part("left_hand") else 14.0
	if target.global_position.distance_to(global_position) > max_reach:
		return

	var snap_pos := target.global_position
	fused_prop_type = target.prop_type
	target.queue_free()
	AudioFX.play_sfx("snap", 0.06, 1.5)
	FxSpawner.spawn_zip_trail(get_tree().current_scene, snap_pos, global_position + Vector3(0, 0.9, 0), Color(1.0, 0.85, 0.12))
	_viewmodel_kick = 0.55
	_screen_shake = maxf(_screen_shake, 0.16)

	active_combo = ComboSystem.check_forbidden_combo(possessed_prop_type, fused_prop_type)
	if not active_combo.is_empty():
		var cid := String(active_combo["id"])
		var cname := String(active_combo["name"])
		GameManager.register_combo_discovery(cid, cname)
		AudioFX.play_sfx("combo", 0.04, 2.5)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.9, 0), "⚡ " + cname + "!", active_combo["color"], 98)
		emit_signal("impact_flash", active_combo["color"])

	_rebuild_visuals()
	_emit_state()


func _execute_zip_possess() -> void:
	if _targeted_prop != null and is_instance_valid(_targeted_prop):
		_begin_zip_into(_targeted_prop, true)


func _begin_zip_into(target: PropItem, throw_old: bool) -> void:
	var cam := _get_current_view_camera()
	var aim_dir := -cam.global_transform.basis.z

	if throw_old and not possessed_prop_type.is_empty():
		var old_combo_id := String(active_combo.get("id", ""))
		var old_combo_name := String(active_combo.get("name", ""))
		_spawn_thrown_prop(possessed_prop_type, global_position + Vector3(0, 0.95, 0) + aim_dir * 0.95, aim_dir * 38.0 + Vector3(0, 2.0, 0), old_combo_id, old_combo_name)

	_zip_start = global_position
	_zip_end = target.global_position + Vector3(0, 0.25, 0)
	_zip_pending_prop_type = target.prop_type
	_zip_exit_vel = (_zip_end - _zip_start).normalized() * 14.0 + Vector3(0, 2.6, 0)
	_zip_elapsed = 0.0
	_zip_active = true
	rescue_slowmo_timer = 0.0
	target.queue_free()

	FxSpawner.spawn_zip_trail(get_tree().current_scene, _zip_start + Vector3(0, 0.9, 0), _zip_end + Vector3(0, 0.5, 0), Color(0.12, 0.96, 1.0))
	AudioFX.play_sfx("whoosh", 0.06, 1.5)


func _finish_zip_possess() -> void:
	_zip_active = false
	global_position = _zip_end
	velocity = _zip_exit_vel
	flight_energy = max_flight_energy
	_set_possessed_type(_zip_pending_prop_type)
	_viewmodel_kick = 0.65
	_screen_shake = maxf(_screen_shake, 0.14)
	AudioFX.play_sfx("snap", 0.05, 1.8)
	FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.6, 0), Color(0.12, 0.96, 1.0), 4, 0.7)


func _throw_current_prop() -> void:
	if possessed_prop_type.is_empty():
		return
	var cam := _get_current_view_camera()
	var aim_dir := -cam.global_transform.basis.z
	var old_combo_id := String(active_combo.get("id", ""))
	var old_combo_name := String(active_combo.get("name", ""))
	_spawn_thrown_prop(possessed_prop_type, global_position + Vector3(0, 0.95, 0) + aim_dir * 1.0, aim_dir * 40.0 + Vector3(0, 2.2, 0), old_combo_id, old_combo_name)
	possessed_prop_type = ""
	fused_prop_type = ""
	active_combo = {}
	rescue_slowmo_timer = 0.85
	velocity = -aim_dir * 6.0 + Vector3(0, 5.2, 0)
	AudioFX.play_sfx("whoosh", 0.08, 1.5)
	_rebuild_visuals()
	_emit_state()


func _set_possessed_type(new_type: String) -> void:
	possessed_prop_type = new_type
	fused_prop_type = ""
	active_combo = {}
	var data := ComboSystem.get_prop(new_type)
	prop_durability = int(data["durability"])
	_rebuild_visuals()
	_emit_state()


func _trigger_primary_action() -> void:
	if action_cooldown > 0.0 or _zip_active:
		return

	var cam := _get_current_view_camera()
	var aim_dir := -cam.global_transform.basis.z

	if possessed_prop_type.is_empty():
		if _targeted_prop != null and is_instance_valid(_targeted_prop) and _targeted_prop.global_position.distance_to(global_position) < 20.0:
			_begin_zip_into(_targeted_prop, false)
			return
		velocity = aim_dir * 23.0 + Vector3(0, 3.5, 0)
		action_cooldown = 0.40
		AudioFX.play_sfx("whoosh", 0.1, 0.0)
		return

	_viewmodel_kick = 0.75
	var cid := String(active_combo.get("id", ""))
	if cid in ["plasma_microwave", "grease_fireball", "rocket_torpedo"]:
		var launch_spd := 48.0 if cid == "rocket_torpedo" else 36.0
		_spawn_thrown_prop(possessed_prop_type, global_position + Vector3(0, 1.0, 0) + aim_dir * 1.1, aim_dir * launch_spd + Vector3(0, 1.8, 0), cid, String(active_combo["name"]))
		possessed_prop_type = ""
		fused_prop_type = ""
		active_combo = {}
		rescue_slowmo_timer = 1.0
		velocity = -aim_dir * 9.0 + Vector3(0, 6.8, 0)
		AudioFX.play_sfx("ding" if cid == "plasma_microwave" else "explosion", 0.06, 2.5)
		_rebuild_visuals()
		_emit_state()
		action_cooldown = 0.35
		return

	if cid == "metal_beyblade":
		beyblade_timer = 2.6
		dash_timer = 2.6
		velocity = Vector3(aim_dir.x, 0.0, aim_dir.z).normalized() * 24.0 + Vector3(0, 3.0, 0)
		AudioFX.play_sfx("zap", 0.05, 2.5)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.8, 0), "🌪️ KOVOVÝ BEYBLADE!", Color(0.28, 1.0, 0.58), 108)
		_trigger_impact_juice(Color(0.28, 1.0, 0.58), 0.35, 0.03)
		action_cooldown = 0.65
		return

	if cid == "electro_shock":
		AudioFX.play_sfx("zap", 0.05, 3.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.8, 0), "ZAP! 10,000V!", Color(0.15, 0.95, 1.0), 116)
		FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.8, 0), Color(0.15, 0.95, 1.0), 10, 1.4)
		GameManager.add_damage(3500, "ZAKÁZANÉ KOMBO: ELEKTROŠOKOVÝ KÚPEĽ")
		var shock_r := 16.0 if GameManager.has_perk("chain_blast") else 12.0
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= shock_r:
				if enemy.has_method("take_lethal_hit"):
					var dir: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.7, 0)
					enemy.take_lethal_hit(dir.normalized() * 28.0, "ELEKTROŠOKOVÝ KÚPEĽ", 115.0, true, global_position)
		velocity.y = 14.5
		_trigger_impact_juice(Color(0.15, 0.95, 1.0), 0.45, 0.06)
		fused_prop_type = ""
		active_combo = {}
		_rebuild_visuals()
		_emit_state()
		action_cooldown = 0.55
		return

	if cid == "turbo_drift":
		velocity = aim_dir * 36.0 + Vector3(0, 2.5, 0)
		dash_timer = 0.65
		_trigger_impact_juice(Color(1.0, 0.5, 0.1), 0.28, 0.02)
		AudioFX.play_sfx("hiss", 0.08, 2.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.4, 0), "TURBO!", Color(1.0, 0.45, 0.08), 86)
		action_cooldown = 0.35
		return

	match possessed_prop_type:
		"chair":
			velocity = Vector3(aim_dir.x, 0.0, aim_dir.z).normalized() * 29.0 + Vector3(0, 2.2, 0)
			dash_timer = 0.45
			AudioFX.play_sfx("whoosh", 0.08, 1.0)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.4, 0), Color(1.0, 0.85, 0.1), 4, 0.6)
			action_cooldown = 0.50
		"extinguisher":
			velocity += aim_dir * 22.0 + Vector3(0, 3.0, 0)
			dash_timer = 0.40
			AudioFX.play_sfx("hiss", 0.1, 1.0)
			action_cooldown = 0.22
		"gas_canister":
			_throw_current_prop()
			action_cooldown = 0.35
		"microwave", "deep_fryer", "blender":
			var sfx := "ding" if possessed_prop_type == "microwave" else ("zap" if possessed_prop_type == "blender" else "hiss")
			var txt := String(ComboSystem.get_prop(possessed_prop_type)["onomatopoeia"])
			var col: Color = ComboSystem.get_prop(possessed_prop_type)["color"]
			AudioFX.play_sfx(sfx, 0.06, 2.2)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.5, 0), txt, col, 100)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.8, 0), col, 8, 1.2)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 7.2:
					if enemy.has_method("take_lethal_hit"):
						var dir: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.5, 0)
						enemy.take_lethal_hit(dir.normalized() * 24.0, String(ComboSystem.get_prop(possessed_prop_type)["name"]), 88.0, false, global_position)
			for glass in get_tree().get_nodes_in_group("glass"):
				if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= 7.2:
					if glass.has_method("shatter"):
						glass.shatter(global_position, aim_dir)
			_trigger_impact_juice(col, 0.30, 0.04)
			action_cooldown = 0.68
		"toaster":
			velocity = aim_dir * 16.5 + Vector3(0, 17.5, 0)
			dash_timer = 0.45
			AudioFX.play_sfx("ding", 0.12, 0.8)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.2, 0), "POP!", Color(0.1, 0.9, 0.75), 86)
			action_cooldown = 0.50
		_:
			velocity = aim_dir * 26.0 + Vector3(0, 2.0, 0)
			dash_timer = 0.42
			AudioFX.play_sfx("bonk", 0.1, 0.8)
			action_cooldown = 0.50


func _spawn_thrown_prop(p_type: String, spawn_pos: Vector3, launch_vel: Vector3, combo_id: String, combo_name: String) -> void:
	var prop := PropItem.new()
	prop.prop_type = p_type
	get_tree().current_scene.add_child(prop)
	prop.global_position = spawn_pos
	prop.launch_as_projectile(launch_vel, combo_id, combo_name)


func _trigger_impact_juice(flash_color: Color, shake: float, hitstop: float) -> void:
	_screen_shake = maxf(_screen_shake, shake)
	_hitstop_timer = maxf(_hitstop_timer, hitstop)
	emit_signal("impact_flash", flash_color)


func take_enemy_hit(reason: String, knockback_dir: Vector3) -> void:
	if is_dead or invuln_timer > 0.0 or is_overload or beyblade_timer > 0.0 or _zip_active or GameManager.is_floor_complete:
		return

	if not possessed_prop_type.is_empty():
		var old_data := ComboSystem.get_prop(possessed_prop_type)
		GameManager.add_damage(int(old_data["value"]), String(old_data["name"]) + " (Rozbité)")
		AudioFX.play_sfx("glass", 0.1, 1.5)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.5, 0), "ŠTÍT ROZBITÝ! PRESKOČ [RMB]!", Color(1.0, 0.35, 0.15), 86)
		possessed_prop_type = ""
		fused_prop_type = ""
		active_combo = {}
		invuln_timer = 0.72
		rescue_slowmo_timer = 1.35
		flight_energy = max_flight_energy
		velocity = (knockback_dir + Vector3(0, 0.85, 0)).normalized() * 14.0
		_trigger_impact_juice(Color(1.0, 0.2, 0.15), 0.45, 0.05)
		_rebuild_visuals()
		_emit_state()
	else:
		is_dead = true
		GameManager.report_player_death(reason)


func apply_vacuum_pull(pull_vec: Vector3, delta: float) -> void:
	if is_dead or is_overload or _zip_active:
		return
	var resist := 1.0 if possessed_prop_type.is_empty() else (0.28 if possessed_prop_type in ["water_cooler", "metal_bin", "deep_fryer"] else 0.55)
	velocity += pull_vec * resist * delta


func _start_overload() -> void:
	is_overload = true
	overload_timer = 6.5
	_overload_orbit.visible = true
	AudioFX.play_sfx("combo", 0.0, 3.0)
	AudioFX.set_hype_level(1.0)
	ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.2, 0), "🔥 POLTER-OVERLOAD!", Color(0.15, 0.95, 1.0), 124)
	emit_signal("impact_flash", Color(0.15, 0.95, 1.0))
	_update_active_camera()
	_emit_state()


func _end_overload() -> void:
	is_overload = false
	_overload_orbit.visible = false
	_update_active_camera()
	_emit_state()


func _on_kill_cam_requested(target_pos: Vector3, _label_text: String) -> void:
	if is_dead or GameManager.is_floor_complete:
		return
	_kill_cam_target = target_pos + Vector3(0, 1.0, 0)
	_kill_cam_timer = 0.34
	var offset := (global_position - target_pos).normalized() * 4.0 + Vector3(1.6, 1.8, 0.0)
	if offset.length() < 1.5:
		offset = Vector3(2.8, 1.8, 2.8)
	_kill_cam.global_position = _kill_cam_target + offset
	_kill_cam.look_at(_kill_cam_target, Vector3.UP)
	_kill_cam.current = true


func _update_kill_cam(unscaled_delta: float) -> void:
	_kill_cam.global_position = _kill_cam.global_position.lerp(_kill_cam_target + Vector3(2.4, 1.5, 2.4), clampf(unscaled_delta * 3.5, 0.0, 1.0))
	_kill_cam.look_at(_kill_cam_target, Vector3.UP)


func _update_active_camera() -> void:
	if _kill_cam_timer > 0.0:
		_kill_cam.current = true
		return
	var show_tp := is_third_person or is_overload or beyblade_timer > 0.0
	_camera.current = not show_tp
	_tp_camera.current = show_tp
	_fps_main_holder.visible = not show_tp
	_fps_fused_holder.visible = not show_tp
	_fps_spectral_hand.visible = (not show_tp) and GameManager.has_soul_part("left_hand")
	_fps_aura_ring.visible = (not show_tp) and (not possessed_prop_type.is_empty())
	_tp_body_holder.visible = show_tp
	_tp_fused_holder.visible = show_tp


func _rebuild_visuals() -> void:
	for holder in [_fps_main_holder, _fps_fused_holder, _tp_body_holder, _tp_fused_holder]:
		for child in holder.get_children():
			child.queue_free()

	if possessed_prop_type.is_empty():
		_tp_body_holder.add_child(PropFactory.build_ghost_orb())
	else:
		_fps_main_holder.add_child(PropFactory.build_prop_visual(possessed_prop_type))
		_tp_body_holder.add_child(PropFactory.build_prop_visual(possessed_prop_type))

	if not fused_prop_type.is_empty():
		_fps_fused_holder.add_child(PropFactory.build_prop_visual(fused_prop_type))
		_tp_fused_holder.add_child(PropFactory.build_prop_visual(fused_prop_type))

	_update_active_camera()


func _update_camera_juice(delta: float, unscaled_delta: float) -> void:
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var target_fov := clampf(BASE_FOV + horiz_speed * 1.15, BASE_FOV, MAX_FOV)
	if _zip_active:
		target_fov = MAX_FOV + 6.0
	elif is_flying:
		target_fov = clampf(target_fov + 5.0, BASE_FOV, MAX_FOV)
	elif is_slowmo_holding or rescue_slowmo_timer > 0.0:
		target_fov -= 9.0
	_camera.fov = lerpf(_camera.fov, target_fov, clampf(unscaled_delta * 11.0, 0.0, 1.0))

	var strafe := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	_camera.rotation.z = lerpf(_camera.rotation.z, -strafe * deg_to_rad(4.6), clampf(unscaled_delta * 10.0, 0.0, 1.0))

	if horiz_speed > 1.0 and is_on_floor():
		_view_bob_time += delta * (horiz_speed * 0.72)

	var kick_z := _viewmodel_kick * 0.18
	_fps_main_holder.position = Vector3(-0.46, -0.44 + sin(_view_bob_time) * 0.032, -0.78 + kick_z)
	_fps_fused_holder.position = Vector3(0.50, -0.40 + cos(_view_bob_time * 1.1) * 0.035, -0.78 + kick_z * 0.8)
	_fps_aura_ring.rotate_y(unscaled_delta * 2.8)
	_fps_aura_ring.position.y = -0.48 + sin(_view_bob_time) * 0.032

	if not active_combo.is_empty():
		_fps_fused_holder.rotate_y(unscaled_delta * 3.4)
		_tp_fused_holder.rotate_y(unscaled_delta * 3.4)
	else:
		_fps_fused_holder.rotation.y = lerpf(_fps_fused_holder.rotation.y, 0.0, clampf(unscaled_delta * 8.0, 0.0, 1.0))

	if _screen_shake > 0.0:
		_screen_shake = maxf(0.0, _screen_shake - unscaled_delta * 2.0)
		_camera.h_offset = randf_range(-_screen_shake, _screen_shake) * 0.25
		_camera.v_offset = randf_range(-_screen_shake, _screen_shake) * 0.25
	else:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0


func _get_current_view_camera() -> Camera3D:
	return _tp_camera if (is_third_person or is_overload or beyblade_timer > 0.0) else _camera


func get_speed_ratio() -> float:
	if _zip_active:
		return 1.0
	return clampf((Vector2(velocity.x, velocity.z).length() - 11.0) / 16.0, 0.0, 1.0)


func get_screen_markers() -> Dictionary:
	var cam := _get_current_view_camera()
	var prop_markers: Array[Dictionary] = []
	var enemy_markers: Array[Dictionary] = []

	if cam == null:
		return {"props": prop_markers, "enemies": enemy_markers, "vault": {}, "elevator": {}}

	var show_all_props := is_slowmo_holding or rescue_slowmo_timer > 0.0 or possessed_prop_type.is_empty()
	for prop in _visible_props:
		if not is_instance_valid(prop):
			continue
		var is_locked := (prop == _targeted_prop)
		var is_combo := (not possessed_prop_type.is_empty()) and (not ComboSystem.check_forbidden_combo(possessed_prop_type, prop.prop_type).is_empty())
		if not show_all_props and not is_locked and not is_combo:
			continue
		var world_p := prop.global_position + Vector3(0, 0.35, 0)
		if cam.is_position_behind(world_p):
			continue
		prop_markers.append({
			"pos": cam.unproject_position(world_p),
			"locked": is_locked,
			"combo": is_combo,
			"label": String(ComboSystem.get_prop(prop.prop_type)["short"]),
		})

	for node in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(node) or not (node is Node3D):
			continue
		var e3d := node as Node3D
		var wp := e3d.global_position + Vector3(0, 2.4, 0)
		enemy_markers.append({
			"pos": cam.unproject_position(wp),
			"behind": cam.is_position_behind(wp),
			"dist": global_position.distance_to(e3d.global_position),
			"is_boss": (node is GhostHunter) and (node as GhostHunter).is_boss,
		})

	var vault_marker: Dictionary = {}
	var vaults := get_tree().get_nodes_in_group("soul_vault")
	if not vaults.is_empty() and is_instance_valid(vaults[0]) and vaults[0] is Node3D:
		var v3d := vaults[0] as Node3D
		var vwp := v3d.global_position + Vector3(0, 2.4, 0)
		var vlbl := "🔒 VITRÍNA (PORAZ BOSSA)" if GameManager.boss_alive else "✨ ROZBI VITRÍNU DUŠE!"
		vault_marker = {
			"pos": cam.unproject_position(vwp),
			"behind": cam.is_position_behind(vwp),
			"dist": global_position.distance_to(v3d.global_position),
			"label": vlbl,
		}

	var elev_marker: Dictionary = {}
	var elevs := get_tree().get_nodes_in_group("elevator_portal")
	if not elevs.is_empty() and is_instance_valid(elevs[0]) and elevs[0].visible:
		var el3d := elevs[0] as Node3D
		var ewp := el3d.global_position + Vector3(0, 2.0, 0)
		elev_marker = {
			"pos": cam.unproject_position(ewp),
			"behind": cam.is_position_behind(ewp),
			"dist": global_position.distance_to(el3d.global_position),
			"label": "▲ VSTOUP DO VÝŤAHU → SEKTOR 2!",
		}

	return {"props": prop_markers, "enemies": enemy_markers, "vault": vault_marker, "elevator": elev_marker}


func get_hud_state() -> Dictionary:
	return {
		"prop": possessed_prop_type,
		"fused": fused_prop_type,
		"combo_name": String(active_combo.get("name", "")),
		"combo_desc": String(active_combo.get("desc", "")),
		"camera_mode": "3RD PERSON" if (is_third_person or is_overload) else "1ST PERSON",
		"is_overload": is_overload,
		"overload_timer": overload_timer,
		"slowmo_ratio": slowmo_energy / maxf(max_slowmo_energy, 0.1),
		"flight_ratio": flight_energy / maxf(max_flight_energy, 0.1),
		"is_flying": is_flying,
		"is_slowmo": is_slowmo_holding or rescue_slowmo_timer > 0.0,
		"targeted_prop": _targeted_prop.prop_type if (_targeted_prop != null and is_instance_valid(_targeted_prop)) else "",
		"speed_kmh": velocity.length() * 3.6,
	}


func _emit_state() -> void:
	emit_signal("state_changed", get_hud_state())
