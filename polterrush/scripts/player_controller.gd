class_name PlayerController
extends CharacterBody3D

signal state_changed(info: Dictionary)
signal impact_flash(color: Color)
signal cinema_mode_changed(active: bool, tag: String)
signal impact_frame_triggered(tint: Color)

const GRAVITY: float = 23.0
const MOUSE_SENS: float = 0.0024
const BASE_FOV: float = 80.0
const MAX_FOV: float = 106.0

var is_third_person: bool = false
var possessed_prop_type: String = ""
var fused_prop_type: String = ""
var active_combo: Dictionary = {}
var prop_durability: int = 0
var prop_max_durability: int = 1

# Movement feel polish: Coyote Time, Jump Buffering, Landing Camera Dip & Air Slam!
var _coyote_timer: float = 0.0
var _jump_buffer_timer: float = 0.0
var _was_on_floor: bool = false
var _last_fall_speed: float = 0.0
var _land_dip: float = 0.0
var is_air_slamming: bool = false
var _air_time: float = 0.0
var _speed_surge_timer: float = 0.0

# Interactive 3-Step First-Run Onboarding (auto-completes once you Possess -> Fuse -> Fire Combo!)
var onboarding_step: int = 3 # 0=Possess, 1=Hold [E] 0.35s to Fuse, 2=Fire Combo [LMB], 3=Done

# Deserving 0.35s Charged Combo Fuse + Body-Part Reclamation Slow-Mo
var _fuse_charging: bool = false
var _fuse_charge_time: float = 0.0
const FUSE_CHARGE_DURATION: float = 0.35
var _fuse_target: PropItem = null
var _reclaim_slowmo_timer: float = 0.0
var _hand_reach: float = 0.0

# === PERMANENT [Q] NEURAL HIJACK + DEDICATED [X] BLACK MARKET ULTIMATE ===
var is_hijacking_robot: bool = false
var hijack_timer: float = 0.0
const HIJACK_DURATION: float = 4.5
var hijack_cooldown: float = 0.0
const HIJACK_COOLDOWN: float = 18.0
var ultimate_cooldown: float = 0.0
var hijack_ammo: int = 0
const HIJACK_MAX_AMMO: int = 8
var _hijack_fire_cd: float = 0.0
var _hijack_beep_cd: float = 0.0
var _robot_step_cd: float = 0.0
var _muzzle_flash_timer: float = 0.0
var _gun_recoil_pitch: float = 0.0

var is_slowmo_holding: bool = false
var slowmo_energy: float = 1.6
var max_slowmo_energy: float = 1.6
var rescue_slowmo_timer: float = 0.0

var flight_energy: float = 2.4
var max_flight_energy: float = 2.4
var is_flying: bool = false
var _air_jumps_left: int = 0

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
var _zip_pending_hijack: bool = false
var _zip_exit_vel: Vector3 = Vector3.ZERO

# === GOD-TIER 21:9 FINALE TRACKING SLOW-MO KILL-CAM ===
var _hitstop_timer: float = 0.0
var _kill_cam_timer: float = 0.0
var _kill_cam_corpse: Node3D = null
var _kill_cam_fallback: Vector3 = Vector3.ZERO
var _kill_cam_orbit_angle: float = 0.0

var _targeted_prop: PropItem = null
var _targeted_robot: GhostHunter = null
var _snap_prop: PropItem = null
var _visible_props: Array[PropItem] = []
var _combo_partner_props: Array[PropItem] = []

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
	collision_mask = 1 | 2 | 64

	_refresh_perk_stats()
	onboarding_step = 3 if GameManager.onboarding_completed else 0
	_build_rig()
	_rebuild_visuals()
	GameManager.finale_kill_cam_requested.connect(_on_finale_kill_cam_requested)
	GameManager.vault_claimed.connect(_on_vault_claimed)
	call_deferred("_capture_mouse")
	_emit_state()


func _refresh_perk_stats() -> void:
	max_slowmo_energy = 2.6 if GameManager.has_perk("phase_ghost") else 1.6
	max_flight_energy = 3.6 if GameManager.has_perk("phase_ghost") else 2.4
	slowmo_energy = max_slowmo_energy
	flight_energy = max_flight_energy


func _on_vault_claimed(_pid: String, _pname: String, _desc: String) -> void:
	# Dramatic Slow-Mo Body-Part Reclamation Effect!
	_reclaim_slowmo_timer = 1.25
	_hand_reach = 1.0
	_trigger_impact_juice(Color(1.0, 0.88, 0.16), 0.42, 0.05)
	emit_signal("impact_frame_triggered", Color(1.0, 0.88, 0.18))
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
	_camera.far = 480.0
	_camera.current = true
	_head.add_child(_camera)

	# RIGHT SIDE: Possessed prop held cleanly like an FPS weapon (ZERO overlap with Left Spectral Hand!)
	_fps_main_holder = Node3D.new()
	_fps_main_holder.position = Vector3(0.56, -0.44, -0.88)
	_fps_main_holder.scale = Vector3.ONE * 0.38
	_camera.add_child(_fps_main_holder)

	# RIGHT-UPPER ORBIT: Fused combo partner floats crisply beside/above the possessed item!
	_fps_fused_holder = Node3D.new()
	_fps_fused_holder.position = Vector3(0.80, -0.16, -0.98)
	_fps_fused_holder.scale = Vector3.ONE * 0.27
	_camera.add_child(_fps_fused_holder)

	# LEFT SIDE: Reclaimed Cyber-Spectral Left Hand framed cleanly to the left of the Action Dock!
	_fps_spectral_hand = PropFactory.build_spectral_hand()
	_fps_spectral_hand.position = Vector3(-0.66, -0.34, -0.72)
	_fps_spectral_hand.rotation_degrees = Vector3(-42.0, 40.0, -28.0)
	_fps_spectral_hand.scale = Vector3.ONE * 0.54
	_fps_spectral_hand.visible = GameManager.has_soul_part("left_hand")
	_camera.add_child(_fps_spectral_hand)

	# Subtle sleek energy halo tucked neatly beneath the right-hand item (NOT a huge hula-hoop!)
	_fps_aura_ring = MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.44
	tm.outer_radius = 0.48
	_fps_aura_ring.mesh = tm
	var skin_col := GameManager.get_skin_color()
	var aura_mat := StandardMaterial3D.new()
	aura_mat.albedo_color = Color(skin_col.r, skin_col.g, skin_col.b, 0.42)
	aura_mat.emission_enabled = true
	aura_mat.emission = skin_col
	aura_mat.emission_energy_multiplier = 1.6
	aura_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	aura_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fps_aura_ring.material_override = aura_mat
	_fps_aura_ring.position = Vector3(0.56, -0.56, -0.88)
	_fps_aura_ring.scale = Vector3.ONE * 0.28
	_camera.add_child(_fps_aura_ring)

	_spring_arm = SpringArm3D.new()
	_spring_arm.spring_length = 4.9
	_spring_arm.collision_mask = 1
	_spring_arm.position = Vector3(0, 0.65, 0)
	_head.add_child(_spring_arm)

	_tp_camera = Camera3D.new()
	_tp_camera.fov = 86.0
	_tp_camera.near = 0.1
	_tp_camera.far = 480.0
	_spring_arm.add_child(_tp_camera)

	_tp_body_holder = Node3D.new()
	_tp_body_holder.position = Vector3(0, 0.72, 0)
	add_child(_tp_body_holder)

	_tp_fused_holder = Node3D.new()
	_tp_fused_holder.position = Vector3(0.84, 0.95, -0.1)
	_tp_fused_holder.scale = Vector3.ONE * 0.74
	add_child(_tp_fused_holder)

	_overload_orbit = Node3D.new()
	_overload_orbit.position = Vector3(0, 0.95, 0)
	_overload_orbit.visible = false
	add_child(_overload_orbit)

	var orbit_types := ["chair", "microwave", "speaker", "tv", "blender"]
	for i in range(orbit_types.size()):
		var angle := (TAU / float(orbit_types.size())) * float(i)
		var v := PropFactory.build_prop_visual(orbit_types[i])
		v.position = Vector3(cos(angle) * 1.48, sin(angle * 2.0) * 0.25, sin(angle) * 1.48)
		v.scale = Vector3.ONE * 0.72
		_overload_orbit.add_child(v)

	_tether_mesh = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.014
	cm.bottom_radius = 0.022
	cm.height = 1.0
	_tether_mesh.mesh = cm
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.12, 0.96, 1.0, 0.52)
	tmat.emission_enabled = true
	tmat.emission = Color(0.12, 0.96, 1.0)
	tmat.emission_energy_multiplier = 2.8
	tmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_tether_mesh.material_override = tmat
	_tether_mesh.top_level = true
	_tether_mesh.visible = false
	add_child(_tether_mesh)

	_kill_cam = Camera3D.new()
	_kill_cam.fov = 52.0
	_kill_cam.top_level = true
	add_child(_kill_cam)


