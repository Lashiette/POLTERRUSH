extends Node

signal stats_changed
signal combo_discovered(combo_id: String, combo_name: String)
signal finale_kill_cam_requested(corpse_node: Node3D, fallback_pos: Vector3, label_text: String)
signal boss_status_changed(boss_name: String, hp: int, max_hp: int)
signal boss_defeated
signal vault_claimed(part_id: String, part_name: String, ability_desc: String)
signal elevator_entered
signal floor_cleared(summary: Dictionary)
signal player_died(reason: String)

var current_sector: int = 1 # 1 = Night Office, 2 = Neon Kitchen
var floor_time: float = 0.0
var total_run_time: float = 0.0
var is_running: bool = false
var is_floor_complete: bool = false

var insurance_damage: int = 0 # Cumulative across sectors in a tower run!
var combo_count: int = 0
var combo_timer: float = 0.0
var max_combo: int = 0
var overload_charge: float = 0.0
const OVERLOAD_MAX: float = 100.0

var enemies_total: int = 0
var enemies_remaining: int = 0
var total_kills_run: int = 0
var deaths_on_floor: int = 0
var boss_alive: bool = false

var best_kill_text: String = "Kancelársky incident"
var best_kill_score: int = 0
var best_kill_snapshot: ImageTexture = null

var discovered_combos: Dictionary = {}
var unlocked_soul_parts: Array[String] = []
var active_perks: Array[String] = []
var last_claimed_part_name: String = ""
var last_claimed_ability: String = ""
var damage_log: Array[Dictionary] = []

# Persistent Career Records & Live Settings (saved to user://polterrush_save.cfg)
const SAVE_PATH: String = "user://polterrush_save.cfg"
var mouse_sensitivity: float = 1.0
var graphics_quality: int = 2 # 0=Low, 1=Medium, 2=High/Ultra
var music_volume: float = 0.8
var sfx_volume: float = 0.92

var best_run_time: float = 0.0
var best_damage_record: int = 0
var best_rank_record: String = "-"
var career_runs_completed: int = 0
var career_total_kills: int = 0

const COMBO_DECAY_TIME: float = 4.5


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_progress()


func load_progress() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	mouse_sensitivity = float(cfg.get_value("settings", "mouse_sensitivity", 1.0))
	graphics_quality = int(cfg.get_value("settings", "graphics_quality", 2))
	music_volume = float(cfg.get_value("settings", "music_volume", 0.8))
	sfx_volume = float(cfg.get_value("settings", "sfx_volume", 0.92))
	AudioFX.set_music_volume(music_volume)
	AudioFX.set_sfx_volume(sfx_volume)

	best_run_time = float(cfg.get_value("records", "best_run_time", 0.0))
	best_damage_record = int(cfg.get_value("records", "best_damage_record", 0))
	best_rank_record = String(cfg.get_value("records", "best_rank_record", "-"))
	career_runs_completed = int(cfg.get_value("records", "career_runs_completed", 0))
	career_total_kills = int(cfg.get_value("records", "career_total_kills", 0))

	var saved_combos = cfg.get_value("encyclopedia", "combos", {})
	if saved_combos is Dictionary:
		for k in saved_combos.keys():
			discovered_combos[String(k)] = String(saved_combos[k])


func save_progress() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("settings", "graphics_quality", graphics_quality)
	cfg.set_value("settings", "music_volume", music_volume)
	cfg.set_value("settings", "sfx_volume", sfx_volume)

	cfg.set_value("records", "best_run_time", best_run_time)
	cfg.set_value("records", "best_damage_record", best_damage_record)
	cfg.set_value("records", "best_rank_record", best_rank_record)
	cfg.set_value("records", "career_runs_completed", career_runs_completed)
	cfg.set_value("records", "career_total_kills", career_total_kills)
	cfg.set_value("encyclopedia", "combos", discovered_combos)
	cfg.save(SAVE_PATH)


