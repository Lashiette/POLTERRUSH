class_name IntroCutscene
extends Node3D

signal intro_finished

var _cam: Camera3D
var _ui: CanvasLayer
var _subtitle_lbl: Label
var _chapter_lbl: Label
var _fade_rect: ColorRect
var _glitch_rect: ColorRect

var _apartment_root: Node3D
var _awakening_root: Node3D
var _door_panel: MeshInstance3D
var _breach_robots: Node3D
var _siren_light: OmniLight3D
var _orb_pivot: Node3D
var _holo_pivot: Node3D

var _elapsed: float = 0.0
var _stage: int = 0
var _finished: bool = false


func _ready() -> void:
	_build_apartment_set()
	_build_awakening_set()
	_build_cinema_ui()

	_cam = Camera3D.new()
	_cam.fov = 58.0
	_cam.position = Vector3(-2.6, 1.85, 3.2)
	_cam.current = true
	add_child(_cam)
	_cam.look_at(Vector3(0.0, 1.25, -1.8), Vector3.UP)

	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.75)
	_enter_stage(1)


func _input(event: InputEvent) -> void:
	if _finished:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE, KEY_ESCAPE, KEY_ENTER]:
			_finish_intro()


func _build_apartment_set() -> void:
	_apartment_root = Node3D.new()
	add_child(_apartment_root)

	var concrete := ShaderMaterial.new()
	concrete.shader = load("res://shaders/arch_wall.gdshader")
	concrete.set_shader_parameter("wall_color", Color(0.08, 0.09, 0.13))
	concrete.set_shader_parameter("trim_glow", Color(0.10, 0.72, 1.0))

	var floor_m := ShaderMaterial.new()
	floor_m.shader = load("res://shaders/office_floor.gdshader")
	floor_m.set_shader_parameter("stripe_color", Color(0.10, 0.60, 0.90))

	var rain_m := ShaderMaterial.new()
	rain_m.shader = load("res://shaders/rain_window.gdshader")
	rain_m.set_shader_parameter("rain_color", Color(0.28, 0.86, 1.0))

	# Small moody late-night cyberpunk apartment shell
	_add_box(_apartment_root, Vector3(9.0, 0.3, 9.0), Vector3(0, -0.15, 0), floor_m)
	_add_box(_apartment_root, Vector3(9.0, 0.3, 9.0), Vector3(0, 3.7, 0), concrete)
	_add_box(_apartment_root, Vector3(9.0, 3.8, 0.3), Vector3(0, 1.8, -4.3), concrete)
	_add_box(_apartment_root, Vector3(0.3, 3.8, 9.0), Vector3(-4.4, 1.8, 0), concrete)
	_add_box(_apartment_root, Vector3(0.12, 3.5, 8.6), Vector3(4.4, 1.8, 0), rain_m)

	# Glowing distant night skyscrapers outside apartment rain window
	var facade_s: Shader = load("res://shaders/skyscraper_facade.gdshader")
	for i in range(6):
		var fm := ShaderMaterial.new()
		fm.shader = facade_s
		fm.set_shader_parameter("base_color", Color(0.05, 0.07, 0.13))
		fm.set_shader_parameter("seed_offset", float(i) * 5.2)
		_add_box(_apartment_root, Vector3(9.0, 48.0, 9.0), Vector3(22.0 + float(i % 2) * 11.0, 6.0, -18.0 + float(i) * 8.5), fm)

	# Office Worker Desk, PC Monitor, Chair & Warm Desk Lamp
	var desk := PropFactory.build_decor_glb("desk.glb", 0.92, 0.0)
	if desk != null:
		desk.position = Vector3(-1.2, 0.0, -2.5)
		desk.scale = Vector3(1.4, 1.0, 1.2)
		_apartment_root.add_child(desk)
	var mon := PropFactory.build_decor_glb("computerScreen.glb", 0.62, 180.0)
	if mon != null:
		mon.position = Vector3(-1.2, 0.92, -2.65)
		_apartment_root.add_child(mon)
	var ch := PropFactory.build_decor_glb("chairDesk.glb", 1.05, 0.0)
	if ch != null:
		ch.position = Vector3(-1.1, 0.0, -1.2)
		_apartment_root.add_child(ch)
	var lamp := PropFactory.build_decor_glb("lampRoundFloor.glb", 1.65, 0.0)
	if lamp != null:
		lamp.position = Vector3(-3.2, 0.0, -3.1)
		_apartment_root.add_child(lamp)

	# Tired Office Worker standing beside his late-night desk (Quaternius Suit.glb)
	var worker_ps: PackedScene = load("res://assets/models/robots/Suit.glb")
	if worker_ps != null:
		var worker := worker_ps.instantiate() as Node3D
		worker.position = Vector3(-0.15, 0.0, -1.55)
		worker.rotation_degrees = Vector3(0, -155, 0)
		_apartment_root.add_child(worker)

	# Red Flashing B.O.O. Digital Debt Notice Terminal / Mailbox on Left Wall!
	var term_frame := StandardMaterial3D.new()
	term_frame.albedo_color = Color(0.06, 0.07, 0.10)
	term_frame.metallic = 0.75
	_add_box(_apartment_root, Vector3(0.24, 1.45, 2.2), Vector3(-4.15, 1.65, 0.8), term_frame)

	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.32, 0.02, 0.03)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(1.0, 0.12, 0.14)
	screen_mat.emission_energy_multiplier = 2.4
	screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_box(_apartment_root, Vector3(0.06, 1.25, 1.98), Vector3(-4.01, 1.65, 0.8), screen_mat)

	var notice_lbl := Label3D.new()
	notice_lbl.text = "B.O.O. DEBT RECOVERY\n-------------------------\nOVERDUE: $1,000,000\nSTATUS: TERMINATED\n\nSEIZING ALL ASSETS\n& HUMAN BODY"
	notice_lbl.font_size = 34
	notice_lbl.outline_size = 8
	notice_lbl.modulate = Color(1.0, 0.92, 0.90)
	notice_lbl.position = Vector3(-3.95, 1.68, 0.8)
	notice_lbl.rotation_degrees = Vector3(0, 90, 0)
	_apartment_root.add_child(notice_lbl)

	# Apartment Heavy Front Door (gets blasted inward during Shot 3!)
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_color = Color(0.14, 0.16, 0.22)
	door_mat.metallic = 0.55
	door_mat.roughness = 0.35
	_door_panel = _add_box(_apartment_root, Vector3(1.8, 2.65, 0.16), Vector3(1.6, 1.32, -4.10), door_mat)

	# B.O.O. Security Robot Extraction Squad behind the door (revealed on breach!)
	_breach_robots = Node3D.new()
	_breach_robots.position = Vector3(1.6, 0.0, -5.6)
	_breach_robots.visible = false
	_apartment_root.add_child(_breach_robots)
	var b1 := PropFactory.build_hunter_visual("sweeper")
	b1.position = Vector3(-0.9, 0.0, 0.0)
	b1.rotation_degrees = Vector3(0, 180, 0)
	_breach_robots.add_child(b1)
	var b2 := PropFactory.build_hunter_visual("sniper")
	b2.position = Vector3(0.95, 0.0, -0.3)
	b2.rotation_degrees = Vector3(0, 180, 0)
	_breach_robots.add_child(b2)

	# Moody Apartment Lighting + Breach Siren
	var desk_l := OmniLight3D.new()
	desk_l.light_color = Color(0.35, 0.82, 1.0)
	desk_l.light_energy = 3.2
	desk_l.omni_range = 7.5
	desk_l.position = Vector3(-1.2, 1.9, -2.0)
	_apartment_root.add_child(desk_l)

	var red_mail := OmniLight3D.new()
	red_mail.light_color = Color(1.0, 0.12, 0.14)
	red_mail.light_energy = 3.8
	red_mail.omni_range = 6.5
	red_mail.position = Vector3(-3.2, 1.8, 0.8)
	_apartment_root.add_child(red_mail)

	_siren_light = OmniLight3D.new()
	_siren_light.light_color = Color(1.0, 0.08, 0.10)
	_siren_light.light_energy = 0.0
	_siren_light.omni_range = 16.0
	_siren_light.position = Vector3(1.6, 2.5, -2.6)
	_apartment_root.add_child(_siren_light)


