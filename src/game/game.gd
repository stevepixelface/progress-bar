extends Control

const DEFAULT_CURSOR := preload("res://assets/ui/cursors/default.png")
const PROGRESS_PER_CLICK := 10.0
const HIT_PITCH_START := 1.0
const HIT_PITCH_STEP := 0.035
const SHAKE_STEP_SECONDS := 0.035
const SHAKE_OFFSETS: Array[Vector2] = [
	Vector2(14.0, -9.0),
	Vector2(-12.0, 11.0),
	Vector2(10.0, 7.0),
	Vector2(-8.0, -7.0),
	Vector2(5.0, -3.0),
	Vector2(-3.0, 3.0),
]

var _click_count := 0
var _is_complete := false
var _shake_tween: Tween

@onready var _shake_root: Control = %ShakeRoot
@onready var _heart: Heart = %Heart
@onready var _progress_bar: AnimatedProgressBar = %AnimatedProgressBar
@onready var _blood_splatter_burst: BloodSplatterBurst = %BloodSplatterBurst
@onready var _hit_audio_player: AudioStreamPlayer = %HitAudioPlayer
@onready var _burst_audio_player: AudioStreamPlayer = %BurstAudioPlayer


func _ready() -> void:
	Input.set_custom_mouse_cursor(DEFAULT_CURSOR, Input.CURSOR_ARROW, Vector2.ZERO)
	Input.set_custom_mouse_cursor(DEFAULT_CURSOR, Input.CURSOR_POINTING_HAND, Vector2.ZERO)
	_progress_bar.value_changed.connect(_on_progress_bar_value_changed)
	_progress_bar.filled.connect(_on_progress_bar_filled)


func _exit_tree() -> void:
	Input.set_custom_mouse_cursor(null, Input.CURSOR_ARROW)
	Input.set_custom_mouse_cursor(null, Input.CURSOR_POINTING_HAND)


func _input(event: InputEvent) -> void:
	if _is_complete:
		return

	var mouse_event := event as InputEventMouseButton
	if mouse_event == null or mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return
	if not mouse_event.pressed:
		return

	if _progress_bar.add_progress(PROGRESS_PER_CLICK):
		get_viewport().set_input_as_handled()
		_click_count += 1
		_heart.pulse()
		_hit_audio_player.pitch_scale = HIT_PITCH_START + HIT_PITCH_STEP * _click_count
		_hit_audio_player.play()


func _on_progress_bar_value_changed(_new_value: float) -> void:
	_heart.set_wriggle_progress(_progress_bar.ratio)


func _on_progress_bar_filled() -> void:
	_is_complete = true
	var heart_center := _heart.get_global_rect().get_center()
	_heart.explode()
	_blood_splatter_burst.play_burst(heart_center)
	_burst_audio_player.play()
	_play_screen_shake()


func _play_screen_shake() -> void:
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()

	_shake_root.position = Vector2.ZERO
	_shake_tween = create_tween()
	for offset in SHAKE_OFFSETS:
		_shake_tween.tween_property(
			_shake_root,
			"position",
			offset,
			SHAKE_STEP_SECONDS,
		)
	_shake_tween.tween_property(
		_shake_root,
		"position",
		Vector2.ZERO,
		SHAKE_STEP_SECONDS,
	)
	_shake_tween.tween_callback(_on_screen_shake_finished)


func _on_screen_shake_finished() -> void:
	_shake_tween = null