func _input(event: InputEvent) -> void:
	if is_dead or GameManager.is_floor_complete or get_tree().paused:
		return

	if event is InputEventMouseButton and event.pressed:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return

	# Allow clicking LMB to skip Finale Kill-Cam early if desired!
	if _kill_cam_timer > 0.0 and event.is_action_pressed("primary_action"):
		_end_finale_kill_cam()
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
		if not is_hijacking_robot:
			_begin_fuse_charge()

	if event.is_action_released("magnet_snap"):
		if _fuse_charging:
			if _fuse_charge_time < FUSE_CHARGE_DURATION:
				ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.5, 0), "HOLD [E] 0.35s TO FUSE!", Color(1.0, 0.84, 0.14), 68)
			_cancel_fuse_charge()

	if event.is_action_pressed("hijack_robot"):
		_try_trigger_hijack_superpower()

	if event.is_action_pressed("use_ultimate"):
		_try_trigger_ultimate_power()

	if event.is_action_pressed("air_slam"):
		_try_start_air_slam()

	if event.is_action_pressed("throw_prop"):
		if is_hijacking_robot:
			_end_robot_hijack(true)
		else:
			_throw_current_prop()

	if event.is_action_pressed("primary_action"):
		if is_hijacking_robot:
			_fire_hijack_blaster()
		else:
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
	if _speed_surge_timer > 0.0:
		_speed_surge_timer -= unscaled_delta
	if _hijack_fire_cd > 0.0:
		_hijack_fire_cd -= unscaled_delta
	if _muzzle_flash_timer > 0.0:
		_muzzle_flash_timer -= unscaled_delta
		if _muzzle_flash_timer <= 0.0:
			_set_muzzle_flash_visible(false)
	if _gun_recoil_pitch > 0.0:
		_gun_recoil_pitch = maxf(0.0, _gun_recoil_pitch - unscaled_delta * 2.2)
	if not is_hijacking_robot and hijack_cooldown > 0.0:
		hijack_cooldown = maxf(0.0, hijack_cooldown - unscaled_delta)
	if ultimate_cooldown > 0.0:
		ultimate_cooldown = maxf(0.0, ultimate_cooldown - unscaled_delta)
	if dash_timer > 0.0:
		dash_timer -= delta
	if beyblade_timer > 0.0:
		beyblade_timer -= delta
		_tp_body_holder.rotate_y(delta * 26.0)
	if invuln_timer > 0.0:
		invuln_timer -= unscaled_delta
	if rescue_slowmo_timer > 0.0:
		rescue_slowmo_timer -= unscaled_delta
	if _reclaim_slowmo_timer > 0.0:
		_reclaim_slowmo_timer = maxf(0.0, _reclaim_slowmo_timer - unscaled_delta)
	if _hand_reach > 0.0:
		_hand_reach = maxf(0.0, _hand_reach - unscaled_delta * 3.0)
	if _viewmodel_kick > 0.0:
		_viewmodel_kick = maxf(0.0, _viewmodel_kick - unscaled_delta * 5.0)

	# === DESERVING 0.35s CHARGED COMBO FUSE ===
	if _fuse_charging:
		if not Input.is_action_pressed("magnet_snap") or _fuse_target == null or not is_instance_valid(_fuse_target) or possessed_prop_type.is_empty():
			_cancel_fuse_charge()
		else:
			_fuse_charge_time += unscaled_delta
			_hand_reach = clampf(_fuse_charge_time / FUSE_CHARGE_DURATION, 0.0, 1.0)
			if _fuse_charge_time >= FUSE_CHARGE_DURATION:
				var locked_t := _fuse_target
				_cancel_fuse_charge()
				_complete_fuse_snap(locked_t)

	# === FIRST-PERSON ROBOT HIJACK COUNTDOWN, WARNING BEEPS & PLASMA RIFLE ===
	if is_hijacking_robot:
		hijack_timer -= unscaled_delta
		if hijack_timer <= 1.55 and hijack_timer > 0.0:
			_hijack_beep_cd -= unscaled_delta
			if _hijack_beep_cd <= 0.0:
				_hijack_beep_cd = 0.22 if hijack_timer < 0.7 else 0.36
				AudioFX.play_sfx("hijack_beep", 0.02, -1.5)
		if Input.is_action_pressed("primary_action") and _hijack_fire_cd <= 0.0 and hijack_ammo > 0:
			_fire_hijack_blaster()
		if hijack_timer <= 0.0:
			_end_robot_hijack(true)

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

	# Time-scale priority: Hit-Stop > 21:9 Finale Kill-Cam > Body Reclaim > Slow-Mo Aim > Normal
	if _hitstop_timer > 0.0:
		_hitstop_timer -= unscaled_delta
		Engine.time_scale = 0.04
	elif _kill_cam_timer > 0.0:
		_kill_cam_timer -= unscaled_delta
		Engine.time_scale = 0.13 # Ultra-dramatic cinematic glass-shattering slow-mo!
		AudioFX.set_slowmo_intensity(0.92)
		_update_kill_cam(unscaled_delta)
		if _kill_cam_timer <= 0.0:
			_end_finale_kill_cam()
	elif _reclaim_slowmo_timer > 0.0:
		Engine.time_scale = 0.34
		AudioFX.set_slowmo_intensity(0.55)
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

	# Continuous extinguisher / Turbo Drift / Ceiling Fan thrust
	if not is_hijacking_robot and Input.is_action_pressed("primary_action") and (possessed_prop_type in ["extinguisher", "ceiling_fan"] or active_combo.get("id", "") == "turbo_drift"):
		var forward := -_camera.global_transform.basis.z
		var thrust := 36.0 if active_combo.get("id", "") == "turbo_drift" else 24.0
		velocity += forward * thrust * delta
		if possessed_prop_type == "ceiling_fan":
			velocity.y = lerpf(velocity.y, 7.5, clampf(delta * 6.0, 0.0, 1.0))
		else:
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
	_scan_targets()
	_update_tether_beam()
	_update_camera_juice(delta, unscaled_delta)


func _set_muzzle_flash_visible(vis: bool) -> void:
	var mf := _fps_fused_holder.find_child("MuzzleFlash", true, false) as Node3D
	if mf != null:
		mf.visible = vis
		if vis:
			mf.rotation.z = randf_range(0.0, TAU)


func _fire_hijack_blaster() -> void:
	if _hijack_fire_cd > 0.0 or hijack_ammo <= 0:
		return
	hijack_ammo -= 1
	_hijack_fire_cd = 0.26 # Heavy, punchy Cyberpunk plasma cannon cadence
	_viewmodel_kick = 0.95
	_gun_recoil_pitch = 0.28
	_muzzle_flash_timer = 0.065
	_set_muzzle_flash_visible(true)
	_screen_shake = maxf(_screen_shake, 0.20)
	AudioFX.play_sfx("plasma_shot", 0.08, 1.5)

	var cam := _camera
	var origin := cam.global_position + (-cam.global_transform.basis.z * 0.7) + Vector3(0, -0.06, 0)
	var dir := -cam.global_transform.basis.z
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 65.0, 1 | 2 | 16)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	var end_pos := origin + dir * 58.0

	if not hit.is_empty():
		end_pos = hit["position"]
		FxSpawner.spawn_plasma_impact(get_tree().current_scene, end_pos)
		var collider: Object = hit["collider"]
		if collider != null and collider.has_method("shatter"):
			collider.shatter(end_pos, dir)
		elif collider != null and collider.has_method("take_lethal_hit"):
			collider.take_lethal_hit(dir * 28.0 + Vector3(0, 5.2, 0), "HIJACKED ROBOT BLASTER", 148.0, false, global_position)
			ComicPopup.spawn(get_tree().current_scene, end_pos + Vector3(0, 0.9, 0), "PLASMA HIT", Color(1.0, 0.28, 0.16), 80)
			slowmo_energy = max_slowmo_energy

	var muzzle_world := cam.global_position + cam.global_transform.basis.x * 0.36 - cam.global_transform.basis.y * 0.22 - cam.global_transform.basis.z * 0.95
	FxSpawner.spawn_zip_trail(get_tree().current_scene, muzzle_world, end_pos, Color(1.0, 0.26, 0.14))
	_emit_state()

	# Empty plasma magazine triggers immediate overload detonation!
	if hijack_ammo <= 0:
		hijack_timer = minf(hijack_timer, 0.24)


func _end_robot_hijack(self_destruct: bool) -> void:
	is_hijacking_robot = false
	hijack_timer = 0.0
	hijack_ammo = 0
	_set_muzzle_flash_visible(false)
	if self_destruct:
		AudioFX.play_sfx("robot_explode", 0.05, 3.0)
		FxSpawner.spawn_robot_explosion(get_tree().current_scene, global_position + Vector3(0, 1.1, 0), Vector3.UP, false)
		_trigger_impact_juice(Color(1.0, 0.42, 0.12), 0.55, 0.035)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.9, 0), "OVERLOAD SELF-DESTRUCT", Color(1.0, 0.38, 0.12), 96)
		GameManager.add_damage(4200, "Zničený hacknutý robot B.O.O.")
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 8.5:
				if enemy.has_method("take_lethal_hit"):
					var d: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.6, 0)
					enemy.take_lethal_hit(d.normalized() * 26.0, "HIJACK SELF-DESTRUCT", 120.0, true, global_position)
		velocity = Vector3(velocity.x, 11.5, velocity.z)
		rescue_slowmo_timer = 1.15
		invuln_timer = 0.65
		flight_energy = max_flight_energy
	_rebuild_visuals()
	_emit_state()


func _move_player(delta: float, unscaled_delta: float) -> void:
	var input_vec := Vector2(
		Input.get_action_strength("move_right") - Input.get_action_strength("move_left"),
		Input.get_action_strength("move_back") - Input.get_action_strength("move_forward")
	)
	var wish_dir := (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()

	var max_speed := 15.0
	var accel := 16.0
	var jump_vel := 9.4
	if is_hijacking_robot:
		max_speed = 11.8 # Heavy armored security droid stride!
		accel = 14.0
		jump_vel = 7.4
	elif is_overload:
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

	# Mutator & Perk Speed Modifiers
	if GameManager.get_mutator_id() == "turbo_overdrive":
		max_speed *= 1.22
	if _speed_surge_timer > 0.0:
		max_speed *= 1.32

	is_flying = false
	if Input.is_action_just_pressed("jump"):
		_jump_buffer_timer = 0.13
	elif _jump_buffer_timer > 0.0:
		_jump_buffer_timer = maxf(0.0, _jump_buffer_timer - unscaled_delta)

	var on_floor := is_on_floor()
	if on_floor:
		if is_air_slamming:
			_execute_air_slam_impact()
		elif not _was_on_floor and _last_fall_speed < -7.5:
			_land_dip = clampf(-_last_fall_speed * 0.011, 0.04, 0.22)
			AudioFX.play_sfx("robot_step" if is_hijacking_robot else "bonk", 0.14, -10.0)
		_coyote_timer = 0.13
		_air_time = 0.0
		flight_energy = minf(max_flight_energy, flight_energy + unscaled_delta * 1.9)
		_air_jumps_left = 1 if GameManager.has_soul_part("legs") else 0
		if is_hijacking_robot and Vector2(velocity.x, velocity.z).length() > 2.5:
			_robot_step_cd -= unscaled_delta
			if _robot_step_cd <= 0.0:
				_robot_step_cd = 0.34
				AudioFX.play_sfx("robot_step", 0.08, -4.0)
	else:
		_coyote_timer = maxf(0.0, _coyote_timer - unscaled_delta)
		_air_time += unscaled_delta
		_last_fall_speed = minf(_last_fall_speed, velocity.y)
	_was_on_floor = on_floor
	if on_floor:
		_last_fall_speed = 0.0

	if _jump_buffer_timer > 0.0 and _coyote_timer > 0.0:
		velocity.y = jump_vel
		_jump_buffer_timer = 0.0
		_coyote_timer = 0.0
		is_air_slamming = false
		AudioFX.play_sfx("robot_step" if is_hijacking_robot else "whoosh", 0.12, -3.5 if is_hijacking_robot else -6.0)
	elif not on_floor:
		if is_air_slamming:
			velocity.y = -38.0
		elif Input.is_action_just_pressed("jump") and _air_jumps_left > 0 and not is_hijacking_robot:
			_air_jumps_left -= 1
			_jump_buffer_timer = 0.0
			velocity.y = jump_vel * 1.12
			AudioFX.play_sfx("snap", 0.08, 1.2)
			AudioFX.play_sfx("whoosh", 0.08, 0.5)
			# Visible Kinetic Legs Boot Shockwave Ring!
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.1, 0), 3.6, GameManager.get_skin_color())
			FxSpawner.spawn_puff(get_tree().current_scene, global_position, GameManager.get_skin_color(), 6, 0.85)
		elif Input.is_action_pressed("jump") and flight_energy > 0.05 and not is_hijacking_robot:
			is_flying = true
			flight_energy = maxf(0.0, flight_energy - unscaled_delta)
			var lift_speed := 7.6 if GameManager.has_perk("phase_ghost") else 6.4
			velocity.y = lerpf(velocity.y, lift_speed, clampf(delta * 7.5, 0.0, 1.0))
			_fx_timer -= unscaled_delta
			if _fx_timer <= 0.0:
				_fx_timer = 0.09
				FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.25, 0), GameManager.get_skin_color(), 2, 0.55)
		else:
			var wall_run := is_on_wall() and GameManager.has_soul_part("legs") and wish_dir.length() > 0.1 and not is_hijacking_robot
			var mut_grav := 0.62 if GameManager.get_mutator_id() == "low_gravity" else 1.0
			var grav_mult := 0.22 if wall_run else ((0.58 if (possessed_prop_type.is_empty() and not is_hijacking_robot) else 1.0) * mut_grav)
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
				_trigger_impact_juice(Color(0.3, 0.92, 1.0), 0.28, 0.025)


