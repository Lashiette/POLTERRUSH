class_name ElevatorRide
extends Node3D

signal perk_chosen(perk_id: String)

var _cam: Camera3D
var _hologram_pivot: Node3D
var _city_towers: Array[MeshInstance3D] = []
var _floor_led_label: Label3D
var _ui_layer: CanvasLayer
var _top_lbl: Label
var _shop_panel: PanelContainer
var _shop_box: VBoxContainer
var _ride_time: float = 0.0
var _floor_counter: float = 25.0
var _perk_selected: bool = false


func _ready() -> void:
	_build_luxury_glass_elevator()
	_build_perk_ui()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_luxury_glass_elevator() -> void:
	var brushed_steel := StandardMaterial3D.new()
	brushed_steel.albedo_color = Color(0.10, 0.12, 0.16)
	brushed_steel.metallic = 0.82
	brushed_steel.roughness = 0.24

	var dark_marble := ShaderMaterial.new()
	dark_marble.shader = load("res://shaders/office_floor.gdshader")
	dark_marble.set_shader_parameter("stripe_color", Color(0.12, 0.94, 1.0))

	var chrome := StandardMaterial3D.new()
	chrome.albedo_color = Color(0.86, 0.90, 0.96)
	chrome.metallic = 0.92
	chrome.roughness = 0.14

	var cyan_led := StandardMaterial3D.new()
	cyan_led.albedo_color = Color(0.14, 0.96, 1.0)
	cyan_led.emission_enabled = true
	cyan_led.emission = Color(0.14, 0.96, 1.0)
	cyan_led.emission_energy_multiplier = 3.2
	cyan_led.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var rain_glass := ShaderMaterial.new()
	rain_glass.shader = load("res://shaders/rain_window.gdshader")
	rain_glass.set_shader_parameter("rain_color", Color(0.35, 0.92, 1.0))

	# Polished dark marble floor, recessed ceiling, dark brushed steel side walls
	_add_box(Vector3(6.4, 0.3, 6.2), Vector3(0, -0.15, 0), dark_marble)
	_add_box(Vector3(6.4, 0.3, 6.2), Vector3(0, 4.3, 0), brushed_steel)
	_add_box(Vector3(0.3, 4.5, 6.2), Vector3(-3.1, 2.15, 0), brushed_steel)
	_add_box(Vector3(0.3, 4.5, 6.2), Vector3(3.1, 2.15, 0), brushed_steel)

	# Sleek Chrome Handrails & Overhead Recessed Neon Strip
	_add_box(Vector3(0.08, 0.08, 5.2), Vector3(-2.85, 1.05, 0), chrome)
	_add_box(Vector3(0.08, 0.08, 5.2), Vector3(2.85, 1.05, 0), chrome)
	_add_box(Vector3(5.6, 0.09, 0.18), Vector3(0, 4.10, -2.2), cyan_led)
	_add_box(Vector3(5.6, 0.09, 0.18), Vector3(0, 4.10, 0.8), cyan_led)

	# Panoramic Floor-to-Ceiling Rain-Streaked Glass Back Wall!
	_add_box(Vector3(6.0, 4.1, 0.08), Vector3(0, 2.1, -2.95), rain_glass)
	_add_box(Vector3(0.18, 4.2, 0.18), Vector3(-1.9, 2.1, -2.92), brushed_steel)
	_add_box(Vector3(0.18, 4.2, 0.18), Vector3(1.9, 2.1, -2.92), brushed_steel)

	# Scrolling 3D Night Skyscraper Cityscape outside the Panoramic Glass!
	var facade_shader: Shader = load("res://shaders/skyscraper_facade.gdshader")
	var rng := RandomNumberGenerator.new()
	rng.seed = 404
	for i in range(16):
		var bmat := ShaderMaterial.new()
		bmat.shader = facade_shader
		bmat.set_shader_parameter("base_color", Color(0.06, 0.08, 0.15))
		bmat.set_shader_parameter("seed_offset", float(i) * 4.3)
		var bx := rng.randf_range(-28.0, 28.0)
		var bz := rng.randf_range(-16.0, -48.0)
		var bh := rng.randf_range(26.0, 56.0)
		var b := _add_box(Vector3(rng.randf_range(5.5, 11.5), bh, rng.randf_range(5.5, 11.5)), Vector3(bx, rng.randf_range(-12.0, 22.0), bz), bmat)
		_city_towers.append(b)

	# Overhead Architectural Spotlights
	var spot := SpotLight3D.new()
	spot.position = Vector3(0, 4.0, -0.4)
	spot.rotation_degrees = Vector3(-75, 0, 0)
	spot.light_color = Color(0.70, 0.94, 1.0)
	spot.light_energy = 7.5
	spot.spot_range = 12.0
	spot.spot_angle = 48.0
	add_child(spot)

	var warm_fill := OmniLight3D.new()
	warm_fill.position = Vector3(0, 3.2, 1.8)
	warm_fill.light_color = Color(1.0, 0.78, 0.52)
	warm_fill.light_energy = 2.6
	warm_fill.omni_range = 10.0
	add_child(warm_fill)

	# Digital LED Floor Display cleanly above panoramic window (zero overlap with HUD!)
	_floor_led_label = Label3D.new()
	_floor_led_label.text = "FLOOR 25  //  ASCENDING"
	_floor_led_label.font_size = 42
	_floor_led_label.outline_size = 10
	_floor_led_label.modulate = Color(0.14, 0.96, 1.0)
	_floor_led_label.position = Vector3(0, 3.05, -2.75)
	add_child(_floor_led_label)

	# === ADULT 1.85m HOLOGRAPHIC HUMANITY SCANNER (Quaternius Suit.glb + Scanline Shader!) ===
	var pad := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.05
	pm.bottom_radius = 1.18
	pm.height = 0.14
	pad.mesh = pm
	pad.material_override = brushed_steel
	pad.position = Vector3(0, 0.07, -1.1)
	add_child(pad)

	var ring := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.96
	rm.outer_radius = 1.04
	ring.mesh = rm
	ring.material_override = cyan_led
	ring.position = Vector3(0, 0.15, -1.1)
	add_child(ring)

	_hologram_pivot = Node3D.new()
	_hologram_pivot.position = Vector3(0, 0.18, -1.1)
	_hologram_pivot.scale = Vector3.ONE * 1.02
	add_child(_hologram_pivot)
	_hologram_pivot.add_child(PropFactory.build_humanity_hologram(
		GameManager.has_soul_part("left_hand"),
		GameManager.has_soul_part("legs")
	))

	_cam = Camera3D.new()
	_cam.fov = 62.0
	_cam.position = Vector3(0, 1.72, 2.25)
	_cam.current = true
	add_child(_cam)
	_cam.look_at(Vector3(0, 1.55, -1.5), Vector3.UP)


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
	_floor_counter = minf(30.0, _floor_counter + delta * 0.9)
	_floor_led_label.text = "FLOOR %02d  //  SECTOR 02: NEON KITCHEN" % int(_floor_counter)

	# Subtle realistic cabin motion + smooth breathing camera
	_cam.position.x = sin(_ride_time * 0.6) * 0.14 + sin(_ride_time * 28.0) * 0.006
	_cam.position.y = 1.72 + cos(_ride_time * 22.0) * 0.008
	_cam.look_at(Vector3(0, 1.52, -1.2), Vector3.UP)

	# Scroll glittering city skyscrapers smoothly downward past the rain-streaked glass!
	for b in _city_towers:
		b.position.y -= delta * 7.5
		if b.position.y < -36.0:
			b.position.y += 68.0

	if _hologram_pivot != null:
		_hologram_pivot.rotate_y(delta * 0.85)


