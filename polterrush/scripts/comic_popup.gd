class_name ComicPopup
extends Node3D

var _label: Label3D
var _lifetime: float = 0.85
var _elapsed: float = 0.0
var _velocity: Vector3 = Vector3(0.0, 2.2, 0.0)


static func spawn(parent: Node, world_pos: Vector3, text: String, color: Color = Color(1.0, 0.92, 0.15), font_size: int = 86) -> ComicPopup:
	if parent == null:
		return null
	var popup := ComicPopup.new()
	parent.add_child(popup)
	popup.global_position = world_pos + Vector3(randf_range(-0.35, 0.35), randf_range(0.2, 0.6), randf_range(-0.35, 0.35))
	popup._setup(text, color, font_size)
	return popup


func _setup(text: String, color: Color, font_size: int) -> void:
	_label = Label3D.new()
	_label.text = text
	_label.font_size = font_size
	_label.outline_size = 20
	_label.outline_modulate = Color(0.04, 0.04, 0.06, 1.0)
	_label.modulate = color
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.pixel_size = 0.009
	add_child(_label)
	scale = Vector3.ONE * 0.15
	_velocity = Vector3(randf_range(-0.8, 0.8), randf_range(2.2, 3.4), randf_range(-0.8, 0.8))


func _process(delta: float) -> void:
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)
	_elapsed += unscaled_delta
	global_position += _velocity * unscaled_delta
	_velocity.y = maxf(0.2, _velocity.y - 2.6 * unscaled_delta)

	var t := clampf(_elapsed / 0.14, 0.0, 1.0)
	var bounce := 1.0 + sin(t * PI) * 0.35
	scale = Vector3.ONE * lerpf(0.2, 1.05, t) * bounce

	if _elapsed > _lifetime * 0.55:
		var fade := 1.0 - clampf((_elapsed - _lifetime * 0.55) / (_lifetime * 0.45), 0.0, 1.0)
		_label.modulate.a = fade
		_label.outline_modulate.a = fade

	if _elapsed >= _lifetime:
		queue_free()
