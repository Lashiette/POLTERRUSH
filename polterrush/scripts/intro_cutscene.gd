class_name IntroCutscene
extends Node3D

# POLTERRUSH v1.0 — Living 4-Stage 3D Story Cutscene (~20.5s, [SPACE] to skip):
#   Shot 1 (0.0-5.8s): Rainy Night Skyline Fly-Through straight through the apartment window ->
#                      Living animated worker typing at flickering PC + live TV news + sudden red debt alert!
#   Shot 2 (5.8-10.0s): Worker turns to flashing $1,000,000 B.O.O. Debt Terminal + 3 red robot lasers lock on!
#   Shot 3 (10.0-15.4s): Door blasts inward with flying papers + animated B.O.O. Robots + LIVE SOUL EXTRACTION
#                        (cyan Soul Orb physically ripped from his chest as his body dissolves into crimson data!)
#   Shot 4 (15.4-20.4s): Awakening as a Poltergeist inside the enclosed B.O.O. Containment Lab!

signal intro_finished

var _cam: Camera3D
var _ui: CanvasLayer
var _subtitle_lbl: Label
var _chapter_lbl: Label
var _fade_rect: ColorRect
var _glitch_rect: ColorRect

var _apartment_root: Node3D
var _awakening_root: Node3D
var _worker: Node3D
var _door_panel: MeshInstance3D
var _breach_robots: Node3D
var _siren_light: OmniLight3D
var _red_mail_light: OmniLight3D
var _pc_screen_lbl: Label3D
var _pc_screen_mat: StandardMaterial3D
var _tv_news_lbl: Label3D
var _target_lasers: Node3D
var _extract_beam: MeshInstance3D
var _ripped_soul_orb: Node3D
var _orb_pivot: Node3D
var _holo_pivot: Node3D

var _elapsed: float = 0.0
var _stage: int = 0
var _alert_triggered: bool = false
var _lasers_triggered: bool = false
var _extraction_triggered: bool = false
var _finished: bool = false


