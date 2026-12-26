class_name MenuController
extends CanvasLayer

signal start_game_requested
signal start_sector2_requested
signal resume_game_requested
signal restart_game_requested
signal main_menu_requested
signal graphics_quality_changed(level: int)

enum Screen { NONE, MAIN, BRIEFING, PAUSE, HELP, SETTINGS, MARKET }

var current_screen: Screen = Screen.MAIN
var _return_screen: Screen = Screen.MAIN

var _backdrop: ColorRect
var _main_panel: PanelContainer
var _briefing_panel: PanelContainer
var _pause_panel: PanelContainer
var _help_panel: PanelContainer
var _settings_panel: PanelContainer
var _market_panel: PanelContainer
var _market_bank_lbl: Label
var _market_powers_box: VBoxContainer
var _market_skins_box: HBoxContainer

var _sens_value_lbl: Label
var _music_value_lbl: Label
var _sfx_value_lbl: Label
var _records_lbl: Label
var _encyclopedia_lbl: Label
var _gfx_buttons: Array[Button] = []


func _ready() -> void:
	layer = 30
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	show_screen(Screen.MAIN)


func show_screen(screen: Screen) -> void:
	current_screen = screen
	var any_visible := screen != Screen.NONE
	_backdrop.visible = any_visible and screen != Screen.MAIN
	_main_panel.visible = (screen == Screen.MAIN)
	_briefing_panel.visible = (screen == Screen.BRIEFING)
	_pause_panel.visible = (screen == Screen.PAUSE)
	_help_panel.visible = (screen == Screen.HELP)
	_settings_panel.visible = (screen == Screen.SETTINGS)
	_market_panel.visible = (screen == Screen.MARKET)

	if screen == Screen.MAIN:
		_refresh_records()
	elif screen == Screen.HELP:
		_refresh_encyclopedia()
	elif screen == Screen.MARKET:
		_refresh_market()

	if any_visible:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_ui() -> void:
	_backdrop = ColorRect.new()
	_backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	_backdrop.color = Color(0.02, 0.03, 0.06, 0.78)
	add_child(_backdrop)

	_build_main_panel()
	_build_briefing_panel()
	_build_pause_panel()
	_build_help_panel()
	_build_settings_panel()
	_build_market_panel()


func _make_card_style(border_col: Color = Color(0.14, 0.94, 1.0)) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.06, 0.10, 0.93)
	sb.border_color = border_col
	sb.border_width_left = 4
	sb.border_width_top = 1
	sb.border_width_right = 1
	sb.border_width_bottom = 1
	sb.set_corner_radius_all(4)
	sb.set_content_margin_all(26)
	return sb


func _make_btn(text: String, accent: Color = Color(0.14, 0.92, 1.0), primary: bool = false) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 48 if primary else 42)
	btn.add_theme_font_size_override("font_size", 18 if primary else 16)

	var normal := StyleBoxFlat.new()
	normal.bg_color = accent if primary else Color(0.10, 0.13, 0.19, 0.95)
	normal.border_color = accent
	normal.border_width_left = 3
	normal.border_width_top = 1
	normal.border_width_right = 1
	normal.border_width_bottom = 1
	normal.set_corner_radius_all(4)
	normal.set_content_margin_all(10)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = accent.lightened(0.16) if primary else Color(0.16, 0.21, 0.30, 1.0)
	hover.border_color = Color(1.0, 0.88, 0.18)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = accent.darkened(0.15)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
	btn.add_theme_color_override("font_color", Color(0.03, 0.04, 0.06) if primary else Color(0.92, 0.95, 0.98))
	btn.add_theme_color_override("font_hover_color", Color(0.03, 0.04, 0.06) if primary else Color(1.0, 0.92, 0.24))
	return btn


func _make_lbl(txt: String, size: int, color: Color = Color(0.95, 0.97, 1.0)) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.05))
	l.add_theme_constant_override("outline_size", 3)
	return l


