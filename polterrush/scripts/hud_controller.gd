class_name HudController
extends CanvasLayer

signal restart_requested
signal main_menu_requested

var _player: PlayerController = null

var _speed_lines_rect: ColorRect
var _slowmo_vignette: ColorRect
var _impact_flash_rect: ColorRect
var _impact_alpha: float = 0.0
var _markers: HudMarkers
var _timer_label: Label
var _enemies_label: Label
var _cam_label: Label
var _damage_label: Label
var _rank_label: Label
var _combo_label: Label
var _overload_bar: ProgressBar

var _crosshair: Control
var _target_hint: Label
var _slowmo_bar: ProgressBar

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
	GameManager.player_died.connect(_on_player_died)
	GameManager.floor_cleared.connect(_on_floor_cleared)
	_refresh_stats()


func bind_player(p: PlayerController) -> void:
	_player = p
	_player.state_changed.connect(_on_player_state_changed)
	_player.impact_flash.connect(_on_impact_flash)
	_on_player_state_changed(_player.get_hud_state())


func _on_impact_flash(col: Color) -> void:
	_impact_alpha = 0.38
	_impact_flash_rect.color = Color(col.r, col.g, col.b, _impact_alpha)
	_impact_flash_rect.visible = true


func _process(delta: float) -> void:
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)

	if GameManager.is_running:
		_timer_label.text = "ČAS: %.2fs" % GameManager.floor_time

	if _banner_timer > 0.0:
		_banner_timer -= unscaled_delta
		_combo_banner.visible = _banner_timer > 0.0

	if _impact_alpha > 0.0:
		_impact_alpha = maxf(0.0, _impact_alpha - unscaled_delta * 2.6)
		_impact_flash_rect.color.a = _impact_alpha
		_impact_flash_rect.visible = _impact_alpha > 0.01

	if _player != null and is_instance_valid(_player):
		_markers.update_markers(_player.get_screen_markers(), unscaled_delta)
		var st := _player.get_hud_state()
		var speed_mat := _speed_lines_rect.material as ShaderMaterial
		if speed_mat != null:
			var intensity := 0.95 if bool(st["is_overload"]) else _player.get_speed_ratio()
			speed_mat.set_shader_parameter("intensity", intensity)
		_slowmo_vignette.visible = bool(st["is_slowmo"])
		_slowmo_bar.value = float(st["slowmo_ratio"]) * 100.0

		var tgt := String(st["targeted_prop"])
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not GameManager.is_floor_complete:
			_target_hint.text = "🖱️ KLIKNI DO OKNA PRE OVLÁDANIE MYŠOU"
			_target_hint.modulate = Color(1.0, 0.92, 0.15)
		elif not tgt.is_empty():
			var tdata := ComboSystem.get_prop(tgt)
			var cur := String(st["prop"])
			var potential := ComboSystem.check_forbidden_combo(cur, tgt) if not cur.is_empty() else {}
			if not potential.is_empty():
				_target_hint.text = "[E] ⚡ ZAKÁZANÉ KOMBO: %s!  |  [RMB] PRESKOČ" % String(potential["name"])
				_target_hint.modulate = Color(1.0, 0.85, 0.1)
			elif cur.is_empty():
				_target_hint.text = "[LMB / RMB / E] POSADNI → %s" % String(tdata["short"])
				_target_hint.modulate = Color(0.15, 0.96, 1.0)
			else:
				_target_hint.text = "[RMB] HOĎ & PRESKOČ → %s  |  [E] PRILEP" % String(tdata["short"])
				_target_hint.modulate = Color(0.15, 0.96, 1.0)
		else:
			_target_hint.text = ""


