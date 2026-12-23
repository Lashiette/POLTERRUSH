extends Node

signal stats_changed
signal combo_discovered(combo_id: String, combo_name: String)
signal kill_cam_requested(target_pos: Vector3, label_text: String)
signal floor_cleared(summary: Dictionary)
signal player_died(reason: String)

var floor_time: float = 0.0
var is_running: bool = false
var is_floor_complete: bool = false

var insurance_damage: int = 0
var combo_count: int = 0
var combo_timer: float = 0.0
var max_combo: int = 0
var overload_charge: float = 0.0 # 0..100, fills on kills/combos
const OVERLOAD_MAX: float = 100.0

var enemies_total: int = 0
var enemies_remaining: int = 0
var deaths_on_floor: int = 0

var best_kill_text: String = "Žiadna zatiaľ"
var best_kill_score: int = 0
var best_kill_snapshot: ImageTexture = null

var discovered_combos: Dictionary = {}
var unlocked_soul_parts: Array[String] = []
var last_claimed_part_name: String = ""
var last_claimed_ability: String = ""
var damage_log: Array[Dictionary] = []

# Live user settings
var mouse_sensitivity: float = 1.0
var graphics_quality: int = 2 # 0=Low, 1=Medium, 2=High/Ultra (SSR+SSIL+VolumetricFog)

const COMBO_DECAY_TIME: float = 4.2


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if not is_running or is_floor_complete:
		return
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)
	floor_time += unscaled_delta

	if combo_count > 0:
		combo_timer -= unscaled_delta
		if combo_timer <= 0.0:
			combo_count = 0
			emit_signal("stats_changed")


func start_floor(total_enemies: int, keep_deaths: bool = false) -> void:
	floor_time = 0.0
	is_running = true
	is_floor_complete = false
	insurance_damage = 0
	combo_count = 0
	combo_timer = 0.0
	max_combo = 0
	overload_charge = 0.0
	enemies_total = total_enemies
	enemies_remaining = total_enemies
	if not keep_deaths:
		deaths_on_floor = 0
	best_kill_text = "Kancelársky incident"
	best_kill_score = 0
	best_kill_snapshot = null
	damage_log.clear()
	Engine.time_scale = 1.0
	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.0)
	AudioFX.set_hype_level(0.0)
	emit_signal("stats_changed")


func add_damage(amount: int, reason: String) -> void:
	if amount <= 0:
		return
	var mult := 1.0 + minf(float(combo_count) * 0.15, 2.0)
	var final_amount := int(round(float(amount) * mult))
	insurance_damage += final_amount
	damage_log.append({"item": reason, "cost": final_amount})
	emit_signal("stats_changed")


func register_kill(enemy_name: String, weapon_desc: String, world_pos: Vector3, speed_kmh: float, is_forbidden_combo: bool = false) -> void:
	if is_floor_complete:
		return
	enemies_remaining = maxi(0, enemies_remaining - 1)
	combo_count += 1
	max_combo = maxi(max_combo, combo_count)
	combo_timer = COMBO_DECAY_TIME

	var charge_gain := 35.0 if is_forbidden_combo else 25.0
	overload_charge = minf(OVERLOAD_MAX, overload_charge + charge_gain)

	var kill_cost := 3500 + int(speed_kmh * 35.0)
	if is_forbidden_combo:
		kill_cost += 4500
	add_damage(kill_cost, "%s (%s)" % [enemy_name, weapon_desc])

	var kill_summary := "%s zlikvidovaný: %s (%.0f km/h)" % [enemy_name, weapon_desc, speed_kmh]
	if kill_cost >= best_kill_score:
		best_kill_score = kill_cost
		best_kill_text = kill_summary
		call_deferred("_capture_kill_snapshot")

	AudioFX.set_hype_level(clampf(float(combo_count) / 4.0, 0.0, 1.0))

	if is_forbidden_combo or speed_kmh >= 32.0:
		var tag := "FORBIDDEN KILL!" if is_forbidden_combo else "WIPEOUT!"
		emit_signal("kill_cam_requested", world_pos, tag)

	emit_signal("stats_changed")


func claim_soul_part(part_id: String, part_name: String, ability_desc: String, world_pos: Vector3) -> void:
	if is_floor_complete:
		return
	if not unlocked_soul_parts.has(part_id):
		unlocked_soul_parts.append(part_id)
	last_claimed_part_name = part_name
	last_claimed_ability = ability_desc
	add_damage(15000, "Zničená vitrína duše B.O.O. (" + part_name + ")")
	best_kill_score = maxi(best_kill_score, 15000)
	if best_kill_snapshot == null:
		call_deferred("_capture_kill_snapshot")
	emit_signal("kill_cam_requested", world_pos, part_name)
	emit_signal("stats_changed")
	call_deferred("_finish_floor")


func has_soul_part(part_id: String) -> bool:
	return unlocked_soul_parts.has(part_id)


func _capture_kill_snapshot() -> void:
	var vp := get_viewport()
	if vp == null:
		return
	var tex := vp.get_texture()
	if tex == null:
		return
	var img := tex.get_image()
	if img == null or img.is_empty():
		return
	img.resize(480, 270, Image.INTERPOLATE_BILINEAR)
	best_kill_snapshot = ImageTexture.create_from_image(img)


func register_combo_discovery(combo_id: String, combo_name: String) -> void:
	if not discovered_combos.has(combo_id):
		discovered_combos[combo_id] = combo_name
		emit_signal("combo_discovered", combo_id, combo_name)


func consume_overload() -> bool:
	if overload_charge >= OVERLOAD_MAX:
		overload_charge = 0.0
		emit_signal("stats_changed")
		return true
	return false


func report_player_death(reason: String) -> void:
	if is_floor_complete:
		return
	deaths_on_floor += 1
	is_running = false
	Engine.time_scale = 1.0
	AudioFX.play_sfx("death")
	emit_signal("player_died", reason)


func get_style_rank() -> String:
	var score := insurance_damage + max_combo * 2500 - deaths_on_floor * 4000
	if floor_time < 35.0 and deaths_on_floor == 0 and score >= 28000:
		return "S++"
	if score >= 24000 and deaths_on_floor == 0:
		return "S+"
	if score >= 18000:
		return "S"
	if score >= 13000:
		return "A"
	if score >= 8000:
		return "B"
	if score >= 4000:
		return "C"
	return "D"


func _finish_floor() -> void:
	if is_floor_complete:
		return
	is_floor_complete = true
	is_running = false
	Engine.time_scale = 1.0
	AudioFX.set_slowmo_intensity(0.0)
	AudioFX.set_elevator_mode(true)
	var summary := {
		"time": floor_time,
		"damage": insurance_damage,
		"max_combo": max_combo,
		"deaths": deaths_on_floor,
		"enemies_killed": enemies_total - enemies_remaining,
		"enemies_total": enemies_total,
		"rank": get_style_rank(),
		"best_kill": best_kill_text,
		"snapshot": best_kill_snapshot,
		"combos_found": discovered_combos.values(),
		"soul_part_name": last_claimed_part_name,
		"soul_ability": last_claimed_ability,
		"humanity_count": unlocked_soul_parts.size(),
		"seed": "ATRIUM-01-3F",
	}
	emit_signal("floor_cleared", summary)