func _ready() -> void:
	_build_apartment_set()
	_build_awakening_set()
	_build_cinema_ui()

	_cam = Camera3D.new()
	_cam.fov = 56.0
	_cam.far = 260.0
	_cam.position = Vector3(13.5, 2.5, 2.8)
	_cam.current = true
	add_child(_cam)
	_cam.look_at(Vector3(-1.4, 1.35, -2.5), Vector3.UP)

	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.65)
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

	# Warm dark apartment plaster walls (zero office neon strips!)
	var plaster := ShaderMaterial.new()
	plaster.shader = load("res://shaders/arch_wall.gdshader")
	plaster.set_shader_parameter("wall_color", Color(0.10, 0.105, 0.13))
	plaster.set_shader_parameter("trim_glow", Color(0.0, 0.0, 0.0))
	plaster.set_shader_parameter("glow_strength", 0.0)

	var wood_floor := ShaderMaterial.new()
	wood_floor.shader = load("res://shaders/apartment_wood.gdshader")

	var dark_ceil := StandardMaterial3D.new()
	dark_ceil.albedo_color = Color(0.055, 0.06, 0.08)
	dark_ceil.roughness = 0.85

	var rain_m := ShaderMaterial.new()
	rain_m.shader = load("res://shaders/rain_window.gdshader")
	rain_m.set_shader_parameter("rain_color", Color(0.32, 0.84, 1.0))

	# Apartment Room Shell (x = -4.5..4.5, z = -4.3..4.5, h = 3.6m)
	_add_box(_apartment_root, Vector3(9.4, 0.3, 9.4), Vector3(0, -0.15, 0), wood_floor)
	_add_box(_apartment_root, Vector3(9.4, 0.3, 9.4), Vector3(0, 3.75, 0), dark_ceil)
	_add_box(_apartment_root, Vector3(0.3, 3.8, 9.2), Vector3(-4.5, 1.8, 0), plaster)
	_add_box(_apartment_root, Vector3(9.2, 3.8, 0.3), Vector3(0, 1.8, 4.5), plaster)

	# Rainy Night Panoramic Window on East Wall (x = 4.5) — camera glides straight through it in Shot 1!
	_add_box(_apartment_root, Vector3(0.06, 3.3, 8.2), Vector3(4.5, 1.8, 0), rain_m)
	var frame_m := StandardMaterial3D.new()
	frame_m.albedo_color = Color(0.06, 0.07, 0.09)
	frame_m.metallic = 0.65
	_add_box(_apartment_root, Vector3(0.24, 0.4, 8.8), Vector3(4.5, 0.2, 0), frame_m)
	_add_box(_apartment_root, Vector3(0.24, 0.3, 8.8), Vector3(4.5, 3.55, 0), frame_m)
	for wz in [-3.4, 3.4]:
		_add_box(_apartment_root, Vector3(0.22, 3.5, 0.18), Vector3(4.5, 1.8, wz), frame_m)

	# North Wall WITH REAL OPEN DOORWAY (x = 0.7..2.5, y = 0..2.65) into siren-lit corridor!
	_add_box(_apartment_root, Vector3(5.2, 3.8, 0.3), Vector3(-1.9, 1.8, -4.3), plaster)
	_add_box(_apartment_root, Vector3(2.0, 3.8, 0.3), Vector3(3.5, 1.8, -4.3), plaster)
	_add_box(_apartment_root, Vector3(1.8, 1.15, 0.3), Vector3(1.6, 3.22, -4.3), plaster)
	_add_box(_apartment_root, Vector3(0.12, 2.7, 0.38), Vector3(0.7, 1.35, -4.3), frame_m)
	_add_box(_apartment_root, Vector3(0.12, 2.7, 0.38), Vector3(2.5, 1.35, -4.3), frame_m)
	_add_box(_apartment_root, Vector3(1.92, 0.12, 0.38), Vector3(1.6, 2.68, -4.3), frame_m)

	# Dark Outer Hallway behind Front Door
	var hall_m := StandardMaterial3D.new()
	hall_m.albedo_color = Color(0.05, 0.055, 0.075)
	hall_m.roughness = 0.6
	_add_box(_apartment_root, Vector3(5.4, 0.3, 6.5), Vector3(1.6, -0.15, -7.5), hall_m)
	_add_box(_apartment_root, Vector3(5.4, 0.3, 6.5), Vector3(1.6, 3.65, -7.5), hall_m)
	_add_box(_apartment_root, Vector3(5.4, 3.8, 0.3), Vector3(1.6, 1.8, -10.6), hall_m)
	_add_box(_apartment_root, Vector3(0.3, 3.8, 6.5), Vector3(-1.0, 1.8, -7.5), hall_m)
	_add_box(_apartment_root, Vector3(0.3, 3.8, 6.5), Vector3(4.2, 1.8, -7.5), hall_m)

	# Exterior Cyberpunk Cityscape + Giant Holographic Street Billboard visible during Shot 1 Fly-Through!
	var facade_s: Shader = load("res://shaders/skyscraper_facade.gdshader")
	for i in range(10):
		var fm := ShaderMaterial.new()
		fm.shader = facade_s
		fm.set_shader_parameter("base_color", Color(0.04, 0.06, 0.11))
		fm.set_shader_parameter("seed_offset", float(i) * 4.7)
		_add_box(_apartment_root, Vector3(11.0, 62.0, 11.0), Vector3(24.0 + float(i % 2) * 14.0, 6.0, -32.0 + float(i) * 8.0), fm)

	var holo_s: Shader = load("res://shaders/holo_sign.gdshader")
	var city_sign := MeshInstance3D.new()
	var csqm := QuadMesh.new()
	csqm.size = Vector2(9.0, 2.8)
	city_sign.mesh = csqm
	var csmat := ShaderMaterial.new()
	csmat.shader = holo_s
	csmat.set_shader_parameter("holo_color", Color(1.0, 0.22, 0.28))
	csmat.set_shader_parameter("opacity", 0.78)
	city_sign.material_override = csmat
	city_sign.position = Vector3(12.0, 4.4, -7.5)
	city_sign.rotation_degrees = Vector3(0, -18, 0)
	_apartment_root.add_child(city_sign)
	var city_lbl := Label3D.new()
	city_lbl.text = "B.O.O. CREDIT CORP\n\"OWN NOTHING. OWE EVERYTHING.\""
	city_lbl.font_size = 42
	city_lbl.outline_size = 10
	city_lbl.modulate = Color(1.0, 0.48, 0.42)
	city_lbl.position = Vector3(0, 0, 0.08)
	city_sign.add_child(city_lbl)

	# Cozy Rug & Dark Walnut Apartment Furniture
	var rug_m := StandardMaterial3D.new()
	rug_m.albedo_color = Color(0.14, 0.15, 0.20)
	rug_m.roughness = 0.92
	_add_box(_apartment_root, Vector3(3.6, 0.025, 2.6), Vector3(-1.3, 0.012, -2.1), rug_m)

	var dark_wood_mat := StandardMaterial3D.new()
	dark_wood_mat.albedo_color = Color(0.18, 0.14, 0.12)
	dark_wood_mat.roughness = 0.55
	var dark_chair_mat := StandardMaterial3D.new()
	dark_chair_mat.albedo_color = Color(0.14, 0.16, 0.22)
	dark_chair_mat.roughness = 0.50

	var desk := PropFactory.build_decor_glb("desk.glb", 0.92, 0.0)
	if desk != null:
		desk.position = Vector3(-1.4, 0.0, -3.2)
		desk.scale = Vector3(1.50, 1.0, 1.2)
		_tint_node_meshes(desk, dark_wood_mat)
		_apartment_root.add_child(desk)
	var mon := PropFactory.build_decor_glb("computerScreen.glb", 0.64, 180.0)
	if mon != null:
		mon.position = Vector3(-1.4, 0.92, -3.4)
		_apartment_root.add_child(mon)

	# Live Animated PC Screen (switches from blue work ledger to flashing RED SEIZURE ALERT at t=4.0s!)
	_pc_screen_mat = StandardMaterial3D.new()
	_pc_screen_mat.albedo_color = Color(0.10, 0.28, 0.42)
	_pc_screen_mat.emission_enabled = true
	_pc_screen_mat.emission = Color(0.22, 0.72, 1.0)
	_pc_screen_mat.emission_energy_multiplier = 1.6
	_pc_screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_box(_apartment_root, Vector3(0.60, 0.36, 0.02), Vector3(-1.4, 1.26, -3.31), _pc_screen_mat)
	_pc_screen_lbl = Label3D.new()
	_pc_screen_lbl.text = "SHIFT LOG #409\nOVERTIME: 14h 12m\nBALANCE: -$1,000,000"
	_pc_screen_lbl.font_size = 18
	_pc_screen_lbl.outline_size = 4
	_pc_screen_lbl.modulate = Color(0.85, 0.96, 1.0)
	_pc_screen_lbl.position = Vector3(-1.4, 1.26, -3.28)
	_apartment_root.add_child(_pc_screen_lbl)

	# Corner Glowing News TV playing live B.O.O. news feed!
	var tv := PropFactory.build_decor_glb("televisionModern.glb", 0.92, -35.0)
	if tv != null:
		tv.position = Vector3(2.9, 0.65, -3.1)
		_apartment_root.add_child(tv)
	_add_box(_apartment_root, Vector3(1.15, 0.65, 0.55), Vector3(2.9, 0.325, -3.1), dark_wood_mat)
	_tv_news_lbl = Label3D.new()
	_tv_news_lbl.text = "CITY NEWS // LIVE\nB.O.O. SEIZURES +420%"
	_tv_news_lbl.font_size = 22
	_tv_news_lbl.outline_size = 5
	_tv_news_lbl.modulate = Color(0.18, 0.94, 1.0)
	_tv_news_lbl.position = Vector3(2.72, 1.15, -2.84)
	_tv_news_lbl.rotation_degrees = Vector3(0, -35, 0)
	_apartment_root.add_child(_tv_news_lbl)

	var ch := PropFactory.build_decor_glb("chairDesk.glb", 1.02, 22.0)
	if ch != null:
		ch.position = Vector3(-2.3, 0.0, -2.0)
		_tint_node_meshes(ch, dark_chair_mat)
		_apartment_root.add_child(ch)
	var lamp := PropFactory.build_decor_glb("lampRoundFloor.glb", 1.72, 0.0)
	if lamp != null:
		lamp.position = Vector3(-3.6, 0.0, -3.4)
		_apartment_root.add_child(lamp)
	var bk := PropFactory.build_decor_glb("bookcaseClosed.glb", 2.2, 90.0)
	if bk != null:
		bk.position = Vector3(-3.9, 0.0, -1.6)
		_tint_node_meshes(bk, dark_wood_mat)
		_apartment_root.add_child(bk)
	var sofa := PropFactory.build_decor_glb("loungeSofa.glb", 0.98, -90.0)
	if sofa != null:
		sofa.position = Vector3(3.1, 0.0, 1.6)
		_apartment_root.add_child(sofa)
	var plant := PropFactory.build_decor_glb("pottedPlant.glb", 1.25, 0.0)
	if plant != null:
		plant.position = Vector3(3.5, 0.0, -1.6)
		_apartment_root.add_child(plant)

	# LIVING ANIMATED OFFICE WORKER (Suit.glb driven procedurally every frame!)
	var worker_ps: PackedScene = load("res://assets/models/robots/Suit.glb")
	if worker_ps != null:
		_worker = worker_ps.instantiate() as Node3D
		_worker.position = Vector3(-1.35, 0.0, -2.45)
		_worker.rotation_degrees = Vector3(0, 180, 0)
		_apartment_root.add_child(_worker)
		PropFactory.animate_human_pose(_worker, "typing", 0.0, 0.0)

	# Red Flashing B.O.O. Debt Recovery Terminal on West Wall
	_add_box(_apartment_root, Vector3(0.18, 1.55, 2.3), Vector3(-4.28, 1.65, 1.2), frame_m)
	var screen_mat := StandardMaterial3D.new()
	screen_mat.albedo_color = Color(0.28, 0.015, 0.025)
	screen_mat.emission_enabled = true
	screen_mat.emission = Color(1.0, 0.10, 0.12)
	screen_mat.emission_energy_multiplier = 1.6
	screen_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_box(_apartment_root, Vector3(0.05, 1.32, 2.04), Vector3(-4.17, 1.65, 1.2), screen_mat)

	var notice_lbl := Label3D.new()
	notice_lbl.text = "B.O.O. DEBT RECOVERY\n-------------------------\nOVERDUE: $1,000,000\nSTATUS: TERMINATED\n\nSEIZING ALL ASSETS\n& HUMAN BODY"
	notice_lbl.font_size = 34
	notice_lbl.outline_size = 8
	notice_lbl.modulate = Color(1.0, 0.94, 0.92)
	notice_lbl.position = Vector3(-4.12, 1.68, 1.2)
	notice_lbl.rotation_degrees = Vector3(0, 90, 0)
	_apartment_root.add_child(notice_lbl)

	# Steel Apartment Front Door inside the real doorway (z = -4.25)
	var door_mat := StandardMaterial3D.new()
	door_mat.albedo_color = Color(0.14, 0.16, 0.21)
	door_mat.metallic = 0.60
	door_mat.roughness = 0.34
	_door_panel = _add_box(_apartment_root, Vector3(1.74, 2.60, 0.14), Vector3(1.6, 1.30, -4.25), door_mat)

	# 3 Piercing Red Robot Targeting Lasers sweeping through the window/door onto the worker in Shot 2!
	_target_lasers = Node3D.new()
	_target_lasers.visible = false
	_apartment_root.add_child(_target_lasers)
	var las_mat := StandardMaterial3D.new()
	las_mat.albedo_color = Color(1.0, 0.08, 0.12, 0.92)
	las_mat.emission_enabled = true
	las_mat.emission = Color(1.0, 0.08, 0.12)
	las_mat.emission_energy_multiplier = 4.6
	las_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	las_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	for l_start in [Vector3(4.4, 2.2, 0.8), Vector3(4.4, 1.8, -0.5), Vector3(1.6, 2.3, -4.2)]:
		var dst := Vector3(-1.35, 1.25, -1.3)
		var lmi := MeshInstance3D.new()
		var lcm := CylinderMesh.new()
		lcm.top_radius = 0.015
		lcm.bottom_radius = 0.015
		lcm.height = l_start.distance_to(dst)
		lmi.mesh = lcm
		lmi.material_override = las_mat
		lmi.position = (l_start + dst) * 0.5
		_target_lasers.add_child(lmi)
		lmi.look_at(_apartment_root.to_global(dst), Vector3.UP)
		lmi.rotate_object_local(Vector3.RIGHT, PI * 0.5)

	# Towering Animated B.O.O. Security Robot Extraction Squad in the Hallway behind the Door!
	_breach_robots = Node3D.new()
	_breach_robots.position = Vector3(1.6, 0.0, -6.2)
	_breach_robots.visible = false
	_apartment_root.add_child(_breach_robots)
	var b1 := PropFactory.build_hunter_visual("sweeper")
	b1.position = Vector3(-0.45, 0.0, 0.0)
	b1.rotation_degrees = Vector3(0, 180, 0)
	_breach_robots.add_child(b1)
	_play_any_anim(b1, ["CharacterArmature|Walk", "CharacterArmature|Shoot", "CharacterArmature|Idle"])
	var b2 := PropFactory.build_hunter_visual("sniper")
	b2.position = Vector3(0.65, 0.0, -1.2)
	b2.rotation_degrees = Vector3(0, 180, 0)
	_breach_robots.add_child(b2)
	_play_any_anim(b2, ["CharacterArmature|Shoot", "CharacterArmature|Walk", "CharacterArmature|Idle"])

	# DRAMATIC SOUL EXTRACTION BEAM + RIPPED CYAN SOUL ORB (Triggers at t = 12.2s in Shot 3!)
	_extract_beam = MeshInstance3D.new()
	var ebcm := CylinderMesh.new()
	ebcm.top_radius = 0.14
	ebcm.bottom_radius = 0.28
	ebcm.height = 1.0
	ebcm.cap_top = false
	ebcm.cap_bottom = false
	_extract_beam.mesh = ebcm
	var ebmat := ShaderMaterial.new()
	ebmat.shader = load("res://shaders/godray.gdshader")
	ebmat.set_shader_parameter("beam_color", Color(0.14, 0.96, 1.0))
	ebmat.set_shader_parameter("intensity", 0.42)
	_extract_beam.material_override = ebmat
	_extract_beam.visible = false
	_apartment_root.add_child(_extract_beam)

	_ripped_soul_orb = PropFactory.build_ghost_orb()
	_ripped_soul_orb.scale = Vector3.ONE * 0.72
	_ripped_soul_orb.visible = false
	_apartment_root.add_child(_ripped_soul_orb)

	# Cinematic Warm-vs-Cool Apartment Lighting
	var warm_lamp := OmniLight3D.new()
	warm_lamp.light_color = Color(1.0, 0.72, 0.38)
	warm_lamp.light_energy = 4.2
	warm_lamp.omni_range = 9.0
	warm_lamp.position = Vector3(-3.1, 2.0, -2.9)
	_apartment_root.add_child(warm_lamp)

	var pc_blue := OmniLight3D.new()
	pc_blue.light_color = Color(0.32, 0.78, 1.0)
	pc_blue.light_energy = 2.6
	pc_blue.omni_range = 5.5
	pc_blue.position = Vector3(-1.4, 1.5, -2.7)
	_apartment_root.add_child(pc_blue)

	_red_mail_light = OmniLight3D.new()
	_red_mail_light.light_color = Color(1.0, 0.14, 0.16)
	_red_mail_light.light_energy = 0.8
	_red_mail_light.omni_range = 4.5
	_red_mail_light.position = Vector3(-3.4, 1.7, 1.2)
	_apartment_root.add_child(_red_mail_light)

	var fill_l := OmniLight3D.new()
	fill_l.light_color = Color(0.55, 0.70, 0.95)
	fill_l.light_energy = 1.6
	fill_l.omni_range = 12.0
	fill_l.position = Vector3(1.5, 2.8, 1.0)
	_apartment_root.add_child(fill_l)

	_siren_light = OmniLight3D.new()
	_siren_light.light_color = Color(1.0, 0.10, 0.12)
	_siren_light.light_energy = 0.0
	_siren_light.omni_range = 18.0
	_siren_light.position = Vector3(1.6, 2.4, -5.0)
	_apartment_root.add_child(_siren_light)


