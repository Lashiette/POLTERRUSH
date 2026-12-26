class_name HudController
extends CanvasLayer

signal restart_requested
signal main_menu_requested

var _player: PlayerController = null

var _speed_lines_rect: ColorRect
var _slowmo_vignette: ColorRect
var _hijack_visor_rect: ColorRect
var _hijack_visor_header: Label
var _impact_flash_rect: ColorRect
var _impact_frame_rect: ColorRect
var _impact_alpha: float = 0.0
var _impact_frame_timer: float = 0.0
var _markers: HudMarkers

# 21:9 Cinema Letterbox Bars for Finale Slow-Mo Kill-Cam!
var _cinema_top: ColorRect
var _cinema_bot: ColorRect
var _cinema_tag: Label
var _cinema_active: bool = false

var _timer_label: Label
var _sector_label: Label
var _enemies_label: Label
var _damage_label: Label
var _rank_label: Label
var _combo_label: Label
var _overload_bar: ProgressBar

var _boss_box: VBoxContainer
var _boss_name_lbl: Label
var _boss_hp_bar: ProgressBar

var _crosshair: Control
var _target_hint: Label
var _slowmo_bar: ProgressBar
var _flight_bar: ProgressBar
var _hijack_bar: ProgressBar
var _power_label: Label
var _power_bar: ProgressBar

var _vessel_label: Label
var _action_label: Label
var _combo_banner: Label
var _banner_timer: float = 0.0

var _death_overlay: ColorRect
var _death_label: Label

var _invoice_panel: PanelContainer
var _invoice_stats: Label
var _invoice_rank: Label
var _invoice_kill_photo: TextureRect
var _invoice_best_kill: Label
var _invoice_combos: Label


func _ready() -> void:
	layer = 10
	_build_hud()
	GameManager.stats_changed.connect(_refresh_stats)
	GameManager.combo_discovered.connect(_on_combo_discovered)
	GameManager.boss_status_changed.connect(_on_boss_status_changed)
	GameManager.vault_claimed.connect(_on_vault_claimed)
	GameManager.player_died.connect(_on_player_died)
	GameManager.floor_cleared.connect(_on_floor_cleared)
	_refresh_stats()


func bind_player(p: PlayerController) -> void:
	_player = p
	_player.state_changed.connect(_on_player_state_changed)
	_player.impact_flash.connect(_on_impact_flash)
	_player.cinema_mode_changed.connect(_on_cinema_mode_changed)
	_player.impact_frame_triggered.connect(_on_impact_frame_triggered)
	_on_player_state_changed(_player.get_hud_state())


func _on_impact_flash(col: Color) -> void:
	_impact_alpha = 0.30
	_impact_flash_rect.color = Color(col.r, col.g, col.b, _impact_alpha)
	_impact_flash_rect.visible = true


func _on_impact_frame_triggered(tint: Color) -> void:
	_impact_frame_timer = 0.065
	var mat := _impact_frame_rect.material as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("tint", tint)
		mat.set_shader_parameter("strength", 1.0)
	_impact_frame_rect.visible = true


