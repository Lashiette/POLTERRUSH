class_name HudMinimap
extends Control

# Rotating Player-Centered Cyberpunk Combo-Radar Minimap!
# UP on the radar ALWAYS matches the direction the player is looking.
# Highlights compatible Forbidden Combo partner props in PULSING GOLD (with rim clamping if far!)
# and draws the real 7-zone skyscraper room walls, hazards, robots, Soul Vault & floor arrows (^ / v).

const RADAR_SIZE: float = 192.0
const RADAR_RADIUS: float = 84.0
const WORLD_RANGE: float = 52.0 # Meters from center to outer radar rim (scaled for 112m x 214m complex!)

# Architectural wall segments of our 112m x 214m 7-Zone Skyscraper [x1, z1, x2, z2]
const WALL_SEGMENTS: Array = [
	# Outer Perimeter (x = +-56, z = +50..-164)
	[-56.0, 50.0, 56.0, 50.0],
	[-56.0, -164.0, 56.0, -164.0],
	[-56.0, 50.0, -56.0, -164.0],
	[56.0, 50.0, 56.0, -164.0],
	# Zone 1 Security Checkpoint Wall (z = +22)
	[-56.0, 22.0, -39.0, 22.0],
	[-31.0, 22.0, -8.0, 22.0],
	[8.0, 22.0, 31.0, 22.0],
	[39.0, 22.0, 56.0, 22.0],
	# Atrium Wing Dividers (x = +-21.0)
	[-21.0, 22.0, -21.0, 12.0],
	[-21.0, -14.0, -21.0, -38.0],
	[-21.0, -50.0, -21.0, -62.0],
	[-21.0, -72.0, -21.0, -80.0],
	[21.0, 22.0, 21.0, 12.0],
	[21.0, -14.0, 21.0, -38.0],
	[21.0, -50.0, 21.0, -62.0],
	[21.0, -72.0, 21.0, -80.0],
	# Mid-Wing Cross Walls (z = -24: Boardroom/Vault & DataCenter/Archive)
	[-56.0, -24.0, -43.5, -24.0],
	[-33.0, -24.0, -21.0, -24.0],
	[21.0, -24.0, 33.0, -24.0],
	[43.5, -24.0, 56.0, -24.0],
	# Interrogation Cell Wall (z = -62)
	[-56.0, -62.0, -35.0, -62.0],
	# Tier 2 Front Edge (z = -22) & Tier 3 Penthouse Front Edge (z = -104)
	[-56.0, -22.0, -18.0, -22.0],
	[18.0, -22.0, 56.0, -22.0],
	[-56.0, -104.0, -38.0, -104.0],
	[-30.0, -104.0, -21.0, -104.0],
	[-16.0, -104.0, 16.0, -104.0],
	[21.0, -104.0, 30.0, -104.0],
	[38.0, -104.0, 56.0, -104.0],
]

var _data: Dictionary = {}
var _t: float = 0.0
var _font: Font = null


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(RADAR_SIZE, RADAR_SIZE + 44.0)
	size = Vector2(RADAR_SIZE, RADAR_SIZE + 44.0)
	_font = ThemeDB.fallback_font


func update_radar(data: Dictionary, delta: float) -> void:
	_data = data
	_t += delta
	queue_redraw()


func _world_to_radar(world_pos: Vector3, p_pos: Vector3, cos_y: float, sin_y: float) -> Vector2:
	# Convert world XZ offset into player-oriented radar coordinates (UP = forward look direction!)
	# In Godot, player facing forward at yaw=0 looks along -Z, with +X to the right.
	var dx := world_pos.x - p_pos.x
	var dz := world_pos.z - p_pos.z
	var rx := dx * cos_y - dz * sin_y
	var ry := dx * sin_y + dz * cos_y
	return Vector2(rx, ry) * (RADAR_RADIUS / WORLD_RANGE)


