class_name Heart
extends TextureRect

const PULSE_STRENGTH := 0.75
const PULSE_SCALE := Vector2(1.06, 0.94)

var _pulse_tween: Tween
var _shader_material: ShaderMaterial


func _ready() -> void:
	_shader_material = material.duplicate() as ShaderMaterial
	material = _shader_material
	pivot_offset = size * 0.5


func set_wriggle_progress(progress_ratio: float) -> void:
	_shader_material.set_shader_parameter(
		"progress_intensity",
		clampf(progress_ratio, 0.0, 1.0),
	)


func pulse() -> void:
	_kill_pulse_tween()
	_set_pulse_amount(PULSE_STRENGTH)
	_pulse_tween = create_tween()
	_pulse_tween.set_parallel()
	_pulse_tween.tween_method(_set_pulse_amount, PULSE_STRENGTH, 0.0, 0.18)
	_pulse_tween.tween_property(self, "scale", PULSE_SCALE, 0.06)
	_pulse_tween.chain().tween_property(self, "scale", Vector2.ONE, 0.12)


func explode() -> void:
	_kill_pulse_tween()
	var explode_tween := create_tween()
	explode_tween.tween_property(self, "scale", Vector2.ONE * 1.2, 0.06)
	explode_tween.tween_callback(hide)


func _set_pulse_amount(amount: float) -> void:
	_shader_material.set_shader_parameter("pulse_amount", amount)


func _kill_pulse_tween() -> void:
	if _pulse_tween and _pulse_tween.is_valid():
		_pulse_tween.kill()
	_pulse_tween = null