func _build_hud() -> void:
	# Speed lines full-screen shader
	_speed_lines_rect = ColorRect.new()
	_speed_lines_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_speed_lines_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sl_mat := ShaderMaterial.new()
	sl_mat.shader = load("res://shaders/speed_lines.gdshader")
	_speed_lines_rect.material = sl_mat
	add_child(_speed_lines_rect)

	# Slow-Mo cyan tint overlay
	_slowmo_vignette = ColorRect.new()
	_slowmo_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slowmo_vignette.color = Color(0.05, 0.72, 0.95, 0.16)
	_slowmo_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slowmo_vignette.visible = false
	add_child(_slowmo_vignette)

	# 1-frame Impact Flash overlay
	_impact_flash_rect = ColorRect.new()
	_impact_flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_impact_flash_rect.color = Color(1, 1, 1, 0)
	_impact_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_impact_flash_rect.visible = false
	add_child(_impact_flash_rect)

	# 2D Screen-space Prop Lock-On Diamonds & Red Agency Enemy Threat Markers
	_markers = HudMarkers.new()
	add_child(_markers)

	# TOP-LEFT PANEL
	var tl := VBoxContainer.new()
	tl.position = Vector2(22, 18)
	add_child(tl)

	_timer_label = _make_label("ČAS: 0.00s", 24, Color(0.1, 0.12, 0.16), Color(1, 1, 1))
	_enemies_label = _make_label("CIEĽ: ROZBI VITRÍNU DUŠE (3. PODLAŽIE) | LOVCI: 7", 18, Color(1.0, 0.88, 0.14), Color(0.05, 0.05, 0.08))
	_cam_label = _make_label("[V] 1ST PERSON", 15, Color(0.15, 0.95, 1.0), Color(0.05, 0.05, 0.08))
	tl.add_child(_timer_label)
	tl.add_child(_enemies_label)
	tl.add_child(_cam_label)

	# TOP-RIGHT PANEL (Insurance Damage + Style Rank + Overload)
	var tr := VBoxContainer.new()
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.offset_left = -320
	tr.offset_top = 18
	tr.offset_right = -22
	tr.alignment = BoxContainer.ALIGNMENT_END
	add_child(tr)

	_damage_label = _make_label("ŠKODA: $0", 28, Color(1.0, 0.88, 0.1), Color(0.05, 0.05, 0.08))
	_damage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rank_label = _make_label("RANK: D", 34, Color(0.15, 0.95, 1.0), Color(0.05, 0.05, 0.08))
	_rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_combo_label = _make_label("", 22, Color(1.0, 0.45, 0.1), Color(0.05, 0.05, 0.08))
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var ov_lbl := _make_label("POLTER-OVERLOAD", 13, Color(0.15, 0.95, 1.0), Color(0.05, 0.05, 0.08))
	ov_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_overload_bar = ProgressBar.new()
	_overload_bar.custom_minimum_size = Vector2(220, 14)
	_overload_bar.max_value = 100.0
	_overload_bar.show_percentage = false

	tr.add_child(_damage_label)
	tr.add_child(_rank_label)
	tr.add_child(_combo_label)
	tr.add_child(ov_lbl)
	tr.add_child(_overload_bar)

	# CENTER CROSSHAIR & TARGET PROMPT
	_crosshair = Control.new()
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_crosshair)

	var dot := ColorRect.new()
	dot.color = Color(0.12, 0.96, 1.0)
	dot.size = Vector2(8, 8)
	dot.position = Vector2(-4, -4)
	_crosshair.add_child(dot)

	_slowmo_bar = ProgressBar.new()
	_slowmo_bar.size = Vector2(76, 6)
	_slowmo_bar.position = Vector2(-38, 16)
	_slowmo_bar.max_value = 100.0
	_slowmo_bar.value = 100.0
	_slowmo_bar.show_percentage = false
	_crosshair.add_child(_slowmo_bar)

	_target_hint = _make_label("", 18, Color(0.15, 0.96, 1.0), Color(0.04, 0.04, 0.06))
	_target_hint.set_anchors_preset(Control.PRESET_CENTER)
	_target_hint.offset_left = -280
	_target_hint.offset_right = 280
	_target_hint.offset_top = 34
	_target_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_target_hint)

	# TOP-CENTER COMBO DISCOVERY BANNER
	_combo_banner = _make_label("", 28, Color(1.0, 0.85, 0.1), Color(0.04, 0.04, 0.06))
	_combo_banner.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_combo_banner.offset_left = -360
	_combo_banner.offset_right = 360
	_combo_banner.offset_top = 82
	_combo_banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_combo_banner.visible = false
	add_child(_combo_banner)

	# BOTTOM STATUS BAR
	var bot := VBoxContainer.new()
	bot.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot.offset_top = -104
	bot.offset_bottom = -14
	bot.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(bot)

	_vessel_label = _make_label("HOLÝ DUCH (1-HIT!)", 24, Color(0.15, 0.96, 1.0), Color(0.04, 0.04, 0.06))
	_vessel_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_action_label = _make_label("LMB: Posadni / Dash", 17, Color(1.0, 1.0, 1.0), Color(0.04, 0.04, 0.06))
	_action_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var controls := _make_label("WASD Pohyb • Space Skok • LMB Akcia • RMB (Drž) Slow-Mo Preskok • E Prilep Kombo • F Hoď Predmet • V Kamera • R Reštart", 14, Color(0.92, 0.94, 0.98), Color(0.04, 0.04, 0.06))
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bot.add_child(_vessel_label)
	bot.add_child(_action_label)
	bot.add_child(controls)

	# DEATH FLASH OVERLAY (0.25s instant restart!)
	_death_overlay = ColorRect.new()
	_death_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_death_overlay.color = Color(0.88, 0.08, 0.12, 0.55)
	_death_overlay.visible = false
	add_child(_death_overlay)

	_death_label = _make_label("ZÁSAH HOLÉHO DUCHA! REŠTARTUJEM...", 38, Color(1.0, 1.0, 1.0), Color(0.05, 0.05, 0.08))
	_death_label.set_anchors_preset(Control.PRESET_CENTER)
	_death_label.offset_left = -380
	_death_label.offset_right = 380
	_death_label.offset_top = -30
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
	_invoice_panel.offset_left = -370
	_invoice_panel.offset_right = 370
	_invoice_panel.offset_top = -285
	_invoice_panel.offset_bottom = 285
	_invoice_panel.visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.08, 0.09, 0.12, 0.95)
	sb.border_color = Color(1.0, 0.85, 0.1)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(22)
	_invoice_panel.add_theme_stylebox_override("panel", sb)
	add_child(_invoice_panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	_invoice_panel.add_child(vbox)

	var header := _make_label("📄 FAKTÚRA Z POISŤOVNE & CCTV ZÁZNAM — POLTERRUSH", 22, Color(1.0, 0.86, 0.12), Color.BLACK)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(header)

	var hbox := HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 18)
	vbox.add_child(hbox)

	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(left_col)

	_invoice_rank = _make_label("RANK: S++", 44, Color(0.15, 0.96, 1.0), Color.BLACK)
	_invoice_stats = _make_label("", 18, Color(0.95, 0.96, 0.98), Color.BLACK)
	left_col.add_child(_invoice_rank)
	left_col.add_child(_invoice_stats)

	var photo_frame := VBoxContainer.new()
	hbox.add_child(photo_frame)
	var cctv_lbl := _make_label("📷 CCTV KILL-CAM ZÁBER:", 14, Color(1.0, 0.35, 0.25), Color.BLACK)
	_invoice_kill_photo = TextureRect.new()
	_invoice_kill_photo.custom_minimum_size = Vector2(320, 180)
	_invoice_kill_photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_invoice_kill_photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo_frame.add_child(cctv_lbl)
	photo_frame.add_child(_invoice_kill_photo)

	_invoice_best_kill = _make_label("", 16, Color(1.0, 0.85, 0.2), Color.BLACK)
	_invoice_best_kill.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_invoice_combos = _make_label("", 15, Color(0.55, 0.95, 1.0), Color.BLACK)
	_invoice_combos.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_invoice_best_kill)
	vbox.add_child(_invoice_combos)

	var inv_btns := HBoxContainer.new()
	inv_btns.add_theme_constant_override("separation", 12)
	vbox.add_child(inv_btns)

	var menu_btn := Button.new()
	menu_btn.text = "🏠 HLAVNÉ MENU"
	menu_btn.custom_minimum_size = Vector2(180, 48)
	menu_btn.pressed.connect(func(): emit_signal("main_menu_requested"))
	inv_btns.add_child(menu_btn)

	var btn := Button.new()
	btn.text = "⚡ [R] HRAŤ ZNOVA — PREKONAJ ČAS & ŠKODU!"
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 48)
	btn.pressed.connect(func(): emit_signal("restart_requested"))
	inv_btns.add_child(btn)


