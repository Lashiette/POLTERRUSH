class_name ComicPopup
extends Node3D

var _label: Label3D
var _lifetime: float = 0.68
var _elapsed: float = 0.0
var _velocity: Vector3 = Vector3(0.0, 2.0, 0.0)


static func spawn(parent: Node, world_pos: Vector3, text: String, color: Color = Color(1.0, 0.92, 0.15), font_size: int = 64) -> ComicPopup:
	if parent == null:
		return null
	var popup := ComicPopup.new()
	parent.add_child(popup)
	popup.global_position = world_pos + Vector3(randf_range(-0.35, 0.35), randf_range(0.35, 0.75), randf_range(-0.35, 0.35))
	popup._setup(text, color, mini(font_size, 70))
	return popup


func _setup(text: String, color: Color, font_size: int) -> void:
	_label = Label3D.new()
	_label.text = text
	_label.font_size = font_size
	_label.outline_size = 14
	_label.outline_modulate = Color(0.03, 0.04, 0.06, 1.0)
	_label.modulate = color
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.no_depth_test = true
	_label.pixel_size = 0.0046
	add_child(_label)
	scale = Vector3.ONE * 0.25
	_velocity = Vector3(randf_range(-0.6, 0.6), randf_range(1.8, 2.8), randf_range(-0.6, 0.6))


func _process(delta: float) -> void:
	var unscaled_delta := delta / maxf(Engine.time_scale, 0.05)
	_elapsed += unscaled_delta
	global_position += _velocity * unscaled_delta
	_velocity.y = maxf(0.2, _velocity.y - 2.4 * unscaled_delta)

	var t := clampf(_elapsed / 0.12, 0.0, 1.0)
	var bounce := 1.0 + sin(t * PI) * 0.22
	scale = Vector3.ONE * lerpf(0.30, 0.96, t) * bounce

	if _elapsed > _lifetime * 0.50:
		var fade := 1.0 - clampf((_elapsed - _lifetime * 0.50) / (_lifetime * 0.50), 0.0, 1.0)
		_label.modulate.a = fade
		_label.outline_modulate.a = fade

	if _elapsed >= _lifetime:
		queue_free()