func _draw() -> void:
	if _data.is_empty():
		return

	var center := Vector2(RADAR_SIZE * 0.5, RADAR_SIZE * 0.5 + 18.0)
	var p_pos: Vector3 = _data.get("player_pos", Vector3.ZERO)
	var p_yaw: float = float(_data.get("player_yaw", 0.0))
	var floor_tag: String = String(_data.get("floor_tag", "F1"))
	var partner_hint: String = String(_data.get("partner_hint", ""))
	var has_prop: bool = bool(_data.get("has_prop", false))
	var accent: Color = _data.get("accent", Color(0.14, 0.96, 1.0))

	var cos_y := cos(p_yaw)
	var sin_y := sin(p_yaw)
	var pulse := 0.5 + 0.5 * sin(_t * 7.5)

	# 1) Dark Smoked-Glass Circular Radar Backing + Neon Rim + Range Rings
	draw_circle(center, RADAR_RADIUS + 4.0, Color(0.02, 0.035, 0.065, 0.86))
	draw_arc(center, RADAR_RADIUS + 4.0, 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.78), 2.0, true)
	draw_arc(center, RADAR_RADIUS * 0.50, 0.0, TAU, 36, Color(accent.r, accent.g, accent.b, 0.18), 1.0, true)
	draw_arc(center, RADAR_RADIUS * 0.82, 0.0, TAU, 36, Color(accent.r, accent.g, accent.b, 0.10), 1.0, true)

	# Subtle FOV cone pointing UP (ahead of player)
	var fov_pts := PackedVector2Array([
		center,
		center + Vector2(-RADAR_RADIUS * 0.44, -RADAR_RADIUS * 0.82),
		center + Vector2(RADAR_RADIUS * 0.44, -RADAR_RADIUS * 0.82),
	])
	draw_colored_polygon(fov_pts, Color(accent.r, accent.g, accent.b, 0.07))

	# 2) Projected 7-Zone Room Walls clipped smoothly inside radar circle!
	var wall_col := Color(0.42, 0.68, 0.88, 0.34)
	for seg in WALL_SEGMENTS:
		var p1 := _world_to_radar(Vector3(float(seg[0]), 0.0, float(seg[1])), p_pos, cos_y, sin_y)
		var p2 := _world_to_radar(Vector3(float(seg[2]), 0.0, float(seg[3])), p_pos, cos_y, sin_y)
		_draw_clipped_segment(center, p1, p2, RADAR_RADIUS - 2.0, wall_col, 1.5)

	# 3) Interactive Room Traps / Volatile Cores (Orange Triangles) & Kinetic Jump-Vents (Cyan Up-Chevrons!)
	var hazards: Array = _data.get("hazards", [])
	for hz in hazards:
		var hp: Vector3 = hz
		var rel := _world_to_radar(hp, p_pos, cos_y, sin_y)
		if rel.length() <= RADAR_RADIUS - 4.0:
			var pt := center + rel
			var tri := PackedVector2Array([pt + Vector2(0, -4.0), pt + Vector2(-3.8, 3.2), pt + Vector2(3.8, 3.2)])
			draw_colored_polygon(tri, Color(1.0, 0.54, 0.12, 0.82))

	var vents: Array = _data.get("vents", [])
	for vn in vents:
		var vp: Vector3 = vn
		var rel := _world_to_radar(vp, p_pos, cos_y, sin_y)
		if rel.length() <= RADAR_RADIUS - 5.0:
			var pt := center + rel
			draw_polyline(PackedVector2Array([pt + Vector2(-3.8, 2.0), pt + Vector2(0, -2.5), pt + Vector2(3.8, 2.0)]), Color(0.14, 0.96, 1.0, 0.90), 1.6, true)
			draw_polyline(PackedVector2Array([pt + Vector2(-3.0, 5.0), pt + Vector2(0, 1.0), pt + Vector2(3.0, 5.0)]), Color(0.14, 0.96, 1.0, 0.65), 1.4, true)

	# 4) Props: Dim normal props when hunting a combo; make COMBO PARTNERS pulse BRIGHT GOLD!
	var props: Array = _data.get("props", [])
	var combo_props: Array[Dictionary] = []
	for pr in props:
		if bool(pr.get("is_combo", false)):
			combo_props.append(pr)
			continue
		var wp: Vector3 = pr["pos"]
		var rel := _world_to_radar(wp, p_pos, cos_y, sin_y)
		if rel.length() > RADAR_RADIUS - 4.0:
			continue
		var pt := center + rel
		var col := Color(0.45, 0.72, 0.84, 0.30) if has_prop else Color(0.18, 0.92, 1.0, 0.72)
		var rad := 2.2 if has_prop else 3.0
		draw_circle(pt, rad, col)

	# 5) Robots & Boss Mech (Red dots / Orange-Red Pulsing Boss Diamond!)
	var enemies: Array = _data.get("enemies", [])
	for en in enemies:
		var wp: Vector3 = en["pos"]
		var is_boss: bool = bool(en.get("is_boss", false))
		var rel := _world_to_radar(wp, p_pos, cos_y, sin_y)
		var dist := rel.length()
		var clamped := dist > RADAR_RADIUS - 5.0
		if clamped and not is_boss:
			continue
		var pt := center + (rel.normalized() * (RADAR_RADIUS - 5.0) if clamped else rel)
		if is_boss:
			var s := 6.2 + pulse * 1.6
			var dia := PackedVector2Array([
				pt + Vector2(0, -s), pt + Vector2(s, 0),
				pt + Vector2(0, s), pt + Vector2(-s, 0)
			])
			draw_colored_polygon(dia, Color(1.0, 0.34, 0.08, 0.96))
			draw_polyline(PackedVector2Array([dia[0], dia[1], dia[2], dia[3], dia[0]]), Color(1.0, 0.92, 0.55), 1.4, true)
		elif bool(en.get("is_riot", false)):
			draw_circle(pt, 3.6, Color(1.0, 0.22, 0.20, 0.94))
			draw_arc(pt, 5.4, 0.0, TAU, 14, Color(1.0, 0.56, 0.12, 0.95), 1.6, true)
		else:
			draw_circle(pt, 3.4, Color(1.0, 0.18, 0.22, 0.92))
		_draw_elevation_tick(pt, wp.y - p_pos.y, Color(1.0, 0.45, 0.32))

	# 6) Soul Vault / Open Elevator Objective Marker (Clamped to rim if far!)
	var obj: Dictionary = _data.get("objective", {})
	if not obj.is_empty():
		var owp: Vector3 = obj["pos"]
		var ocol: Color = obj.get("col", Color(0.16, 0.96, 1.0))
		var rel := _world_to_radar(owp, p_pos, cos_y, sin_y)
		var pt := center + (rel.normalized() * (RADAR_RADIUS - 5.0) if rel.length() > RADAR_RADIUS - 5.0 else rel)
		draw_arc(pt, 5.5, 0.0, TAU, 16, ocol, 2.0, true)
		draw_circle(pt, 2.6, Color.WHITE)
		_draw_elevation_tick(pt, owp.y - p_pos.y, ocol)

	# 7) PULSING GOLD COMBO PARTNER PROPS (Drawn LAST on top — ALWAYS unmistakable!)
	var gold := Color(1.0, 0.88, 0.14)
	for cp in combo_props:
		var wp: Vector3 = cp["pos"]
		var rel := _world_to_radar(wp, p_pos, cos_y, sin_y)
		var clamped := rel.length() > RADAR_RADIUS - 5.0
		var pt := center + (rel.normalized() * (RADAR_RADIUS - 4.0) if clamped else rel)
		if clamped:
			# Outward-pointing pulsing gold rim chevron showing exact direction to distant combo piece!
			var dir := rel.normalized()
			var perp := Vector2(-dir.y, dir.x)
			var chev := PackedVector2Array([
				pt + dir * 5.0,
				pt - dir * 3.5 + perp * 4.2,
				pt - dir * 3.5 - perp * 4.2,
			])
			draw_colored_polygon(chev, gold.lerp(Color.WHITE, pulse * 0.4))
		else:
			# Pulsing double-ring gold beacon right on the radar!
			draw_arc(pt, 5.5 + pulse * 4.0, 0.0, TAU, 18, Color(gold.r, gold.g, gold.b, 0.85 - pulse * 0.45), 1.8, true)
			draw_circle(pt, 4.4, gold.lerp(Color.WHITE, pulse * 0.35))
			draw_circle(pt, 2.0, Color.WHITE)
			_draw_elevation_tick(pt, wp.y - p_pos.y, gold)

	# 8) Player Center Directional Arrow (Always pointing UP!)
	var p_tri := PackedVector2Array([
		center + Vector2(0, -6.5),
		center + Vector2(-4.8, 5.0),
		center + Vector2(0, 2.4),
		center + Vector2(4.8, 5.0),
	])
	draw_colored_polygon(p_tri, Color.WHITE)
	draw_polyline(PackedVector2Array([p_tri[0], p_tri[1], p_tri[2], p_tri[3], p_tri[0]]), accent, 1.4, true)

	# 9) Crisp Top Header & Live Bottom Combo-Hunt Legend!
	if _font != null:
		var hdr := "COMBO RADAR  [%s]" % floor_tag
		draw_string(_font, Vector2(center.x - 66.0, 12.0), hdr, HORIZONTAL_ALIGNMENT_CENTER, 132.0, 11, Color(accent.r, accent.g, accent.b, 0.96))

		var foot_y := center.y + RADAR_RADIUS + 18.0
		if not partner_hint.is_empty():
			var bg_r := Rect2(center.x - 92.0, foot_y - 13.0, 184.0, 18.0)
			draw_rect(bg_r, Color(0.03, 0.04, 0.08, 0.86), true)
			draw_rect(bg_r, Color(gold.r, gold.g, gold.b, 0.65 + pulse * 0.30), false, 1.2)
			draw_string(_font, Vector2(center.x - 88.0, foot_y), partner_hint, HORIZONTAL_ALIGNMENT_CENTER, 176.0, 11, gold.lerp(Color.WHITE, pulse * 0.25))
		else:
			draw_string(_font, Vector2(center.x - 88.0, foot_y), "GOLD: COMBO  |  RED: BOTS", HORIZONTAL_ALIGNMENT_CENTER, 176.0, 10, Color(0.76, 0.84, 0.94, 0.88))