func _build_awakening_set() -> void:
	_awakening_root = Node3D.new()
	_awakening_root.position = Vector3(140.0, 0.0, 0.0)
	add_child(_awakening_root)

	var floor_m := ShaderMaterial.new()
	floor_m.shader = load("res://shaders/office_floor.gdshader")
	floor_m.set_shader_parameter("stripe_color", Color(0.12, 0.94, 1.0))

	var wall_m := ShaderMaterial.new()
	wall_m.shader = load("res://shaders/arch_wall.gdshader")
	wall_m.set_shader_parameter("wall_color", Color(0.06, 0.075, 0.11))
	wall_m.set_shader_parameter("trim_glow", Color(0.12, 0.92, 1.0))
	wall_m.set_shader_parameter("glow_strength", 1.2)

	var rack_m := ShaderMaterial.new()
	rack_m.shader = load("res://shaders/server_rack.gdshader")
	rack_m.set_shader_parameter("led_primary", Color(1.0, 0.22, 0.18))

	_add_box(_awakening_root, Vector3(14.0, 0.3, 14.0), Vector3(0, -0.15, 0), floor_m)
	_add_box(_awakening_root, Vector3(14.0, 0.3, 14.0), Vector3(0, 6.2, 0), wall_m)
	_add_box(_awakening_root, Vector3(14.0, 6.4, 0.3), Vector3(0, 3.1, -6.5), wall_m)
	_add_box(_awakening_root, Vector3(0.3, 6.4, 14.0), Vector3(-6.8, 3.1, 0), wall_m)
	_add_box(_awakening_root, Vector3(0.3, 6.4, 14.0), Vector3(6.8, 3.1, 0), wall_m)
	for rx in [-4.0, -2.2, 2.2, 4.0]:
		_add_box(_awakening_root, Vector3(1.3, 4.2, 1.0), Vector3(rx, 2.1, -5.6), rack_m)

	var beam := MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.6
	bcm.bottom_radius = 3.8
	bcm.height = 6.0
	bcm.cap_top = false
	bcm.cap_bottom = false
	beam.mesh = bcm
	var gmat := ShaderMaterial.new()
	gmat.shader = load("res://shaders/godray.gdshader")
	gmat.set_shader_parameter("beam_color", Color(0.14, 0.92, 1.0))
	gmat.set_shader_parameter("intensity", 0.22)
	beam.material_override = gmat
	beam.position = Vector3(0.0, 3.0, -1.6)
	_awakening_root.add_child(beam)

	var ped_m := StandardMaterial3D.new()
	ped_m.albedo_color = Color(0.08, 0.10, 0.15)
	ped_m.metallic = 0.85
	ped_m.roughness = 0.22
	var ped := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 1.15
	pm.bottom_radius = 1.35
	pm.height = 0.32
	ped.mesh = pm
	ped.material_override = ped_m
	ped.position = Vector3(1.1, 0.16, -2.0)
	_awakening_root.add_child(ped)

	_holo_pivot = Node3D.new()
	_holo_pivot.position = Vector3(1.1, 0.34, -2.0)
	_holo_pivot.scale = Vector3.ONE * 1.15
	_awakening_root.add_child(_holo_pivot)
	_holo_pivot.add_child(PropFactory.build_humanity_hologram(false, false))

	_orb_pivot = Node3D.new()
	_orb_pivot.position = Vector3(-1.35, 1.65, 0.1)
	_orb_pivot.scale = Vector3.ONE * 1.15
	_awakening_root.add_child(_orb_pivot)
	_orb_pivot.add_child(PropFactory.build_ghost_orb())

	var lbl := Label3D.new()
	lbl.text = "SUBJECT #409 // BODY CONFISCATED\n0 / 5 PARTS RECLAIMED\nDEBT BALANCE: $1,000,000"
	lbl.font_size = 38
	lbl.outline_size = 10
	lbl.modulate = Color(1.0, 0.32, 0.26)
	lbl.position = Vector3(1.1, 2.95, -2.0)
	_awakening_root.add_child(lbl)

	var cyan_l := OmniLight3D.new()
	cyan_l.light_color = Color(0.14, 0.96, 1.0)
	cyan_l.light_energy = 4.6
	cyan_l.omni_range = 12.0
	cyan_l.position = Vector3(-1.2, 2.2, 0.8)
	_awakening_root.add_child(cyan_l)

	var red_l := OmniLight3D.new()
	red_l.light_color = Color(1.0, 0.22, 0.20)
	red_l.light_energy = 3.5
	red_l.omni_range = 10.0
	red_l.position = Vector3(1.4, 2.4, -1.2)
	_awakening_root.add_child(red_l)


