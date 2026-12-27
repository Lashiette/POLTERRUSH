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
var _minimap: HudMinimap

var _cinema_top: ColorRect
var _cinema_bot: ColorRect
var _cinema_tag: Label
var _cinema_active: bool = false

var _timer_label: Label
var _sector_label: Label
var _mutator_label: Label
var _enemies_label: Label
var _damage_label: Label
var _rank_label: Label
var _combo_label: Label
var _overload_bar: ProgressBar

var _boss_box: VBoxContainer
var _boss_name_lbl: Label
var _boss_hp_bar: ProgressBar

# Interactive 3-Step First-Run Onboarding Banner
var _onboard_panel: PanelContainer
var _onboard_label: Label

# Pulsing Top "COMBO ARMED" Live Explainer Banner + Crosshair Combo Callout!
var _armed_combo_panel: PanelContainer
var _armed_combo_title: Label
var _armed_combo_hint: Label
var _crosshair_combo_lbl: Label
var _crosshair_brackets: Array[ColorRect] = []
var _hud_pulse_t: float = 0.0

var _crosshair: Control
var _target_hint: Label
var _slowmo_fill: ColorRect
var _flight_fill: ColorRect
var _hijack_track: ColorRect
var _hijack_fill: ColorRect
var _fuse_track: ColorRect
var _fuse_fill: ColorRect

# In-Game Black Market Shop Overlay ([B] at Lobby Terminal!)
var _ingame_shop_panel: PanelContainer
var _shop_bank_lbl: Label
var _shop_perks_box: HBoxContainer
var _shop_powers_box: VBoxContainer
var _shop_skins_box: HBoxContainer
var is_shop_open: bool = false

# Clean 4-Slot Tactical Action Dock ([LMB] | [E] COMBO | [Q] HIJACK | [X] ULTIMATE)
var _dock_container: VBoxContainer
var _vessel_label: Label
var _air_slam_pill: Label
var _lmb_card: PanelContainer
var _lmb_title: Label
var _lmb_sub: Label
var _e_card: PanelContainer
var _e_title: Label
var _e_sub: Label
var _q_card: PanelContainer
var _q_title: Label
var _q_sub: Label
var _q_bar: ProgressBar
var _x_card: PanelContainer
var _x_title: Label
var _x_sub: Label
var _x_bar: ProgressBar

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
	_impact_alpha = 0.28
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
	_dock_container.visible = not active
	if _minimap != null:
		_minimap.visible = not active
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
		if _minimap != null and _minimap.visible:
			_minimap.update_radar(_player.get_minimap_data(), unscaled_delta)
		var st := _player.get_hud_state()
		var speed_mat := _speed_lines_rect.material as ShaderMaterial
		if speed_mat != null:
			var intensity := 0.72 if bool(st["is_overload"]) else (_player.get_speed_ratio() * 0.78)
			speed_mat.set_shader_parameter("intensity", 0.0 if _cinema_active else intensity)
		_slowmo_vignette.visible = bool(st["is_slowmo"]) and not _cinema_active
		_slowmo_fill.size.x = 68.0 * clampf(float(st["slowmo_ratio"]), 0.0, 1.0)
		_flight_fill.size.x = 68.0 * clampf(float(st["flight_ratio"]), 0.0, 1.0)
		var f_chg := bool(st.get("fuse_charging", false))
		_fuse_track.visible = f_chg
		if f_chg:
			_fuse_fill.size.x = 110.0 * clampf(float(st.get("fuse_ratio", 0.0)), 0.0, 1.0)

		# Live 3-Slot Action Dock Refresh (zero confusion about what LMB / E / Q / C do!)
		_refresh_action_dock(st)
		_hud_pulse_t += unscaled_delta
		_refresh_armed_combo_callout(st)

		var hijacking := bool(st["is_hijacking"])
		var h_ammo := int(st.get("hijack_ammo", 0))
		var h_max_ammo := int(st.get("hijack_max_ammo", 8))
		var h_time := float(st["hijack_timer"])
		_hijack_track.visible = hijacking
		_hijack_visor_rect.visible = hijacking and not _cinema_active
		_hijack_visor_header.visible = hijacking and not _cinema_active
		if hijacking:
			var warn := 1.0 if (h_time <= 1.55 or h_ammo <= 2) else 0.0
			var vmat := _hijack_visor_rect.material as ShaderMaterial
			if vmat != null:
				vmat.set_shader_parameter("warning_pulse", warn)
			_hijack_visor_header.text = "NEURAL LINK // B.O.O. UNIT-OS   |   PLASMA CELLS: %d/%d   |   OVERLOAD: %.1fs" % [h_ammo, h_max_ammo, h_time]
			_hijack_visor_header.modulate = Color(1.0, 0.24, 0.16) if warn > 0.5 else Color(1.0, 0.48, 0.42)
			_hijack_fill.size.x = 120.0 * clampf(float(st["hijack_ratio"]), 0.0, 1.0)

		# Live 3-Step Interactive Onboarding Banner (disappears forever after first combo!)
		var step := int(st.get("onboarding_step", 3))
		_onboard_panel.visible = (step < 3) and (not _cinema_active) and (not GameManager.is_floor_complete)
		if _onboard_panel.visible:
			match step:
				0: _onboard_label.text = "1/3:  Namier na STOLICKU  ->  Drz [RMB] & pusti"
				1: _onboard_label.text = "2/3:  Na ZLATY predmet DRZ [E] (0.35s) pre KOMBO!"
				2: _onboard_label.text = "3/3:  KOMBO NABITE!  Stlac [LMB] a odpal ho!"

		if _cinema_active:
			_target_hint.text = ""
			return

		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED and not GameManager.is_floor_complete and not get_tree().paused:
			_target_hint.text = "CLICK WINDOW TO LOCK CURSOR"
			_target_hint.modulate = Color(1.0, 0.88, 0.16)
		elif bool(st["targeted_robot"]) and bool(st["hijack_ready"]) and not hijacking:
			_target_hint.text = "[Q] NEURAL HIJACK  (4.2s / 8 CELLS)"
			_target_hint.modulate = Color(1.0, 0.24, 0.20)
		else:
			var tgt := String(st["targeted_prop"])
			if not tgt.is_empty():
				var tdata := ComboSystem.get_prop(tgt)
				var cur := String(st["prop"])
				var potential := ComboSystem.check_forbidden_combo(cur, tgt) if (not cur.is_empty() and String(st["combo_name"]).is_empty()) else {}
				if not potential.is_empty():
					_target_hint.text = "[E] FUSE COMBO -> %s!" % String(potential["name"])
					_target_hint.modulate = Color(1.0, 0.86, 0.12)
				elif cur.is_empty():
					_target_hint.text = "[RMB] POSSESS %s [%s] (%s)" % [String(tdata["short"]), String(tdata.get("role", "")), String(tdata["ability_tag"])]
					_target_hint.modulate = GameManager.get_skin_color()
				else:
					_target_hint.text = "[RMB] SWAP %s [%s] (%s)" % [String(tdata["short"]), String(tdata.get("role", "")), String(tdata["ability_tag"])]
					_target_hint.modulate = GameManager.get_skin_color()
			else:
				_target_hint.text = ""