func _check_high_speed_impacts() -> void:
	if is_hijacking_robot:
		return
	var speed := velocity.length()
	var can_ram := is_overload or beyblade_timer > 0.0 or (not possessed_prop_type.is_empty() and (speed > 12.2 or dash_timer > 0.0))
	if not can_ram:
		return

	var hit_radius := 3.8 if beyblade_timer > 0.0 else (2.5 if is_overload else 1.65)
	var center := global_position + Vector3(0, 0.85, 0)

	for glass in get_tree().get_nodes_in_group("glass"):
		if is_instance_valid(glass) and glass.global_position.distance_to(center) <= hit_radius + 0.85:
			if glass.has_method("shatter"):
				glass.shatter(center, velocity.normalized())
				_trigger_impact_juice(Color(0.3, 0.92, 1.0), 0.25, 0.02)

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		if enemy.global_position.distance_to(center) <= hit_radius + 0.75 and enemy.has_method("take_lethal_hit"):
			var speed_kmh := maxf(speed * 3.6, 58.0)
			var w_name := "KOVOVÝ BEYBLADE" if beyblade_timer > 0.0 else ("POLTER-OVERLOAD" if is_overload else String(ComboSystem.get_prop(possessed_prop_type)["name"]))
			var is_combo := not active_combo.is_empty() or is_overload or beyblade_timer > 0.0
			if not active_combo.is_empty():
				w_name = String(active_combo["name"])
			var popup_txt := "SHRED" if beyblade_timer > 0.0 else ("OVERLOAD" if is_overload else String(ComboSystem.get_prop(possessed_prop_type)["onomatopoeia"]))
			var popup_col: Color = Color(0.28, 1.0, 0.58) if beyblade_timer > 0.0 else (Color(0.15, 0.95, 1.0) if is_overload else ComboSystem.get_prop(possessed_prop_type)["color"])
			var knock := (velocity.normalized() + Vector3(0, 0.45, 0)).normalized() * maxf(speed * 1.25, 25.0)
			var hit_registered: bool = bool(enemy.take_lethal_hit(knock, w_name, speed_kmh, is_combo, global_position))
			if not hit_registered:
				continue
			AudioFX.play_sfx("bonk", 0.08, 2.0)
			ComicPopup.spawn(get_tree().current_scene, enemy.global_position + Vector3(0, 2.0, 0), popup_txt, popup_col, 64)
			_trigger_impact_juice(popup_col, 0.34, 0.04)
			slowmo_energy = max_slowmo_energy
			flight_energy = max_flight_energy
			# Cleanly bounce off a surviving multi-HP Boss Mech instead of grinding inside its collider!
			if is_instance_valid(enemy) and bool(enemy.get("is_boss")) and enemy is Node3D:
				var away: Vector3 = global_position - (enemy as Node3D).global_position
				away.y = 0.0
				away = away.normalized() if away.length() > 0.05 else Vector3(0, 0, 1)
				velocity = away * 15.0 + Vector3(0, 6.2, 0)


func _has_los_to(pos: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var from := _get_current_view_camera().global_position
	var query := PhysicsRayQueryParameters3D.create(from, pos, 1)
	query.exclude = [get_rid()]
	return space.intersect_ray(query).is_empty()


func _scan_targets() -> void:
	_visible_props.clear()
	_combo_partner_props.clear()
	var prev_prop := _targeted_prop
	var best_prop: PropItem = null
	var best_prop_score: float = -1.0
	var best_snap: PropItem = null
	var reach_mult := 1.8 if GameManager.has_perk("magnet_overdrive") else 1.0
	var best_snap_dist: float = (20.0 if GameManager.has_soul_part("left_hand") else 14.0) * reach_mult

	var best_robot: GhostHunter = null
	var best_robot_score: float = -1.0

	var cam := _get_current_view_camera()
	var cam_pos := cam.global_position
	var cam_fwd := -cam.global_transform.basis.z

	var has_vessel := (not possessed_prop_type.is_empty()) and active_combo.is_empty()

	# Pre-filter by distance & dot angle FIRST, plus light up GOLD COMBO PARTNERS automatically!
	var candidates: Array[Dictionary] = []
	for node in get_tree().get_nodes_in_group("props"):
		var prop := node as PropItem
		if prop == null or not is_instance_valid(prop):
			continue
		prop.set_highlighted(false)
		var is_partner := has_vessel and (not ComboSystem.check_forbidden_combo(possessed_prop_type, prop.prop_type).is_empty())
		var to_prop := prop.global_position - cam_pos
		var dist := to_prop.length()
		if is_partner and dist <= 22.0 and dist >= 0.4:
			prop.set_combo_partner_glow(true)
			_combo_partner_props.append(prop)
		else:
			prop.set_combo_partner_glow(false)

		if dist > 30.0 or dist < 0.35:
			continue
		var dot := cam_fwd.dot(to_prop / dist)
		if dot <= 0.35:
			continue
		var score := dot * 2.4 - (dist / 30.0) * 0.40
		if is_partner:
			score += 0.22
		if is_slowmo_holding and prop == prev_prop:
			score += 0.35
		candidates.append({"prop": prop, "dist": dist, "dot": dot, "score": score})

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["score"]) > float(b["score"]))
	var ray_budget := mini(candidates.size(), 8 if (is_slowmo_holding or rescue_slowmo_timer > 0.0) else 5)
	for i in range(ray_budget):
		var c: Dictionary = candidates[i]
		var prop := c["prop"] as PropItem
		var dist: float = float(c["dist"])
		var dot: float = float(c["dot"])
		var score: float = float(c["score"])
		if not _has_los_to(prop.global_position + Vector3(0, 0.2, 0)):
			continue
		_visible_props.append(prop)

		var min_cone := 0.58 if dist < 4.5 else (0.78 if is_slowmo_holding else 0.86)
		if dot > min_cone and score > best_prop_score:
			best_prop_score = score
			best_prop = prop

		if dist < best_snap_dist and dot > (0.50 if dist < 5.0 else 0.78):
			best_snap_dist = dist
			best_snap = prop

	# Scan Hijackable Security Robots ONLY when Neural Hijack is equipped!
	if GameManager.equipped_power == "hijack":
		for node in get_tree().get_nodes_in_group("enemies"):
			var bot := node as GhostHunter
			if bot == null or not is_instance_valid(bot) or not bot.can_be_hijacked():
				continue
			var target_pos := bot.global_position + Vector3(0, 1.45, 0)
			var to_bot := target_pos - cam_pos
			var dist := to_bot.length()
			if dist > 24.0 or dist < 1.0:
				continue
			var dot := cam_fwd.dot(to_bot / dist)
			if dot > 0.72 and _has_los_to(target_pos):
				var score := dot * 2.5 - (dist / 24.0) * 0.45
				if score > best_robot_score:
					best_robot_score = score
					best_robot = bot

	_targeted_robot = best_robot
	_targeted_prop = best_prop
	_snap_prop = best_snap

	if _targeted_prop != null:
		var col := GameManager.get_skin_color()
		if not possessed_prop_type.is_empty():
			if not ComboSystem.check_forbidden_combo(possessed_prop_type, _targeted_prop.prop_type).is_empty():
				col = Color(1.0, 0.86, 0.10)
		_targeted_prop.set_highlighted(true, col)


func _update_tether_beam() -> void:
	var target_node: PropItem = null
	var beam_col := GameManager.get_skin_color()
	if _fuse_charging and _fuse_target != null and is_instance_valid(_fuse_target):
		target_node = _fuse_target
		beam_col = Color(1.0, 0.86, 0.12) # Crackling Gold Charge Arc!
	elif (is_slowmo_holding or rescue_slowmo_timer > 0.0) and _targeted_prop != null and is_instance_valid(_targeted_prop):
		target_node = _targeted_prop

	if target_node != null:
		# Sleek telekinetic energy thread originating from Left Spectral Hand / lower-left (never dead-center face!)
		var start := global_position + Vector3(0, 0.92, 0)
		if _camera.current:
			if _fps_spectral_hand.visible:
				start = _fps_spectral_hand.global_position + (-_camera.global_transform.basis.z * 0.14)
			else:
				start = _camera.global_position - _camera.global_transform.basis.x * 0.48 - _camera.global_transform.basis.y * 0.36 - _camera.global_transform.basis.z * 0.58
		var end := target_node.global_position + Vector3(0, 0.25, 0)
		var dist := start.distance_to(end)
		if dist > 0.35:
			_tether_mesh.visible = true
			var tmat := _tether_mesh.material_override as StandardMaterial3D
			if tmat != null:
				tmat.albedo_color = Color(beam_col.r, beam_col.g, beam_col.b, 0.68 if _fuse_charging else 0.42)
				tmat.emission = beam_col
			_tether_mesh.global_position = (start + end) * 0.5
			_tether_mesh.look_at(end, Vector3.UP)
			_tether_mesh.rotate_object_local(Vector3.RIGHT, PI * 0.5)
			var thick := 1.45 if _fuse_charging else 0.85
			_tether_mesh.scale = Vector3(thick, dist, thick)
			return
	_tether_mesh.visible = false


func on_glass_vampire_trigger() -> void:
	slowmo_energy = max_slowmo_energy
	flight_energy = max_flight_energy
	hijack_cooldown = maxf(0.0, hijack_cooldown - 2.0)
	ultimate_cooldown = maxf(0.0, ultimate_cooldown - 2.0)


func _try_start_air_slam() -> void:
	if is_on_floor() or is_hijacking_robot or _zip_active or is_air_slamming:
		return
	if _air_time < 0.14:
		return
	is_air_slamming = true
	velocity.y = -38.0
	AudioFX.play_sfx("whoosh", 0.05, 1.8)
	ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.2, 0), "AIR SLAM!", Color(1.0, 0.72, 0.14), 76)