func _build_awakening_set() -> void:
	_awakening_root = Node3D.new()
	_awakening_root.position = Vector3(120.0, 0.0, 0.0) # Separate stage far from apartment
	add_child(_awakening_root)

	var floor_m := ShaderMaterial.new()
	floor_m.shader = load("res://shaders/office_floor.gdshader")
	floor_m.set_shader_parameter("stripe_color", Color(0.12, 0.94, 1.0))
	_add_box(_awakening_root, Vector3(14.0, 0.3, 14.0), Vector3(0, -0.15, 0), floor_m)

	_orb_pivot = Node3D.new()
	_orb_pivot.position = Vector3(-1.2, 1.55, 0.6)
	_orb_pivot.scale = Vector3.ONE * 1.45
	_awakening_root.add_child(_orb_pivot)
	_orb_pivot.add_child(PropFactory.build_ghost_orb())

	_holo_pivot = Node3D.new()
	_holo_pivot.position = Vector3(1.2, 0.1, -1.6)
	_holo_pivot.scale = Vector3.ONE * 1.15
	_awakening_root.add_child(_holo_pivot)
	_holo_pivot.add_child(PropFactory.build_humanity_hologram(false, false))

	var lbl := Label3D.new()
	lbl.text = "SUBJECT #409 // BODY SEIZED\n0 / 5 PARTS RECLAIMED\nTARGET DAMAGE: $1,000,000"
	lbl.font_size = 42
	lbl.outline_size = 10
	lbl.modulate = Color(1.0, 0.24, 0.22)
	lbl.position = Vector3(1.2, 2.85, -1.6)
	_awakening_root.add_child(lbl)

	var cyan_l := OmniLight3D.new()
	cyan_l.light_color = Color(0.12, 0.96, 1.0)
	cyan_l.light_energy = 5.0
	cyan_l.omni_range = 12.0
	cyan_l.position = Vector3(-1.2, 2.0, 1.0)
	_awakening_root.add_child(cyan_l)


