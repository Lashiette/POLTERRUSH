class_name GhostHunter
extends CharacterBody3D

@export var hunter_type: String = "sweeper" # "sweeper", "sniper", "boss_shield", "boss_pyro"
@export var is_vip_golden: bool = false

const GRAVITY: float = 24.0

var is_boss: bool = false
var hp: int = 1
var max_hp: int = 1
var display_name: String = "B.O.O. SECURITY BOT"
var stun_timer: float = 0.0
var _stun_spark_cd: float = 0.0

var _is_dead: bool = false
var _visual: Node3D
var _anim_player: AnimationPlayer = null
var _current_anim: String = ""
var _laser_mesh: MeshInstance3D = null
var _vacuum_cone: MeshInstance3D = null
var _flame_cone: MeshInstance3D = null

var _aim_timer: float = 0.0
var _shot_cooldown: float = 1.2
var _hit_cooldown: float = 0.0
var _hurt_invuln: float = 0.0
var _cached_player: PlayerController = null
var _laser_warn_stage: int = 0
var _boss_bar_shown: bool = false


func _ready() -> void:
	add_to_group("enemies")
	collision_layer = 16 # Layer 5: Enemies
	collision_mask = 1 | 2 | 16 | 64

	is_boss = hunter_type.begins_with("boss")
	match hunter_type:
		"sweeper":
			display_name = "B.O.O. DRONE UNIT"
			max_hp = 1
		"sniper":
			display_name = "B.O.O. HEAVY ENFORCER"
			max_hp = 1
		"boss_shield":
			display_name = "UNIT-01: UV SHIELD MECH"
			max_hp = 3
		"boss_pyro":
			display_name = "UNIT-02: PYRO MECH"
			max_hp = 4
	hp = max_hp

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	if is_boss:
		cap.radius = 1.05
		cap.height = 3.55
	elif hunter_type == "sniper":
		cap.radius = 0.78
		cap.height = 2.65
	else:
		cap.radius = 0.65
		cap.height = 2.25
	col.shape = cap
	col.position = Vector3(0, cap.height * 0.5, 0)
	add_child(col)

	_visual = PropFactory.build_hunter_visual(hunter_type)
	add_child(_visual)
	if is_vip_golden:
		display_name = "VIP GOLDEN UNIT [+$15,000]"
		var gold_light := OmniLight3D.new()
		gold_light.light_color = Color(1.0, 0.86, 0.14)
		gold_light.light_energy = 4.2
		gold_light.omni_range = 9.0
		gold_light.position = Vector3(0, 1.8, 0)
		add_child(gold_light)
		var ring := MeshInstance3D.new()
		var rm := TorusMesh.new()
		rm.inner_radius = 0.85
		rm.outer_radius = 1.0
		ring.mesh = rm
		var gmat := StandardMaterial3D.new()
		gmat.albedo_color = Color(1.0, 0.88, 0.16)
		gmat.emission_enabled = true
		gmat.emission = Color(1.0, 0.84, 0.12)
		gmat.emission_energy_multiplier = 4.0
		gmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = gmat
		ring.position = Vector3(0, 2.55, 0)
		add_child(ring)
	_anim_player = _find_anim_player(_visual)
	_play_semantic_anim("idle")

	if hunter_type == "sniper":
		_build_laser()
	elif hunter_type in ["sweeper", "boss_shield"]:
		_build_vacuum_cone()
	elif hunter_type == "boss_pyro":
		_build_flame_cone()


func _find_anim_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for ch in node.get_children():
		var found := _find_anim_player(ch)
		if found != null:
			return found
	return null


func _play_semantic_anim(kind: String) -> void:
	if _anim_player == null:
		return
	var candidates: Array[String] = []
	match kind:
		"idle": candidates = ["CharacterArmature|Idle", "Idle"]
		"run": candidates = ["CharacterArmature|Run", "Run", "CharacterArmature|Walk", "Walk"]
		"walk": candidates = ["CharacterArmature|Walk", "Walk"]
		"shoot": candidates = ["CharacterArmature|Shoot", "Shoot", "CharacterArmature|Attack"]
		"hit": candidates = ["HitRecieve_1", "CharacterArmature|Attack"]
		"death": candidates = ["CharacterArmature|Death", "Death"]
	for c in candidates:
		if _anim_player.has_animation(c):
			if _current_anim != c:
				_current_anim = c
				_anim_player.play(c, 0.14)
			return