func _refresh_action_dock(st: Dictionary) -> void:
	# 1) LMB Card
	var lmb_col: Color = st.get("lmb_col", Color(0.14, 0.94, 1.0))
	_lmb_title.text = "[LMB]  " + String(st.get("lmb_tag", "ACTION"))
	_lmb_title.add_theme_color_override("font_color", lmb_col)
	_lmb_sub.text = String(st.get("lmb_desc", ""))
	_set_card_border(_lmb_card, lmb_col)

	# 2) [E] Combo Card (Turns BRIGHT GOLD whenever a combo partner is near or combo is armed!)
	var e_gold := bool(st.get("e_gold", false))
	var e_col := Color(1.0, 0.86, 0.12) if e_gold else Color(0.45, 0.56, 0.68)
	_e_title.text = "[E]  " + String(st.get("e_tag", "COMBO"))
	_e_title.add_theme_color_override("font_color", e_col if e_gold else Color(0.86, 0.92, 0.98))
	_e_sub.text = String(st.get("e_desc", ""))
	_set_card_border(_e_card, e_col)

	# 3) [Q] PERMANENT NEURAL HIJACK Card
	var q_col: Color = Color(1.0, 0.24, 0.20)
	var hijacking := bool(st["is_hijacking"])
	var q_ready := bool(st.get("hijack_ready", false))
	var q_cd := float(st.get("hijack_cooldown", 0.0))
	if hijacking:
		_q_title.text = "[Q]  DETONATE (%.1fs)" % float(st["hijack_timer"])
		_q_title.add_theme_color_override("font_color", q_col)
		_q_sub.text = "Self-destruct + eject"
		_q_bar.value = float(st["hijack_ratio"]) * 100.0
		_q_bar.modulate = q_col
		_set_card_border(_q_card, q_col)
	elif q_ready:
		_q_title.text = "[Q]  NEURAL HIJACK"
		_q_title.add_theme_color_override("font_color", q_col)
		_q_sub.text = "Aim at robot -> Control!"
		_q_bar.value = 100.0
		_q_bar.modulate = q_col
		_set_card_border(_q_card, q_col)
	else:
		_q_title.text = "[Q]  NEURAL HIJACK"
		_q_title.add_theme_color_override("font_color", Color(0.62, 0.68, 0.76))
		_q_sub.text = "CHARGING: %.1fs" % q_cd
		_q_bar.value = float(st.get("hijack_charge_ratio", 0.0)) * 100.0
		_q_bar.modulate = Color(1.0, 0.62, 0.14)
		_set_card_border(_q_card, Color(0.32, 0.38, 0.48))

	# 4) [X] DEDICATED BLACK MARKET ULTIMATE Card
	var has_ult := bool(st.get("has_ult", false))
	var x_col: Color = st.get("x_col", Color(0.55, 0.62, 0.72))
	if not has_ult:
		_x_title.text = "[X]  ULTIMATE SLOT"
		_x_title.add_theme_color_override("font_color", Color(0.62, 0.68, 0.78))
		_x_sub.text = "Buy in Black Market [B]"
		_x_bar.value = 0.0
		_x_bar.modulate = Color(0.35, 0.42, 0.52)
		_set_card_border(_x_card, Color(0.30, 0.36, 0.46))
	elif bool(st.get("ult_ready", false)):
		_x_title.text = "[X]  " + String(st.get("x_name", "ULTIMATE"))
		_x_title.add_theme_color_override("font_color", x_col)
		_x_sub.text = "READY  (Press [X]!)"
		_x_bar.value = 100.0
		_x_bar.modulate = x_col
		_set_card_border(_x_card, x_col)
	else:
		_x_title.text = "[X]  " + String(st.get("x_name", "ULTIMATE"))
		_x_title.add_theme_color_override("font_color", Color(0.62, 0.68, 0.76))
		_x_sub.text = "CHARGING: %.1fs" % float(st.get("ult_cooldown", 0.0))
		_x_bar.value = float(st.get("ult_charge_ratio", 0.0)) * 100.0
		_x_bar.modulate = Color(1.0, 0.62, 0.14)
		_set_card_border(_x_card, Color(0.32, 0.38, 0.48))

	# Air Slam contextual indicator (ONLY visible while airborne!)
	_air_slam_pill.visible = bool(st.get("can_air_slam", false))