func _on_cinema_mode_changed(active: bool, tag: String) -> void:
	_cinema_active = active
	_cinema_tag.text = tag + "  //  [LMB] SKIP" if active else ""
	_cinema_tag.visible = active
	_crosshair.visible = not active
	var target_h := 88.0 if active else 0.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(_cinema_top, "offset_bottom", target_h, 0.16).set_ease(Tween.EASE_OUT)
	tw.tween_property(_cinema_bot, "offset_top", -target_h, 0.16).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)

	if GameManager.is_running:
		_timer_label.text = "%.2fs" % GameManager.total_run_time

	if _banner_timer > 0.0:
		_banner_timer -= unscaled_delta
		_combo_banner.visible = _banner_timer > 0.0

	if _impact_alpha > 0.0:
		_impact_alpha = maxf(0.0, _impact_alpha - unscaled_delta * 2.8)
		_impact_flash_rect.color.a = _impact_alpha
		_impact_flash_rect.visible = _impact_alpha > 0.01

	if _impact_frame_timer > 0.0:
		_impact_frame_timer -= unscaled_delta
		var mat := _impact_frame_rect.material as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("strength", clampf(_impact_frame_timer / 0.065, 0.0, 1.0))
		if _impact_frame_timer <= 0.0:
			_impact_frame_rect.visible = false

	if _player != null and is_instance_valid(_player):
		_markers.update_markers(_player.get_screen_markers(), unscaled_delta)
		var st := _player.get_hud_state()
		var speed_mat := _speed_lines_rect.material as ShaderMaterial
		if speed_mat != null:
			var intensity := 0.90 if bool(st["is_overload"]) else _player.get_speed_ratio()
			speed_mat.set_shader_parameter("intensity", 0.0 if _cinema_active else intensity)
		_slowmo_vignette.visible = bool(st["is_slowmo"]) and not _cinema_active
		_slowmo_bar.value = float(st["slowmo_ratio"]) * 100.0
		_flight_bar.value = float(st["flight_ratio"]) * 100.0

		var hijacking := bool(st["is_hijacking"])
		var h_ready := bool(st.get("hijack_ready", false))
		var h_cd := float(st.get("hijack_cooldown", 0.0))
		var h_ammo := int(st.get("hijack_ammo", 0))
		var h_max_ammo := int(st.get("hijack_max_ammo", 8))
		var h_time := float(st["hijack_timer"])
		_hijack_bar.visible = hijacking
		_hijack_visor_rect.visible = hijacking and not _cinema_active
		_hijack_visor_header.visible = hijacking and not _cinema_active
		if hijacking:
			var warn := 1.0 if (h_time <= 1.55 or h_ammo <= 2) else 0.0
			var vmat := _hijack_visor_rect.material as ShaderMaterial
			if vmat != null:
				vmat.set_shader_parameter("warning_pulse", warn)
			_hijack_visor_header.text = "NEURAL LINK // B.O.O. UNIT-OS   |   PLASMA CELLS: %d/%d   |   OVERLOAD: %.1fs" % [h_ammo, h_max_ammo, h_time]
			_hijack_visor_header.modulate = Color(1.0, 0.24, 0.16) if warn > 0.5 else Color(1.0, 0.48, 0.42)
			_hijack_bar.value = float(st["hijack_ratio"]) * 100.0
			_vessel_label.text = "NEURAL HIJACK  //  CELLS %d/%d  //  %.1fs" % [h_ammo, h_max_ammo, h_time]
			_power_label.text = "[Q / F] DETONATE ROBOT  (%.1fs)" % h_time
			_power_label.modulate = Color(1.0, 0.22, 0.18)
			_power_bar.value = float(st["hijack_ratio"]) * 100.0
			_power_bar.modulate = Color(1.0, 0.22, 0.18)
		elif h_ready:
			_power_label.text = "[Q] NEURAL HIJACK  //  READY"
			_power_label.modulate = Color(1.0, 0.30, 0.26)
			_power_bar.value = 100.0
			_power_bar.modulate = Color(1.0, 0.24, 0.20)
		else:
			_power_label.text = "[Q] NEURAL HIJACK  //  %.1fs" % h_cd
			_power_label.modulate = Color(0.68, 0.74, 0.82)
			_power_bar.value = float(st.get("hijack_charge_ratio", 0.0)) * 100.0
			_power_bar.modulate = Color(1.0, 0.62, 0.14)

		if _cinema_active:
			_target_hint.text = ""
			return

		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not GameManager.is_floor_complete and not get_tree().paused:
			_target_hint.text = "CLICK WINDOW TO LOCK CURSOR"
			_target_hint.modulate = Color(1.0, 0.88, 0.16)
		elif bool(st["targeted_robot"]) and h_ready and not hijacking:
			_target_hint.text = "[Q] NEURAL HIJACK  //  1ST-PERSON CONTROL (4.2s / 8 CELLS)"
			_target_hint.modulate = Color(1.0, 0.24, 0.20)
		else:
			var tgt := String(st["targeted_prop"])
			if not tgt.is_empty():
				var tdata := ComboSystem.get_prop(tgt)
				var cur := String(st["prop"])
				var potential := ComboSystem.check_forbidden_combo(cur, tgt) if not cur.is_empty() else {}
				if not potential.is_empty():
					_target_hint.text = "[E] FUSE COMBO: %s   |   [RMB] ZIP" % String(potential["name"])
					_target_hint.modulate = Color(1.0, 0.86, 0.14)
				elif cur.is_empty():
					_target_hint.text = "[RMB / LMB] POSSESS %s" % String(tdata["short"])
					_target_hint.modulate = Color(0.14, 0.95, 1.0)
				else:
					_target_hint.text = "[RMB] ZIP TO %s   |   [E] SNAP" % String(tdata["short"])
					_target_hint.modulate = Color(0.14, 0.95, 1.0)
			else:
				_target_hint.text = ""


