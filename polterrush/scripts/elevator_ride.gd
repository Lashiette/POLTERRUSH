class_name ElevatorRide
extends Node3D

signal perk_chosen(perk_id: String)

var _cam: Camera3D
var _shaft_stripes: Array[MeshInstance3D] = []
var _mirror_avatar: Node3D
var _ui_layer: CanvasLayer
var _ride_time: float = 0.0


func _ready() -> void:
	_build_cabin()
	_build_perk_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_cabin() -> void:
	var dark := PropFactory.make_toon_material(Color(0.10, 0.12, 0.18), 0.5, 0.28, Color.BLACK, 0.0, 0.0)
	var gold := PropFactory.make_toon_material(Color(1.0, 0.84, 0.14), 0.7, 0.22, Color(1.0, 0.78, 0.1), 1.8, 0.0)
	var cyan := StandardMaterial3D.new()
	cyan.albedo_color = Color(0.12, 0.96, 1.0)
	cyan.emission_enabled = true
	cyan.emission = Color(0.12, 0.96, 1.0)
	cyan.emission_energy_multiplier = 3.0
	cyan.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	# Elevator Floor, Ceiling, Side Walls
	_add_box(Vector3(5.6, 0.3, 5.6), Vector3(0, -0.15, 0), dark)
	_add_box(Vector3(5.6, 0.3, 5.6), Vector3(0, 4.2, 0), dark)
	_add_box(Vector3(0.3, 4.4, 5.6), Vector3(-2.7, 2.1, 0), dark)
	_add_box(Vector3(0.3, 4.4, 5.6), Vector3(2.7, 2.1, 0), dark)
	_add_box(Vector3(4.8, 0.14, 0.14), Vector3(0, 3.9, -2.2), cyan)
	_add_box(Vector3(4.8, 0.14, 0.14), Vector3(0, 0.1, -2.2), gold)

	# Warm cozy elevator light
	var ol := OmniLight3D.new()
	ol.light_color = Color(1.0, 0.88, 0.65)
	ol.light_energy = 4.5
	ol.omni_range = 12.0
	ol.position = Vector3(0, 3.4, 0.5)
	add_child(ol)

	# Moving Neon Shaft Floor Stripes outside glass back wall (creates genuine ascending illusion!)
	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = Color(1.0, 0.42, 0.10)
	stripe_mat.emission_enabled = true
	stripe_mat.emission = Color(1.0, 0.38, 0.08)
	stripe_mat.emission_energy_multiplier = 2.6
	stripe_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in range(10):
		var st := _add_box(Vector3(9.0, 0.25, 0.25), Vector3(0, float(i) * 2.2 - 5.0, -4.5), stripe_mat)
		_shaft_stripes.append(st)

	# === THE HUMANITY MIRROR / HOLOGRAM BODY SCANNER! ===
	var mirror_frame := _add_box(Vector3(2.5, 3.1, 0.14), Vector3(0, 1.95, -2.35), gold)
	var mirror_glass := StandardMaterial3D.new()
	mirror_glass.albedo_color = Color(0.05, 0.14, 0.24, 0.85)
	mirror_glass.emission_enabled = true
	mirror_glass.emission = Color(0.08, 0.45, 0.68)
	mirror_glass.emission_energy_multiplier = 0.85
	mirror_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_box(Vector3(2.2, 2.8, 0.16), Vector3(0, 1.95, -2.33), mirror_glass)

	var scan_lbl := Label3D.new()
	var hcount := GameManager.unlocked_soul_parts.size()
	scan_lbl.text = "SKENER ĽUDSKOSTI: %d / 5" % hcount
	scan_lbl.font_size = 54
	scan_lbl.outline_size = 14
	scan_lbl.modulate = Color(0.14, 0.96, 1.0)
	scan_lbl.position = Vector3(0, 3.68, -2.25)
	add_child(scan_lbl)

	# Visually assemble the Ghost -> Human inside the Mirror!
	_mirror_avatar = Node3D.new()
	_mirror_avatar.position = Vector3(0, 1.85, -1.75)
	add_child(_mirror_avatar)
	_mirror_avatar.add_child(PropFactory.build_ghost_orb())

	if GameManager.has_soul_part("left_hand"):
		var hand := PropFactory.build_spectral_hand()
		hand.position = Vector3(-0.62, 0.05, 0.12)
		hand.scale = Vector3.ONE * 1.15
		_mirror_avatar.add_child(hand)
	if GameManager.has_soul_part("legs"):
		var legs := PropFactory.build_spectral_legs()
		legs.position = Vector3(0.0, -0.78, 0.0)
		legs.scale = Vector3.ONE * 1.25
		_mirror_avatar.add_child(legs)

	_cam = Camera3D.new()
	_cam.fov = 68.0
	_cam.position = Vector3(0, 1.95, 2.05)
	_cam.current = true
	add_child(_cam)