func _build_laser() -> void:
	_laser_mesh = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.028
	cm.bottom_radius = 0.028
	cm.height = 1.0
	_laser_mesh.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.08, 0.16, 0.92)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.08, 0.16)
	mat.emission_energy_multiplier = 4.8
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_laser_mesh.material_override = mat
	_laser_mesh.top_level = true
	_laser_mesh.visible = false
	add_child(_laser_mesh)


func _build_vacuum_cone() -> void:
	_vacuum_cone = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.14
	cm.bottom_radius = 1.65 if is_boss else 1.25
	cm.height = 6.2 if is_boss else 5.2
	_vacuum_cone.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.42, 0.06, 0.22)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.42, 0.06)
	mat.emission_energy_multiplier = 2.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_vacuum_cone.material_override = mat
	_vacuum_cone.position = Vector3(0.45, 1.35 if is_boss else 1.10, -3.4)
	_vacuum_cone.rotation_degrees = Vector3(90, 0, 0)
	_vacuum_cone.visible = false
	add_child(_vacuum_cone)


func _build_flame_cone() -> void:
	_flame_cone = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.22
	cm.bottom_radius = 2.15
	cm.height = 7.6
	_flame_cone.mesh = cm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.30, 0.04, 0.36)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.35, 0.05)
	mat.emission_energy_multiplier = 3.5
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_flame_cone.material_override = mat
	_flame_cone.position = Vector3(0.55, 1.45, -4.1)
	_flame_cone.rotation_degrees = Vector3(90, 0, 0)
	_flame_cone.visible = false
	add_child(_flame_cone)


func _physics_process(delta: float) -> void:
	if _is_dead or GameManager.is_floor_complete:
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if _hit_cooldown > 0.0:
		_hit_cooldown -= delta
	if _hurt_invuln > 0.0:
		_hurt_invuln -= delta
	if stun_timer > 0.0:
		stun_timer = maxf(0.0, stun_timer - delta)
		_hide_fx()
		velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 4.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 4.0, 0.0, 1.0))
		_play_semantic_anim("hit")
		_stun_spark_cd -= delta
		if _stun_spark_cd <= 0.0:
			_stun_spark_cd = 0.25
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), Color(0.18, 0.94, 1.0), 2, 0.55)
		move_and_slide()
		return

	if _cached_player == null or not is_instance_valid(_cached_player):
		var players := get_tree().get_nodes_in_group("player")
		if players.is_empty():
			move_and_slide()
			_play_semantic_anim("idle")
			return
		_cached_player = players[0] as PlayerController
	var player := _cached_player
	if player == null or player.is_dead:
		_hide_fx()
		_play_semantic_anim("idle")
		return

	var to_player := player.global_position - global_position
	var dy := absf(to_player.y)
	var flat_to := Vector3(to_player.x, 0.0, to_player.z)
	var dist := flat_to.length()

	var aggro_range := 22.0 if is_boss else 16.5
	var vertical_range := 5.8 if is_boss else 4.2
	if dist >= aggro_range or dy >= vertical_range:
		velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		_hide_fx()
		if is_boss and _boss_bar_shown:
			_boss_bar_shown = false
			GameManager.update_boss_bar("", 0, 0)
		_play_semantic_anim("idle")
		move_and_slide()
		return

	if is_boss:
		_boss_bar_shown = true
		GameManager.update_boss_bar(display_name, hp, max_hp)

	if dist > 0.2:
		var turn_speed := 3.2 if hunter_type == "boss_shield" else 6.5
		var target_yaw := atan2(-flat_to.x, -flat_to.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(delta * turn_speed, 0.0, 1.0))

	match hunter_type:
		"sweeper", "boss_shield":
			_process_sweeper(player, flat_to, dist, delta)
		"sniper":
			_process_sniper(player, flat_to, dist, delta)
		"boss_pyro":
			_process_pyro_boss(player, flat_to, dist, delta)

	move_and_slide()


