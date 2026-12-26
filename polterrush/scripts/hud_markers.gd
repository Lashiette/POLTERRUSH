class_name HudMarkers
extends Control

var prop_markers: Array[Dictionary] = []
var hijack_marker: Dictionary = {}
var boss_marker: Dictionary = {}
var vault_marker: Dictionary = {}
var elevator_marker: Dictionary = {}
var _pulse_time: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func update_markers(data: Dictionary, dt: float) -> void:
	prop_markers = data.get("props", [])
	hijack_marker = data.get("hijack", {})
	boss_marker = data.get("boss", {})
	vault_marker = data.get("vault", {})
	elevator_marker = data.get("elevator", {})
	_pulse_time += dt * 7.5
	queue_redraw()


func _draw() -> void:
	var vp_size := get_viewport_rect().size
	var font := ThemeDB.fallback_font
	var pulse := 1.0 + sin(_pulse_time) * 0.12
	var skin_col := GameManager.get_skin_color()

	# 1) Crystal-Clear Prop & GOLD COMBO PARTNER Radar!
	for pm in prop_markers:
		var pos: Vector2 = pm["pos"]
		if pos.x < -30 or pos.x > vp_size.x + 30 or pos.y < -30 or pos.y > vp_size.y + 30:
			continue
		var locked: bool = bool(pm["locked"])
		var is_combo: bool = bool(pm["combo"])
		var lbl: String = String(pm["label"])
		var pshort: String = String(pm.get("partner_short", lbl))

		if is_combo:
			var gold := Color(1.0, 0.86, 0.12, 0.98)
			var r := (24.0 * pulse) if locked else (16.0 * pulse)
			_draw_brackets(pos, r, gold, 3.0 if locked else 2.2)
			var tag := "[E] FUSE +%s -> %s" % [pshort, lbl] if locked else ("[E] +%s (COMBO)" % pshort)
			draw_string(font, pos + Vector2(-62, -r - 9), tag, HORIZONTAL_ALIGNMENT_LEFT, -1, 14 if locked else 12, gold)
		else:
			var col := Color(skin_col.r, skin_col.g, skin_col.b, 0.92)
			var r := (19.0 * pulse) if locked else 10.0
			var thick := 2.4 if locked else 1.4
			_draw_brackets(pos, r, col, thick)
			if locked:
				draw_string(font, pos + Vector2(-40, -r - 8), "[RMB] " + lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col)

	# 2) Crimson [Q] Superpower Robot Hijack Lock-On Reticle
	if not hijack_marker.is_empty():
		var hpos: Vector2 = hijack_marker["pos"]
		var hready: bool = bool(hijack_marker.get("ready", true))
		var hlbl: String = String(hijack_marker.get("label", "[Q] HIJACK"))
		var hr := (28.0 * pulse) if hready else 20.0
		var col := Color(1.0, 0.20, 0.18, 0.98) if hready else Color(1.0, 0.56, 0.16, 0.80)
		_draw_brackets(hpos, hr, col, 3.2 if hready else 2.0)
		draw_string(font, hpos + Vector2(-46, -hr - 10), hlbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, col)

	# 3) Single Clean Objective Waypoint (Priority: Elevator > Unlocked Vault > Mini-Boss!)
	if not elevator_marker.is_empty():
		_draw_waypoint(elevator_marker, Color(0.14, 0.96, 1.0), vp_size, font)
	elif not vault_marker.is_empty() and not GameManager.boss_alive:
		_draw_waypoint(vault_marker, Color(1.0, 0.86, 0.14), vp_size, font)
	elif not boss_marker.is_empty():
		_draw_waypoint(boss_marker, Color(1.0, 0.42, 0.10), vp_size, font)
	elif not vault_marker.is_empty():
		_draw_waypoint(vault_marker, Color(1.0, 0.86, 0.14), vp_size, font)


func _draw_brackets(center: Vector2, r: float, col: Color, thick: float) -> void:
	var arm := r * 0.48
	for sx in [-1.0, 1.0]:
		for sy in [-1.0, 1.0]:
			var corner := center + Vector2(sx * r, sy * r)
			draw_line(corner, corner + Vector2(-sx * arm, 0), col, thick)
			draw_line(corner, corner + Vector2(0, -sy * arm), col, thick)


func _draw_waypoint(m: Dictionary, col: Color, vp_size: Vector2, font: Font) -> void:
	var vpos: Vector2 = m["pos"]
	var vbehind: bool = bool(m["behind"])
	var vdist: float = float(m["dist"])
	var vlbl: String = String(m["label"])
	if vbehind:
		vpos = Vector2(vp_size.x - vpos.x, vp_size.y - 115.0)
	var vm := 64.0
	var c := Vector2(clampf(vpos.x, vm, vp_size.x - vm), clampf(vpos.y, vm, vp_size.y - 115.0))
	var r := 11.0
	var dia := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r, 0), c + Vector2(0, r), c + Vector2(-r, 0), c + Vector2(0, -r)])
	draw_polyline(dia, Color(0.03, 0.04, 0.06, 0.9), 4.5)
	draw_polyline(dia, col, 2.2)
	draw_string(font, c + Vector2(-46, -16), "%s  %.0fm" % [vlbl, vdist], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, col)