func _add_box(size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	add_child(mi)
	return mi


func _process(delta: float) -> void:
	_ride_time += delta
	# Subtle elevator hum vibration
	_cam.position.x = sin(_ride_time * 32.0) * 0.012
	_cam.position.y = 1.95 + cos(_ride_time * 24.0) * 0.015

	# Rush neon shaft stripes downward (elevator climbing fast!)
	for st in _shaft_stripes:
		st.position.y -= delta * 14.0
		if st.position.y < -6.0:
			st.position.y += 22.0

	if _mirror_avatar != null:
		_mirror_avatar.rotate_y(delta * 1.1)
		_mirror_avatar.position.y = 1.85 + sin(_ride_time * 2.8) * 0.08


func _build_perk_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 20
	add_child(_ui_layer)

	var top_lbl := Label.new()
	top_lbl.text = "🎵 PREKLIATY VÝŤAH — STÚPAME NA SEKTOR 2: NEÓNOVÁ KUCHYŇA!\nVyber 1 Rule-Breaker Perk (kumulatívna škoda: $%d)" % GameManager.insurance_damage
	top_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	top_lbl.offset_left = -450
	top_lbl.offset_right = 450
	top_lbl.offset_top = 24
	top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_lbl.add_theme_font_size_override("font_size", 22)
	top_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.14))
	top_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	top_lbl.add_theme_constant_override("outline_size", 5)
	_ui_layer.add_child(top_lbl)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hbox.offset_left = 80
	hbox.offset_right = -80
	hbox.offset_top = -225
	hbox.offset_bottom = -28
	hbox.add_theme_constant_override("separation", 22)
	_ui_layer.add_child(hbox)

	var perks := [
		{
			"id": "phase_ghost",
			"title": "⚡ FÁZOVÝ DUCH",
			"desc": "+60% dĺžka Slow-Mo\n+50% energia lietania [Space]\n+ rýchlejšie stúpanie vo vzduchu",
			"col": Color(0.14, 0.96, 1.0),
		},
		{
			"id": "chain_blast",
			"title": "💥 REŤAZOVÝ VÝBUCH",
			"desc": "+45% väčší rádius všetkých explózií\n2× poškodenie Mini-Bossom!\n(Ideálne do Kuchyne!)",
			"col": Color(1.0, 0.42, 0.10),
		},
		{
			"id": "hyper_overload",
			"title": "🔥 HYPER-OVERLOAD",
			"desc": "Polter-Overload (Katamari Golem)\nsa nabije už po 2 killoch\nnamiesto 4!",
			"col": Color(1.0, 0.85, 0.12),
		},
	]

	for p in perks:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.06, 0.08, 0.14, 0.92)
		sb.border_color = p["col"]
		sb.set_border_width_all(3)
		sb.set_corner_radius_all(10)
		sb.set_content_margin_all(16)
		panel.add_theme_stylebox_override("panel", sb)
		hbox.add_child(panel)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 8)
		panel.add_child(vb)

		var tl := Label.new()
		tl.text = String(p["title"])
		tl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tl.add_theme_font_size_override("font_size", 22)
		tl.add_theme_color_override("font_color", p["col"])
		vb.add_child(tl)

		var dl := Label.new()
		dl.text = String(p["desc"])
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		dl.add_theme_font_size_override("font_size", 15)
		vb.add_child(dl)

		var btn := Button.new()
		btn.text = "VYBRAŤ & OTVORIŤ DVERE!"
		btn.custom_minimum_size = Vector2(0, 42)
		var pid := String(p["id"])
		btn.pressed.connect(func():
			AudioFX.play_sfx("combo", 0.0, 3.0)
			emit_signal("perk_chosen", pid)
		)
		vb.add_child(btn)