func _build_hud() -> void:
	_speed_lines_rect = ColorRect.new()
	_speed_lines_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var sl_mat := ShaderMaterial.new()
	sl_mat.shader = load("res://shaders/speed_lines.gdshader")
	_speed_lines_rect.material = sl_mat
	add_child(_speed_lines_rect)

	_slowmo_vignette = ColorRect.new()
	_slowmo_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slowmo_vignette.color = Color(0.04, 0.65, 0.88, 0.12)
	_slowmo_vignette.visible = false
	add_child(_slowmo_vignette)

	# First-Person Robotic Helmet Visor Overlay during [Q] Neural Hijack!
	_hijack_visor_rect = ColorRect.new()
	_hijack_visor_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var hv_mat := ShaderMaterial.new()
	hv_mat.shader = load("res://shaders/hijack_visor.gdshader")
	_hijack_visor_rect.material = hv_mat
	_hijack_visor_rect.visible = false
	add_child(_hijack_visor_rect)

	_hijack_visor_header = _make_label("NEURAL LINK // B.O.O. UNIT-OS", 14, Color(1.0, 0.42, 0.36), Color(0.03, 0.01, 0.01))
	_hijack_visor_header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_hijack_visor_header.offset_top = 18
	_hijack_visor_header.offset_bottom = 42
	_hijack_visor_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hijack_visor_header.visible = false
	add_child(_hijack_visor_header)

	_impact_flash_rect = ColorRect.new()
	_impact_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_impact_flash_rect.color = Color(1, 1, 1, 0)
	_impact_flash_rect.visible = false
	add_child(_impact_flash_rect)

	_impact_frame_rect = ColorRect.new()
	_impact_frame_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	var if_mat := ShaderMaterial.new()
	if_mat.shader = load("res://shaders/impact_invert.gdshader")
	_impact_frame_rect.material = if_mat
	_impact_frame_rect.visible = false
	add_child(_impact_frame_rect)

	_markers = HudMarkers.new()
	add_child(_markers)

	# 21:9 Cinema Letterbox Bars (slide in ONLY on Finale / Boss Kill-Cam!)
	_cinema_top = ColorRect.new()
	_cinema_top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_cinema_top.offset_bottom = 0.0
	_cinema_top.color = Color(0.01, 0.01, 0.02, 1.0)
	add_child(_cinema_top)

	_cinema_bot = ColorRect.new()
	_cinema_bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_cinema_bot.offset_top = 0.0
	_cinema_bot.color = Color(0.01, 0.01, 0.02, 1.0)
	add_child(_cinema_bot)

	_cinema_tag = _make_label("", 18, Color(0.95, 0.97, 1.0), Color.BLACK)
	_cinema_tag.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_cinema_tag.offset_top = -54
	_cinema_tag.offset_bottom = -18
	_cinema_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_cinema_tag.visible = false
	add_child(_cinema_tag)

	# TOP-LEFT MINIMALIST TELEMETRY (Control / Ghostrunner style — ZERO emojis!)
	var tl := VBoxContainer.new()
	tl.position = Vector2(24, 20)
	tl.add_theme_constant_override("separation", 2)
	add_child(tl)

	_sector_label = _make_label("SECTOR 01  //  OFFICE ATRIUM", 13, Color(0.14, 0.94, 1.0), Color(0.03, 0.04, 0.06))
	_timer_label = _make_label("0.00s", 26, Color(0.98, 0.98, 1.0), Color(0.03, 0.04, 0.06))
	_enemies_label = _make_label("HUMANITY 0/5   //   UNITS 7", 14, Color(0.80, 0.86, 0.94), Color(0.03, 0.04, 0.06))
	tl.add_child(_sector_label)
	tl.add_child(_timer_label)
	tl.add_child(_enemies_label)

	# TOP-CENTER BOSS BAR
	_boss_box = VBoxContainer.new()
	_boss_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_boss_box.offset_left = -250
	_boss_box.offset_right = 250
	_boss_box.offset_top = 20
	_boss_box.visible = false
	add_child(_boss_box)

	_boss_name_lbl = _make_label("MINI-BOSS", 15, Color(1.0, 0.48, 0.12), Color(0.03, 0.04, 0.06))
	_boss_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_boss_hp_bar = ProgressBar.new()
	_boss_hp_bar.custom_minimum_size = Vector2(500, 14)
	_boss_hp_bar.show_percentage = false
	_boss_box.add_child(_boss_name_lbl)
	_boss_box.add_child(_boss_hp_bar)

	# TOP-RIGHT INSURANCE & RANK
	var tr := VBoxContainer.new()
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.offset_left = -280
	tr.offset_top = 20
	tr.offset_right = -24
	tr.add_theme_constant_override("separation", 2)
	add_child(tr)

	_damage_label = _make_label("$0", 26, Color(1.0, 0.86, 0.14), Color(0.03, 0.04, 0.06))
	_damage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rank_label = _make_label("RANK D", 20, Color(0.14, 0.94, 1.0), Color(0.03, 0.04, 0.06))
	_rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_combo_label = _make_label("", 18, Color(1.0, 0.44, 0.12), Color(0.03, 0.04, 0.06))
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_overload_bar = ProgressBar.new()
	_overload_bar.custom_minimum_size = Vector2(180, 7)
	_overload_bar.max_value = 100.0
	_overload_bar.show_percentage = false
	tr.add_child(_damage_label)
	tr.add_child(_rank_label)
	tr.add_child(_combo_label)
	tr.add_child(_overload_bar)

	# CENTER ULTRA-CLEAN CROSSHAIR
	_crosshair = Control.new()
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	add_child(_crosshair)

	var dot := ColorRect.new()
	dot.color = Color(0.95, 0.98, 1.0)
	dot.size = Vector2(5, 5)
	dot.position = Vector2(-2.5, -2.5)
	_crosshair.add_child(dot)

	_slowmo_bar = ProgressBar.new()
	_slowmo_bar.size = Vector2(68, 4)
	_slowmo_bar.position = Vector2(-34, 14)
	_slowmo_bar.max_value = 100.0
	_slowmo_bar.value = 100.0
	_slowmo_bar.show_percentage = false
	_crosshair.add_child(_slowmo_bar)

	_flight_bar = ProgressBar.new()
	_flight_bar.size = Vector2(68, 4)
	_flight_bar.position = Vector2(-34, 21)
	_flight_bar.max_value = 100.0
	_flight_bar.value = 100.0
	_flight_bar.modulate = Color(0.24, 1.0, 0.72)
	_flight_bar.show_percentage = false
	_crosshair.add_child(_flight_bar)

	_hijack_bar = ProgressBar.new()
	_hijack_bar.size = Vector2(120, 6)
	_hijack_bar.position = Vector2(-60, -28)
	_hijack_bar.max_value = 100.0
	_hijack_bar.modulate = Color(1.0, 0.22, 0.18)
	_hijack_bar.show_percentage = false
	_hijack_bar.visible = false
	_crosshair.add_child(_hijack_bar)

	_target_hint = _make_label("", 15, Color(0.14, 0.95, 1.0), Color(0.03, 0.04, 0.06))
	_target_hint.set_anchors_preset(Control.PRESET_CENTER)
	_target_hint.offset_left = -280
	_target_hint.offset_right = 280
	_target_hint.offset_top = 34
	_target_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_target_hint)

	_combo_banner = _make_label("", 22, Color(1.0, 0.86, 0.14), Color(0.03, 0.04, 0.06))
	_combo_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_combo_banner.offset_left = -420
	_combo_banner.offset_right = 420
	_combo_banner.offset_top = 74
	_combo_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_banner.visible = false
	add_child(_combo_banner)

	# BOTTOM-LEFT SUPERPOWER WIDGET ([Q] NEURAL HIJACK)
	var bl := VBoxContainer.new()
	bl.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bl.offset_left = 24
	bl.offset_top = -64
	bl.offset_right = 310
	bl.offset_bottom = -18
	bl.add_theme_constant_override("separation", 4)
	add_child(bl)

	_power_label = _make_label("[Q] NEURAL HIJACK  //  READY", 14, Color(1.0, 0.30, 0.26), Color(0.03, 0.04, 0.06))
	_power_bar = ProgressBar.new()
	_power_bar.custom_minimum_size = Vector2(220, 8)
	_power_bar.max_value = 100.0
	_power_bar.value = 100.0
	_power_bar.modulate = Color(1.0, 0.24, 0.20)
	_power_bar.show_percentage = false
	bl.add_child(_power_label)
	bl.add_child(_power_bar)

	# BOTTOM SLEEK VESSEL STATUS (minimal, zero control spam!)
	var bot := VBoxContainer.new()
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.offset_top = -72
	bot.offset_bottom = -16
	bot.add_theme_constant_override("separation", 2)
	add_child(bot)

	_vessel_label = _make_label("SPECTRAL FORM", 20, Color(0.14, 0.94, 1.0), Color(0.03, 0.04, 0.06))
	_vessel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_action_label = _make_label("", 13, Color(0.78, 0.84, 0.92), Color(0.03, 0.04, 0.06))
	_action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bot.add_child(_vessel_label)
	bot.add_child(_action_label)

	_death_overlay = ColorRect.new()
	_death_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_overlay.color = Color(0.82, 0.06, 0.10, 0.48)
	_death_overlay.visible = false
	add_child(_death_overlay)

	_death_label = _make_label("TERMINATED  //  RESTARTING", 34, Color(1.0, 1.0, 1.0), Color(0.03, 0.04, 0.06))
	_death_label.set_anchors_preset(Control.PRESET_CENTER)
	_death_label.offset_left = -360
	_death_label.offset_right = 360
	_death_label.offset_top = -24
	_death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_overlay.add_child(_death_label)

	_set_mouse_ignore_recursive(self)
	_build_invoice_panel()