func _refresh_armed_combo_callout(st: Dictionary) -> void:
	var cname := String(st.get("combo_name", ""))
	var active := (not cname.is_empty()) and (not bool(st.get("is_hijacking", false))) and (not _cinema_active) and (not GameManager.is_floor_complete)
	_armed_combo_panel.visible = active
	_crosshair_combo_lbl.visible = active
	for br in _crosshair_brackets:
		br.visible = active
	if not active:
		return

	var col: Color = st.get("combo_color", Color(1.0, 0.86, 0.14))
	var pulse := 0.55 + 0.45 * sin(_hud_pulse_t * 7.5)
	var pair_s := String(st.get("combo_pair", ""))
	var hint_s := String(st.get("combo_hud_hint", String(st.get("combo_desc", ""))))
	var ret_s := String(st.get("combo_reticle", "[LMB] FIRE COMBO"))

	# Auto-offset cleanly below Boss Health Bar or Onboarding Banner so ZERO HUD elements ever collide!
	var top_y := 72.0 if (_boss_box.visible or _onboard_panel.visible) else 18.0
	_armed_combo_panel.offset_top = top_y
	_armed_combo_panel.offset_bottom = top_y + 62.0

	var sb := _armed_combo_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = col.lerp(Color.WHITE, pulse * 0.42)
		sb.bg_color = Color(0.03, 0.04, 0.08, 0.88).lerp(Color(col.r * 0.18, col.g * 0.18, col.b * 0.18, 0.90), pulse * 0.45)

	_armed_combo_title.text = "COMBO ARMED  //  %s   [%s]" % [cname, pair_s]
	_armed_combo_title.add_theme_color_override("font_color", col.lerp(Color.WHITE, pulse * 0.35))
	_armed_combo_hint.text = hint_s

	_crosshair_combo_lbl.text = ret_s
	_crosshair_combo_lbl.add_theme_color_override("font_color", col.lerp(Color.WHITE, pulse * 0.30))
	var bcol := Color(col.r, col.g, col.b, 0.55 + pulse * 0.40)
	for br in _crosshair_brackets:
		br.color = bcol


func _set_card_border(panel: PanelContainer, col: Color) -> void:
	var sb := panel.get_theme_stylebox("panel") as StyleBoxFlat
	if sb != null:
		sb.border_color = col