func _build_main_panel() -> void:
	_main_panel = PanelContainer.new()
	_main_panel.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_main_panel.offset_left = 60
	_main_panel.offset_right = 515
	_main_panel.offset_top = -275
	_main_panel.offset_bottom = 275
	_main_panel.add_theme_stylebox_override("panel", _make_card_style(Color(0.14, 0.94, 1.0)))
	add_child(_main_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_main_panel.add_child(vb)

	vb.add_child(_make_lbl("B.O.O. CONTAINMENT BREACH  //  BUILD v0.7", 12, Color(1.0, 0.84, 0.14)))
	vb.add_child(_make_lbl("POLTERRUSH", 54, Color(0.98, 0.99, 1.0)))
	vb.add_child(_make_lbl("Possess everyday objects. Fuse golden combos.\nUnlock superpowers & skins in the Black Market.", 15, Color(0.74, 0.82, 0.92)))
	_records_lbl = _make_lbl("", 13, Color(0.14, 0.96, 1.0))
	vb.add_child(_records_lbl)
	vb.add_child(HSeparator.new())

	var play_btn := _make_btn("PLAY TOWER  //  SECTOR 01 -> ELEVATOR -> SECTOR 02", Color(0.14, 0.94, 1.0), true)
	play_btn.pressed.connect(func():
		_return_screen = Screen.MAIN
		show_screen(Screen.BRIEFING)
	)
	var s2_btn := _make_btn("JUMP TO SECTOR 02  //  NEON KITCHEN", Color(1.0, 0.44, 0.10))
	s2_btn.pressed.connect(func():
		show_screen(Screen.NONE)
		emit_signal("start_sector2_requested")
	)
	var market_btn := _make_btn("B.O.O. BLACK MARKET  //  [Q] POWERS & AURA SKINS", Color(1.0, 0.86, 0.14))
	market_btn.pressed.connect(func():
		_return_screen = Screen.MAIN
		show_screen(Screen.MARKET)
	)
	var help_btn := _make_btn("COMBO ENCYCLOPEDIA & CONTROLS")
	help_btn.pressed.connect(func():
		_return_screen = Screen.MAIN
		show_screen(Screen.HELP)
	)
	var set_btn := _make_btn("SETTINGS  //  GRAPHICS, MOUSE, AUDIO")
	set_btn.pressed.connect(func():
		_return_screen = Screen.MAIN
		show_screen(Screen.SETTINGS)
	)
	var quit_btn := _make_btn("EXIT TO DESKTOP", Color(0.95, 0.24, 0.22))
	quit_btn.pressed.connect(func(): get_tree().quit())

	vb.add_child(play_btn)
	vb.add_child(s2_btn)
	vb.add_child(market_btn)
	vb.add_child(help_btn)
	vb.add_child(set_btn)
	vb.add_child(quit_btn)


func _build_briefing_panel() -> void:
	_briefing_panel = PanelContainer.new()
	_briefing_panel.set_anchors_preset(Control.PRESET_CENTER)
	_briefing_panel.offset_left = -435
	_briefing_panel.offset_right = 435
	_briefing_panel.offset_top = -275
	_briefing_panel.offset_bottom = 275
	_briefing_panel.add_theme_stylebox_override("panel", _make_card_style(Color(1.0, 0.84, 0.14)))
	add_child(_briefing_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 14)
	_briefing_panel.add_child(vb)

	var h := _make_lbl("MISSION BRIEFING  //  SECTOR 01: NIGHT OFFICE", 24, Color(1.0, 0.86, 0.14))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	var mission := _make_lbl("OBJECTIVE: Ascend 3 atrium floors, destroy the UV Shield Mech on Floor 3, shatter the Soul Vault (1/5 ARM), and enter the Penthouse Elevator to Sector 02.", 16, Color(0.16, 0.94, 1.0))
	mission.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(mission)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 24)
	vb.add_child(cols)

	var c1 := VBoxContainer.new()
	c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c1.add_theme_constant_override("separation", 6)
	cols.add_child(c1)
	c1.add_child(_make_lbl("CORE CONTROLS", 17, Color(1.0, 0.84, 0.14)))
	var ctrl_txt := _make_lbl(
		"1. POSSESS    Hold [RMB] & release on ANY prop\n2. COMBO      Look for GLOWING GOLD prop -> press [E]\n3. UNLEASH    Press [LMB] to fire your item / combo!\n\nSPACE         Jump  |  HOLD IN AIR = Ghost Flight\nC / CTRL      AIR SLAM (while airborne -> crater shockwave!)\nQ (ABILITY)   Your Black Market Superpower (Hijack / Tornado / EMP)\nF / V / R     Throw prop / 1st-3rd Camera / Instant Restart",
		14,
		Color(0.90, 0.94, 0.98)
	)
	ctrl_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c1.add_child(ctrl_txt)

	var c2 := VBoxContainer.new()
	c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c2.add_theme_constant_override("separation", 6)
	cols.add_child(c2)
	c2.add_child(_make_lbl("KEY FORBIDDEN COMBOS [E]", 17, Color(1.0, 0.44, 0.12)))
	var combo_txt := _make_lbl(
		"Chair + Extinguisher      -> TURBO ROCKET DRIFT\nMicrowave + Metal Bin     -> PLASMA BOMB (DING!)\nToaster + Fridge/Water    -> 10,000V ELECTROSHOCK\nSpeaker + Microwave       -> SONIC PLASMA WAVE\n4K TV + Fridge/Water      -> SHORT-CIRCUIT BLAST\nDeep Fryer + Water        -> GREASE FIREBALL\nGas Canister + Toaster    -> ROCKET TORPEDO\nBlender / Washer + Metal  -> METAL BEYBLADE\n\nSUPERPOWER [Q]: Press Q at a Robot for 1st-person Hijack (24s CD; -4s per Combo)!",
		14,
		Color(0.92, 0.95, 0.98)
	)
	combo_txt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c2.add_child(combo_txt)

	var btns := HBoxContainer.new()
	btns.add_theme_constant_override("separation", 16)
	vb.add_child(btns)

	var back_btn := _make_btn("BACK")
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.pressed.connect(func(): show_screen(Screen.MAIN))

	var go_btn := _make_btn("START BREACH", Color(0.14, 0.94, 1.0), true)
	go_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	go_btn.pressed.connect(func():
		show_screen(Screen.NONE)
		emit_signal("start_game_requested")
	)

	btns.add_child(back_btn)
	btns.add_child(go_btn)