func _build_perk_ui() -> void:
	_ui_layer = CanvasLayer.new()
	_ui_layer.layer = 20
	add_child(_ui_layer)

	_top_lbl = Label.new()
	_top_lbl.text = "PENTHOUSE ELEVATOR  //  SELECT FREE UPGRADE  (BANK: $%d)" % GameManager.career_bank
	_top_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_top_lbl.offset_left = -460
	_top_lbl.offset_right = 460
	_top_lbl.offset_top = 24
	_top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top_lbl.add_theme_font_size_override("font_size", 20)
	_top_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0))
	_top_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07))
	_top_lbl.add_theme_constant_override("outline_size", 4)
	_ui_layer.add_child(_top_lbl)

	var sub_lbl := Label.new()
	var hcount := GameManager.unlocked_soul_parts.size()
	sub_lbl.text = "HUMANITY RECONSTRUCTION [%d / 5]   |   LEFT ARM ONLINE  ->  NEXT TARGET: KINETIC LEGS (SECTOR 02)" % hcount
	sub_lbl.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sub_lbl.offset_left = -480
	sub_lbl.offset_right = 480
	sub_lbl.offset_top = 54
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.add_theme_font_size_override("font_size", 13)
	sub_lbl.add_theme_color_override("font_color", Color(0.14, 0.96, 1.0))
	sub_lbl.add_theme_color_override("font_outline_color", Color(0.03, 0.04, 0.07))
	sub_lbl.add_theme_constant_override("outline_size", 3)
	_ui_layer.add_child(sub_lbl)

	# In-Elevator Black Market Quick-Buy Toggle!
	var shop_btn := Button.new()
	shop_btn.text = "BLACK MARKET ($%d)" % GameManager.career_bank
	shop_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	shop_btn.offset_left = -245
	shop_btn.offset_right = -24
	shop_btn.offset_top = 18
	shop_btn.offset_bottom = 58
	shop_btn.pressed.connect(func():
		_shop_panel.visible = not _shop_panel.visible
		if _shop_panel.visible:
			_refresh_elevator_shop(shop_btn)
	)
	_ui_layer.add_child(shop_btn)

	_shop_panel = PanelContainer.new()
	_shop_panel.set_anchors_preset(Control.PRESET_CENTER)
	_shop_panel.offset_left = -360
	_shop_panel.offset_right = 360
	_shop_panel.offset_top = -175
	_shop_panel.offset_bottom = 145
	_shop_panel.visible = false
	var ssb := StyleBoxFlat.new()
	ssb.bg_color = Color(0.04, 0.06, 0.10, 0.96)
	ssb.border_color = Color(1.0, 0.86, 0.14)
	ssb.border_width_top = 3
	ssb.set_corner_radius_all(5)
	ssb.set_content_margin_all(16)
	_shop_panel.add_theme_stylebox_override("panel", ssb)
	_ui_layer.add_child(_shop_panel)
	_shop_box = VBoxContainer.new()
	_shop_box.add_theme_constant_override("separation", 8)
	_shop_panel.add_child(_shop_box)

	var hbox := HBoxContainer.new()
	hbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hbox.offset_left = 100
	hbox.offset_right = -100
	hbox.offset_top = -205
	hbox.offset_bottom = -28
	hbox.add_theme_constant_override("separation", 20)
	_ui_layer.add_child(hbox)

	var perks := GameManager.roll_elevator_perks(3)

	for p in perks:
		var panel := PanelContainer.new()
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.05, 0.07, 0.11, 0.92)
		sb.border_color = p["col"]
		sb.border_width_top = 3
		sb.border_width_left = 1
		sb.border_width_right = 1
		sb.border_width_bottom = 1
		sb.set_corner_radius_all(4)
		sb.set_content_margin_all(16)
		panel.add_theme_stylebox_override("panel", sb)
		hbox.add_child(panel)

		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		panel.add_child(vb)

		var cl := Label.new()
		cl.text = String(p["code"])
		cl.add_theme_font_size_override("font_size", 12)
		cl.add_theme_color_override("font_color", p["col"])
		vb.add_child(cl)

		var tl := Label.new()
		tl.text = String(p["title"])
		tl.add_theme_font_size_override("font_size", 21)
		tl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
		vb.add_child(tl)

		var dl := Label.new()
		dl.text = String(p["desc"])
		dl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		dl.size_flags_vertical = Control.SIZE_EXPAND_FILL
		dl.add_theme_font_size_override("font_size", 14)
		dl.add_theme_color_override("font_color", Color(0.76, 0.82, 0.90))
		vb.add_child(dl)

		var btn := Button.new()
		btn.text = "INSTALL & BREACH SECTOR 02"
		btn.custom_minimum_size = Vector2(0, 38)
		var pid := String(p["id"])
		btn.pressed.connect(func():
			if _perk_selected:
				return
			_perk_selected = true
			AudioFX.play_sfx("combo", 0.0, 3.0)
			emit_signal("perk_chosen", pid)
		)
		vb.add_child(btn)