func _make_dock_card(border_col: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.06, 0.10, 0.84)
	sb.border_color = border_col
	sb.border_width_top = 3
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(9)
	p.add_theme_stylebox_override("panel", sb)
	return p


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

	# 21:9 Cinema Letterbox Bars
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

	# TOP-LEFT CLEAN TELEMETRY + ACTIVE FLOOR MUTATOR
	var tl := VBoxContainer.new()
	tl.position = Vector2(24, 18)
	tl.add_theme_constant_override("separation", 2)
	add_child(tl)

	_sector_label = _make_label("SECTOR 01  //  NIGHT OFFICE", 13, Color(0.14, 0.94, 1.0), Color(0.03, 0.04, 0.06))
	_timer_label = _make_label("0.00s", 26, Color(0.98, 0.98, 1.0), Color(0.03, 0.04, 0.06))
	_enemies_label = _make_label("HUMANITY 0/5   //   UNITS 7", 13, Color(0.80, 0.86, 0.94), Color(0.03, 0.04, 0.06))
	_mutator_label = _make_label("", 12, Color(1.0, 0.84, 0.14), Color(0.03, 0.04, 0.06))
	tl.add_child(_sector_label)
	tl.add_child(_timer_label)
	tl.add_child(_enemies_label)
	tl.add_child(_mutator_label)

	# TOP-CENTER INTERACTIVE 3-STEP ONBOARDING STRIP
	_onboard_panel = _make_dock_card(Color(1.0, 0.86, 0.14))
	_onboard_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_onboard_panel.offset_left = -330
	_onboard_panel.offset_right = 330
	_onboard_panel.offset_top = 18
	_onboard_panel.offset_bottom = 62
	_onboard_panel.visible = false
	add_child(_onboard_panel)
	_onboard_label = _make_label("", 15, Color(1.0, 0.94, 0.35), Color.BLACK)
	_onboard_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_onboard_panel.add_child(_onboard_label)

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
	_style_bar(_boss_hp_bar, Color(1.0, 0.34, 0.10))
	_boss_box.add_child(_boss_name_lbl)
	_boss_box.add_child(_boss_hp_bar)

	# TOP-CENTER PULSING "COMBO ARMED" LIVE CALLOUT BANNER (Always shows EXACT combo effect!)
	_armed_combo_panel = PanelContainer.new()
	_armed_combo_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_armed_combo_panel.offset_left = -335
	_armed_combo_panel.offset_right = 335
	_armed_combo_panel.offset_top = 18
	_armed_combo_panel.offset_bottom = 80
	_armed_combo_panel.visible = false
	var ac_sb := StyleBoxFlat.new()
	ac_sb.bg_color = Color(0.03, 0.05, 0.10, 0.90)
	ac_sb.border_color = Color(1.0, 0.86, 0.14)
	ac_sb.border_width_top = 3
	ac_sb.border_width_bottom = 2
	ac_sb.border_width_left = 2
	ac_sb.border_width_right = 2
	ac_sb.set_corner_radius_all(5)
	ac_sb.content_margin_left = 14
	ac_sb.content_margin_right = 14
	ac_sb.content_margin_top = 6
	ac_sb.content_margin_bottom = 6
	_armed_combo_panel.add_theme_stylebox_override("panel", ac_sb)
	add_child(_armed_combo_panel)

	var ac_vb := VBoxContainer.new()
	ac_vb.add_theme_constant_override("separation", 2)
	_armed_combo_panel.add_child(ac_vb)
	_armed_combo_title = _make_label("COMBO ARMED", 16, Color(1.0, 0.88, 0.16), Color.BLACK)
	_armed_combo_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_armed_combo_hint = _make_label("", 13, Color(0.95, 0.98, 1.0), Color.BLACK)
	_armed_combo_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ac_vb.add_child(_armed_combo_title)
	ac_vb.add_child(_armed_combo_hint)

	# TOP-RIGHT INSURANCE & RANK
	var tr := VBoxContainer.new()
	tr.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	tr.offset_left = -280
	tr.offset_top = 18
	tr.offset_right = -24
	tr.add_theme_constant_override("separation", 2)
	add_child(tr)

	_damage_label = _make_label("$0", 26, Color(1.0, 0.86, 0.14), Color(0.03, 0.04, 0.06))
	_damage_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_rank_label = _make_label("RANK D", 19, Color(0.14, 0.94, 1.0), Color(0.03, 0.04, 0.06))
	_rank_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_combo_label = _make_label("", 17, Color(1.0, 0.44, 0.12), Color(0.03, 0.04, 0.06))
	_combo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_overload_bar = ProgressBar.new()
	_overload_bar.custom_minimum_size = Vector2(180, 7)
	_overload_bar.max_value = 100.0
	_overload_bar.show_percentage = false
	_style_bar(_overload_bar, Color(0.14, 0.94, 1.0))
	tr.add_child(_damage_label)
	tr.add_child(_rank_label)
	tr.add_child(_combo_label)
	tr.add_child(_overload_bar)

	# RIGHT-SIDE CYBERPUNK COMBO-RADAR MINIMAP (Directly beneath Top-Right Telemetry!)
	_minimap = HudMinimap.new()
	_minimap.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_minimap.offset_left = -214
	_minimap.offset_right = -22
	_minimap.offset_top = 114
	_minimap.offset_bottom = 350
	add_child(_minimap)

	# CENTER ULTRA-CLEAN CROSSHAIR
	_crosshair = Control.new()
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	add_child(_crosshair)

	var dot := ColorRect.new()
	dot.color = Color(0.95, 0.98, 1.0)
	dot.size = Vector2(5, 5)
	dot.position = Vector2(-2.5, -2.5)
	_crosshair.add_child(dot)

	# Glowing outer crosshair corner brackets + live combo callout pill when a Forbidden Combo is ARMED!
	for bspec in [
		{"pos": Vector2(-14, -14), "sz": Vector2(7, 2)}, {"pos": Vector2(-14, -14), "sz": Vector2(2, 7)},
		{"pos": Vector2(7, -14),   "sz": Vector2(7, 2)}, {"pos": Vector2(12, -14),  "sz": Vector2(2, 7)},
		{"pos": Vector2(-14, 12),  "sz": Vector2(7, 2)}, {"pos": Vector2(-14, 7),   "sz": Vector2(2, 7)},
		{"pos": Vector2(7, 12),    "sz": Vector2(7, 2)}, {"pos": Vector2(12, 7),    "sz": Vector2(2, 7)},
	]:
		var br := ColorRect.new()
		br.position = bspec["pos"]
		br.size = bspec["sz"]
		br.color = Color(1.0, 0.86, 0.14, 0.9)
		br.visible = false
		_crosshair.add_child(br)
		_crosshair_brackets.append(br)

	_crosshair_combo_lbl = _make_label("", 13, Color(1.0, 0.88, 0.16), Color(0.02, 0.03, 0.06))
	_crosshair_combo_lbl.position = Vector2(-150, -44)
	_crosshair_combo_lbl.size = Vector2(300, 22)
	_crosshair_combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_crosshair_combo_lbl.visible = false
	_crosshair.add_child(_crosshair_combo_lbl)

	# Razor-thin 4px micro-bars beneath crosshair (never bloated by ProgressBar theme min-height!)
	var sm_bg := ColorRect.new()
	sm_bg.color = Color(0.04, 0.06, 0.11, 0.78)
	sm_bg.size = Vector2(68, 4)
	sm_bg.position = Vector2(-34, 14)
	_crosshair.add_child(sm_bg)
	_slowmo_fill = ColorRect.new()
	_slowmo_fill.color = Color(0.14, 0.94, 1.0, 0.95)
	_slowmo_fill.size = Vector2(68, 4)
	sm_bg.add_child(_slowmo_fill)

	var fl_bg := ColorRect.new()
	fl_bg.color = Color(0.04, 0.06, 0.11, 0.78)
	fl_bg.size = Vector2(68, 4)
	fl_bg.position = Vector2(-34, 21)
	_crosshair.add_child(fl_bg)
	_flight_fill = ColorRect.new()
	_flight_fill.color = Color(0.24, 1.0, 0.72, 0.95)
	_flight_fill.size = Vector2(68, 4)
	fl_bg.add_child(_flight_fill)

	_hijack_track = ColorRect.new()
	_hijack_track.color = Color(0.05, 0.03, 0.04, 0.84)
	_hijack_track.size = Vector2(120, 6)
	_hijack_track.position = Vector2(-60, -26)
	_hijack_track.visible = false
	_crosshair.add_child(_hijack_track)
	_hijack_fill = ColorRect.new()
	_hijack_fill.color = Color(1.0, 0.22, 0.18, 0.96)
	_hijack_fill.size = Vector2(120, 6)
	_hijack_track.add_child(_hijack_fill)

	_fuse_track = ColorRect.new()
	_fuse_track.color = Color(0.05, 0.05, 0.08, 0.84)
	_fuse_track.size = Vector2(110, 6)
	_fuse_track.position = Vector2(-55, -18)
	_fuse_track.visible = false
	_crosshair.add_child(_fuse_track)
	_fuse_fill = ColorRect.new()
	_fuse_fill.color = Color(1.0, 0.86, 0.12, 0.98)
	_fuse_fill.size = Vector2(0, 6)
	_fuse_track.add_child(_fuse_fill)

	_target_hint = _make_label("", 15, Color.WHITE, Color(0.03, 0.04, 0.06))
	_target_hint.set_anchors_preset(Control.PRESET_CENTER)
	_target_hint.offset_left = -300
	_target_hint.offset_right = 300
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

	# === BOTTOM-CENTER CRYSTAL-CLEAR 4-SLOT TACTICAL ACTION DOCK ===
	_dock_container = VBoxContainer.new()
	_dock_container.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_dock_container.offset_left = -480
	_dock_container.offset_right = 480
	_dock_container.offset_top = -126
	_dock_container.offset_bottom = -14
	_dock_container.add_theme_constant_override("separation", 5)
	add_child(_dock_container)

	var top_pill := PanelContainer.new()
	top_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var psb := StyleBoxFlat.new()
	psb.bg_color = Color(0.03, 0.05, 0.09, 0.78)
	psb.border_color = Color(0.18, 0.28, 0.42, 0.75)
	psb.set_border_width_all(1)
	psb.set_corner_radius_all(4)
	psb.content_margin_left = 14
	psb.content_margin_right = 14
	psb.content_margin_top = 3
	psb.content_margin_bottom = 3
	top_pill.add_theme_stylebox_override("panel", psb)
	_dock_container.add_child(top_pill)

	var top_bar := HBoxContainer.new()
	top_bar.alignment = BoxContainer.ALIGNMENT_CENTER
	top_bar.add_theme_constant_override("separation", 18)
	top_pill.add_child(top_bar)

	_vessel_label = _make_label("SPECTRAL FORM  |  1-HIT", 14, Color(0.14, 0.94, 1.0), Color(0.03, 0.04, 0.06))
	_air_slam_pill = _make_label("[C / CTRL] AIR SLAM", 13, Color(1.0, 0.78, 0.16), Color(0.03, 0.04, 0.06))
	_air_slam_pill.visible = false
	top_bar.add_child(_vessel_label)
	top_bar.add_child(_air_slam_pill)

	var cards := HBoxContainer.new()
	cards.add_theme_constant_override("separation", 10)
	_dock_container.add_child(cards)

	# Card 1: [LMB] Current Item / Combo Action
	_lmb_card = _make_dock_card(Color(0.14, 0.94, 1.0))
	cards.add_child(_lmb_card)
	var vb1 := VBoxContainer.new()
	vb1.add_theme_constant_override("separation", 2)
	_lmb_card.add_child(vb1)
	_lmb_title = _make_label("[LMB]  GHOST DASH", 14, Color(0.14, 0.94, 1.0), Color.BLACK)
	_lmb_sub = _make_label("Aim + RMB to possess", 12, Color(0.76, 0.82, 0.90), Color.BLACK)
	vb1.add_child(_lmb_title)
	vb1.add_child(_lmb_sub)

	# Card 2: [E] Live Combo Partner Radar
	_e_card = _make_dock_card(Color(0.45, 0.56, 0.68))
	cards.add_child(_e_card)
	var vb2 := VBoxContainer.new()
	vb2.add_theme_constant_override("separation", 2)
	_e_card.add_child(vb2)
	_e_title = _make_label("[E]  COMBO RADAR", 14, Color(0.86, 0.92, 0.98), Color.BLACK)
	_e_sub = _make_label("Possess a prop first", 12, Color(0.76, 0.82, 0.90), Color.BLACK)
	vb2.add_child(_e_title)
	vb2.add_child(_e_sub)

	# Card 3: [Q] Permanent Neural Hijack
	_q_card = _make_dock_card(Color(1.0, 0.24, 0.20))
	cards.add_child(_q_card)
	var vb3 := VBoxContainer.new()
	vb3.add_theme_constant_override("separation", 3)
	_q_card.add_child(vb3)
	_q_title = _make_label("[Q]  NEURAL HIJACK", 13, Color(1.0, 0.24, 0.20), Color.BLACK)
	_q_sub = _make_label("READY", 11, Color(0.76, 0.82, 0.90), Color.BLACK)
	_q_bar = ProgressBar.new()
	_q_bar.custom_minimum_size = Vector2(0, 6)
	_q_bar.max_value = 100.0
	_q_bar.value = 100.0
	_q_bar.show_percentage = false
	_style_bar(_q_bar, Color.WHITE)
	vb3.add_child(_q_title)
	vb3.add_child(_q_sub)
	vb3.add_child(_q_bar)

	# Card 4: [X] Dedicated Black Market Ultimate
	_x_card = _make_dock_card(Color(0.32, 0.38, 0.48))
	cards.add_child(_x_card)
	var vb4 := VBoxContainer.new()
	vb4.add_theme_constant_override("separation", 3)
	_x_card.add_child(vb4)
	_x_title = _make_label("[X]  ULTIMATE SLOT", 13, Color(0.62, 0.68, 0.78), Color.BLACK)
	_x_sub = _make_label("Buy in Shop [B]", 11, Color(0.76, 0.82, 0.90), Color.BLACK)
	_x_bar = ProgressBar.new()
	_x_bar.custom_minimum_size = Vector2(0, 6)
	_x_bar.max_value = 100.0
	_x_bar.value = 0.0
	_x_bar.show_percentage = false
	_style_bar(_x_bar, Color.WHITE)
	vb4.add_child(_x_title)
	vb4.add_child(_x_sub)
	vb4.add_child(_x_bar)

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
	_build_ingame_shop_panel()