func _make_label(txt: String, size: int, color: Color, outline_col: Color) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", outline_col)
	lbl.add_theme_constant_override("outline_size", 5)
	return lbl


func _refresh_stats() -> void:
	var hum := GameManager.unlocked_soul_parts.size()
	_enemies_label.text = "✋ ĽUDSKOSŤ: %d/5  •  LOVCI B.O.O.: %d / %d" % [hum, GameManager.enemies_remaining, GameManager.enemies_total]
	_damage_label.text = "ŠKODA: $%d" % GameManager.insurance_damage
	_rank_label.text = "RANK: %s" % GameManager.get_style_rank()
	_combo_label.text = "COMBO x%d!" % GameManager.combo_count if GameManager.combo_count > 1 else ""
	_overload_bar.value = GameManager.overload_charge


func _on_player_state_changed(st: Dictionary) -> void:
	_cam_label.text = "[V] %s" % String(st["camera_mode"])
	var p := String(st["prop"])
	var f := String(st["fused"])
	var cname := String(st["combo_name"])

	if bool(st["is_overload"]):
		_vessel_label.text = "🔥 POLTER-OVERLOAD — KATAMARI GOLEM! 🔥"
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.55, 0.1))
		_action_label.text = "ROZBI VŠETKO V CESTE!"
	elif p.is_empty():
		_vessel_label.text = "👻 HOLÝ DUCH (1-HIT! RÝCHLO POSADNI PREDMET!)"
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.28, 0.22))
		_action_label.text = "LMB / RMB: Posadni predmet alebo Phase-Dash"
	else:
		var pdata := ComboSystem.get_prop(p)
		if not cname.is_empty():
			_vessel_label.text = "⚡ %s + %s → %s!" % [String(pdata["short"]), String(ComboSystem.get_prop(f)["short"]), cname]
			_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.1))
			_action_label.text = String(st["combo_desc"])
		elif not f.is_empty():
			_vessel_label.text = "%s + %s (FÚZIA)" % [String(pdata["short"]), String(ComboSystem.get_prop(f)["short"])]
			_vessel_label.add_theme_color_override("font_color", Color(0.15, 0.96, 1.0))
			_action_label.text = String(pdata["action"])
		else:
			_vessel_label.text = String(pdata["name"]).to_upper()
			_vessel_label.add_theme_color_override("font_color", pdata["color"])
			_action_label.text = String(pdata["action"]) + "  |  [E] Prilep 2. predmet"