func _execute_air_slam_impact() -> void:
	is_air_slamming = false
	var has_quake := GameManager.has_perk("slam_quake")
	var slam_r := 13.5 if has_quake else 8.5
	var kill_r := 8.5 if has_quake else 4.8
	var col := Color(1.0, 0.52, 0.10) if has_quake else GameManager.get_skin_color()

	_land_dip = 0.26
	_trigger_impact_juice(col, 0.48, 0.04)
	AudioFX.play_sfx("explosion", 0.06, 2.5)
	FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.2, 0), slam_r, col)
	ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.8, 0), "SEISMIC SLAM!" if has_quake else "AIR SLAM!", col, 102)
	GameManager.add_damage(1800, "Kráter v mramorovej podlahe (Air Slam)")

	for glass in get_tree().get_nodes_in_group("glass"):
		if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= slam_r:
			if glass.has_method("shatter"):
				glass.shatter(global_position, (glass.global_position - global_position).normalized())

	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not is_instance_valid(enemy):
			continue
		var d: float = enemy.global_position.distance_to(global_position)
		if d <= kill_r and enemy.has_method("take_lethal_hit"):
			var dir: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.85, 0)
			enemy.take_lethal_hit(dir.normalized() * 28.0, "AIR SLAM", 122.0, has_quake, global_position)
		elif d <= slam_r:
			if enemy.has_method("apply_knockback"):
				var dir: Vector3 = (enemy.global_position - global_position).normalized() * 14.0 + Vector3(0, 13.5, 0)
				enemy.apply_knockback(dir)
			if enemy.has_method("apply_stun"):
				enemy.apply_stun(2.4, "LAUNCHED")


func _cancel_fuse_charge() -> void:
	_fuse_charging = false
	_fuse_charge_time = 0.0
	_fuse_target = null


func _begin_fuse_charge() -> void:
	if possessed_prop_type.is_empty():
		if _targeted_prop != null and is_instance_valid(_targeted_prop):
			_begin_zip_into_prop(_targeted_prop, false)
		return

	var target := _snap_prop if _snap_prop != null else _targeted_prop
	if target == null and not _combo_partner_props.is_empty():
		var nearest_p: PropItem = null
		var best_d := 16.0
		for cp in _combo_partner_props:
			if is_instance_valid(cp):
				var d := global_position.distance_to(cp.global_position)
				if d < best_d:
					best_d = d
					nearest_p = cp
		target = nearest_p

	if target == null or not is_instance_valid(target):
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), "LOOK AT GOLD PROP [HOLD E]", Color(1.0, 0.84, 0.14), 68)
		return
	var reach_mult := 1.8 if GameManager.has_perk("magnet_overdrive") else 1.0
	var max_reach := (22.0 if GameManager.has_soul_part("left_hand") else 15.0) * reach_mult
	if target.global_position.distance_to(global_position) > max_reach:
		return

	_fuse_charging = true
	_fuse_charge_time = 0.0
	_fuse_target = target
	AudioFX.play_sfx("hijack_in", 0.15, -3.5)


func _complete_fuse_snap(target: PropItem) -> void:
	if target == null or not is_instance_valid(target):
		return
	var snap_pos := target.global_position
	fused_prop_type = target.prop_type
	target.queue_free()
	AudioFX.play_sfx("snap", 0.04, 2.2)
	FxSpawner.spawn_zip_trail(get_tree().current_scene, snap_pos, global_position + Vector3(0, 0.9, 0), Color(1.0, 0.86, 0.12))
	_viewmodel_kick = 0.72
	_hand_reach = 1.0

	if GameManager.has_perk("magnet_overdrive"):
		_speed_surge_timer = 1.8
		invuln_timer = maxf(invuln_timer, 0.65)

	active_combo = ComboSystem.check_forbidden_combo(possessed_prop_type, fused_prop_type)
	if not active_combo.is_empty():
		var cid := String(active_combo["id"])
		var cname := String(active_combo["name"])
		GameManager.register_combo_discovery(cid, cname)
		GameManager.add_damage(1500, "CHARGED COMBO FUSE: " + cname)
		var cd_cut := 8.0 if GameManager.has_perk("combo_frenzy") else 5.0
		hijack_cooldown = maxf(0.0, hijack_cooldown - cd_cut)
		ultimate_cooldown = maxf(0.0, ultimate_cooldown - cd_cut)
		AudioFX.play_sfx("combo", 0.02, 3.0)
		FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.7, 0), 5.5, Color(1.0, 0.86, 0.14))
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.9, 0), cname + " +$1,500 // [LMB]!", active_combo["color"], 102)
		_trigger_impact_juice(active_combo["color"], 0.32, 0.05)
		if onboarding_step == 1:
			onboarding_step = 2

	_rebuild_visuals()
	_emit_state()


func _get_hijack_base_cd() -> float:
	return HIJACK_COOLDOWN * (0.65 if GameManager.has_perk("overclocked_q") else 1.0)


func _get_ultimate_base_cd() -> float:
	var pdata := GameManager.get_equipped_power_data()
	var base := float(pdata.get("cd", 18.0))
	return base * (0.65 if GameManager.has_perk("overclocked_q") else 1.0)


func _try_trigger_ultimate_power() -> void:
	# DEDICATED [X] BLACK MARKET ULTIMATE (NEVER overwrites [Q] Neural Hijack!)
	if _zip_active:
		return
	var power_id := GameManager.equipped_power
	if power_id.is_empty():
		AudioFX.play_sfx("shield", 0.08, -2.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "BUY [X] ULTIMATE IN SHOP [B]!", Color(1.0, 0.84, 0.14), 64)
		return
	if ultimate_cooldown > 0.0:
		AudioFX.play_sfx("shield", 0.08, -2.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "[X] CHARGING: %.1fs" % ultimate_cooldown, Color(1.0, 0.56, 0.14), 64)
		return

	var overclock := 1.35 if GameManager.has_perk("overclocked_q") else 1.0
	ultimate_cooldown = _get_ultimate_base_cd()

	if power_id == "phantom_surge":
		# [X] ULTIMATE 1: PHANTOM OVERCLOCK (Reflects all plasma bolts + refills Slow-Mo & +2 Prop Armor!)
		var rad := 14.0 * overclock
		var col := Color(1.0, 0.84, 0.14)
		slowmo_energy = max_slowmo_energy
		flight_energy = max_flight_energy
		if not possessed_prop_type.is_empty():
			prop_max_durability = maxi(prop_max_durability, prop_durability + 2)
			prop_durability += 2
		AudioFX.play_sfx("combo", 0.04, 2.8)
		FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.7, 0), rad, col)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.0, 0), "PHANTOM OVERCLOCK!", col, 68)
		_trigger_impact_juice(col, 0.36, 0.03)
		for bolt in get_tree().get_nodes_in_group("enemy_bolts"):
			if is_instance_valid(bolt) and bolt is Node3D and (bolt as Node3D).global_position.distance_to(global_position) <= rad:
				if bolt.has_method("reflect_bolt"):
					bolt.reflect_bolt(((bolt as Node3D).global_position - global_position).normalized())
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= rad:
				if enemy.has_method("apply_knockback"):
					var out_d: Vector3 = (enemy.global_position - global_position).normalized() * 20.0 + Vector3(0, 8.0, 0)
					enemy.apply_knockback(out_d)
				if enemy.has_method("apply_stun"):
					enemy.apply_stun(2.5, "KNOCKED BACK")
		_emit_state()
		return

	if power_id == "tornado":
		# [X] ULTIMATE 2: TELEKINESIS TORNADO (14m gravity vortex!)
		var rad := 14.0 * overclock
		var col := Color(0.14, 0.96, 1.0)
		AudioFX.play_sfx("combo", 0.04, 3.0)
		AudioFX.play_sfx("whoosh", 0.05, 3.0)
		FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.5, 0), rad, col)
		FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 2.2, 0), rad * 0.8, Color(0.55, 0.98, 1.0))
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.1, 0), "TELEKINESIS TORNADO!", col, 68)
		_trigger_impact_juice(col, 0.50, 0.04)
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= rad:
				var out_d: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.75, 0)
				if enemy.has_method("take_lethal_hit"):
					enemy.take_lethal_hit(out_d.normalized() * 34.0, "TELEKINESIS TORNADO", 142.0, true, global_position)
		for prop in get_tree().get_nodes_in_group("props"):
			if is_instance_valid(prop) and prop is RigidBody3D and prop.global_position.distance_to(global_position) <= rad:
				var out_p: Vector3 = (prop.global_position - global_position).normalized() + Vector3(0, 0.85, 0)
				(prop as RigidBody3D).linear_velocity = out_p.normalized() * 28.0
		for glass in get_tree().get_nodes_in_group("glass"):
			if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= rad:
				if glass.has_method("shatter"):
					glass.shatter(global_position, (glass.global_position - global_position).normalized())
		_emit_state()
		return

	if power_id == "emp_blackout":
		# [X] ULTIMATE 3: EMP BLACKOUT (22m floor-wide EMP shatters ALL Riot/Boss Shields + fries drones!)
		var rad := 22.0 * overclock
		var kill_r := 11.0 * overclock
		var col := Color(0.74, 0.34, 1.0)
		AudioFX.play_sfx("zap", 0.04, 3.2)
		AudioFX.play_sfx("explosion", 0.08, 1.8)
		FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 1.0, 0), rad, col)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.1, 0), "EMP BLACKOUT!", col, 68)
		_trigger_impact_juice(col, 0.48, 0.045)
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if not is_instance_valid(enemy):
				continue
			var d: float = enemy.global_position.distance_to(global_position)
			if d <= rad and enemy.has_method("shatter_shield"):
				enemy.shatter_shield(5.0 * overclock)
			if d <= kill_r and enemy.has_method("take_lethal_hit"):
				var out_d: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.5, 0)
				enemy.take_lethal_hit(out_d.normalized() * 24.0, "EMP BLACKOUT", 130.0, true, global_position)
		for glass in get_tree().get_nodes_in_group("glass"):
			if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= 14.0:
				if glass.has_method("shatter"):
					glass.shatter(global_position, (glass.global_position - global_position).normalized())
		_emit_state()
		return


func _try_trigger_hijack_superpower() -> void:
	# PERMANENT [Q] SIGNATURE ABILITY: NEURAL HIJACK (ALWAYS AVAILABLE — NEVER OVERWRITTEN!)
	if _zip_active:
		return
	if is_hijacking_robot:
		_end_robot_hijack(true)
		return
	if hijack_cooldown > 0.0:
		AudioFX.play_sfx("shield", 0.08, -2.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "[Q] HIJACK CHARGING: %.1fs" % hijack_cooldown, Color(1.0, 0.44, 0.22), 64)
		return

	var target_bot: GhostHunter = _targeted_robot if (_targeted_robot != null and is_instance_valid(_targeted_robot) and _targeted_robot.can_be_hijacked()) else null
	if target_bot == null:
		var cam := _get_current_view_camera()
		var cam_pos := cam.global_position
		var cam_fwd := -cam.global_transform.basis.z
		var best_dist := 24.0
		for node in get_tree().get_nodes_in_group("enemies"):
			var b := node as GhostHunter
			if b == null or not is_instance_valid(b) or not b.can_be_hijacked():
				continue
			var tp := b.global_position + Vector3(0, 1.45, 0)
			var to_b := tp - cam_pos
			var d := to_b.length()
			if d < best_dist and cam_fwd.dot(to_b / maxf(d, 0.01)) > 0.45 and _has_los_to(tp):
				best_dist = d
				target_bot = b

	if target_bot == null:
		AudioFX.play_sfx("shield", 0.12, -3.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "NO ROBOT TARGET IN SIGHT", Color(1.0, 0.36, 0.22), 72)
		return

	is_slowmo_holding = false
	hijack_cooldown = _get_hijack_base_cd()
	_begin_zip_into_robot(target_bot)


