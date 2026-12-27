extends Node3D

var _arena: OfficeArena = null
var _player: PlayerController = null
var _hud: HudController = null
var _menu: MenuController = null
var _elevator_ride: ElevatorRide = null
var _intro_cutscene: IntroCutscene = null
var _world_env: WorldEnvironment = null
var _moon_light: DirectionalLight3D = null
var _menu_cam: Camera3D = null
var _menu_cam_angle: float = 0.0
var _in_menu: bool = true
var _in_elevator: bool = false
var _in_intro: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_environment()
	_setup_menu_camera()
	_setup_menu()
	GameManager.player_died.connect(_on_player_died)
	GameManager.elevator_entered.connect(_on_elevator_entered)
	_enter_main_menu()


func _exit_tree() -> void:
	PropFactory.clear_cache()
	FxSpawner.clear_cache()
	OfficeArena.clear_cache()
	BreakableGlass.clear_cache()


func _process(delta: float) -> void:
	if _in_menu and _menu_cam != null:
		_menu_cam_angle += delta * 0.14
		var cam_x := sin(_menu_cam_angle) * 14.0
		var cam_y := 7.4 + sin(_menu_cam_angle * 1.4) * 2.4
		var cam_z := 6.0 + cos(_menu_cam_angle * 0.7) * 8.0
		_menu_cam.global_position = Vector3(cam_x, cam_y, cam_z)
		_menu_cam.look_at(Vector3(0.0, 13.5, -68.0), Vector3.UP)


func _input(event: InputEvent) -> void:
	if _in_menu or _in_elevator or _in_intro:
		return

	if event.is_action_pressed("open_market") and _hud != null and _player != null:
		if _hud.is_shop_open:
			_hud.close_ingame_shop()
		elif not get_tree().paused:
			var near_term := (_arena != null and _arena.market_terminal != null and _arena.market_terminal.is_player_near())
			var in_lobby := _player.global_position.z >= 18.0
			if near_term or in_lobby:
				_hud.open_ingame_shop()
			else:
				ComicPopup.spawn(self, _player.global_position + Vector3(0, 1.7, 0), "BLACK MARKET AVAILABLE IN LOBBY / ELEVATOR", Color(1.0, 0.84, 0.14), 68)
		return

	if event.is_action_pressed("restart_floor") and not get_tree().paused:
		_start_sector(GameManager.current_sector, GameManager.current_sector > 1)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _hud != null and _hud.is_shop_open:
			_hud.close_ingame_shop()
		elif GameManager.is_floor_complete:
			_enter_main_menu()
		elif get_tree().paused:
			_resume_game()
		else:
			_pause_game()


func _setup_environment() -> void:
	# Neon-Noir Cyberpunk Night Skyscraper Atmosphere!
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.01, 0.015, 0.045)
	sky_mat.sky_horizon_color = Color(0.08, 0.05, 0.16)
	sky_mat.ground_bottom_color = Color(0.01, 0.01, 0.03)
	sky_mat.ground_horizon_color = Color(0.06, 0.04, 0.12)
	sky_mat.sun_angle_max = 10.0

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.16, 0.22, 0.34)
	env.ambient_light_energy = 0.38
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.08
	env.glow_enabled = true
	env.glow_intensity = 0.52
	env.glow_bloom = 0.14
	env.glow_hdr_threshold = 1.15
	env.fog_enabled = true
	env.fog_light_color = Color(0.07, 0.09, 0.18)
	env.fog_density = 0.0014
	env.volumetric_fog_density = 0.006
	env.volumetric_fog_albedo = Color(0.24, 0.48, 0.72)
	env.volumetric_fog_emission = Color(0.03, 0.12, 0.22)
	env.volumetric_fog_emission_energy = 0.08

	_world_env = WorldEnvironment.new()
	_world_env.environment = env
	add_child(_world_env)
	_apply_graphics_quality(GameManager.graphics_quality)

	# Crisp Neon-Noir Moonlight + Warm Cyberpunk Horizon Rim Light!
	_moon_light = DirectionalLight3D.new()
	_moon_light.rotation_degrees = Vector3(-34.0, -58.0, 0.0)
	_moon_light.light_color = Color(0.68, 0.86, 1.0)
	_moon_light.light_energy = 1.25
	_moon_light.shadow_enabled = true
	_moon_light.shadow_bias = 0.025
	add_child(_moon_light)

	var neon_rim := DirectionalLight3D.new()
	neon_rim.rotation_degrees = Vector3(-22.0, 128.0, 0.0)
	neon_rim.light_color = Color(1.0, 0.42, 0.55)
	neon_rim.light_energy = 0.65
	neon_rim.shadow_enabled = false
	add_child(neon_rim)


func _apply_graphics_quality(level: int) -> void:
	if _world_env == null or _world_env.environment == null:
		return
	var env := _world_env.environment
	match level:
		0:
			env.ssr_enabled = false
			env.ssao_enabled = false
			env.ssil_enabled = false
			env.volumetric_fog_enabled = false
			env.glow_enabled = false
		1:
			env.ssr_enabled = false
			env.ssao_enabled = true
			env.ssao_radius = 1.4
			env.ssao_intensity = 1.6
			env.ssil_enabled = false
			env.volumetric_fog_enabled = false
			env.glow_enabled = true
		_:
			env.ssr_enabled = true
			env.ssr_max_steps = 32
			env.ssao_enabled = true
			env.ssao_radius = 1.6
			env.ssao_intensity = 1.9
			env.ssil_enabled = true
			env.ssil_intensity = 0.95
			env.volumetric_fog_enabled = true
			env.glow_enabled = true


