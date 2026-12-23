extends Node3D

var _arena: OfficeArena = null
var _player: PlayerController = null
var _hud: HudController = null
var _menu: MenuController = null
var _world_env: WorldEnvironment = null
var _menu_cam: Camera3D = null
var _menu_cam_angle: float = 0.0
var _in_menu: bool = true


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_environment()
	_setup_menu_camera()
	_setup_menu()
	GameManager.player_died.connect(_on_player_died)
	_enter_main_menu()


func _process(delta: float) -> void:
	if _in_menu and _menu_cam != null:
		_menu_cam_angle += delta * 0.14
		# Cinematic slow glide through the 3-story sunlit atrium facing the 3rd-floor Soul Vault!
		var cam_x := sin(_menu_cam_angle) * 9.5
		var cam_y := 5.4 + sin(_menu_cam_angle * 1.4) * 1.8
		var cam_z := 2.0 + cos(_menu_cam_angle * 0.7) * 6.0
		_menu_cam.global_position = Vector3(cam_x, cam_y, cam_z)
		_menu_cam.look_at(Vector3(0.0, 10.8, -44.0), Vector3.UP)


func _input(event: InputEvent) -> void:
	if _in_menu:
		return

	if event.is_action_pressed("restart_floor") and not get_tree().paused:
		_start_new_floor(false)
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if GameManager.is_floor_complete:
			_enter_main_menu()
		elif get_tree().paused:
			_resume_game()
		else:
			_pause_game()


func _setup_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.08, 0.20, 0.52)
	sky_mat.sky_horizon_color = Color(1.0, 0.52, 0.26)
	sky_mat.ground_bottom_color = Color(0.10, 0.12, 0.20)
	sky_mat.ground_horizon_color = Color(0.92, 0.46, 0.24)
	sky_mat.sun_angle_max = 20.0

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.05
	env.glow_enabled = true
	env.glow_intensity = 0.68
	env.glow_bloom = 0.24
	env.glow_hdr_threshold = 1.02
	env.fog_enabled = true
	env.fog_light_color = Color(0.98, 0.62, 0.40)
	env.fog_density = 0.0022
	env.volumetric_fog_density = 0.0065
	env.volumetric_fog_albedo = Color(1.0, 0.80, 0.62)
	env.volumetric_fog_emission = Color(0.15, 0.35, 0.50)
	env.volumetric_fog_emission_energy = 0.08

	_world_env = WorldEnvironment.new()
	_world_env.environment = env
	add_child(_world_env)
	_apply_graphics_quality(GameManager.graphics_quality)

	# Warm golden sunset sunlight streaming through 3-story panoramic windows
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-26.0, -64.0, 0.0)
	sun.light_color = Color(1.0, 0.86, 0.68)
	sun.light_energy = 1.65
	sun.shadow_enabled = true
	sun.shadow_bias = 0.025
	add_child(sun)

	# Cool Mirror's Edge sky fill light
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-60.0, 122.0, 0.0)
	fill.light_color = Color(0.62, 0.86, 1.0)
	fill.light_energy = 0.45
	fill.shadow_enabled = false
	add_child(fill)


func _apply_graphics_quality(level: int) -> void:
	if _world_env == null or _world_env.environment == null:
		return
	var env := _world_env.environment
	match level:
		0: # Low (Max FPS)
			env.ssr_enabled = false
			env.ssao_enabled = false
			env.ssil_enabled = false
			env.volumetric_fog_enabled = false
			env.glow_enabled = false
		1: # Medium
			env.ssr_enabled = false
			env.ssao_enabled = true
			env.ssao_radius = 1.4
			env.ssao_intensity = 1.5
			env.ssil_enabled = false
			env.volumetric_fog_enabled = false
			env.glow_enabled = true
		_: # High / Ultra (Default — SSR + SSIL + SSAO + Volumetric Fog + Glow!)
			env.ssr_enabled = true
			env.ssr_max_steps = 32
			env.ssao_enabled = true
			env.ssao_radius = 1.6
			env.ssao_intensity = 1.8
			env.ssil_enabled = true
			env.ssil_intensity = 0.85
			env.volumetric_fog_enabled = true
			env.glow_enabled = true


func _setup_menu_camera() -> void:
	_menu_cam = Camera3D.new()
	_menu_cam.fov = 72.0
	_menu_cam.far = 340.0
	add_child(_menu_cam)


func _setup_menu() -> void:
	_menu = MenuController.new()
	add_child(_menu)
	_menu.start_game_requested.connect(func(): _start_new_floor(false))
	_menu.resume_game_requested.connect(_resume_game)
	_menu.restart_game_requested.connect(func(): _start_new_floor(false))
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

	for child in get_children():
		if child is RigidBody3D or child is ComicPopup or child is MeshInstance3D:
			child.queue_free()


func _enter_main_menu() -> void:
	get_tree().paused = false
	_in_menu = true
	Engine.time_scale = 1.0
	_clear_play_objects()

	# Build the live sunlit 3-floor atrium as the animated 3D Main Menu background!
	_arena = OfficeArena.new()
	add_child(_arena)
	_arena.build_floor()

	_menu_cam.current = true
	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.65) # Atmospheric bassy Synthwave in Main Menu!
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


func _start_new_floor(keep_deaths: bool) -> void:
	get_tree().paused = false
	_in_menu = false
	_menu.show_screen(MenuController.Screen.NONE)
	_clear_play_objects()

	_arena = OfficeArena.new()
	add_child(_arena)
	var enemy_count := _arena.build_floor()

	_player = PlayerController.new()
	_player.position = Vector3(0.0, 0.4, 15.0)
	add_child(_player)

	_hud = HudController.new()
	add_child(_hud)
	_hud.bind_player(_player)
	_hud.restart_requested.connect(func(): _start_new_floor(false))
	_hud.main_menu_requested.connect(_enter_main_menu)

	GameManager.start_floor(enemy_count, keep_deaths)


func _on_player_died(_reason: String) -> void:
	var tw := create_tween()
	tw.tween_interval(0.32)
	tw.tween_callback(func():
		if not _in_menu:
			_start_new_floor(true)
	)