func _execute_zip_possess() -> void:
	if _targeted_prop != null and is_instance_valid(_targeted_prop):
		_begin_zip_into_prop(_targeted_prop, true)


func _begin_zip_into_robot(bot: GhostHunter) -> void:
	if is_hijacking_robot:
		_end_robot_hijack(false)
	_zip_start = global_position
	_zip_end = bot.global_position + Vector3(0, 0.1, 0)
	_zip_pending_hijack = true
	_zip_pending_prop_type = ""
	_zip_exit_vel = Vector3.ZERO
	_zip_elapsed = 0.0
	_zip_active = true
	rescue_slowmo_timer = 0.0
	bot.consume_for_hijack()
	FxSpawner.spawn_zip_trail(get_tree().current_scene, _zip_start + Vector3(0, 0.9, 0), _zip_end + Vector3(0, 1.4, 0), Color(1.0, 0.20, 0.18))
	AudioFX.play_sfx("hijack_in", 0.04, 2.2)


func _begin_zip_into_prop(target: PropItem, throw_old: bool) -> void:
	if is_hijacking_robot:
		_end_robot_hijack(true)
	var cam := _get_current_view_camera()
	var aim_dir := -cam.global_transform.basis.z

	if throw_old and not possessed_prop_type.is_empty():
		var old_combo_id := String(active_combo.get("id", ""))
		var old_combo_name := String(active_combo.get("name", ""))
		_spawn_thrown_prop(possessed_prop_type, global_position + Vector3(0, 0.95, 0) + aim_dir * 0.95, aim_dir * 38.0 + Vector3(0, 2.0, 0), old_combo_id, old_combo_name)

	_zip_start = global_position
	_zip_end = target.global_position + Vector3(0, 0.25, 0)
	_zip_pending_hijack = false
	_zip_pending_prop_type = target.prop_type
	_zip_exit_vel = (_zip_end - _zip_start).normalized() * 14.0 + Vector3(0, 2.6, 0)
	_zip_elapsed = 0.0
	_zip_active = true
	rescue_slowmo_timer = 0.0
	target.queue_free()

	FxSpawner.spawn_zip_trail(get_tree().current_scene, _zip_start + Vector3(0, 0.9, 0), _zip_end + Vector3(0, 0.5, 0), GameManager.get_skin_color())
	AudioFX.play_sfx("whoosh", 0.06, 1.5)


func _finish_zip_possess() -> void:
	_zip_active = false
	global_position = _zip_end
	velocity = _zip_exit_vel
	flight_energy = max_flight_energy
	_viewmodel_kick = 0.65
	_screen_shake = maxf(_screen_shake, 0.16)

	if _zip_pending_hijack:
		_zip_pending_hijack = false
		is_hijacking_robot = true
		var oc := 1.35 if GameManager.has_perk("overclocked_q") else 1.0
		hijack_timer = HIJACK_DURATION * oc
		hijack_ammo = int(round(float(HIJACK_MAX_AMMO) * oc))
		_hijack_beep_cd = 0.0
		possessed_prop_type = ""
		fused_prop_type = ""
		active_combo = {}
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.1, 0), "NEURAL LINK ONLINE  //  %d CELLS" % hijack_ammo, Color(1.0, 0.24, 0.18), 92)
		emit_signal("impact_flash", Color(1.0, 0.22, 0.18))
		_rebuild_visuals()
		_emit_state()
	else:
		_set_possessed_type(_zip_pending_prop_type)
		if onboarding_step == 0:
			onboarding_step = 1
		AudioFX.play_sfx("snap", 0.05, 1.8)
		var scol := GameManager.get_skin_color()
		FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.6, 0), scol, 4, 0.7)
		if GameManager.has_perk("sonic_zip"):
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.6, 0), 7.5, scol)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 7.5:
					if enemy.has_method("apply_knockback"):
						var d: Vector3 = (enemy.global_position - global_position).normalized() * 20.0 + Vector3(0, 7.0, 0)
						enemy.apply_knockback(d)
					if enemy.has_method("apply_stun"):
						enemy.apply_stun(1.5, "SONIC ZIP!")


func _throw_current_prop() -> void:
	if possessed_prop_type.is_empty():
		return
	var cam := _get_current_view_camera()
	var aim_dir := -cam.global_transform.basis.z
	var old_combo_id := String(active_combo.get("id", ""))
	var old_combo_name := String(active_combo.get("name", ""))
	_spawn_thrown_prop(possessed_prop_type, global_position + Vector3(0, 0.95, 0) + aim_dir * 1.0, aim_dir * 42.0 + Vector3(0, 2.2, 0), old_combo_id, old_combo_name)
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
	var bonus_hp := 2 if GameManager.has_perk("armor_plating") else 0
	prop_durability = int(data["durability"]) + bonus_hp
	prop_max_durability = maxi(1, prop_durability)
	_rebuild_visuals()
	_emit_state()


func _complete_onboarding_if_needed() -> void:
	if onboarding_step < 3:
		onboarding_step = 3
		GameManager.onboarding_completed = true
		GameManager.save_progress()


func _trigger_primary_action() -> void:
	if action_cooldown > 0.0 or _zip_active:
		return

	var cam := _get_current_view_camera()
	var aim_dir := -cam.global_transform.basis.z

	if possessed_prop_type.is_empty():
		if _targeted_prop != null and is_instance_valid(_targeted_prop) and _targeted_prop.global_position.distance_to(global_position) < 20.0:
			_begin_zip_into_prop(_targeted_prop, false)
			return
		velocity = aim_dir * 23.0 + Vector3(0, 3.5, 0)
		action_cooldown = 0.40
		AudioFX.play_sfx("whoosh", 0.1, 0.0)
		return

	_viewmodel_kick = 0.75
	var cid := String(active_combo.get("id", ""))
	if not cid.is_empty():
		_complete_onboarding_if_needed()

	if cid in ["plasma_microwave", "grease_fireball", "rocket_torpedo", "sonic_plasma", "tv_shortcircuit", "flashbang_smoke"]:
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

	if cid in ["metal_beyblade", "centrifuge_cannon"]:
		beyblade_timer = 2.6
		dash_timer = 2.6
		velocity = Vector3(aim_dir.x, 0.0, aim_dir.z).normalized() * 24.0 + Vector3(0, 3.0, 0)
		AudioFX.play_sfx("zap", 0.05, 2.5)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.8, 0), String(active_combo["name"]), active_combo["color"], 104)
		_trigger_impact_juice(active_combo["color"], 0.35, 0.03)
		action_cooldown = 0.65
		return

	if cid == "electro_shock":
		AudioFX.play_sfx("zap", 0.05, 3.0)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.8, 0), "10,000V ZAP!", Color(0.15, 0.95, 1.0), 112)
		var shock_r := 16.0 if GameManager.has_perk("chain_blast") else 12.0
		FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.6, 0), shock_r, Color(0.15, 0.95, 1.0))
		GameManager.add_damage(3500, "ZAKÁZANÉ KOMBO: ELEKTROŠOK")
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= shock_r:
				if enemy.has_method("take_lethal_hit"):
					var dir: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.7, 0)
					enemy.take_lethal_hit(dir.normalized() * 28.0, "ELEKTROŠOK", 115.0, true, global_position)
		velocity.y = 14.5
		_trigger_impact_juice(Color(0.15, 0.95, 1.0), 0.45, 0.05)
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
		action_cooldown = 0.35
		return

	# === UNIQUE TACTILE LMB ARCHETYPES PER EVERYDAY PROP ===
	var pdata := ComboSystem.get_prop(possessed_prop_type)
	var pcol: Color = pdata["color"]
	match possessed_prop_type:
		"chair":
			velocity = Vector3(aim_dir.x, 0.0, aim_dir.z).normalized() * 31.0 + Vector3(0, 2.2, 0)
			dash_timer = 0.52
			AudioFX.play_sfx("whoosh", 0.08, 1.2)
			action_cooldown = 0.48
		"sofa", "washer":
			# Heavy 4-HP Bulldozer Ram + wider shock knockback
			velocity = Vector3(aim_dir.x, 0.0, aim_dir.z).normalized() * 28.0 + Vector3(0, 1.8, 0)
			dash_timer = 0.65
			AudioFX.play_sfx("bonk", 0.06, 2.2)
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.5, 0), 5.0, pcol)
			_trigger_impact_juice(pcol, 0.28, 0.02)
			action_cooldown = 0.58
		"extinguisher", "ceiling_fan":
			velocity += aim_dir * 22.0 + Vector3(0, 5.5 if possessed_prop_type == "ceiling_fan" else 3.8, 0)
			dash_timer = 0.42
			AudioFX.play_sfx("hiss" if possessed_prop_type == "extinguisher" else "whoosh", 0.1, 1.0)
			action_cooldown = 0.22
		"gas_canister", "laptop", "crate":
			_throw_current_prop()
			action_cooldown = 0.32
		"tv", "radio":
			# [EMP] SHIELD BREAKER PULSE: Shatters ALL Riot/Boss Shields in 12.5m + disables Laser Gates!
			var rad := 13.0 if possessed_prop_type == "radio" else 12.0
			AudioFX.play_sfx("zap", 0.06, 2.4)
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.7, 0), rad, pcol)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), String(pdata["onomatopoeia"]), pcol, 66)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= rad:
					if enemy.has_method("shatter_shield"):
						enemy.shatter_shield(4.0)
					elif enemy.has_method("apply_stun"):
						enemy.apply_stun(3.8, "EMP STUN [3.8s]")
			for glass in get_tree().get_nodes_in_group("glass"):
				if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= rad * 0.85:
					if glass.has_method("shatter"):
						glass.shatter(global_position, aim_dir)
			_trigger_impact_juice(pcol, 0.26, 0.025)
			action_cooldown = 0.85
		"floor_lamp":
			# [EMP] FLASHBANG: Shatters Riot Shields & blinds all robots in 12.5m for 4.0s + tactical backflip escape!
			AudioFX.play_sfx("zap", 0.08, 2.4)
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.9, 0), 12.5, pcol)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "FLASHBANG!", pcol, 66)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 12.5:
					if enemy.has_method("shatter_shield"):
						enemy.shatter_shield(4.0)
					elif enemy.has_method("apply_stun"):
						enemy.apply_stun(4.0, "BLINDED [4s]")
			velocity = -aim_dir * 11.0 + Vector3(0, 7.5, 0)
			_trigger_impact_juice(Color(1.0, 0.96, 0.55), 0.30, 0.03)
			action_cooldown = 0.90
		"speaker":
			# [BLAST] BASS YEET WAVE: Massive 12m sonic wave flings bots AND deflects incoming plasma bolts!
			AudioFX.play_sfx("explosion", 0.08, 2.2)
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.7, 0), 12.0, pcol)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "BASS DROP!", pcol, 68)
			for bolt in get_tree().get_nodes_in_group("enemy_bolts"):
				if is_instance_valid(bolt) and bolt is Node3D and (bolt as Node3D).global_position.distance_to(global_position) <= 12.0:
					if bolt.has_method("reflect_bolt"):
						bolt.reflect_bolt(aim_dir)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 12.0:
					var out_v: Vector3 = (enemy.global_position - global_position).normalized()
					if enemy.global_position.distance_to(global_position) <= 5.5 and enemy.has_method("take_lethal_hit"):
						enemy.take_lethal_hit((out_v + Vector3(0, 0.45, 0)).normalized() * 32.0, "Štúdiový reproduktor", 112.0, false, global_position)
					elif enemy.has_method("apply_knockback"):
						enemy.apply_knockback((out_v * 26.0) + Vector3(0, 9.5, 0))
						if enemy.has_method("apply_stun"):
							enemy.apply_stun(1.8, "BASS YEET!")
			for prop in get_tree().get_nodes_in_group("props"):
				if is_instance_valid(prop) and prop is RigidBody3D and prop.global_position.distance_to(global_position) <= 12.0:
					var out_p: Vector3 = (prop.global_position - global_position).normalized() + Vector3(0, 0.5, 0)
					(prop as RigidBody3D).linear_velocity = out_p.normalized() * 24.0
			for glass in get_tree().get_nodes_in_group("glass"):
				if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= 12.0:
					if glass.has_method("shatter"):
						glass.shatter(global_position, (glass.global_position - global_position).normalized())
			_trigger_impact_juice(pcol, 0.36, 0.035)
			action_cooldown = 0.85
		"microwave":
			# [EMP] DING! GRAVITY IMPLOSION: Shatters Riot Shields + pulls & slams nearby bots!
			AudioFX.play_sfx("ding", 0.04, 2.8)
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.8, 0), 9.5, pcol)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.7, 0), "DING!", pcol, 68)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 9.5:
					if enemy.has_method("shatter_shield"):
						enemy.shatter_shield(2.8)
					if enemy.global_position.distance_to(global_position) <= 4.5 and enemy.has_method("take_lethal_hit"):
						var out_v: Vector3 = (enemy.global_position - global_position).normalized() + Vector3(0, 0.6, 0)
						enemy.take_lethal_hit(out_v.normalized() * 26.0, "Mikrovlnka (DING!)", 96.0, false, global_position)
					elif enemy.has_method("apply_knockback"):
						var in_v: Vector3 = (global_position - enemy.global_position).normalized() * 16.0 + Vector3(0, 6.0, 0)
						enemy.apply_knockback(in_v)
			_trigger_impact_juice(pcol, 0.28, 0.03)
			action_cooldown = 0.78
		"coffee_machine", "deep_fryer":
			# SCALDING CONE SPRAY: Forward 10m directional blast!
			AudioFX.play_sfx("hiss", 0.06, 2.4)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + aim_dir * 3.0 + Vector3(0, 0.9, 0), pcol, 10, 1.5)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), String(pdata["onomatopoeia"]), pcol, 92)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy):
					var to_e: Vector3 = enemy.global_position - global_position
					var d := to_e.length()
					if d <= 10.0 and aim_dir.dot(to_e / maxf(d, 0.01)) > 0.55:
						if enemy.has_method("take_lethal_hit"):
							enemy.take_lethal_hit((aim_dir + Vector3(0, 0.45, 0)).normalized() * 24.0, String(pdata["name"]), 94.0, false, global_position)
			_trigger_impact_juice(pcol, 0.24, 0.025)
			action_cooldown = 0.72
		"blender":
			# SHRED SPIN DASH: 1.2s spinning melee lunge!
			beyblade_timer = maxf(beyblade_timer, 1.2)
			dash_timer = maxf(dash_timer, 1.2)
			velocity = Vector3(aim_dir.x, 0.0, aim_dir.z).normalized() * 25.0 + Vector3(0, 2.5, 0)
			AudioFX.play_sfx("zap", 0.08, 1.8)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), "SHRED DASH!", pcol, 90)
			action_cooldown = 0.80
		"water_cooler":
			# CRYO WAVE: 9.5m icy stun & glass breaker!
			AudioFX.play_sfx("glass", 0.08, 1.4)
			FxSpawner.spawn_shockwave_ring(get_tree().current_scene, global_position + Vector3(0, 0.6, 0), 9.5, pcol)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), "CRYO WAVE!", pcol, 92)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(global_position) <= 9.5:
					if enemy.has_method("apply_stun"):
						enemy.apply_stun(2.8, "FROZEN [2.8s]")
			for glass in get_tree().get_nodes_in_group("glass"):
				if is_instance_valid(glass) and glass.global_position.distance_to(global_position) <= 8.5:
					if glass.has_method("shatter"):
						glass.shatter(global_position, aim_dir)
			_trigger_impact_juice(pcol, 0.26, 0.025)
			action_cooldown = 0.80
		"toaster":
			velocity = aim_dir * 16.5 + Vector3(0, 18.5, 0)
			dash_timer = 0.45
			AudioFX.play_sfx("ding", 0.12, 1.0)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.5, 0), "SKY POP!", pcol, 86)
			action_cooldown = 0.50
		_:
			velocity = aim_dir * 26.0 + Vector3(0, 2.0, 0)
			dash_timer = 0.42
			AudioFX.play_sfx("bonk", 0.1, 1.2)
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


