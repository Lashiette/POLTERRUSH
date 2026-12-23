class_name HudMarkers
extends Control

var prop_markers: Array[Dictionary] = []
var enemy_markers: Array[Dictionary] = []
var vault_marker: Dictionary = {}
var elevator_marker: Dictionary = {}
var _pulse_time: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_markers(data: Dictionary, dt: float) -> void:
	prop_markers = data.get("props", [])
	enemy_markers = data.get("enemies", [])
	vault_marker = data.get("vault", {})
	elevator_marker = data.get("elevator", {})
	_pulse_time += dt * 8.0
	queue_redraw()


func _draw() -> void:
	var vp_size := get_viewport_rect().size
	var font := ThemeDB.fallback_font
	var pulse := 1.0 + sin(_pulse_time) * 0.12

	# 1) Enemy & Boss Threat Markers
	for em in enemy_markers:
		var pos: Vector2 = em["pos"]
		var behind: bool = bool(em["behind"])
		var dist: float = float(em["dist"])
		var is_boss: bool = bool(em.get("is_boss", false))
		if behind:
			pos = Vector2(vp_size.x - pos.x, vp_size.y - 36.0)
		var margin := 44.0
		var clamped := Vector2(clampf(pos.x, margin, vp_size.x - margin), clampf(pos.y, margin, vp_size.y - margin))
		var col := Color(1.0, 0.52, 0.05, 0.98) if is_boss else Color(1.0, 0.22, 0.16, 0.90)
		var sz := 13.0 if is_boss else 8.5
		var pts := PackedVector2Array([
			clamped + Vector2(0, sz),
			clamped + Vector2(-sz, -sz * 0.65),
			clamped + Vector2(sz, -sz * 0.65),
		])
		draw_colored_polygon(pts, col)
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color(0.05, 0.05, 0.08), 2.0)
		var tag := ("👑 BOSS %.0fm" % dist) if is_boss else ("%.0fm" % dist)
		draw_string(font, clamped + Vector2(-28 if is_boss else -14, -sz - 6), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 14 if is_boss else 12, col)

	# 2) Prop Lock-On & Golden Combo-Sense Diamonds
	for pm in prop_markers:
		var pos: Vector2 = pm["pos"]
		if pos.x < -40 or pos.x > vp_size.x + 40 or pos.y < -40 or pos.y > vp_size.y + 40:
			continue
		var locked: bool = bool(pm["locked"])
		var is_combo: bool = bool(pm["combo"])
		var lbl: String = String(pm["label"])

		var col := Color(1.0, 0.84, 0.08, 0.98) if is_combo else Color(0.12, 0.96, 1.0, 0.95)
		var r := (24.0 * pulse) if locked else (16.0 if is_combo else 12.0)
		var thick := 3.5 if locked else 2.2

		var diamond := PackedVector2Array([
			pos + Vector2(0, -r),
			pos + Vector2(r, 0),
			pos + Vector2(0, r),
			pos + Vector2(-r, 0),
			pos + Vector2(0, -r),
		])
		draw_polyline(diamond, Color(0.04, 0.05, 0.08, 0.9), thick + 3.0)
		draw_polyline(diamond, col, thick)

		if locked or is_combo:
			if locked:
				var r2 := r * 0.48
				draw_rect(Rect2(pos - Vector2(r2, r2), Vector2(r2 * 2.0, r2 * 2.0)), col, false, 2.0)
			var tag := ("⚡ KOMBO [E]: " + lbl) if is_combo else ("▶ " + lbl)
			draw_string(font, pos + Vector2(-48, -r - 8), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)

	# 3) Soul Vault Objective Beacon
	if not vault_marker.is_empty():
		_draw_objective_beacon(vault_marker, Color(1.0, 0.88, 0.14, 0.98), vp_size, font, pulse)

	# 4) Open Haunted Elevator Beacon (after Soul Vault is claimed!)
	if not elevator_marker.is_empty() and vault_marker.is_empty():
		_draw_objective_beacon(elevator_marker, Color(0.14, 0.98, 1.0, 0.98), vp_size, font, pulse)


func _draw_objective_beacon(m: Dictionary, col: Color, vp_size: Vector2, font: Font, pulse: float) -> void:
	var vpos: Vector2 = m["pos"]
	var vbehind: bool = bool(m["behind"])
	var vdist: float = float(m["dist"])
	var vlbl: String = String(m["label"])
	if vbehind:
		vpos = Vector2(vp_size.x - vpos.x, vp_size.y - 54.0)
	var vm := 56.0
	var vclamped := Vector2(clampf(vpos.x, vm, vp_size.x - vm), clampf(vpos.y, vm, vp_size.y - vm))
	var vr := 18.0 * pulse
	var vdia := PackedVector2Array([
		vclamped + Vector2(0, -vr),
		vclamped + Vector2(vr, 0),
		vclamped + Vector2(0, vr),
		vclamped + Vector2(-vr, 0),
		vclamped + Vector2(0, -vr),
	])
	draw_polyline(vdia, Color(0.05, 0.05, 0.08, 0.95), 6.0)
	draw_polyline(vdia, col, 3.2)
	draw_string(font, vclamped + Vector2(-95, -vr - 10), "%s [%.0fm]" % [vlbl, vdist], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)