func _build_pause_panel() -> void:
	_pause_panel = PanelContainer.new()
	_pause_panel.set_anchors_preset(Control.PRESET_CENTER)
	_pause_panel.offset_left = -215
	_pause_panel.offset_right = 215
	_pause_panel.offset_top = -205
	_pause_panel.offset_bottom = 205
	_pause_panel.add_theme_stylebox_override("panel", _make_card_style(Color(0.14, 0.94, 1.0)))
	add_child(_pause_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_pause_panel.add_child(vb)

	var h := _make_lbl("PAUSED", 30, Color(0.14, 0.94, 1.0))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	var res_btn := _make_btn("RESUME", Color(0.14, 0.94, 1.0), true)
	res_btn.pressed.connect(func():
		show_screen(Screen.NONE)
		emit_signal("resume_game_requested")
	)
	var rst_btn := _make_btn("RESTART SECTOR [R]")
	rst_btn.pressed.connect(func():
		show_screen(Screen.NONE)
		emit_signal("restart_game_requested")
	)
	var hlp_btn := _make_btn("CONTROLS & COMBOS")
	hlp_btn.pressed.connect(func():
		_return_screen = Screen.PAUSE
		show_screen(Screen.HELP)
	)
	var set_btn := _make_btn("SETTINGS")
	set_btn.pressed.connect(func():
		_return_screen = Screen.PAUSE
		show_screen(Screen.SETTINGS)
	)
	var menu_btn := _make_btn("MAIN MENU", Color(1.0, 0.42, 0.16))
	menu_btn.pressed.connect(func():
		emit_signal("main_menu_requested")
		show_screen(Screen.MAIN)
	)

	vb.add_child(res_btn)
	vb.add_child(rst_btn)
	vb.add_child(hlp_btn)
	vb.add_child(set_btn)
	vb.add_child(menu_btn)


func _build_help_panel() -> void:
	_help_panel = PanelContainer.new()
	_help_panel.set_anchors_preset(Control.PRESET_CENTER)
	_help_panel.offset_left = -395
	_help_panel.offset_right = 395
	_help_panel.offset_top = -255
	_help_panel.offset_bottom = 255
	_help_panel.add_theme_stylebox_override("panel", _make_card_style(Color(0.14, 0.94, 1.0)))
	add_child(_help_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_help_panel.add_child(vb)

	var h := _make_lbl("TACTICAL MANUAL  //  19 PROPS & 10 FORBIDDEN COMBOS", 22, Color(1.0, 0.86, 0.14))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	_encyclopedia_lbl = _make_lbl("", 14, Color(0.90, 0.94, 0.98))
	_encyclopedia_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_encyclopedia_lbl)
	_refresh_encyclopedia()

	var back := _make_btn("BACK", Color(0.14, 0.94, 1.0), true)
	back.pressed.connect(func(): show_screen(_return_screen))
	vb.add_child(back)


func _refresh_records() -> void:
	if _records_lbl == null:
		return
	var best_t := ("%.2fs" % GameManager.best_run_time) if GameManager.best_run_time > 0.0 else "--"
	_records_lbl.text = "BANK: $%d   |   RANK: %s   |   PB: %s   |   COMBOS: %d/10" % [
		GameManager.career_bank, GameManager.best_rank_record, best_t, GameManager.discovered_combos.size()
	]


func _refresh_encyclopedia() -> void:
	if _encyclopedia_lbl == null:
		return
	var lines: Array[String] = [
		"SUPERPOWER [Q] NEURAL HIJACK: Aim at a Security Robot (within 24m) and press [Q] for 1st-person cyber-visor control (4.2s / 8 cells / 24s CD; Forbidden Combos shave -4s).",
		"",
		"FORBIDDEN COMBO ENCYCLOPEDIA (%d / %d DISCOVERED) - Snap 2nd prop with [E]:" % [GameManager.discovered_combos.size(), ComboSystem.FORBIDDEN_COMBOS.size()],
	]
	for idx in range(ComboSystem.FORBIDDEN_COMBOS.size()):
		var c: Dictionary = ComboSystem.FORBIDDEN_COMBOS[idx]
		var cid := String(c["id"])
		var pair: Array = c["pair"]
		var p1 := String(ComboSystem.get_prop(String(pair[0]))["short"])
		var p2 := String(ComboSystem.get_prop(String(pair[1]))["short"])
		if GameManager.discovered_combos.has(cid):
			lines.append("%02d. [OK] %s + %s  =  %s" % [idx + 1, p1, p2, String(c["name"])])
		else:
			lines.append("%02d. [??] %s + %s  =  UNDISCOVERED COMBO" % [idx + 1, p1, p2])
	_encyclopedia_lbl.text = "\n".join(lines)


func _build_settings_panel() -> void:
	_settings_panel = PanelContainer.new()
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.offset_left = -310
	_settings_panel.offset_right = 310
	_settings_panel.offset_top = -235
	_settings_panel.offset_bottom = 235
	_settings_panel.add_theme_stylebox_override("panel", _make_card_style(Color(0.14, 0.94, 1.0)))
	add_child(_settings_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	_settings_panel.add_child(vb)

	var h := _make_lbl("SETTINGS", 26, Color(0.14, 0.94, 1.0))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	_sens_value_lbl = _make_lbl("Mouse Sensitivity: %.2fx" % GameManager.mouse_sensitivity, 15)
	var sens_sl := HSlider.new()
	sens_sl.min_value = 0.4
	sens_sl.max_value = 2.4
	sens_sl.step = 0.05
	sens_sl.value = GameManager.mouse_sensitivity
	sens_sl.value_changed.connect(func(v: float):
		GameManager.mouse_sensitivity = v
		_sens_value_lbl.text = "Mouse Sensitivity: %.2fx" % v
	)
	vb.add_child(_sens_value_lbl)
	vb.add_child(sens_sl)

	_music_value_lbl = _make_lbl("Music Volume: %d%%" % int(round(GameManager.music_volume * 100.0)), 15)
	var mus_sl := HSlider.new()
	mus_sl.min_value = 0.0
	mus_sl.max_value = 1.0
	mus_sl.step = 0.05
	mus_sl.value = GameManager.music_volume
	mus_sl.value_changed.connect(func(v: float):
		GameManager.music_volume = v
		AudioFX.set_music_volume(v)
		_music_value_lbl.text = "Music Volume: %d%%" % int(round(v * 100.0))
	)
	vb.add_child(_music_value_lbl)
	vb.add_child(mus_sl)

	_sfx_value_lbl = _make_lbl("SFX Volume: %d%%" % int(round(GameManager.sfx_volume * 100.0)), 15)
	var sfx_sl := HSlider.new()
	sfx_sl.min_value = 0.0
	sfx_sl.max_value = 1.0
	sfx_sl.step = 0.05
	sfx_sl.value = GameManager.sfx_volume
	sfx_sl.value_changed.connect(func(v: float):
		GameManager.sfx_volume = v
		AudioFX.set_sfx_volume(v)
		_sfx_value_lbl.text = "SFX Volume: %d%%" % int(round(v * 100.0))
	)
	vb.add_child(_sfx_value_lbl)
	vb.add_child(sfx_sl)

	vb.add_child(_make_lbl("Graphics Preset (SSR Reflections / SSIL / Volumetric Fog):", 15, Color(1.0, 0.84, 0.14)))
	var gfx_row := HBoxContainer.new()
	gfx_row.add_theme_constant_override("separation", 10)
	vb.add_child(gfx_row)

	var names := ["LOW (FPS)", "MEDIUM", "ULTRA"]
	_gfx_buttons.clear()
	for i in range(3):
		var b := _make_btn(names[i])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var idx := i
		b.pressed.connect(func():
			GameManager.graphics_quality = idx
			_refresh_gfx_buttons()
			emit_signal("graphics_quality_changed", idx)
		)
		gfx_row.add_child(b)
		_gfx_buttons.append(b)
	_refresh_gfx_buttons()

	var back := _make_btn("APPLY & SAVE", Color(0.14, 0.94, 1.0), true)
	back.pressed.connect(func():
		GameManager.save_progress()
		show_screen(_return_screen)
	)
	var tut_btn := _make_btn("RESET 3-STEP COMBO TUTORIAL", Color(1.0, 0.84, 0.14))
	tut_btn.pressed.connect(func():
		GameManager.onboarding_completed = false
		GameManager.save_progress()
		tut_btn.text = "TUTORIAL ENABLED FOR NEXT RUN!"
	)
	vb.add_child(tut_btn)
	vb.add_child(back)


func _build_market_panel() -> void:
	_market_panel = PanelContainer.new()
	_market_panel.set_anchors_preset(Control.PRESET_CENTER)
	_market_panel.offset_left = -435
	_market_panel.offset_right = 435
	_market_panel.offset_top = -290
	_market_panel.offset_bottom = 290
	_market_panel.add_theme_stylebox_override("panel", _make_card_style(Color(1.0, 0.86, 0.14)))
	add_child(_market_panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	_market_panel.add_child(vb)

	var h := _make_lbl("B.O.O. BLACK MARKET  //  [Q] SUPERPOWERS & AURA SKINS", 24, Color(1.0, 0.86, 0.14))
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(h)

	_market_bank_lbl = _make_lbl("INSURANCE BANK: $0", 18, Color(0.14, 0.96, 1.0))
	_market_bank_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(_market_bank_lbl)

	vb.add_child(_make_lbl("EQUIP OR UNLOCK [Q] SUPERPOWER:", 14, Color(0.86, 0.92, 0.98)))
	_market_powers_box = VBoxContainer.new()
	_market_powers_box.add_theme_constant_override("separation", 8)
	vb.add_child(_market_powers_box)

	vb.add_child(HSeparator.new())
	vb.add_child(_make_lbl("COSMETIC SPECTRAL AURA & TRAIL SKINS:", 14, Color(0.86, 0.92, 0.98)))
	_market_skins_box = HBoxContainer.new()
	_market_skins_box.add_theme_constant_override("separation", 10)
	vb.add_child(_market_skins_box)

	var back := _make_btn("BACK TO MENU", Color(0.14, 0.94, 1.0), true)
	back.pressed.connect(func(): show_screen(Screen.MAIN))
	vb.add_child(back)


func _refresh_market() -> void:
	if _market_bank_lbl == null:
		return
	_market_bank_lbl.text = "INSURANCE BANK: $%d   (Earn $ by smashing props, glass & robots!)" % GameManager.career_bank

	for ch in _market_powers_box.get_children():
		ch.queue_free()
	for p in GameManager.SUPERPOWERS:
		var pid := String(p["id"])
		var owned := GameManager.unlocked_powers.has(pid)
		var equipped := (GameManager.equipped_power == pid)
		var cost := int(p["cost"])
		var label_txt := "[EQUIPPED]  %s  -  %s" % [String(p["name"]), String(p["desc"])] if equipped else (
			"[EQUIP]  %s  -  %s" % [String(p["name"]), String(p["desc"])] if owned else
			"[UNLOCK $%d]  %s  -  %s" % [cost, String(p["name"]), String(p["desc"])]
		)
		var btn := _make_btn(label_txt, p["col"], equipped)
		btn.add_theme_font_size_override("font_size", 14)
		btn.pressed.connect(func():
			if GameManager.buy_or_equip_power(pid):
				AudioFX.play_sfx("combo", 0.04, 2.0)
				_refresh_market()
			else:
				AudioFX.play_sfx("shield", 0.08, -1.0)
		)
		_market_powers_box.add_child(btn)

	for ch in _market_skins_box.get_children():
		ch.queue_free()
	for s in GameManager.AURA_SKINS:
		var sid := String(s["id"])
		var owned := GameManager.unlocked_skins.has(sid)
		var equipped := (GameManager.equipped_skin == sid)
		var cost := int(s["cost"])
		var stxt := "[ACTIVE] " + String(s["name"]) if equipped else (
			String(s["name"]) if owned else ("%s\n$%d" % [String(s["name"]), cost])
		)
		var sb := _make_btn(stxt, s["col"], equipped)
		sb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sb.add_theme_font_size_override("font_size", 13)
		sb.pressed.connect(func():
			if GameManager.buy_or_equip_skin(sid):
				AudioFX.play_sfx("snap", 0.04, 2.0)
				_refresh_market()
			else:
				AudioFX.play_sfx("shield", 0.08, -1.0)
		)
		_market_skins_box.add_child(sb)


func _refresh_gfx_buttons() -> void:
	for i in range(_gfx_buttons.size()):
		var active := (i == GameManager.graphics_quality)
		_gfx_buttons[i].modulate = Color(1.0, 0.90, 0.22) if active else Color(0.70, 0.76, 0.85)