func take_projectile_hit(bolt_dir: Vector3, dmg_pips: int, reason: String) -> bool:
	# Returns TRUE if a [TANK] prop deflected the plasma bolt straight back at the robot!
	if is_dead or invuln_timer > 0.0 or _zip_active or GameManager.is_floor_complete:
		return false
	if is_overload or beyblade_timer > 0.0:
		AudioFX.play_sfx("shield", 0.06, 1.8)
		return true

	# [TANK] Class Props (Sofa, Washer, Water Cooler, Metal Bin) deflect bolts while dashing, and shrug off knockback!
	if not possessed_prop_type.is_empty():
		var role := String(ComboSystem.get_prop(possessed_prop_type).get("role", ""))
		if role == "TANK" and dash_timer > 0.0:
			AudioFX.play_sfx("shield", 0.04, 2.2)
			AudioFX.play_sfx("zap", 0.06, 1.5)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), "TANK DEFLECT!", Color(0.18, 0.96, 1.0), 66)
			_trigger_impact_juice(Color(0.18, 0.96, 1.0), 0.16, 0.02)
			return true

		# Apply multi-pip damage (e.g. Heavy Sniper strips 2 armor pips!)
		if prop_durability > dmg_pips:
			prop_durability -= dmg_pips
			invuln_timer = 0.45
			if role != "TANK":
				velocity = (bolt_dir + Vector3(0, 0.35, 0)).normalized() * 9.5
			AudioFX.play_sfx("shield", 0.08, 1.5)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.9, 0), Color(1.0, 0.72, 0.16), 5, 0.65)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), ("TANK BLOCK %d/%d" if role == "TANK" else "ARMOR %d/%d") % [prop_durability, prop_max_durability], Color(1.0, 0.80, 0.18), 62)
			_trigger_impact_juice(Color(1.0, 0.56, 0.14), 0.24, 0.02)
			_emit_state()
			return false

	take_enemy_hit(reason, bolt_dir)
	return false


func take_enemy_hit(reason: String, knockback_dir: Vector3) -> void:
	if is_dead or invuln_timer > 0.0 or is_overload or beyblade_timer > 0.0 or _zip_active or GameManager.is_floor_complete:
		return

	if is_hijacking_robot:
		_end_robot_hijack(true)
		return

	if not possessed_prop_type.is_empty():
		var old_data := ComboSystem.get_prop(possessed_prop_type)
		# Heavy props (Sofa, Washer, Fridge, Metal Bin, Chair) genuinely absorb hits based on durability!
		if prop_durability > 1:
			prop_durability -= 1
			invuln_timer = 0.68
			velocity = (knockback_dir + Vector3(0, 0.45, 0)).normalized() * 11.5
			AudioFX.play_sfx("shield", 0.08, 1.5)
			AudioFX.play_sfx("bonk", 0.10, 0.8)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 0.9, 0), Color(1.0, 0.72, 0.16), 5, 0.75)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), "ARMOR %d/%d" % [prop_durability, prop_max_durability], Color(1.0, 0.80, 0.18), 80)
			_trigger_impact_juice(Color(1.0, 0.56, 0.14), 0.30, 0.025)
			_emit_state()
			return
		GameManager.add_damage(int(old_data["value"]), String(old_data["name"]) + " (Rozbité)")
		AudioFX.play_sfx("glass", 0.1, 1.5)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 1.5, 0), "VESSEL SHATTERED - ZIP [RMB]", Color(1.0, 0.35, 0.15), 84)
		possessed_prop_type = ""
		fused_prop_type = ""
		active_combo = {}
		prop_durability = 0
		prop_max_durability = 1
		invuln_timer = 0.72
		rescue_slowmo_timer = 1.35
		flight_energy = max_flight_energy
		velocity = (knockback_dir + Vector3(0, 0.85, 0)).normalized() * 14.0
		_trigger_impact_juice(Color(1.0, 0.2, 0.15), 0.45, 0.04)
		_rebuild_visuals()
		_emit_state()
	else:
		is_dead = true
		GameManager.report_player_death(reason)


func apply_vacuum_pull(pull_vec: Vector3, delta: float) -> void:
	if is_dead or is_overload or _zip_active or is_hijacking_robot:
		return
	var resist := 1.0 if possessed_prop_type.is_empty() else (0.28 if possessed_prop_type in ["water_cooler", "metal_bin", "deep_fryer", "sofa", "washer"] else 0.55)
	velocity += pull_vec * resist * delta


func _start_overload() -> void:
	is_overload = true
	overload_timer = 6.5
	_overload_orbit.visible = true
	AudioFX.play_sfx("combo", 0.0, 3.0)
	AudioFX.set_hype_level(1.0)
	ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.2, 0), "POLTER-OVERLOAD", Color(0.15, 0.95, 1.0), 118)
	emit_signal("impact_flash", Color(0.15, 0.95, 1.0))
	_update_active_camera()
	_emit_state()


func _end_overload() -> void:
	is_overload = false
	_overload_orbit.visible = false
	_update_active_camera()
	_emit_state()


func _on_finale_kill_cam_requested(corpse_node: Node3D, fallback_pos: Vector3, label_text: String) -> void:
	if is_dead or GameManager.is_floor_complete:
		return
	_kill_cam_corpse = corpse_node
	_kill_cam_fallback = fallback_pos + Vector3(0, 1.1, 0)
	_kill_cam_timer = 0.88 # Epic cinematic slow-mo tracking shot!
	_kill_cam_orbit_angle = 0.0
	_hitstop_timer = 0.05 # Spider-Verse micro-freeze right on impact!
	emit_signal("impact_frame_triggered", Color(0.14, 0.96, 1.0))
	emit_signal("cinema_mode_changed", true, label_text)

	var target_pos := _kill_cam_corpse.global_position if (_kill_cam_corpse != null and is_instance_valid(_kill_cam_corpse)) else _kill_cam_fallback
	_kill_cam.global_position = target_pos + Vector3(3.4, 1.5, 3.4)
	_kill_cam.look_at(target_pos, Vector3.UP)
	_kill_cam.current = true