func toggle_ingame_shop() -> void:
	if is_shop_open:
		close_ingame_shop()
	else:
		open_ingame_shop()


func open_ingame_shop() -> void:
	if GameManager.is_floor_complete:
		return
	is_shop_open = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioFX.set_slowmo_intensity(0.75)
	_refresh_ingame_shop()
	_ingame_shop_panel.visible = true


func close_ingame_shop() -> void:
	is_shop_open = false
	_ingame_shop_panel.visible = false
	get_tree().paused = false
	AudioFX.set_slowmo_intensity(0.0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _build_ingame_shop_panel() -> void:
	_ingame_shop_panel = PanelContainer.new()
	_ingame_shop_panel.process_mode = Node.PROCESS_MODE_ALWAYS
	_ingame_shop_panel.set_anchors_preset(Control.PRESET_CENTER)
	_ingame_shop_panel.offset_left = -450
	_ingame_shop_panel.offset_right = 450
	_ingame_shop_panel.offset_top = -295
	_ingame_shop_panel.offset_bottom = 295
	_ingame_shop_panel.visible = false

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.09, 0.96)
	sb.border_color = Color(1.0, 0.86, 0.14)
	sb.border_width_top = 4
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(20)
	_ingame_shop_panel.add_theme_stylebox_override("panel", sb)
	add_child(_ingame_shop_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_ingame_shop_panel.add_child(vb)

	var h := _make_label("B.O.O. IN-GAME BLACK MARKET TERMINAL  //  [B] CLOSE", 22, Color(1.0, 0.86, 0.14), Color.BLACK)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	_shop_bank_lbl = _make_label("AVAILABLE $: $0", 17, Color(0.14, 0.96, 1.0), Color.BLACK)
	_shop_bank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_shop_bank_lbl)

	vb.add_child(_make_label("INSTANT RUN UPGRADES (ACTIVE THIS TOWER RUN):", 13, Color(0.86, 0.92, 0.98), Color.BLACK))
	_shop_perks_box = HBoxContainer.new()
	_shop_perks_box.add_theme_constant_override("separation", 8)
	vb.add_child(_shop_perks_box)

	vb.add_child(_make_label("PERMANENT [X] ULTIMATE POWERS (KEEPS [Q] NEURAL HIJACK!):", 13, Color(0.86, 0.92, 0.98), Color.BLACK))
	_shop_powers_box = VBoxContainer.new()
	_shop_powers_box.add_theme_constant_override("separation", 6)
	vb.add_child(_shop_powers_box)

	vb.add_child(_make_label("COSMETIC AURA & TRAIL SKINS:", 13, Color(0.86, 0.92, 0.98), Color.BLACK))
	_shop_skins_box = HBoxContainer.new()
	_shop_skins_box.add_theme_constant_override("separation", 8)
	vb.add_child(_shop_skins_box)

	var close_btn := Button.new()
	close_btn.text = "CLOSE TERMINAL & RESUME [B]"
	close_btn.custom_minimum_size = Vector2(0, 42)
	close_btn.pressed.connect(close_ingame_shop)
	vb.add_child(close_btn)