func _on_combo_discovered(_cid: String, cname: String) -> void:
	_combo_banner.text = "⚡ NOVÉ ZAKÁZANÉ KOMBO OBJAVENÉ: %s!" % cname
	_combo_banner.visible = true
	_banner_timer = 3.2


func _on_player_died(reason: String) -> void:
	_death_label.text = "%s — REŠTART..." % reason.to_upper()
	_death_overlay.visible = true


func _on_floor_cleared(summary: Dictionary) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_invoice_panel.visible = true
	_invoice_rank.text = "RANK: %s  (%d/5 ČLOVEKA)" % [String(summary["rank"]), int(summary.get("humanity_count", 1))]
	_invoice_stats.text = "✋ Získané: %s\nČas sektora: %.2f s\nCelková škoda: $%d\nZlikvidovaní lovci: %d / %d\nMax kombo: x%d | Smrti: %d" % [
		String(summary.get("soul_part_name", "RUKA")),
		float(summary["time"]),
		int(summary["damage"]),
		int(summary.get("enemies_killed", 0)),
		int(summary.get("enemies_total", 7)),
		int(summary["max_combo"]),
		int(summary["deaths"]),
	]
	_invoice_best_kill.text = "⚡ %s\n🏆 NAJABSURDNEJŠÍ KILL: %s" % [String(summary.get("soul_ability", "")), String(summary["best_kill"])]
	var combos: Array = summary["combos_found"]
	if combos.is_empty():
		_invoice_combos.text = "💡 TIP: Skús prilepiť [E] Stoličku+Hasičák, Mikrovlnku+Kov alebo Hriankovač+Vodu!"
	else:
		_invoice_combos.text = "⚡ Objavované Zakázané kombá (%d/3 v M1): %s" % [combos.size(), ", ".join(combos)]
	var snap: Texture2D = summary["snapshot"]
	if snap != null:
		_invoice_kill_photo.texture = snap