func _set_mouse_ignore_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_mouse_ignore_recursive(child)


func _build_invoice_panel() -> void:
	_invoice_panel = PanelContainer.new()
	_invoice_panel.set_anchors_preset(Control.PRESET_CENTER)
	_invoice_panel.offset_left = -390
	_invoice_panel.offset_right = 390
	_invoice_panel.offset_top = -285
	_invoice_panel.offset_bottom = 285
	_invoice_panel.visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.10, 0.96)
	sb.border_color = Color(1.0, 0.84, 0.14)
	sb.border_width_top = 4
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(24)
	_invoice_panel.add_theme_stylebox_override("panel", sb)
	add_child(_invoice_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	_invoice_panel.add_child(vbox)

	var header := _make_label("B.O.O. INSURANCE CLAIM  //  CCTV INCIDENT REPORT", 20, Color(1.0, 0.86, 0.14), Color.BLACK)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(header)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 20)
	vbox.add_child(hbox)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(left_col)

	_invoice_rank = _make_label("RANK S++", 40, Color(0.14, 0.96, 1.0), Color.BLACK)
	_invoice_stats = _make_label("", 16, Color(0.92, 0.95, 0.98), Color.BLACK)
	left_col.add_child(_invoice_rank)
	left_col.add_child(_invoice_stats)

	var photo_frame := VBoxContainer.new()
	hbox.add_child(photo_frame)
	var cctv_lbl := _make_label("CCTV FRAME CAPTURE", 12, Color(1.0, 0.32, 0.22), Color.BLACK)
	_invoice_kill_photo = TextureRect.new()
	_invoice_kill_photo.custom_minimum_size = Vector2(320, 180)
	_invoice_kill_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_invoice_kill_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo_frame.add_child(cctv_lbl)
	photo_frame.add_child(_invoice_kill_photo)

	_invoice_best_kill = _make_label("", 15, Color(1.0, 0.86, 0.18), Color.BLACK)
	_invoice_best_kill.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_invoice_combos = _make_label("", 14, Color(0.55, 0.94, 1.0), Color.BLACK)
	_invoice_combos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_invoice_best_kill)
	vbox.add_child(_invoice_combos)

	var inv_btns := HBoxContainer.new()
	inv_btns.add_theme_constant_override("separation", 12)
	vbox.add_child(inv_btns)

	var menu_btn := Button.new()
	menu_btn.text = "MAIN MENU"
	menu_btn.custom_minimum_size = Vector2(160, 44)
	menu_btn.pressed.connect(func(): emit_signal("main_menu_requested"))
	inv_btns.add_child(menu_btn)

	var btn := Button.new()
	btn.text = "[R] NEW TOWER RUN"
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 44)
	btn.pressed.connect(func(): emit_signal("restart_requested"))
	inv_btns.add_child(btn)