func _setup_menu_camera() -> void:
	_menu_cam = Camera3D.new()
	_menu_cam.fov = 72.0
	_menu_cam.far = 480.0
	add_child(_menu_cam)


func _setup_menu() -> void:
	_menu = MenuController.new()
	add_child(_menu)
	_menu.start_game_requested.connect(func():
		if not GameManager.intro_seen:
			_play_intro_then_start()
		else:
			_start_sector(1, false)
	)
	_menu.replay_intro_requested.connect(_play_intro_then_start)
	_menu.start_sector2_requested.connect(func(): _start_sector(2, false))
	_menu.resume_game_requested.connect(_resume_game)
	_menu.restart_game_requested.connect(func(): _start_sector(GameManager.current_sector, GameManager.current_sector > 1))
	_menu.main_menu_requested.connect(_enter_main_menu)
	_menu.graphics_quality_changed.connect(_apply_graphics_quality)


func _clear_play_objects() -> void:
	if _arena != null and is_instance_valid(_arena):
		_arena.queue_free()
		_arena = null
	if _player != null and is_instance_valid(_player):
		_player.queue_free()
		_player = null
	if _hud != null and is_instance_valid(_hud):
		_hud.queue_free()
		_hud = null
	if _elevator_ride != null and is_instance_valid(_elevator_ride):
		_elevator_ride.queue_free()
		_elevator_ride = null
	if _intro_cutscene != null and is_instance_valid(_intro_cutscene):
		_intro_cutscene.queue_free()
		_intro_cutscene = null

	for child in get_children():
		if child is RigidBody3D or child is ComicPopup or child is MeshInstance3D:
			child.queue_free()


func _play_intro_then_start() -> void:
	get_tree().paused = false
	_in_menu = false
	_in_elevator = false
	_in_intro = true
	_menu.show_screen(MenuController.Screen.NONE)
	_clear_play_objects()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	_intro_cutscene = IntroCutscene.new()
	add_child(_intro_cutscene)
	_intro_cutscene.intro_finished.connect(func():
		_in_intro = false
		_start_sector(1, false)
	)


func _enter_main_menu() -> void:
	get_tree().paused = false
	_in_menu = true
	_in_elevator = false
	_in_intro = false
	Engine.time_scale = 1.0
	_clear_play_objects()

	_arena = OfficeArena.new()
	add_child(_arena)
	_arena.build_sector(1, true) # Decorative only: zero live AI/rigidbody churn in Main Menu!

	if _world_env != null and _world_env.environment != null:
		_world_env.environment.ambient_light_energy = 0.55
	if _moon_light != null:
		_moon_light.light_energy = 1.25

	_menu_cam.current = true
	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.28)
	AudioFX.set_hype_level(0.0)
	_menu.show_screen(MenuController.Screen.MAIN)


func _pause_game() -> void:
	get_tree().paused = true
	Engine.time_scale = 1.0
	AudioFX.set_slowmo_intensity(0.85)
	_menu.show_screen(MenuController.Screen.PAUSE)


func _resume_game() -> void:
	get_tree().paused = false
	AudioFX.set_slowmo_intensity(0.0)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _start_sector(sector_num: int, keep_progress: bool) -> void:
	get_tree().paused = false
	_in_menu = false
	_in_elevator = false
	_in_intro = false
	_menu.show_screen(MenuController.Screen.NONE)
	_clear_play_objects()

	# Pre-set boss_alive & roll Roguelike Floor Mutator BEFORE building arena!
	GameManager.boss_alive = true
	GameManager.current_sector = sector_num
	GameManager.roll_mutator(sector_num)

	# Blackout Protocol mutator dramatically dims ambient & moonlight so neon glows pop!
	var is_blackout := GameManager.get_mutator_id() == "blackout"
	if _world_env != null and _world_env.environment != null:
		_world_env.environment.ambient_light_energy = 0.14 if is_blackout else 0.55
	if _moon_light != null:
		_moon_light.light_energy = 0.28 if is_blackout else 1.25

	_arena = OfficeArena.new()
	add_child(_arena)
	var enemy_count := _arena.build_sector(sector_num)

	_player = PlayerController.new()
	_player.position = Vector3(0.0, 0.4, 44.0)
	add_child(_player)

	_hud = HudController.new()
	add_child(_hud)
	_hud.bind_player(_player)
	_hud.restart_requested.connect(func(): _start_sector(1, false))
	_hud.main_menu_requested.connect(_enter_main_menu)

	GameManager.start_sector(sector_num, enemy_count, true, keep_progress)
	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.0)


func _on_elevator_entered() -> void:
	_in_elevator = true
	_clear_play_objects()
	_elevator_ride = ElevatorRide.new()
	add_child(_elevator_ride)
	_elevator_ride.perk_chosen.connect(func(perk_id: String):
		GameManager.add_perk(perk_id)
		_start_sector(2, true) # BASS DROP straight into Sector 2: Neon Restaurant Kitchen!
	)


func _on_player_died(_reason: String) -> void:
	var tw := create_tween()
	tw.tween_interval(0.32)
	tw.tween_callback(func():
		if not _in_menu and not _in_elevator:
			_start_sector(GameManager.current_sector, true)
	)
