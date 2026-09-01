class_name AnimatedProgressBar
extends ProgressBar

signal filled

@export_range(0.0, 2.0, 0.01) var animation_seconds := 0.3

var _target_value := 0.0
var _value_tween: Tween


func _ready() -> void:
	_target_value = value


func add_progress(amount: float) -> bool:
	if amount <= 0.0 or is_equal_approx(_target_value, max_value):
		return false

	_target_value = clampf(_target_value + amount, min_value, max_value)
	_animate_to_target()
	return true


func _animate_to_target() -> void:
	_kill_value_tween()
	_value_tween = create_tween()
	_value_tween.set_trans(Tween.TRANS_QUAD)
	_value_tween.set_ease(Tween.EASE_OUT)
	_value_tween.tween_method(
		_set_progress,
		value,
		_target_value,
		animation_seconds,
	)
	_value_tween.tween_callback(_on_animation_finished)


func _set_progress(new_value: float) -> void:
	value = new_value


func _on_animation_finished() -> void:
	_value_tween = null
	if is_equal_approx(_target_value, max_value):
		filled.emit()


func _kill_value_tween() -> void:
	if _value_tween and _value_tween.is_valid():
		_value_tween.kill()
	_value_tween = null