func _refresh_elevator_shop(shop_btn: Button) -> void:
	shop_btn.text = "BLACK MARKET ($%d)" % GameManager.career_bank
	_top_lbl.text = "PENTHOUSE ELEVATOR  //  SELECT FREE UPGRADE  (BANK: $%d)" % GameManager.career_bank
	for ch in _shop_box.get_children():
		ch.queue_free()

	var hdr := Label.new()
	hdr.text = "IN-ELEVATOR BLACK MARKET  //  BANK: $%d" % GameManager.career_bank
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.add_theme_font_size_override("font_size", 18)
	hdr.add_theme_color_override("font_color", Color(1.0, 0.86, 0.14))
	_shop_box.add_child(hdr)

	for p in GameManager.SUPERPOWERS:
		var pid := String(p["id"])
		var owned := GameManager.unlocked_powers.has(pid)
		var eq := (GameManager.equipped_power == pid)
		var cost := int(p["cost"])
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 38)
		b.text = ("[EQUIPPED] " + String(p["name"])) if eq else (("[EQUIP] " + String(p["name"])) if owned else ("[BUY $%d] %s" % [cost, String(p["name"])]))
		b.pressed.connect(func():
			if GameManager.buy_or_equip_power(pid):
				AudioFX.play_sfx("combo", 0.04, 2.0)
				_refresh_elevator_shop(shop_btn)
			else:
				AudioFX.play_sfx("shield", 0.08, -1.0)
		)
		_shop_box.add_child(b)

	var close_b := Button.new()
	close_b.text = "CLOSE SHOP"
	close_b.custom_minimum_size = Vector2(0, 34)
	close_b.pressed.connect(func(): _shop_panel.visible = false)
	_shop_box.add_child(close_b)