func _hide_fx() -> void:
	if _laser_mesh != null:
		_laser_mesh.visible = false
	if _vacuum_cone != null:
		_vacuum_cone.visible = false
	if _flame_cone != null:
		_flame_cone.visible = false


func _process_sweeper(player: PlayerController, flat_to: Vector3, dist: float, delta: float) -> void:
	var has_los := _has_line_of_sight(player)
	var move_spd := 4.6 if is_boss else 5.6
	if dist > 2.5 and has_los:
		var dir := flat_to.normalized()
		velocity.x = lerpf(velocity.x, dir.x * move_spd, clampf(delta * 6.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, dir.z * move_spd, clampf(delta * 6.0, 0.0, 1.0))
		_play_semantic_anim("run" if not is_boss else "walk")
	else:
		velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))
		_play_semantic_anim("shoot")

	if dist < (9.5 if is_boss else 8.0) and has_los:
		_vacuum_cone.visible = true
		var pull_dir := (global_position - player.global_position).normalized()
		player.apply_vacuum_pull(pull_dir * (18.0 if is_boss else 14.5), delta)
		if dist < (2.2 if is_boss else 1.55) and _hit_cooldown <= 0.0:
			_hit_cooldown = 1.15
			player.take_enemy_hit("ZASAH: " + display_name, -pull_dir)
	else:
		_vacuum_cone.visible = false


func _process_sniper(player: PlayerController, flat_to: Vector3, _dist: float, delta: float) -> void:
	velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 8.0, 0.0, 1.0))
	velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 8.0, 0.0, 1.0))

	if _shot_cooldown > 0.0:
		_shot_cooldown -= delta
		_laser_mesh.visible = false
		_play_semantic_anim("idle")
		return

	var has_los := _has_line_of_sight(player)
	if has_los:
		_play_semantic_anim("shoot")
		_aim_timer += delta
		var start := global_position + Vector3(0, 1.85, 0)
		var end := player.global_position + Vector3(0, 0.85, 0)
		_update_laser_transform(start, end)
		_laser_mesh.visible = true
		var pulse := 1.0 + (_aim_timer / 1.45) * 1.8
		_laser_mesh.scale = Vector3(pulse, start.distance_to(end), pulse)

		# Audio telegraph so players can react & dodge even if sniped from behind!
		if _aim_timer >= 0.55 and _laser_warn_stage == 0:
			_laser_warn_stage = 1
			AudioFX.play_sfx("hijack_beep", 0.02, -5.0)
		elif _aim_timer >= 1.12 and _laser_warn_stage == 1:
			_laser_warn_stage = 2
			AudioFX.play_sfx("hijack_beep", 0.02, -1.5)

		if _aim_timer >= 1.45:
			_aim_timer = 0.0
			_laser_warn_stage = 0
			_shot_cooldown = 2.0
			_laser_mesh.visible = false
			AudioFX.play_sfx("plasma_shot", 0.10, -1.0)
			if _has_line_of_sight(player):
				player.take_enemy_hit("ZASAH: HEAVY ENFORCER", flat_to.normalized())
	else:
		_aim_timer = maxf(0.0, _aim_timer - delta * 2.0)
		if _aim_timer < 0.2:
			_laser_warn_stage = 0
		_laser_mesh.visible = false
		_play_semantic_anim("idle")