func _update_kill_cam(unscaled_delta: float) -> void:
	_kill_cam_orbit_angle += unscaled_delta * 1.45
	var focus := _kill_cam_corpse.global_position + Vector3(0, 0.6, 0) if (_kill_cam_corpse != null and is_instance_valid(_kill_cam_corpse)) else _kill_cam_fallback
	# Dramatic sweeping tracking orbit flying right beside the robot smashing through glass!
	var desired := focus + Vector3(cos(_kill_cam_orbit_angle) * 4.2, 1.35, sin(_kill_cam_orbit_angle) * 4.2)
	_kill_cam.global_position = _kill_cam.global_position.lerp(desired, clampf(unscaled_delta * 7.5, 0.0, 1.0))
	_kill_cam.look_at(focus, Vector3.UP)


func _end_finale_kill_cam() -> void:
	_kill_cam_timer = 0.0
	_kill_cam_corpse = null
	emit_signal("cinema_mode_changed", false, "")
	_update_active_camera()


func _update_active_camera() -> void:
	if _kill_cam_timer > 0.0:
		_kill_cam.current = true
		return
	# Force crisp First-Person Cyber-Helmet Perspective while piloting a hijacked robot!
	var show_tp := (is_third_person or is_overload or beyblade_timer > 0.0) and (not is_hijacking_robot)
	_camera.current = not show_tp
	_tp_camera.current = show_tp
	_fps_main_holder.visible = not show_tp
	_fps_fused_holder.visible = not show_tp
	_fps_spectral_hand.visible = (not show_tp) and GameManager.has_soul_part("left_hand") and (not is_hijacking_robot)
	_fps_aura_ring.visible = (not show_tp) and (not possessed_prop_type.is_empty()) and (not is_hijacking_robot)
	_tp_body_holder.visible = show_tp
	_tp_fused_holder.visible = show_tp


func _rebuild_visuals() -> void:
	for holder in [_fps_main_holder, _fps_fused_holder, _tp_body_holder, _tp_fused_holder]:
		for child in holder.get_children():
			child.queue_free()

	if is_hijacking_robot:
		_fps_main_holder.add_child(PropFactory.build_hijack_left_arm())
		_fps_fused_holder.add_child(PropFactory.build_hijack_gun_viewmodel())
		_tp_body_holder.add_child(PropFactory.build_hunter_visual("sweeper"))
	elif possessed_prop_type.is_empty():
		_tp_body_holder.add_child(PropFactory.build_ghost_orb())
	else:
		_fps_main_holder.add_child(PropFactory.build_prop_visual(possessed_prop_type))
		_tp_body_holder.add_child(PropFactory.build_prop_visual(possessed_prop_type))

	if not fused_prop_type.is_empty() and not is_hijacking_robot:
		_fps_fused_holder.add_child(PropFactory.build_prop_visual(fused_prop_type))
		_tp_fused_holder.add_child(PropFactory.build_prop_visual(fused_prop_type))

	_update_active_camera()


func _update_camera_juice(delta: float, unscaled_delta: float) -> void:
	var horiz_speed := Vector2(velocity.x, velocity.z).length()
	var target_fov := clampf(BASE_FOV + horiz_speed * 1.15, BASE_FOV, MAX_FOV)
	if is_hijacking_robot:
		target_fov = clampf(76.0 + horiz_speed * 0.7, 74.0, 88.0) # Focused robotic visor FOV
	elif _zip_active:
		target_fov = MAX_FOV + 6.0
	elif is_flying:
		target_fov = clampf(target_fov + 5.0, BASE_FOV, MAX_FOV)
	elif is_slowmo_holding or rescue_slowmo_timer > 0.0:
		target_fov -= 9.0
	_camera.fov = lerpf(_camera.fov, target_fov, clampf(unscaled_delta * 11.0, 0.0, 1.0))

	var strafe := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	_camera.rotation.z = lerpf(_camera.rotation.z, -strafe * deg_to_rad(2.2 if is_hijacking_robot else 4.4), clampf(unscaled_delta * 10.0, 0.0, 1.0))

	if horiz_speed > 1.0 and is_on_floor():
		_view_bob_time += delta * (horiz_speed * (0.58 if is_hijacking_robot else 0.72))

	var kick_z := _viewmodel_kick * (0.24 if is_hijacking_robot else 0.16)
	if is_hijacking_robot:
		_fps_main_holder.scale = Vector3.ONE * 0.48
		_fps_fused_holder.scale = Vector3.ONE * 0.44
		_fps_main_holder.position = Vector3(-0.46, -0.42 + sin(_view_bob_time) * 0.024, -0.66 + kick_z * 0.35)
		_fps_fused_holder.position = Vector3(0.42, -0.30 + cos(_view_bob_time) * 0.022 + _gun_recoil_pitch * 0.10, -0.68 + kick_z)
		_fps_fused_holder.rotation.x = _gun_recoil_pitch
	else:
		# Clean FPS Dual-Side Layout: Spectral Left Hand on LEFT, Possessed Item + Fused Combo on RIGHT!
		_fps_main_holder.scale = Vector3.ONE * 0.38
		_fps_fused_holder.scale = Vector3.ONE * 0.27
		_fps_main_holder.position = Vector3(0.56, -0.44 + sin(_view_bob_time) * 0.024, -0.88 + kick_z)
		_fps_fused_holder.position = Vector3(0.80, -0.16 + cos(_view_bob_time * 1.1) * 0.026, -0.98 + kick_z * 0.85)
		_fps_fused_holder.rotation.x = lerpf(_fps_fused_holder.rotation.x, 0.0, clampf(unscaled_delta * 12.0, 0.0, 1.0))
	_fps_aura_ring.rotate_y(unscaled_delta * 2.4)
	_fps_aura_ring.position = Vector3(0.56, -0.56 + sin(_view_bob_time) * 0.024, -0.88 + kick_z)
	if _fps_spectral_hand.visible:
		var reach := maxf(_hand_reach, _fuse_charge_time / FUSE_CHARGE_DURATION if _fuse_charging else 0.0)
		_fps_spectral_hand.position = Vector3(-0.66 + reach * 0.16, -0.34 + reach * 0.14 + sin(_view_bob_time) * 0.018, -0.72 - reach * 0.24)
		_fps_spectral_hand.rotation_degrees = Vector3(-42.0 - reach * 20.0, 40.0 - reach * 16.0, -28.0 + reach * 12.0)

	if not active_combo.is_empty():
		_fps_fused_holder.rotate_y(unscaled_delta * 3.4)
		_tp_fused_holder.rotate_y(unscaled_delta * 3.4)
	else:
		_fps_fused_holder.rotation.y = lerpf(_fps_fused_holder.rotation.y, 0.0, clampf(unscaled_delta * 8.0, 0.0, 1.0))

	if _land_dip > 0.0:
		_land_dip = maxf(0.0, _land_dip - unscaled_delta * 1.4)
	_head.position.y = 1.24 - _land_dip

	if _screen_shake > 0.0:
		_screen_shake = maxf(0.0, _screen_shake - unscaled_delta * 2.0)
		_camera.h_offset = randf_range(-_screen_shake, _screen_shake) * 0.25
		_camera.v_offset = randf_range(-_screen_shake, _screen_shake) * 0.25
	else:
		_camera.h_offset = 0.0
		_camera.v_offset = 0.0


func _get_current_view_camera() -> Camera3D:
	if is_hijacking_robot:
		return _camera
	return _tp_camera if (is_third_person or is_overload or beyblade_timer > 0.0) else _camera


func get_speed_ratio() -> float:
	if _zip_active:
		return 1.0
	return clampf((Vector2(velocity.x, velocity.z).length() - 11.0) / 16.0, 0.0, 1.0)


func get_screen_markers() -> Dictionary:
	# DECLUTTERED HUD: Only show crisp marker on the 1 targeted prop/robot (or nearby props during Slow-Mo)!
	var cam := _get_current_view_camera()
	var prop_markers: Array[Dictionary] = []
	var hijack_marker: Dictionary = {}
	var boss_marker: Dictionary = {}

	if cam == null or _kill_cam_timer > 0.0:
		return {"props": prop_markers, "hijack": hijack_marker, "boss": boss_marker, "vault": {}, "elevator": {}}

	var show_all := is_slowmo_holding or rescue_slowmo_timer > 0.0
	var marked_ids: Dictionary = {}
	for prop in _visible_props:
		if not is_instance_valid(prop):
			continue
		var is_locked := (prop == _targeted_prop)
		var combo_hit := ComboSystem.check_forbidden_combo(possessed_prop_type, prop.prop_type) if (not possessed_prop_type.is_empty() and active_combo.is_empty()) else {}
		var is_combo := not combo_hit.is_empty()
		if not is_locked and not (show_all and global_position.distance_to(prop.global_position) < 18.0) and not is_combo:
			continue
		var world_p := prop.global_position + Vector3(0, 0.35, 0)
		if cam.is_position_behind(world_p):
			continue
		marked_ids[prop.get_instance_id()] = true
		prop_markers.append({
			"pos": cam.unproject_position(world_p),
			"locked": is_locked,
			"combo": is_combo,
			"label": String(combo_hit["name"]) if is_combo else String(ComboSystem.get_prop(prop.prop_type)["short"]),
			"partner_short": String(ComboSystem.get_prop(prop.prop_type)["short"]),
		})

	# Always show nearby GOLD COMBO PARTNERS in view so player immediately sees WHICH prop makes a combo!
	for cp in _combo_partner_props:
		if not is_instance_valid(cp) or marked_ids.has(cp.get_instance_id()):
			continue
		if global_position.distance_to(cp.global_position) > 18.0:
			continue
		var world_p := cp.global_position + Vector3(0, 0.45, 0)
		if cam.is_position_behind(world_p):
			continue
		var ch := ComboSystem.check_forbidden_combo(possessed_prop_type, cp.prop_type)
		if ch.is_empty():
			continue
		prop_markers.append({
			"pos": cam.unproject_position(world_p),
			"locked": false,
			"combo": true,
			"label": String(ch["name"]),
			"partner_short": String(ComboSystem.get_prop(cp.prop_type)["short"]),
		})

	if GameManager.equipped_power == "hijack" and _targeted_robot != null and is_instance_valid(_targeted_robot):
		var rwp := _targeted_robot.global_position + Vector3(0, 1.8, 0)
		if not cam.is_position_behind(rwp):
			var ready := (hijack_cooldown <= 0.0) and (not is_hijacking_robot)
			hijack_marker = {
				"pos": cam.unproject_position(rwp),
				"ready": ready,
				"label": "[Q] HIJACK" if ready else ("HIJACK %.1fs" % hijack_cooldown),
			}

	# Only show boss marker (removes cluttered red triangles for every regular robot!)
	for node in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(node) and node is GhostHunter and (node as GhostHunter).is_boss:
			var b3d := node as Node3D
			var bwp := b3d.global_position + Vector3(0, 2.8, 0)
			boss_marker = {
				"pos": cam.unproject_position(bwp),
				"behind": cam.is_position_behind(bwp),
				"dist": global_position.distance_to(b3d.global_position),
				"label": "MINI-BOSS",
			}
			break

	var vault_marker: Dictionary = {}
	var vaults := get_tree().get_nodes_in_group("soul_vault")
	if not vaults.is_empty() and is_instance_valid(vaults[0]) and vaults[0] is Node3D:
		var v3d := vaults[0] as Node3D
		var vwp := v3d.global_position + Vector3(0, 2.4, 0)
		vault_marker = {
			"pos": cam.unproject_position(vwp),
			"behind": cam.is_position_behind(vwp),
			"dist": global_position.distance_to(v3d.global_position),
			"label": "SOUL VAULT" if not GameManager.boss_alive else "VAULT [LOCKED]",
		}

	var elev_marker: Dictionary = {}
	var elevs := get_tree().get_nodes_in_group("elevator_portal")
	if not elevs.is_empty() and is_instance_valid(elevs[0]) and elevs[0].has_method("is_portal_open") and elevs[0].is_portal_open():
		var el3d := elevs[0] as Node3D
		var ewp := el3d.global_position + Vector3(0, 2.2, 0)
		elev_marker = {
			"pos": cam.unproject_position(ewp),
			"behind": cam.is_position_behind(ewp),
			"dist": global_position.distance_to(el3d.global_position),
			"label": "ELEVATOR - SECTOR 2",
		}

	return {"props": prop_markers, "hijack": hijack_marker, "boss": boss_marker, "vault": vault_marker, "elevator": elev_marker}