func _draw_elevation_tick(pt: Vector2, dy: float, col: Color) -> void:
	# Tiny ^ or v chevron beside a blip if it is on a higher or lower floor!
	if absf(dy) < 2.8:
		return
	var off := Vector2(6.5, -4.5) if dy > 0.0 else Vector2(6.5, 4.5)
	var s := -3.0 if dy > 0.0 else 3.0
	var p := pt + off
	draw_polyline(PackedVector2Array([p + Vector2(-2.6, -s), p + Vector2(0.0, s), p + Vector2(2.6, -s)]), col, 1.4, true)


func _draw_clipped_segment(center: Vector2, a: Vector2, b: Vector2, radius: float, col: Color, width: float) -> void:
	# Exact line-segment vs circle intersection so skyscraper walls clip cleanly inside the round radar!
	var d := b - a
	var a_coeff := d.dot(d)
	if a_coeff < 0.0001:
		return
	var b_coeff := 2.0 * a.dot(d)
	var c_coeff := a.dot(a) - radius * radius
	var disc := b_coeff * b_coeff - 4.0 * a_coeff * c_coeff
	if disc < 0.0:
		return
	var sqrt_d := sqrt(disc)
	var t0 := clampf((-b_coeff - sqrt_d) / (2.0 * a_coeff), 0.0, 1.0)
	var t1 := clampf((-b_coeff + sqrt_d) / (2.0 * a_coeff), 0.0, 1.0)
	if t1 <= t0:
		return
	draw_line(center + a + d * t0, center + a + d * t1, col, width, true)