func _refresh_ingame_shop() -> void:
	_shop_bank_lbl.text = "BLACK MARKET BANK: $%d   (Smash tower for $1,000,000 debt!)" % GameManager.career_bank

	for ch in _shop_perks_box.get_children():
		ch.queue_free()
	var run_offers := [
		{"id": "armor_plating", "name": "TITANIUM (+2 HP)", "cost": 8000},
		{"id": "glass_vampire", "name": "SHATTER SURGE", "cost": 10000},
		{"id": "volatile_props", "name": "VOLATILE THROW", "cost": 12000},
		{"id": "slam_quake", "name": "SEISMIC SLAM", "cost": 12000},
	]
	for ro in run_offers:
		var pid := String(ro["id"])
		var cost := int(ro["cost"])
		var owned := GameManager.has_perk(pid)
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 44)
		b.text = "[ACTIVE]\n" + String(ro["name"]) if owned else ("%s\n$%d" % [String(ro["name"]), cost])
		b.disabled = owned
		b.pressed.connect(func():
			if GameManager.buy_run_perk(pid, cost):
				AudioFX.play_sfx("combo", 0.04, 2.2)
				_refresh_ingame_shop()
			else:
				AudioFX.play_sfx("shield", 0.08, -1.0)
		)
		_shop_perks_box.add_child(b)

	for ch in _shop_powers_box.get_children():
		ch.queue_free()
	for p in GameManager.SUPERPOWERS:
		var pid := String(p["id"])
		var owned := GameManager.unlocked_powers.has(pid)
		var eq := (GameManager.equipped_power == pid)
		var cost := int(p["cost"])
		var b := Button.new()
		b.custom_minimum_size = Vector2(0, 36)
		b.text = ("[EQUIPPED] %s - %s" % [String(p["name"]), String(p["desc"])]) if eq else (
			("[EQUIP] %s - %s" % [String(p["name"]), String(p["desc"])]) if owned else
			("[BUY $%d] %s - %s" % [cost, String(p["name"]), String(p["desc"])])
		)
		b.pressed.connect(func():
			if GameManager.buy_or_equip_power(pid):
				AudioFX.play_sfx("combo", 0.04, 2.0)
				_refresh_ingame_shop()
			else:
				AudioFX.play_sfx("shield", 0.08, -1.0)
		)
		_shop_powers_box.add_child(b)

	for ch in _shop_skins_box.get_children():
		ch.queue_free()
	for s in GameManager.AURA_SKINS:
		var sid := String(s["id"])
		var owned := GameManager.unlocked_skins.has(sid)
		var eq := (GameManager.equipped_skin == sid)
		var cost := int(s["cost"])
		var b := Button.new()
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(0, 38)
		b.text = ("[ON] " + String(s["name"])) if eq else (String(s["name"]) if owned else ("%s ($%d)" % [String(s["name"]), cost]))
		b.pressed.connect(func():
			if GameManager.buy_or_equip_skin(sid):
				AudioFX.play_sfx("snap", 0.04, 2.0)
				_refresh_ingame_shop()
			else:
				AudioFX.play_sfx("shield", 0.08, -1.0)
		)
		_shop_skins_box.add_child(b)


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
	menu_btn.text = "MAIN MENU / BLACK MARKET"
	menu_btn.custom_minimum_size = Vector2(210, 44)
	menu_btn.pressed.connect(func(): emit_signal("main_menu_requested"))
	inv_btns.add_child(menu_btn)

	var btn := Button.new()
	btn.text = "[R] NEW TOWER RUN"
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 44)
	btn.pressed.connect(func(): emit_signal("restart_requested"))
	inv_btns.add_child(btn)


