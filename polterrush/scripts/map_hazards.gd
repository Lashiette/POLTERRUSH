class_name MapHazards
extends RefCounted

# Interactive Cyberpunk Room Traps & Environmental Hazards for POLTERRUSH v1.0:
# All destructible triggers sit on Layer 2 ("glass") + implement shatter(), so EVERY player dash,
# thrown prop, Forbidden Combo, Air Slam, [Q] Superpower, Hijack Blaster & flying robot corpse can trigger them!


static func spawn_explosive_core(parent: Node3D, pos: Vector3, accent: Color = Color(1.0, 0.28, 0.12)) -> Node3D:
	var core := ExplosiveCoreNode.new()
	core.position = pos
	core.accent_col = accent
	parent.add_child(core)
	return core


static func spawn_chandelier_trap(parent: Node3D, ceiling_pos: Vector3, floor_y: float, accent: Color = Color(0.14, 0.94, 1.0)) -> Node3D:
	var trap := ChandelierTrapNode.new()
	trap.position = ceiling_pos
	trap.drop_floor_y = floor_y
	trap.accent_col = accent
	parent.add_child(trap)
	return trap


static func spawn_laser_gate(parent: Node3D, pos: Vector3, width: float = 5.4, height: float = 3.8, rot_y_deg: float = 0.0) -> Node3D:
	var gate := LaserGateNode.new()
	gate.position = pos
	gate.rotation_degrees = Vector3(0.0, rot_y_deg, 0.0)
	gate.gate_width = width
	gate.gate_height = height
	parent.add_child(gate)
	return gate


class ExplosiveCoreNode extends StaticBody3D:
	var accent_col: Color = Color(1.0, 0.28, 0.12)
	var _detonated: bool = false
	var _pulse_mesh: MeshInstance3D
	var _t: float = 0.0

	func _ready() -> void:
		add_to_group("glass")
		add_to_group("hazards")
		collision_layer = 2 # Triggered by dashes, thrown props, combos, blaster & slams!
		collision_mask = 1 | 4 | 8 | 32

		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(1.5, 3.2, 1.5)
		col.shape = bs
		col.position = Vector3(0, 1.6, 0)
		add_child(col)

		var steel_mat := StandardMaterial3D.new()
		steel_mat.albedo_color = Color(0.08, 0.09, 0.13)
		steel_mat.metallic = 0.80
		steel_mat.roughness = 0.25

		var base := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(1.45, 0.45, 1.45)
		base.mesh = bbm
		base.material_override = steel_mat
		base.position = Vector3(0, 0.225, 0)
		add_child(base)

		var cap := MeshInstance3D.new()
		cap.mesh = bbm
		cap.material_override = steel_mat
		cap.position = Vector3(0, 3.05, 0)
		add_child(cap)

		for cx in [-0.62, 0.62]:
			for cz in [-0.62, 0.62]:
				var strut := MeshInstance3D.new()
				var sbm := BoxMesh.new()
				sbm.size = Vector3(0.14, 2.8, 0.14)
				strut.mesh = sbm
				strut.material_override = steel_mat
				strut.position = Vector3(cx, 1.65, cz)
				add_child(strut)

		_pulse_mesh = MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.48
		cm.bottom_radius = 0.48
		cm.height = 2.45
		_pulse_mesh.mesh = cm
		var pmat := StandardMaterial3D.new()
		pmat.albedo_color = accent_col
		pmat.emission_enabled = true
		pmat.emission = accent_col
		pmat.emission_energy_multiplier = 3.2
		pmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_pulse_mesh.material_override = pmat
		_pulse_mesh.position = Vector3(0, 1.65, 0)
		add_child(_pulse_mesh)

		var ol := OmniLight3D.new()
		ol.light_color = accent_col
		ol.light_energy = 2.4
		ol.omni_range = 7.5
		ol.position = Vector3(0, 1.8, 0)
		add_child(ol)

		var lbl := Label3D.new()
		lbl.text = "VOLATILE CORE\n[SMASH TO BLAST]"
		lbl.font_size = 34
		lbl.outline_size = 8
		lbl.modulate = Color(1.0, 0.72, 0.24)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.position = Vector3(0, 3.65, 0)
		add_child(lbl)

	func _process(delta: float) -> void:
		if _detonated:
			return
		_t += delta
		var s := 0.94 + 0.08 * sin(_t * 6.5)
		if _pulse_mesh != null:
			_pulse_mesh.scale = Vector3(s, 1.0, s)

	func shatter(_hit_pos: Vector3, impulse_dir: Vector3) -> void:
		if _detonated:
			return
		_detonated = true
		var center := global_position + Vector3(0, 1.5, 0)
		var root := get_tree().current_scene
		AudioFX.play_sfx("boss_explode", 0.06, 2.6)
		AudioFX.play_sfx("zap", 0.06, 2.2)
		GameManager.add_damage(4000, "Explózia preťaženého serverového jadra")
		if root != null:
			FxSpawner.spawn_robot_explosion(root, center, impulse_dir, true)
			FxSpawner.spawn_shockwave_ring(root, center, 10.5, accent_col)
			ComicPopup.spawn(root, center + Vector3(0, 1.6, 0), "CORE MELTDOWN! +$4,000", Color(1.0, 0.48, 0.12), 68)

		# Vaporize bots in 10.5m radius + trigger neighboring chain-reaction hazards & glass!
		for enemy in get_tree().get_nodes_in_group("enemies"):
			if is_instance_valid(enemy) and enemy.global_position.distance_to(center) <= 10.5:
				if enemy.has_method("take_lethal_hit"):
					var out_d: Vector3 = (enemy.global_position - center).normalized() + Vector3(0, 0.65, 0)
					enemy.take_lethal_hit(out_d.normalized() * 34.0, "SERVER CORE MELTDOWN", 138.0, true, center)
		for g in get_tree().get_nodes_in_group("glass"):
			if g != self and is_instance_valid(g) and g is Node3D:
				if (g as Node3D).global_position.distance_to(center) <= 9.5 and g.has_method("shatter"):
					g.call_deferred("shatter", center, ((g as Node3D).global_position - center).normalized())
		queue_free()