func _build_cinema_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 40
	add_child(_ui)

	var top_bar := ColorRect.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_bottom = 78
	top_bar.color = Color(0.01, 0.01, 0.02, 1.0)
	_ui.add_child(top_bar)

	var bot_bar := ColorRect.new()
	bot_bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bot_bar.offset_top = -104
	bot_bar.color = Color(0.01, 0.01, 0.02, 1.0)
	_ui.add_child(bot_bar)

	_chapter_lbl = Label.new()
	_chapter_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_chapter_lbl.offset_top = 24
	_chapter_lbl.offset_bottom = 56
	_chapter_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chapter_lbl.add_theme_font_size_override("font_size", 15)
	_chapter_lbl.add_theme_color_override("font_color", Color(0.14, 0.94, 1.0))
	_ui.add_child(_chapter_lbl)

	_subtitle_lbl = Label.new()
	_subtitle_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_subtitle_lbl.offset_left = 80
	_subtitle_lbl.offset_right = -80
	_subtitle_lbl.offset_top = -90
	_subtitle_lbl.offset_bottom = -34
	_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle_lbl.add_theme_font_size_override("font_size", 20)
	_subtitle_lbl.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0))
	_ui.add_child(_subtitle_lbl)

	var skip_lbl := Label.new()
	skip_lbl.text = "[SPACE] SKIP INTRO"
	skip_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	skip_lbl.offset_left = -220
	skip_lbl.offset_right = -24
	skip_lbl.offset_top = -34
	skip_lbl.offset_bottom = -10
	skip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	skip_lbl.add_theme_font_size_override("font_size", 13)
	skip_lbl.add_theme_color_override("font_color", Color(0.60, 0.68, 0.78))
	_ui.add_child(skip_lbl)

	_glitch_rect = ColorRect.new()
	_glitch_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glitch_rect.color = Color(1.0, 0.12, 0.14, 0.0)
	_glitch_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_glitch_rect)

	_fade_rect = ColorRect.new()
	_fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_rect.color = Color(0.0, 0.0, 0.0, 1.0)
	_fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ui.add_child(_fade_rect)
	var tw := create_tween()
	tw.tween_property(_fade_rect, "color:a", 0.0, 0.8)