func _style_bar(bar: ProgressBar, fill_col: Color) -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.07, 0.12, 0.86)
	bg.set_corner_radius_all(2)
	bg.set_content_margin_all(0)
	var fg := StyleBoxFlat.new()
	fg.bg_color = fill_col
	fg.set_corner_radius_all(2)
	fg.set_content_margin_all(0)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fg)
	bar.add_theme_font_size_override("font_size", 1)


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
	var mut: Dictionary = GameManager.active_mutator
	var mut_id := String(mut.get("id", "standard"))
	_mutator_label.text = ("EVENT: " + String(mut.get("name", "")) + "  //  " + String(mut.get("desc", ""))) if mut_id != "standard" else ""
	_mutator_label.add_theme_color_override("font_color", mut.get("col", Color(1.0, 0.84, 0.14)))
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
	_combo_banner.text = "BODY RECLAIMED: %s\n%s" % [pname, desc]
	_combo_banner.visible = true
	_banner_timer = 5.2


func _on_player_state_changed(st: Dictionary) -> void:
	var p := String(st["prop"])
	var f := String(st["fused"])
	var cname := String(st["combo_name"])

	if bool(st["is_hijacking"]):
		_vessel_label.text = "HIJACKED SECURITY ROBOT  //  CELLS %d/%d" % [int(st.get("hijack_ammo", 0)), int(st.get("hijack_max_ammo", 8))]
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.24, 0.20))
	elif bool(st["is_overload"]):
		_vessel_label.text = "POLTER-OVERLOAD  //  UNSTOPPABLE"
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.52, 0.10))
	elif p.is_empty():
		_vessel_label.text = "SPECTRAL FORM  [1-HIT]  //  HOLD [SPACE] TO FLY"
		_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.36, 0.28))
	else:
		var pdata := ComboSystem.get_prop(p)
		var role_s := String(pdata.get("role", ""))
		var role_tag := (" [" + role_s + "]") if not role_s.is_empty() else ""
		var dur := int(st.get("durability", 1))
		var max_dur := maxi(1, int(st.get("max_durability", 1)))
		var armor_tag := "  |  ARMOR %d/%d" % [dur, max_dur] if max_dur > 1 else "  |  1-HIT"
		if not cname.is_empty():
			_vessel_label.text = "%s (%s + %s)%s" % [cname, String(pdata["short"]), String(ComboSystem.get_prop(f)["short"]), armor_tag]
			_vessel_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.14))
		elif not f.is_empty():
			_vessel_label.text = "%s + %s%s" % [String(pdata["short"]), String(ComboSystem.get_prop(f)["short"]), armor_tag]
			_vessel_label.add_theme_color_override("font_color", Color(0.14, 0.94, 1.0))
		else:
			_vessel_label.text = "%s%s%s  |  [F] THROW" % [String(pdata["name"]).to_upper(), role_tag, armor_tag]
			_vessel_label.add_theme_color_override("font_color", pdata["color"])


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
	_onboard_panel.visible = false
	_dock_container.visible = false
	if _minimap != null:
		_minimap.visible = false
	_invoice_panel.visible = true
	_invoice_rank.text = "RANK %s  //  HUMANITY %d/5" % [String(summary["rank"]), int(summary.get("humanity_count", 2))]
	var pb_t := "  [NEW PB!]" if bool(summary.get("is_new_time_pb", false)) else ""
	var pb_d := "  [NEW RECORD!]" if bool(summary.get("is_new_dmg_pb", false)) else ""
	_invoice_stats.text = "Reclaimed: %s\nTotal Time: %.2f s%s\nProperty Damage: $%d%s\nBlack Market Bank: $%d\nRobots Neutralized: %d  |  Deaths: %d" % [
		String(summary.get("soul_part_name", "LEGS")),
		float(summary["time"]),
		pb_t,
		int(summary["damage"]),
		pb_d,
		int(summary.get("career_bank", GameManager.career_bank)),
		int(summary.get("enemies_killed", 0)),
		int(summary["deaths"]),
	]
	_invoice_best_kill.text = "%s\nTOP INCIDENT: %s" % [String(summary.get("soul_ability", "")), String(summary["best_kill"])]
	var combos: Array = summary["combos_found"]
	if combos.is_empty():
		_invoice_combos.text = "TIP: Follow glowing GOLD props and press [E] to fuse Forbidden Combos!"
	else:
		_invoice_combos.text = "Discovered Combos (%d/10): %s" % [combos.size(), ", ".join(combos)]
	var snap: Texture2D = summary["snapshot"]
	if snap != null:
		_invoice_kill_photo.texture = snap