class ChandelierTrapNode extends StaticBody3D:
	var drop_floor_y: float = 0.0
	var accent_col: Color = Color(0.14, 0.94, 1.0)
	var _dropped: bool = false
	var _fixture: Node3D

	func _ready() -> void:
		add_to_group("glass")
		add_to_group("hazards")
		collision_layer = 2
		collision_mask = 1 | 4 | 8 | 32

		# Wide hitbox on the suspended chandelier so thrown props, air dashes & blasts trigger it easily!
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(5.2, 2.2, 2.6)
		col.shape = bs
		col.position = Vector3(0, -1.2, 0)
		add_child(col)

		var steel_mat := StandardMaterial3D.new()
		steel_mat.albedo_color = Color(0.10, 0.12, 0.16)
		steel_mat.metallic = 0.85
		steel_mat.roughness = 0.22

		var neon_mat := StandardMaterial3D.new()
		neon_mat.albedo_color = accent_col
		neon_mat.emission_enabled = true
		neon_mat.emission = accent_col
		neon_mat.emission_energy_multiplier = 2.6
		neon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

		var gold_mat := StandardMaterial3D.new()
		gold_mat.albedo_color = Color(1.0, 0.84, 0.16)
		gold_mat.emission_enabled = true
		gold_mat.emission = Color(1.0, 0.82, 0.14)
		gold_mat.emission_energy_multiplier = 2.8
		gold_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

		# Ceiling suspension cables
		for sx in [-2.0, 2.0]:
			var cable := MeshInstance3D.new()
			var cbm := CylinderMesh.new()
			cbm.top_radius = 0.04
			cbm.bottom_radius = 0.04
			cbm.height = 1.6
			cable.mesh = cbm
			cable.material_override = steel_mat
			cable.position = Vector3(sx, -0.8, 0)
			add_child(cable)

		_fixture = Node3D.new()
		_fixture.position = Vector3(0, -1.55, 0)
		add_child(_fixture)

		var bar := MeshInstance3D.new()
		var bbm := BoxMesh.new()
		bbm.size = Vector3(5.2, 0.24, 1.55)
		bar.mesh = bbm
		bar.material_override = steel_mat
		_fixture.add_child(bar)

		var tube := MeshInstance3D.new()
		var tbm := BoxMesh.new()
		tbm.size = Vector3(4.9, 0.14, 1.25)
		tube.mesh = tbm
		tube.material_override = neon_mat
		tube.position = Vector3(0, -0.16, 0)
		_fixture.add_child(tube)

		var anchor := MeshInstance3D.new()
		var asm := SphereMesh.new()
		asm.radius = 0.24
		anchor.mesh = asm
		anchor.material_override = gold_mat
		anchor.position = Vector3(0, 0.22, 0)
		_fixture.add_child(anchor)

		var lbl := Label3D.new()
		lbl.text = "[HIT] DROP CHANDELIER"
		lbl.font_size = 30
		lbl.outline_size = 7
		lbl.modulate = Color(1.0, 0.88, 0.22)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.position = Vector3(0, -2.25, 0)
		add_child(lbl)

	func shatter(_hit_pos: Vector3, _impulse_dir: Vector3) -> void:
		if _dropped:
			return
		_dropped = true
		collision_layer = 0
		AudioFX.play_sfx("glass", 0.08, 2.0)
		var drop_dist := maxf(1.5, global_position.y - 1.55 - drop_floor_y)
		var impact_world := Vector3(global_position.x, drop_floor_y + 0.35, global_position.z)
		var tw := create_tween()
		tw.set_parallel(true)
		tw.tween_property(_fixture, "position:y", -1.55 - drop_dist, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_property(_fixture, "rotation_degrees:z", randf_range(-14.0, 14.0), 0.26)
		tw.chain().tween_callback(func():
			var root := get_tree().current_scene
			AudioFX.play_sfx("explosion", 0.06, 2.8)
			GameManager.add_damage(3500, "Zrútený dizajnový luster (B.O.O. Trap)")
			if root != null:
				FxSpawner.spawn_shockwave_ring(root, impact_world, 9.5, Color(1.0, 0.84, 0.16))
				FxSpawner.spawn_puff(root, impact_world, accent_col, 14, 1.8)
				ComicPopup.spawn(root, impact_world + Vector3(0, 1.8, 0), "CHANDELIER DROP! +$3,500", Color(1.0, 0.88, 0.18), 68)
			for enemy in get_tree().get_nodes_in_group("enemies"):
				if is_instance_valid(enemy) and enemy.global_position.distance_to(impact_world) <= 9.5:
					if enemy.has_method("take_lethal_hit"):
						var out_d: Vector3 = (enemy.global_position - impact_world).normalized() + Vector3(0, 0.45, 0)
						enemy.take_lethal_hit(out_d.normalized() * 28.0, "PADAJÚCI LUSTER", 118.0, true, impact_world)
			queue_free()
		)


class LaserGateNode extends Node3D:
	var gate_width: float = 5.4
	var gate_height: float = 3.8
	var _active: bool = true
	var _beams_root: Node3D
	var _trip_area: Area3D
	var _ctrl_box: LaserControlBox

	func _ready() -> void:
		var frame_mat := StandardMaterial3D.new()
		frame_mat.albedo_color = Color(0.08, 0.09, 0.13)
		frame_mat.metallic = 0.78
		frame_mat.roughness = 0.26

		for sx in [-gate_width * 0.5, gate_width * 0.5]:
			var post := MeshInstance3D.new()
			var pbm := BoxMesh.new()
			pbm.size = Vector3(0.32, gate_height, 0.42)
			post.mesh = pbm
			post.material_override = frame_mat
			post.position = Vector3(sx, gate_height * 0.5, 0)
			add_child(post)

		var header := MeshInstance3D.new()
		var hbm := BoxMesh.new()
		hbm.size = Vector3(gate_width + 0.34, 0.34, 0.46)
		header.mesh = hbm
		header.material_override = frame_mat
		header.position = Vector3(0, gate_height, 0)
		add_child(header)

		_beams_root = Node3D.new()
		add_child(_beams_root)
		var lmat := StandardMaterial3D.new()
		lmat.albedo_color = Color(1.0, 0.12, 0.16, 0.86)
		lmat.emission_enabled = true
		lmat.emission = Color(1.0, 0.10, 0.14)
		lmat.emission_energy_multiplier = 3.8
		lmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		lmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

		for by in [0.85, 1.75, 2.65]:
			var beam := MeshInstance3D.new()
			var bcm := CylinderMesh.new()
			bcm.top_radius = 0.032
			bcm.bottom_radius = 0.032
			bcm.height = gate_width - 0.2
			beam.mesh = bcm
			beam.material_override = lmat
			beam.position = Vector3(0, by, 0)
			beam.rotation_degrees = Vector3(0, 0, 90)
			_beams_root.add_child(beam)

		_trip_area = Area3D.new()
		_trip_area.collision_layer = 0
		_trip_area.collision_mask = 8 # Player
		var tcol := CollisionShape3D.new()
		var tbs := BoxShape3D.new()
		tbs.size = Vector3(gate_width - 0.3, gate_height - 0.3, 0.36)
		tcol.shape = tbs
		tcol.position = Vector3(0, gate_height * 0.5, 0)
		_trip_area.add_child(tcol)
		_trip_area.body_entered.connect(_on_trip_entered)
		add_child(_trip_area)

		# Destructible glowing red Control Box right on the side pillar (smash/shoot to disable gate!)
		_ctrl_box = LaserControlBox.new()
		_ctrl_box.gate_owner = self
		_ctrl_box.position = Vector3(gate_width * 0.5 + 0.30, 1.65, 0.25)
		add_child(_ctrl_box)

	func disable_gate() -> void:
		if not _active:
			return
		_active = false
		if _beams_root != null:
			_beams_root.visible = false
		if _trip_area != null:
			_trip_area.monitoring = false
		AudioFX.play_sfx("zap", 0.06, 2.2)
		GameManager.add_damage(1800, "Vyradená laserová brána B.O.O.")
		var root := get_tree().current_scene
		if root != null:
			FxSpawner.spawn_puff(root, global_position + Vector3(0, 1.8, 0), Color(0.14, 0.96, 1.0), 10, 1.2)
			ComicPopup.spawn(root, global_position + Vector3(0, 2.8, 0), "LASER GATE DISABLED! +$1,800", Color(0.14, 0.96, 1.0), 64)

	func _on_trip_entered(body: Node3D) -> void:
		if not _active:
			return
		if body is PlayerController:
			var p := body as PlayerController
			# Ghostrunner skill reward: Zipping, Dashing, Overload, or Beyblade slices straight through lasers safely & disables them!
			if p.dash_timer > 0.0 or p.is_overload or p.beyblade_timer > 0.0 or p.is_hijacking_robot:
				disable_gate()
				return
			# Walking blindly into active red lasers knocks you back & triggers alarm!
			var push_dir := -global_transform.basis.z
			if (p.global_position - global_position).dot(push_dir) < 0.0:
				push_dir = -push_dir
			AudioFX.play_sfx("zap", 0.04, 1.8)
			p.velocity = push_dir * 13.0 + Vector3(0, 4.5, 0)
			ComicPopup.spawn(get_tree().current_scene, global_position + Vector3(0, 2.5, 0), "LASER BLOCKED — DASH OR SMASH BOX!", Color(1.0, 0.26, 0.20), 60)


class LaserControlBox extends StaticBody3D:
	var gate_owner: LaserGateNode
	var _broken: bool = false

	func _ready() -> void:
		add_to_group("glass")
		collision_layer = 2
		collision_mask = 1 | 4 | 8 | 32
		var col := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(0.55, 0.72, 0.45)
		col.shape = bs
		add_child(col)

		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.42, 0.62, 0.30)
		mi.mesh = bm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(1.0, 0.16, 0.16)
		mat.emission_enabled = true
		mat.emission = Color(1.0, 0.16, 0.14)
		mat.emission_energy_multiplier = 2.6
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mi.material_override = mat
		add_child(mi)

		var lbl := Label3D.new()
		lbl.text = "DISABLE\n[HIT]"
		lbl.font_size = 26
		lbl.outline_size = 6
		lbl.modulate = Color(1.0, 0.32, 0.24)
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lbl.position = Vector3(0, 0.62, 0)
		add_child(lbl)

	func shatter(_hit_pos: Vector3, _impulse_dir: Vector3) -> void:
		if _broken:
			return
		_broken = true
		if gate_owner != null and is_instance_valid(gate_owner):
			gate_owner.disable_gate()
		queue_free()
