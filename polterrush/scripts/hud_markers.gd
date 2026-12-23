class_name HudMarkers
extends Control

var prop_markers: Array[Dictionary] = []
var enemy_markers: Array[Dictionary] = []
var vault_marker: Dictionary = {}
var _pulse_time: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_markers(data: Dictionary, dt: float) -> void:
	prop_markers = data.get("props", [])
	enemy_markers = data.get("enemies", [])
	vault_marker = data.get("vault", {})
	_pulse_time += dt * 8.0
	queue_redraw()


func _draw() -> void:
	var vp_size := get_viewport_rect().size
	var font := ThemeDB.fallback_font

	# 1) Red Agency Enemy Threat Markers (always clear where your next target is!)
	for em in enemy_markers:
		var pos: Vector2 = em["pos"]
		var behind: bool = bool(em["behind"])
		var dist: float = float(em["dist"])

		if behind:
			pos = Vector2(vp_size.x - pos.x, vp_size.y - 36.0)

		var margin := 42.0
		var clamped := Vector2(
			clampf(pos.x, margin, vp_size.x - margin),
			clampf(pos.y, margin, vp_size.y - margin)
		)
		var is_offscreen := behind or (clamped.distance_to(pos) > 2.0)
		var col := Color(1.0, 0.22, 0.16, 0.92) if not is_offscreen else Color(1.0, 0.35, 0.14, 0.65)

		# Downward sharp red arrow above enemy
		var pts := PackedVector2Array([
			clamped + Vector2(0, 10),
			clamped + Vector2(-9, -6),
			clamped + Vector2(9, -6),
		])
		draw_colored_polygon(pts, col)
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[0]]), Color(0.05, 0.05, 0.08), 2.0)
		draw_string(font, clamped + Vector2(-14, -12), "%.0fm" % dist, HORIZONTAL_ALIGNMENT_CENTER, -1, 13, Color(1.0, 0.9, 0.85))

	# 2) Cyan / Gold Prop Lock-On Diamonds (makes RMB Slow-Mo 100% crisp & predictable!)
	var pulse := 1.0 + sin(_pulse_time) * 0.12
	for pm in prop_markers:
		var pos: Vector2 = pm["pos"]
		if pos.x < -40 or pos.x > vp_size.x + 40 or pos.y < -40 or pos.y > vp_size.y + 40:
			continue
		var locked: bool = bool(pm["locked"])
		var is_combo: bool = bool(pm["combo"])
		var lbl: String = String(pm["label"])

		var col := Color(1.0, 0.84, 0.08, 0.98) if is_combo else Color(0.12, 0.96, 1.0, 0.95)
		var r := (24.0 * pulse) if locked else 13.0
		var thick := 3.5 if locked else 2.0

		var diamond := PackedVector2Array([
			pos + Vector2(0, -r),
			pos + Vector2(r, 0),
			pos + Vector2(0, r),
			pos + Vector2(-r, 0),
			pos + Vector2(0, -r),
		])
		draw_polyline(diamond, Color(0.04, 0.05, 0.08, 0.9), thick + 3.0)
		draw_polyline(diamond, col, thick)

		if locked:
			# Inner crisp targeting square + clear action label
			var r2 := r * 0.48
			draw_rect(Rect2(pos - Vector2(r2, r2), Vector2(r2 * 2.0, r2 * 2.0)), col, false, 2.0)
			var tag := ("⚡ KOMBO: " + lbl) if is_combo else ("▶ " + lbl)
			draw_string(font, pos + Vector2(-42, -r - 8), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)

	# 3) Golden Objective Beacon for the 3rd-Floor Soul Vault (always clear where to climb!)
	if not vault_marker.is_empty():
		var vpos: Vector2 = vault_marker["pos"]
		var vbehind: bool = bool(vault_marker["behind"])
		var vdist: float = float(vault_marker["dist"])
		var vlbl: String = String(vault_marker["label"])
		if vbehind:
			vpos = Vector2(vp_size.x - vpos.x, vp_size.y - 54.0)
		var vm := 56.0
		var vclamped := Vector2(clampf(vpos.x, vm, vp_size.x - vm), clampf(vpos.y, vm, vp_size.y - vm))
		var vr := 18.0 * pulse
		var gold := Color(1.0, 0.88, 0.14, 0.98)
		var vdia := PackedVector2Array([
			vclamped + Vector2(0, -vr),
			vclamped + Vector2(vr, 0),
			vclamped + Vector2(0, vr),
			vclamped + Vector2(-vr, 0),
			vclamped + Vector2(0, -vr),
		])
		draw_polyline(vdia, Color(0.05, 0.05, 0.08, 0.95), 6.0)
		draw_polyline(vdia, gold, 3.2)
		draw_string(font, vclamped + Vector2(-95, -vr - 10), "%s  [%.0fm]" % [vlbl, vdist], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, gold)