func _play_any_anim(node: Node, names: Array[String]) -> void:
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is AnimationPlayer:
			var ap := c as AnimationPlayer
			for nm in names:
				if ap.has_animation(nm):
					ap.play(nm)
					return
		for ch in c.get_children():
			stack.append(ch)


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
	tw.tween_property(_fade_rect, "color:a", 0.0, 0.75)


func _tint_node_meshes(node: Node, mat: Material) -> void:
	var stack: Array[Node] = [node]
	while not stack.is_empty():
		var c: Node = stack.pop_back()
		if c is MeshInstance3D:
			(c as MeshInstance3D).material_override = mat
		for ch in c.get_children():
			stack.append(ch)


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
			_subtitle_lbl.text = "Another 14-hour shift behind a glowing screen. Outside, the city belongs to B.O.O. Credit Corp."
		2:
			_chapter_lbl.text = "INCOMING NOTICE  //  B.O.O. DEBT RECOVERY"
			_subtitle_lbl.text = "\"OVERDUE DEBT: $1,000,000. COLLATERAL SEIZURE AUTHORIZED — WE ARE TAKING EVERYTHING. INCLUDING YOUR BODY.\""
			AudioFX.play_sfx("hijack_beep", 0.02, 1.2)
			if _red_mail_light != null:
				_red_mail_light.light_energy = 3.8
			if _worker != null:
				var tw_w := create_tween()
				tw_w.set_parallel(true)
				tw_w.tween_property(_worker, "position", Vector3(-1.55, 0.0, -1.25), 0.75).set_ease(Tween.EASE_OUT)
				tw_w.tween_property(_worker, "rotation_degrees", Vector3(0, -82, 0), 0.55)
		3:
			_chapter_lbl.text = "CONTAINMENT BREACH  //  SOUL EXTRACTION IN PROGRESS"
			_subtitle_lbl.text = "B.O.O. Extraction Robots blast your door open and rip your consciousness straight out of your body."
			AudioFX.play_sfx("robot_explode", 0.04, 2.2)
			AudioFX.play_sfx("glass", 0.06, 2.0)
			_breach_robots.visible = true
			if _target_lasers != null:
				_target_lasers.visible = false
			if _worker != null:
				var tw_r := create_tween()
				tw_r.set_parallel(true)
				tw_r.tween_property(_worker, "position", Vector3(-1.35, 0.0, -0.55), 0.55).set_ease(Tween.EASE_OUT)
				tw_r.tween_property(_worker, "rotation_degrees", Vector3(0, 148, 0), 0.35)
			FxSpawner.spawn_shockwave_ring(_apartment_root, Vector3(1.6, 0.08, -4.0), 2.2, Color(1.0, 0.28, 0.14))
			FxSpawner.spawn_puff(_apartment_root, Vector3(1.6, 1.3, -4.0), Color(1.0, 0.52, 0.14), 10, 0.26)
			FxSpawner.spawn_paper_burst(_apartment_root, Vector3(1.2, 1.5, -3.4), 22, Vector3(-0.3, 0.6, 1.0))
			var tw := create_tween()
			tw.set_parallel(true)
			tw.tween_property(_door_panel, "position", Vector3(2.8, 0.18, -0.8), 0.36).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
			tw.tween_property(_door_panel, "rotation_degrees", Vector3(88, 24, -12), 0.36)
			tw.tween_property(_breach_robots, "position", Vector3(1.5, 0.0, -3.1), 2.0).set_ease(Tween.EASE_OUT)
		4:
			_chapter_lbl.text = "B.O.O. TOWER  //  AWAKENING AS A POLTERGEIST"
			_subtitle_lbl.text = "No body. No debt. Possess their skyscraper, rack up $1,000,000 in damages — and take yourself back."
			AudioFX.play_sfx("hijack_in", 0.02, 2.2)
			AudioFX.set_slowmo_intensity(0.18)
			_glitch_rect.color.a = 0.0