func get_minimap_data() -> Dictionary:
	# Compact real-time radar snapshot for HudMinimap (Combo partners highlighted in PULSING GOLD!)
	var props_out: Array[Dictionary] = []
	var has_prop := not possessed_prop_type.is_empty()
	var need_combo := has_prop and active_combo.is_empty() and (not is_hijacking_robot)

	for node in get_tree().get_nodes_in_group("props"):
		if not is_instance_valid(node) or not (node is PropItem):
			continue
		var pr := node as PropItem
		var is_combo := false
		if need_combo:
			is_combo = not ComboSystem.check_forbidden_combo(possessed_prop_type, pr.prop_type).is_empty()
		props_out.append({"pos": pr.global_position, "is_combo": is_combo})

	var enemies_out: Array[Dictionary] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		if is_instance_valid(node) and node is GhostHunter:
			var gh := node as GhostHunter
			enemies_out.append({"pos": gh.global_position, "is_boss": gh.is_boss, "is_riot": gh.hunter_type == "riot" and gh.shield_active})

	var hazards_out: Array[Vector3] = []
	for node in get_tree().get_nodes_in_group("hazards"):
		if is_instance_valid(node) and node is Node3D:
			hazards_out.append((node as Node3D).global_position)

	var vents_out: Array[Vector3] = []
	for node in get_tree().get_nodes_in_group("jump_vents"):
		if is_instance_valid(node) and node is Node3D:
			vents_out.append((node as Node3D).global_position)

	var objective: Dictionary = {}
	var elevs := get_tree().get_nodes_in_group("elevator_portal")
	if not elevs.is_empty() and is_instance_valid(elevs[0]) and elevs[0].has_method("is_portal_open") and elevs[0].is_portal_open():
		objective = {"pos": (elevs[0] as Node3D).global_position, "col": Color(0.20, 1.0, 0.65)}
	else:
		var vaults := get_tree().get_nodes_in_group("soul_vault")
		if not vaults.is_empty() and is_instance_valid(vaults[0]) and vaults[0] is Node3D:
			objective = {"pos": (vaults[0] as Node3D).global_position, "col": Color(1.0, 0.88, 0.16) if not GameManager.boss_alive else Color(0.16, 0.94, 1.0)}

	var partner_hint := ""
	if need_combo:
		var partners := ComboSystem.get_combo_partners_for(possessed_prop_type)
		if not partners.is_empty():
			var names: Array[String] = []
			for pt in partners:
				names.append("+" + String(pt["partner_short"]))
			partner_hint = "COMBO: " + " / ".join(names)
	elif not active_combo.is_empty():
		partner_hint = "ARMED! PRESS [LMB]"

	var ftag := "F3" if global_position.y >= 12.6 else ("F2" if global_position.y >= 5.6 else "F1")
	return {
		"player_pos": global_position,
		"player_yaw": _yaw,
		"floor_tag": ftag,
		"has_prop": has_prop,
		"partner_hint": partner_hint,
		"accent": GameManager.get_skin_color(),
		"props": props_out,
		"enemies": enemies_out,
		"hazards": hazards_out,
		"vents": vents_out,
		"objective": objective,
	}


func get_hud_state() -> Dictionary:
	var pwr := GameManager.get_equipped_power_data()
	var hijack_cd_base := _get_hijack_base_cd()
	var ult_cd_base := _get_ultimate_base_cd()
	var has_ult := not pwr.is_empty()
	var max_ammo_cur := int(round(float(HIJACK_MAX_AMMO) * (1.35 if GameManager.has_perk("overclocked_q") else 1.0)))
	var max_dur_hij := HIJACK_DURATION * (1.35 if GameManager.has_perk("overclocked_q") else 1.0)

	# Crystal-clear live Action Dock texts so player ALWAYS knows what LMB, E, and Q do RIGHT NOW!
	var lmb_tag := "GHOST DASH"
	var lmb_desc := "Aim at prop + RMB to possess"
	var lmb_col := GameManager.get_skin_color()
	var e_tag := "NO VESSEL"
	var e_desc := "First possess a prop [RMB]"
	var e_gold := false

	if is_hijacking_robot:
		lmb_tag = "PLASMA CANNON (%d/%d)" % [hijack_ammo, max_ammo_cur]
		lmb_desc = "Hold LMB to fire plasma bolts"
		lmb_col = Color(1.0, 0.24, 0.20)
		e_tag = "LOCKED IN ROBOT"
		e_desc = "Press [Q] or [F] to Self-Destruct"
	elif not active_combo.is_empty():
		lmb_tag = String(active_combo.get("action_tag", "FIRE COMBO!"))
		lmb_desc = String(active_combo.get("name", ""))
		lmb_col = Color(1.0, 0.86, 0.12)
		e_tag = "COMBO ARMED!"
		e_desc = "Press [LMB] to unleash!"
		e_gold = true
	elif not possessed_prop_type.is_empty():
		var pd := ComboSystem.get_prop(possessed_prop_type)
		lmb_tag = String(pd.get("ability_tag", "ACTION"))
		lmb_desc = String(pd.get("action", ""))
		lmb_col = pd["color"]
		var partners := ComboSystem.get_combo_partners_for(possessed_prop_type)
		if partners.is_empty():
			e_tag = "SNAP PROP [E]"
			e_desc = "No secret combo on this item"
		else:
			var pnames: Array[String] = []
			for pt in partners:
				pnames.append("+" + String(pt["partner_short"]))
			var partner_in_range := not _combo_partner_props.is_empty()
			e_gold = partner_in_range
			if partner_in_range:
				var nearest_cp := _combo_partner_props[0]
				var hit_c := ComboSystem.check_forbidden_combo(possessed_prop_type, nearest_cp.prop_type)
				e_tag = "FUSE GOLD PROP!"
				e_desc = "[E] -> " + String(hit_c.get("name", "COMBO"))
			else:
				e_tag = "COMBO PARTNER:"
				e_desc = "Look for " + " / ".join(pnames)

	var combo_pair_str := ""
	if not active_combo.is_empty() and not possessed_prop_type.is_empty() and not fused_prop_type.is_empty():
		combo_pair_str = "%s + %s" % [String(ComboSystem.get_prop(possessed_prop_type)["short"]), String(ComboSystem.get_prop(fused_prop_type)["short"])]

	return {
		"prop": possessed_prop_type,
		"fused": fused_prop_type,
		"durability": prop_durability,
		"max_durability": prop_max_durability,
		"combo_name": String(active_combo.get("name", "")),
		"combo_desc": String(active_combo.get("desc", "")),
		"combo_hud_hint": String(active_combo.get("hud_hint", "")),
		"combo_reticle": String(active_combo.get("reticle_tag", "")),
		"combo_color": active_combo.get("color", Color(1.0, 0.86, 0.14)),
		"combo_pair": combo_pair_str,
		"lmb_tag": lmb_tag,
		"lmb_desc": lmb_desc,
		"lmb_col": lmb_col,
		"e_tag": e_tag,
		"e_desc": e_desc,
		"e_gold": e_gold,
		"q_name": "NEURAL HIJACK",
		"q_col": Color(1.0, 0.24, 0.20),
		"is_hijacking": is_hijacking_robot,
		"hijack_timer": hijack_timer,
		"hijack_ratio": hijack_timer / maxf(max_dur_hij, 0.1),
		"hijack_ammo": hijack_ammo,
		"hijack_max_ammo": max_ammo_cur,
		"hijack_cooldown": hijack_cooldown,
		"hijack_ready": (hijack_cooldown <= 0.0) and (not is_hijacking_robot),
		"hijack_charge_ratio": 1.0 - (hijack_cooldown / maxf(hijack_cd_base, 0.1)),
		"has_ult": has_ult,
		"x_name": String(pwr.get("name", "SHOP [B]")),
		"x_col": pwr.get("col", Color(0.55, 0.62, 0.72)),
		"ult_cooldown": ultimate_cooldown,
		"ult_ready": has_ult and (ultimate_cooldown <= 0.0),
		"ult_charge_ratio": 1.0 - (ultimate_cooldown / maxf(ult_cd_base, 0.1)) if has_ult else 0.0,
		"prop_role": String(ComboSystem.get_prop(possessed_prop_type).get("role", "")) if not possessed_prop_type.is_empty() else "",
		"can_air_slam": (not is_on_floor()) and (_air_time >= 0.14) and (not is_hijacking_robot) and (not is_air_slamming),
		"fuse_charging": _fuse_charging,
		"fuse_ratio": clampf(_fuse_charge_time / FUSE_CHARGE_DURATION, 0.0, 1.0),
		"onboarding_step": onboarding_step,
		"camera_mode": "3RD PERSON" if (is_third_person or is_overload) else "1ST PERSON",
		"is_overload": is_overload,
		"slowmo_ratio": slowmo_energy / maxf(max_slowmo_energy, 0.1),
		"flight_ratio": flight_energy / maxf(max_flight_energy, 0.1),
		"is_flying": is_flying,
		"is_slowmo": is_slowmo_holding or rescue_slowmo_timer > 0.0,
		"targeted_prop": _targeted_prop.prop_type if (_targeted_prop != null and is_instance_valid(_targeted_prop)) else "",
		"targeted_robot": _targeted_robot != null and is_instance_valid(_targeted_robot),
		"speed_kmh": velocity.length() * 3.6,
	}


func _emit_state() -> void:
	emit_signal("state_changed", get_hud_state())