func _process_pyro_boss(player: PlayerController, flat_to: Vector3, dist: float, delta: float) -> void:
	var has_los := _has_line_of_sight(player)
	if dist > 4.2 and has_los:
		var dir := flat_to.normalized()
		velocity.x = lerpf(velocity.x, dir.x * 5.2, clampf(delta * 5.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, dir.z * 5.2, clampf(delta * 5.0, 0.0, 1.0))
		_play_semantic_anim("walk")
	else:
		velocity.x = lerpf(velocity.x, 0.0, clampf(delta * 7.0, 0.0, 1.0))
		velocity.z = lerpf(velocity.z, 0.0, clampf(delta * 7.0, 0.0, 1.0))
		_play_semantic_anim("shoot")

	_aim_timer += delta
	var firing := fmod(_aim_timer, 3.2) < 1.35 and dist < 8.8 and has_los
	_flame_cone.visible = firing
	if firing and dist < 7.2 and _hit_cooldown <= 0.0:
		var fwd := -global_transform.basis.z
		if fwd.dot(flat_to.normalized()) > 0.65:
			_hit_cooldown = 0.95
			AudioFX.play_sfx("hiss", 0.1, 1.5)
			player.take_enemy_hit("ZASAH: PYRO MECH", flat_to.normalized())


func _update_laser_transform(start: Vector3, end: Vector3) -> void:
	var mid := (start + end) * 0.5
	_laser_mesh.global_position = mid
	if start.distance_to(end) > 0.05:
		_laser_mesh.look_at(end, Vector3.UP)
		_laser_mesh.rotate_object_local(Vector3.RIGHT, PI * 0.5)


func _has_line_of_sight(player: PlayerController) -> bool:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3(0, 1.75, 0)
	var to := player.global_position + Vector3(0, 0.9, 0)
	var query := PhysicsRayQueryParameters3D.create(from, to, 1)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func can_be_hijacked() -> bool:
	return (not _is_dead) and (not is_boss)


func apply_stun(duration: float, label: String = "EMP STUNNED") -> void:
	if _is_dead:
		return
	var eff_dur := duration * (0.55 if is_boss else 1.0)
	stun_timer = maxf(stun_timer, eff_dur)
	_aim_timer = 0.0
	_laser_warn_stage = 0
	_hide_fx()
	ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.6, 0), label, Color(0.18, 0.94, 1.0), 76)
	FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 1.6, 0), Color(0.18, 0.94, 1.0), 5, 0.95)


func apply_knockback(impulse: Vector3) -> void:
	if _is_dead:
		return
	velocity += impulse * (0.45 if is_boss else 1.0)


func consume_for_hijack() -> void:
	if _is_dead:
		return
	_is_dead = true
	_hide_fx()
	# Robot counts as neutralized when hijacked (and later self-destructs!)
	GameManager.enemies_remaining = maxi(0, GameManager.enemies_remaining - 1)
	GameManager.emit_signal("stats_changed")
	queue_free()


func take_lethal_hit(knock_vel: Vector3, weapon_desc: String, speed_kmh: float, is_forbidden_combo: bool = false, attacker_pos: Vector3 = Vector3.ZERO) -> bool:
	if _is_dead or _hurt_invuln > 0.0:
		return false

	if hunter_type == "boss_shield" and stun_timer <= 0.0 and not is_forbidden_combo and attacker_pos != Vector3.ZERO:
		var fwd := -global_transform.basis.z
		var to_atk := (attacker_pos - global_position)
		var flat_atk := Vector3(to_atk.x, 0.0, to_atk.z).normalized()
		if fwd.dot(flat_atk) > 0.42 and to_atk.y < 2.2:
			AudioFX.play_sfx("shield", 0.08, 2.5)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.7, 0), "UV SHIELD BLOCKED - FLANK OR COMBO", Color(1.0, 0.52, 0.08), 64)
			FxSpawner.spawn_puff(get_tree().current_scene, global_position + fwd * 1.2 + Vector3(0, 1.4, 0), Color(1.0, 0.45, 0.05), 6, 0.85)
			_hurt_invuln = 0.28
			return false

	var dmg := 2 if (is_forbidden_combo or GameManager.has_perk("chain_blast")) else 1
	hp -= dmg
	if hp > 0:
		_hurt_invuln = 0.42
		AudioFX.play_sfx("explosion" if is_forbidden_combo else "bonk", 0.08, 2.0)
		FxSpawner.spawn_puff(get_tree().current_scene, global_position + Vector3(0, 1.5, 0), Color(1.0, 0.85, 0.14), 8, 1.1)
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 3.0, 0), "ARMOR HIT %d/%d" % [hp, max_hp], Color(1.0, 0.86, 0.14), 68)
		GameManager.update_boss_bar(display_name, hp, max_hp)
		_play_semantic_anim("hit")
		velocity += knock_vel.normalized() * 10.0 + Vector3(0, 3.0, 0)
		return true

	_is_dead = true
	_hide_fx()

	# Cinema Glass-Launch Bias: On Finale/Boss kill, steer trajectory straight through nearest glass pane!
	var final_knock := knock_vel
	var is_finale := is_boss or (GameManager.enemies_remaining <= 1)
	if is_finale:
		var best_glass := _find_nearest_glass(24.0)
		if best_glass != null:
			var to_g := (best_glass.global_position - global_position).normalized()
			final_knock = (to_g * 0.85 + Vector3(0, 0.22, 0)).normalized() * 36.0
		else:
			final_knock = (knock_vel.normalized() + Vector3(0, 0.35, 0)).normalized() * 32.0

	FxSpawner.spawn_robot_explosion(get_tree().current_scene, global_position + Vector3(0, 1.4, 0), final_knock, is_boss)
	AudioFX.play_sfx("boss_explode" if is_boss else "robot_explode", 0.06, 3.2 if is_boss else 2.2)

	# Domino Chain-Reaction Blast: exploding robot splashes nearby bots within 4.4m (or 9.0m with Domino Detonator perk)!
	var splash_r := 9.0 if GameManager.has_perk("domino_king") else (6.5 if is_boss else 4.4)
	for other in get_tree().get_nodes_in_group("enemies"):
		if other == self or not is_instance_valid(other):
			continue
		var odist: float = other.global_position.distance_to(global_position)
		if odist <= splash_r and other.has_method("take_lethal_hit"):
			var odir: Vector3 = (other.global_position - global_position).normalized() + Vector3(0, 0.55, 0)
			other.take_lethal_hit(odir.normalized() * 24.0, "CHAIN ROBOT BLAST", 118.0, true, global_position)

	if is_vip_golden:
		GameManager.add_damage(15000, "VIP GOLDEN ROBOT BOUNTY")
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 3.0, 0), "VIP BOUNTY +$15,000!", Color(1.0, 0.88, 0.14), 72)

	var corpse := _spawn_flying_corpse(final_knock)
	GameManager.register_kill(display_name, weapon_desc, global_position, speed_kmh, is_forbidden_combo, is_boss, corpse)
	if is_boss:
		ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 3.3, 0), "MECH DESTROYED - VAULT OPEN", Color(1.0, 0.90, 0.14), 72)
	queue_free()
	return true