func _make_label(txt: String, size: int, color: Color, outline_col: Color) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", outline_col)
	lbl.add_theme_constant_override("outline_size", 4)
	return lbl


func _refresh_stats() -> void:
	_sector_label.text = "SECTOR 01  //  NIGHT OFFICE" if GameManager.current_sector == 1 else "SECTOR 02  //  NEON KITCHEN"
	var hum := GameManager.unlocked_soul_parts.size()
	_enemies_label.text = "HUMANITY %d/5   //   UNITS %d/%d" % [hum, GameManager.enemies_remaining, GameManager.enemies_total]
	_damage_label.text = "$%d" % GameManager.insurance_damage
	_rank_label.text = "RANK %s" % GameManager.get_style_rank()
	_combo_label.text = "COMBO x%d" % GameManager.combo_count if GameManager.combo_count > 1 else ""
	_overload_bar.value = GameManager.overload_charge


func _on_boss_status_changed(bname: String, hp: int, max_hp: int) -> void:
	if max_hp <= 0 or hp <= 0:
		_boss_box.visible = false
		return
	_boss_box.visible = true
	_boss_name_lbl.text = "%s  [%d / %d]" % [bname, hp, max_hp]
	_boss_hp_bar.max_value = float(max_hp)
	_boss_hp_bar.value = float(hp)