func _process(delta: float) -> void:
	if not is_running or is_floor_complete:
		return
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)
	floor_time += unscaled_delta
	total_run_time += unscaled_delta

	if combo_count > 0:
		combo_timer -= unscaled_delta
		if combo_timer <= 0.0:
			combo_count = 0
			emit_signal("stats_changed")


func reset_tower_run() -> void:
	current_sector = 1
	total_run_time = 0.0
	insurance_damage = 0
	max_combo = 0
	total_kills_run = 0
	deaths_on_floor = 0
	unlocked_soul_parts.clear()
	active_perks.clear()
	best_kill_text = "Kancelársky incident"
	best_kill_score = 0
	best_kill_snapshot = null
	damage_log.clear()


func start_sector(sector_num: int, total_enemies: int, has_boss: bool, keep_progress: bool = false) -> void:
	if not keep_progress:
		reset_tower_run()
		if sector_num >= 2:
			# Direct jump to Sector 2 grants Sector 1's Spectral Arm so progression feels authentic
			unlocked_soul_parts.append("left_hand")
	current_sector = sector_num
	floor_time = 0.0
	is_running = true
	is_floor_complete = false
	combo_count = 0
	combo_timer = 0.0
	overload_charge = 0.0
	enemies_total = total_enemies
	enemies_remaining = total_enemies
	boss_alive = has_boss
	Engine.time_scale = 1.0
	AudioFX.set_elevator_mode(false)
	AudioFX.set_slowmo_intensity(0.0)
	AudioFX.set_hype_level(0.0)
	emit_signal("boss_status_changed", "", 0, 0)
	emit_signal("stats_changed")


func add_damage(amount: int, reason: String) -> void:
	if amount <= 0:
		return
	var mult := 1.0 + minf(float(combo_count) * 0.15, 2.0)
	var final_amount := int(round(float(amount) * mult))
	insurance_damage += final_amount
	damage_log.append({"item": reason, "cost": final_amount})
	emit_signal("stats_changed")


func register_kill(enemy_name: String, weapon_desc: String, world_pos: Vector3, speed_kmh: float, is_forbidden_combo: bool = false, is_boss: bool = false, corpse_node: Node3D = null) -> void:
	if is_floor_complete:
		return
	enemies_remaining = maxi(0, enemies_remaining - 1)
	total_kills_run += 1
	combo_count += 1
	max_combo = maxi(max_combo, combo_count)
	combo_timer = COMBO_DECAY_TIME

	var charge_gain := 50.0 if has_perk("hyper_overload") else (38.0 if is_forbidden_combo else 26.0)
	if is_boss:
		charge_gain = 100.0
	overload_charge = minf(OVERLOAD_MAX, overload_charge + charge_gain)

	var kill_cost := (12000 if is_boss else 3500) + int(speed_kmh * 35.0)
	if is_forbidden_combo:
		kill_cost += 4500
	add_damage(kill_cost, "%s (%s)" % [enemy_name, weapon_desc])

	var kill_summary := "%s zlikvidovaný: %s (%.0f km/h)" % [enemy_name, weapon_desc, speed_kmh]
	if kill_cost >= best_kill_score:
		best_kill_score = kill_cost
		best_kill_text = kill_summary
		call_deferred("_capture_kill_snapshot")

	AudioFX.set_hype_level(clampf(float(combo_count) / 4.0, 0.0, 1.0))

	# GOD-TIER 21:9 SLOW-MO KILL-CAM ONLY ON LAST ENEMY OR MINI-BOSS (never annoying during fast combat!)
	if is_boss or enemies_remaining == 0:
		var tag := "MINI-BOSS ELIMINATED" if is_boss else "SECTOR FINALE"
		emit_signal("finale_kill_cam_requested", corpse_node, world_pos, tag)

	if is_boss:
		boss_alive = false
		emit_signal("boss_status_changed", "", 0, 0)
		emit_signal("boss_defeated")

	emit_signal("stats_changed")


func update_boss_bar(boss_name: String, hp: int, max_hp: int) -> void:
	emit_signal("boss_status_changed", boss_name, hp, max_hp)


