extends Node3D

var _arena: OfficeArena = null
var _player: PlayerController = null
var _hud: HudController = null


func _ready() -> void:
	_setup_environment()
	GameManager.player_died.connect(_on_player_died)
	_start_new_floor(false)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("restart_floor"):
		_start_new_floor(false)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _setup_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.10, 0.24, 0.56)
	sky_mat.sky_horizon_color = Color(1.0, 0.56, 0.30)
	sky_mat.ground_bottom_color = Color(0.14, 0.16, 0.24)
	sky_mat.ground_horizon_color = Color(0.95, 0.50, 0.28)
	sky_mat.sun_angle_max = 22.0

	var sky := Sky.new()
	sky.sky_material = sky_mat

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.ssao_enabled = true
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.8
	env.glow_enabled = true
	env.glow_intensity = 0.65
	env.glow_bloom = 0.22
	env.glow_hdr_threshold = 1.05
	env.fog_enabled = true
	env.fog_light_color = Color(0.95, 0.64, 0.45)
	env.fog_density = 0.0028

	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	# Warm golden sunset sunlight streaming through the panoramic skyscraper windows!
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28.0, -64.0, 0.0)
	sun.light_color = Color(1.0, 0.88, 0.74)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	sun.shadow_bias = 0.03
	add_child(sun)

	# Subtle cool cyan interior fill light for Mirror's Edge contrast
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-62.0, 125.0, 0.0)
	fill.light_color = Color(0.68, 0.88, 1.0)
	fill.light_energy = 0.42
	fill.shadow_enabled = false
	add_child(fill)


func _start_new_floor(keep_deaths: bool) -> void:
	if _arena != null and is_instance_valid(_arena):
		_arena.queue_free()
	if _player != null and is_instance_valid(_player):
		_player.queue_free()
	if _hud != null and is_instance_valid(_hud):
		_hud.queue_free()

	for child in get_children():
		if child is RigidBody3D or child is ComicPopup or child is MeshInstance3D:
			child.queue_free()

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

	GameManager.start_floor(enemy_count, keep_deaths)


func _on_player_died(_reason: String) -> void:
	var tw := create_tween()
	tw.tween_interval(0.32)
	tw.tween_callback(func(): _start_new_floor(true))