func _on_vault_claimed(_pid: String, pname: String, desc: String) -> void:
	if GameManager.current_sector == 1:
		_combo_banner.text = "%s ACQUIRED  //  ELEVATOR DOORS OPEN" % pname
		_combo_banner.visible = true
		_banner_timer = 5.0


func _on_player_state_changed(st: Dictionary) -> void:
	var p := String(st["prop"])
	var f := String(st["fused"])
	var cname := String(st["combo_name"])

	if bool(st["is_hijacking"]):
		_vessel_label.text = "HIJACKED ROBOT  //  %.1fs" % float(st["hijack_timer"])
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.24, 0.20))
		_action_label.text = "[LMB] HOLD: RAPID PLASMA FIRE   |   [Q / F] SELF-DESTRUCT EJECT"
	elif bool(st["is_overload"]):
		_vessel_label.text = "POLTER-OVERLOAD"
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.52, 0.10))
		_action_label.text = "UNSTOPPABLE DEMOLITION"
	elif p.is_empty():
		_vessel_label.text = "SPECTRAL FORM  [1-HIT]"
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.30, 0.24))
		_action_label.text = "[RMB] POSSESS PROP   |   [Q] HIJACK ROBOT   |   HOLD [SPACE] FLIGHT"
	else:
		var pdata := ComboSystem.get_prop(p)
		var dur := int(st.get("durability", 1))
		var max_dur := maxi(1, int(st.get("max_durability", 1)))
		var pips := "  [" + "#".repeat(clampi(dur, 0, max_dur)) + ".".repeat(clampi(max_dur - dur, 0, max_dur)) + "]"
		if not cname.is_empty():
			_vessel_label.text = "%s  //  %s + %s%s" % [cname, String(pdata["short"]), String(ComboSystem.get_prop(f)["short"]), pips]
			_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.14))
			_action_label.text = String(st["combo_desc"])
		elif not f.is_empty():
			_vessel_label.text = "%s + %s%s" % [String(pdata["short"]), String(ComboSystem.get_prop(f)["short"]), pips]
			_vessel_label.add_theme_color_override("font_color", Color(0.14, 0.94, 1.0))
			_action_label.text = String(pdata["action"])
		else:
			_vessel_label.text = String(pdata["name"]).to_upper() + pips
			_vessel_label.add_theme_color_override("font_color", pdata["color"])
			_action_label.text = String(pdata["action"]) + "   |   [E] FUSE   |   [F] THROW"