func _capture_kill_snapshot() -> void:
	if DisplayServer.get_name() == "headless":
		return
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
		save_progress()
		emit_signal("combo_discovered", combo_id, combo_name)


func add_perk(perk_id: String) -> void:
	if not active_perks.has(perk_id):
		active_perks.append(perk_id)
	emit_signal("stats_changed")


func has_perk(perk_id: String) -> bool:
	return active_perks.has(perk_id)


func has_soul_part(part_id: String) -> bool:
	return unlocked_soul_parts.has(part_id)


func consume_overload() -> bool:
	if overload_charge >= OVERLOAD_MAX:
		overload_charge = 0.0
		emit_signal("stats_changed")
		return true
	return false


func claim_soul_part(part_id: String, part_name: String, ability_desc: String, world_pos: Vector3) -> void:
	if not unlocked_soul_parts.has(part_id):
		unlocked_soul_parts.append(part_id)
	last_claimed_part_name = part_name
	last_claimed_ability = ability_desc
	add_damage(15000, "Zničená vitrína duše B.O.O. (" + part_name + ")")
	if best_kill_snapshot == null:
		call_deferred("_capture_kill_snapshot")
	emit_signal("vault_claimed", part_id, part_name, ability_desc)
	emit_signal("stats_changed")

	# On Sector 2 (current vertical-slice finale), complete the tower run with the grand Insurance Bill!
	if current_sector >= 2:
		call_deferred("_finish_tower_run")


func trigger_elevator_transition() -> void:
	if is_floor_complete:
		return
	is_running = false
	Engine.time_scale = 1.0
	AudioFX.set_slowmo_intensity(0.0)
	AudioFX.set_elevator_mode(true)
	emit_signal("elevator_entered")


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
	if total_run_time < 95.0 and deaths_on_floor == 0 and score >= 45000:
		return "S++"
	if score >= 34000 and deaths_on_floor == 0:
		return "S+"
	if score >= 24000:
		return "S"
	if score >= 16000:
		return "A"
	if score >= 10000:
		return "B"
	if score >= 5000:
		return "C"
	return "D"


func _rank_order(r: String) -> int:
	match r:
		"S++": return 7
		"S+": return 6
		"S": return 5
		"A": return 4
		"B": return 3
		"C": return 2
		"D": return 1
		_: return 0


func _finish_tower_run() -> void:
	if is_floor_complete:
		return
	is_floor_complete = true
	is_running = false
	Engine.time_scale = 1.0
	AudioFX.set_slowmo_intensity(0.0)
	AudioFX.set_elevator_mode(true)

	var final_rank := get_style_rank()
	career_runs_completed += 1
	career_total_kills += total_kills_run
	var is_new_time_pb := false
	var is_new_dmg_pb := false
	if total_run_time > 1.0 and (best_run_time <= 0.0 or total_run_time < best_run_time):
		best_run_time = total_run_time
		is_new_time_pb = true
	if insurance_damage > best_damage_record:
		best_damage_record = insurance_damage
		is_new_dmg_pb = true
	if _rank_order(final_rank) > _rank_order(best_rank_record):
		best_rank_record = final_rank
	save_progress()

	var summary := {
		"time": total_run_time,
		"damage": insurance_damage,
		"max_combo": max_combo,
		"deaths": deaths_on_floor,
		"enemies_killed": total_kills_run,
		"enemies_total": 14,
		"rank": final_rank,
		"best_kill": best_kill_text,
		"snapshot": best_kill_snapshot,
		"combos_found": discovered_combos.values(),
		"soul_part_name": last_claimed_part_name,
		"soul_ability": last_claimed_ability,
		"humanity_count": unlocked_soul_parts.size(),
		"is_new_time_pb": is_new_time_pb,
		"is_new_dmg_pb": is_new_dmg_pb,
		"seed": "TOWER-S1S2-v065",
	}
	emit_signal("floor_cleared", summary)