func _trigger_soul_extraction() -> void:
	if _extraction_triggered:
		return
	_extraction_triggered = true
	AudioFX.play_sfx("zap", 0.04, 2.8)
	AudioFX.play_sfx("hijack_in", 0.02, 2.4)
	if _worker != null:
		# Dissolve worker's physical body into glowing crimson confiscated data hologram!
		var holo_m := PropFactory.make_hologram_material(Color(1.0, 0.18, 0.24), 0.65)
		_tint_node_meshes(_worker, holo_m)
		FxSpawner.spawn_puff(_apartment_root, _worker.position + Vector3(0, 1.2, 0), Color(0.14, 0.96, 1.0), 10, 0.24)
		FxSpawner.spawn_puff(_apartment_root, _worker.position + Vector3(0, 1.2, 0), Color(1.0, 0.20, 0.24), 8, 0.22)
	if _extract_beam != null:
		_extract_beam.visible = true
	if _ripped_soul_orb != null:
		_ripped_soul_orb.visible = true
		_ripped_soul_orb.position = Vector3(-1.35, 1.35, -0.55)


func _process(delta: float) -> void:
	if _finished:
		return
	_elapsed += delta

	# Live cycling TV ticker
	if _tv_news_lbl != null:
		var news_idx := int(_elapsed * 0.5) % 2
		_tv_news_lbl.text = "CITY NEWS // LIVE\nB.O.O. SEIZURES +420%" if news_idx == 0 else "B.O.O. ALERT // DISTRICT 09\nEXTRACTION SQUAD ACTIVE"

	if _elapsed >= 5.8 and _stage == 1:
		_enter_stage(2)
	elif _elapsed >= 10.0 and _stage == 2:
		_enter_stage(3)
	elif _elapsed >= 15.4 and _stage == 3:
		_enter_stage(4)
	elif _elapsed >= 20.4:
		_finish_intro()
		return

	match _stage:
		1:
			# Shot 1: Smooth Rainy Night City Fly-Through straight through the East Window into the living room!
			var t := clampf(_elapsed / 5.8, 0.0, 1.0)
			var ease_t := 1.0 - pow(1.0 - t, 2.4)
			_cam.global_position = Vector3(lerpf(12.2, 0.85, ease_t), lerpf(2.45, 1.68, ease_t), lerpf(2.2, 0.55, ease_t))
			_cam.look_at(Vector3(-1.35, 1.25, -2.55), Vector3.UP)

			# At t=3.8s: Incoming red B.O.O. alert flashes PC monitor + worker snaps his head left!
			var head_turn := 0.0
			if _elapsed >= 3.8:
				if not _alert_triggered:
					_alert_triggered = true
					AudioFX.play_sfx("hijack_beep", 0.02, 1.4)
					if _pc_screen_mat != null:
						_pc_screen_mat.emission = Color(1.0, 0.14, 0.14)
						_pc_screen_mat.albedo_color = Color(0.45, 0.02, 0.02)
					if _pc_screen_lbl != null:
						_pc_screen_lbl.text = "!! ALERT !!\nB.O.O. SEIZURE\nDEBT: $1,000,000"
						_pc_screen_lbl.modulate = Color(1.0, 0.92, 0.90)
					if _red_mail_light != null:
						_red_mail_light.light_energy = 3.2
				head_turn = lerpf(0.0, 46.0, clampf((_elapsed - 3.8) / 0.45, 0.0, 1.0))
			if _worker != null:
				_worker.rotation_degrees.y = 180.0 - head_turn * 0.65
				PropFactory.animate_human_pose(_worker, "typing", _elapsed, head_turn * 0.35)
		2:
			var t := clampf((_elapsed - 5.8) / 4.2, 0.0, 1.0)
			_cam.global_position = Vector3(lerpf(-0.5, -1.65, t), 1.65, lerpf(2.2, 1.45, t))
			_cam.look_at(Vector3(-3.8, 1.55, 0.8), Vector3.UP)
			_glitch_rect.color.a = 0.06 * (0.5 + 0.5 * sin(_elapsed * 16.0))
			if _worker != null:
				PropFactory.animate_human_pose(_worker, "alert_stand", _elapsed, 0.0)
			# At t=8.0s: 3 piercing red targeting lasers lock onto the worker + siren flickers under the door!
			if _elapsed >= 8.0:
				if not _lasers_triggered:
					_lasers_triggered = true
					AudioFX.play_sfx("hijack_beep", 0.02, 2.0)
				if _target_lasers != null:
					_target_lasers.visible = true
				_siren_light.light_energy = 5.5 * (0.5 + 0.5 * sin(_elapsed * 20.0))
		3:
			var t := clampf((_elapsed - 10.0) / 5.4, 0.0, 1.0)
			_siren_light.light_energy = 11.0 * (0.5 + 0.5 * sin(_elapsed * 22.0))
			var shake := Vector3(randf_range(-0.06, 0.06), randf_range(-0.06, 0.06), 0.0) * (1.0 - t * 0.4)
			_cam.global_position = Vector3(lerpf(-0.55, 0.45, t), lerpf(1.62, 1.78, t), lerpf(1.85, 0.65, t)) + shake
			_cam.look_at(Vector3(lerpf(1.2, -0.35, t), 1.45, lerpf(-3.2, -1.2, t)), Vector3.UP)

			if _elapsed >= 12.2:
				_trigger_soul_extraction()
				var et := clampf((_elapsed - 12.2) / 3.0, 0.0, 1.0)
				if _worker != null:
					_worker.position.y = lerpf(0.0, 0.52, clampf(et * 1.4, 0.0, 1.0))
					PropFactory.animate_human_pose(_worker, "soul_ripped", _elapsed, 0.0)
				var beam_start := Vector3(1.1, 1.65, -3.1)
				var chest_pos := Vector3(-1.35, 1.25 + lerpf(0.0, 0.52, clampf(et * 1.4, 0.0, 1.0)), -0.55)
				if _extract_beam != null:
					_extract_beam.position = (beam_start + chest_pos) * 0.5
					_extract_beam.look_at(_apartment_root.to_global(chest_pos), Vector3.UP)
					_extract_beam.rotate_object_local(Vector3.RIGHT, PI * 0.5)
					_extract_beam.scale = Vector3(1.0 + sin(_elapsed * 24.0) * 0.15, beam_start.distance_to(chest_pos), 1.0 + sin(_elapsed * 24.0) * 0.15)
				if _ripped_soul_orb != null:
					# Glowing cyan Poltergeist Soul Orb physically pulled OUT of chest toward the containment beam!
					_ripped_soul_orb.position = chest_pos.lerp(beam_start + Vector3(0, 0.35, 0.4), et * 0.82)
					_ripped_soul_orb.rotate_y(delta * 5.0)
				_glitch_rect.color = Color(0.14, 0.92, 1.0, clampf((et - 0.65) * 2.4, 0.0, 0.82)) if et > 0.65 else Color(1.0, 0.12, 0.14, 0.10 * (0.5 + 0.5 * sin(_elapsed * 28.0)))
			else:
				if _worker != null:
					PropFactory.animate_human_pose(_worker, "shocked_recoil", _elapsed, 0.0)
				_glitch_rect.color.a = 0.08 * (0.5 + 0.5 * sin(_elapsed * 24.0))
		4:
			var t := clampf((_elapsed - 15.4) / 5.0, 0.0, 1.0)
			var base := _awakening_root.global_position
			var ang := lerpf(-0.52, 0.45, t)
			_cam.global_position = base + Vector3(sin(ang) * 4.5, 1.85, cos(ang) * 4.5)
			_cam.look_at(base + Vector3(0.0, 1.45, -1.1), Vector3.UP)
			_orb_pivot.rotate_y(delta * 2.4)
			_orb_pivot.position.y = 1.65 + sin(_elapsed * 3.5) * 0.12
			_holo_pivot.rotate_y(delta * 0.85)
			if t > 0.84:
				_fade_rect.color.a = clampf((t - 0.84) / 0.16, 0.0, 1.0)


func _finish_intro() -> void:
	if _finished:
		return
	_finished = true
	GameManager.intro_seen = true
	GameManager.save_progress()
	emit_signal("intro_finished")