func _on_combo_discovered(_cid: String, cname: String) -> void:
	_combo_banner.text = "FORBIDDEN COMBO UNLOCKED  //  %s" % cname
	_combo_banner.visible = true
	_banner_timer = 3.0


func _on_player_died(reason: String) -> void:
	_death_label.text = "%s  //  RESTARTING" % reason.to_upper()
	_death_overlay.visible = true


func _on_floor_cleared(summary: Dictionary) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_boss_box.visible = false
	_invoice_panel.visible = true
	_invoice_rank.text = "RANK %s  //  HUMANITY %d/5" % [String(summary["rank"]), int(summary.get("humanity_count", 2))]
	var pb_t := "  [NEW PB!]" if bool(summary.get("is_new_time_pb", false)) else ""
	var pb_d := "  [NEW RECORD!]" if bool(summary.get("is_new_dmg_pb", false)) else ""
	_invoice_stats.text = "Reclaimed: %s\nTotal Time: %.2f s%s\nTotal Property Damage: $%d%s\nRobots Neutralized: %d\nMax Combo: x%d   |   Deaths: %d" % [
		String(summary.get("soul_part_name", "LEGS")),
		float(summary["time"]),
		pb_t,
		int(summary["damage"]),
		pb_d,
		int(summary.get("enemies_killed", 0)),
		int(summary["max_combo"]),
		int(summary["deaths"]),
	]
	_invoice_best_kill.text = "%s\nTOP INCIDENT: %s" % [String(summary.get("soul_ability", "")), String(summary["best_kill"])]
	var combos: Array = summary["combos_found"]
	if combos.is_empty():
		_invoice_combos.text = "TIP: Fuse props with [E] to trigger 10 secret Forbidden Combos."
	else:
		_invoice_combos.text = "Discovered Combos (%d/10): %s" % [combos.size(), ", ".join(combos)]
	var snap: Texture2D = summary["snapshot"]
	if snap != null:
		_invoice_kill_photo.texture = snap