func _find_nearest_glass(max_dist: float) -> Node3D:
	var best: Node3D = null
	var best_d := max_dist
	for g in get_tree().get_nodes_in_group("glass"):
		if is_instance_valid(g) and g is Node3D:
			var gn := g as Node3D
			var d := global_position.distance_to(gn.global_position)
			if d < best_d and absf(gn.global_position.y - global_position.y) < 4.5:
				best_d = d
				best = gn
	return best


func _spawn_flying_corpse(knock_vel: Vector3) -> RigidBody3D:
	var root := get_tree().current_scene
	if root == null:
		return null
	var corpse := RigidBody3D.new()
	corpse.collision_layer = 32 # Projectiles — lets flying robot SMASH STRAIGHT THROUGH GLASS in slow-mo!
	corpse.collision_mask = 1 | 2
	corpse.contact_monitor = true
	corpse.max_contacts_reported = 4
	corpse.continuous_cd = true
	corpse.mass = 2.0

	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.95 if is_boss else 0.68
	cap.height = 3.2 if is_boss else 2.35
	col.shape = cap
	col.position = Vector3(0, cap.height * 0.5, 0)
	corpse.add_child(col)

	var vis := PropFactory.build_hunter_visual(hunter_type)
	var ap := _find_anim_player(vis)
	if ap != null:
		for dn in ["CharacterArmature|Death", "Death"]:
			if ap.has_animation(dn):
				ap.play(dn)
				break
	corpse.add_child(vis)
	root.add_child(corpse)
	corpse.global_position = global_position + Vector3(0, 0.3, 0)
	corpse.rotation = rotation
	corpse.linear_velocity = knock_vel
	corpse.angular_velocity = Vector3(randf_range(-12, 12), randf_range(-12, 12), randf_range(-12, 12))

	# Flying robot corpse shatters ANY glass wall or exterior skyscraper window it slams into!
	corpse.body_entered.connect(func(body: Node):
		if body.has_method("shatter"):
			body.shatter(corpse.global_position, corpse.linear_velocity.normalized())
	)

	var tw := corpse.create_tween()
	tw.tween_interval(5.5)
	tw.tween_callback(corpse.queue_free)
	return corpse