func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _enter_stage(s: int) -> void:
	_stage = s
	match s:
		1:
			_chapter_lbl.text = "23:47  //  DISTRICT 09 APARTMENT"
			_subtitle_lbl.text = "Another 14-hour shift behind a screen. You finally get home — and check your inbox."
		2:
			_chapter_lbl.text = "INCOMING NOTICE  //  B.O.O. DEBT RECOVERY"
			_subtitle_lbl.text = "\"OVERDUE DEBT: $1,000,000. COLLATERAL SEIZURE AUTHORIZED — WE ARE TAKING EVERYTHING. INCLUDING YOUR BODY.\""
			AudioFX.play_sfx("hijack_beep", 0.02, 1.0)
		3:
			_chapter_lbl.text = "CONTAINMENT BREACH  //  B.O.O. EXTRACTION SQUAD"
			_subtitle_lbl.text = "B.O.O. Security Robots blast your door off its hinges. Your consciousness is ripped out and split into 5 vaults."
			AudioFX.play_sfx("explosion", 0.04, 2.5)
			AudioFX.play_sfx("glass", 0.06, 2.0)
			_breach_robots.visible = true
			var tw := create_tween()
			tw.set_parallel(true)
			tw.tween_property(_door_panel, "position", Vector3(2.8, 0.35, -1.4), 0.45).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.tween_property(_door_panel, "rotation_degrees", Vector3(82, 24, -18), 0.45)
			tw.tween_property(_breach_robots, "position", Vector3(1.5, 0.0, -2.5), 2.8).set_ease(Tween.EASE_OUT)
		4:
			_chapter_lbl.text = "B.O.O. TOWER  //  AWAKENING AS A POLTERGEIST"
			_subtitle_lbl.text = "No body. No debt. Possess their office, wreck the skyscraper for $1,000,000 — and take yourself back."
			AudioFX.play_sfx("hijack_in", 0.02, 2.0)
			AudioFX.set_slowmo_intensity(0.18)
			_glitch_rect.color.a = 0.0


func _process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta

	if _elapsed >= 4.5 and _stage == 1:
		_enter_stage(2)
	elif _elapsed >= 9.2 and _stage == 2:
		_enter_stage(3)
	elif _elapsed >= 13.8 and _stage == 3:
		_enter_stage(4)
	elif _elapsed >= 18.2:
		_finish_intro()
		return

	match _stage:
		1:
			var t := clampf(_elapsed / 4.5, 0.0, 1.0)
			_cam.global_position = Vector3(lerpf(2.2, 0.8, t), 1.85, lerpf(2.8, 1.2, t))
			_cam.look_at(Vector3(-0.7, 1.25, -2.1), Vector3.UP)
		2:
			var t := clampf((_elapsed - 4.5) / 4.7, 0.0, 1.0)
			_cam.global_position = Vector3(lerpf(-1.0, -1.85, t), 1.72, lerpf(1.6, 0.9, t))
			_cam.look_at(Vector3(-4.0, 1.66, 0.8), Vector3.UP)
			_glitch_rect.color.a = 0.08 * (0.5 + 0.5 * sin(_elapsed * 16.0))
		3:
			var t := clampf((_elapsed - 9.2) / 4.6, 0.0, 1.0)
			_siren_light.light_energy = 7.5 * (0.5 + 0.5 * sin(_elapsed * 22.0))
			var shake := Vector3(randf_range(-0.08, 0.08), randf_range(-0.08, 0.08), 0.0) * (1.0 - t * 0.6)
			_cam.global_position = Vector3(lerpf(-0.6, 0.5, t), 1.55, lerpf(1.4, -0.4, t)) + shake
			_cam.look_at(Vector3(1.5, 1.4, -3.0), Vector3.UP)
			_glitch_rect.color.a = clampf(t * 0.85, 0.0, 0.85) if t > 0.72 else 0.14 * (0.5 + 0.5 * sin(_elapsed * 26.0))
		4:
			var t := clampf((_elapsed - 13.8) / 4.4, 0.0, 1.0)
			var base := _awakening_root.global_position
			var ang := lerpf(-0.55, 0.45, t)
			_cam.global_position = base + Vector3(sin(ang) * 4.4, 1.85, cos(ang) * 4.4)
			_cam.look_at(base + Vector3(0.0, 1.35, -0.6), Vector3.UP)
			_orb_pivot.rotate_y(delta * 2.2)
			_orb_pivot.position.y = 1.55 + sin(_elapsed * 3.5) * 0.12
			_holo_pivot.rotate_y(delta * 0.9)
			if t > 0.82:
				_fade_rect.color.a = clampf((t - 0.82) / 0.18, 0.0, 1.0)


func _finish_intro() -> void:
	if _finished:
		return
	_finished = true
	GameManager.intro_seen = true
	GameManager.save_progress()
	emit_signal("intro_finished")
