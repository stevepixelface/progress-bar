class_name BloodSplatterBurst
extends Control

const SPLATTER_TEXTURES: Array[Texture2D] = [
	preload("res://assets/art/fx/blood_splatter/blood_splatter_01.png"),
	preload("res://assets/art/fx/blood_splatter/blood_splatter_02.png"),
	preload("res://assets/art/fx/blood_splatter/blood_splatter_03.png"),
	preload("res://assets/art/fx/blood_splatter/blood_splatter_04.png"),
	preload("res://assets/art/fx/blood_splatter/blood_splatter_05.png"),
	preload("res://assets/art/fx/blood_splatter/blood_splatter_06.png"),
]

const SPLATTER_COUNT := 18
const MIN_START_RADIUS := 8.0
const MAX_START_RADIUS := 42.0
const MIN_TRAVEL_DISTANCE := 55.0
const MAX_TRAVEL_DISTANCE := 190.0
const MIN_SCALE := 0.75
const MAX_SCALE := 1.75
const SPREAD_SECONDS := 0.16
const HOLD_SECONDS := 0.42
const FADE_SECONDS := 0.2

var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.randomize()


func play_burst(screen_position: Vector2) -> void:
	var local_position := screen_position - global_position
	for index in SPLATTER_COUNT:
		_spawn_splatter(local_position, float(index) / SPLATTER_COUNT)


func _spawn_splatter(origin: Vector2, angle_ratio: float) -> void:
	var splatter := TextureRect.new()
	var texture := _get_random_splatter_texture()
	var direction := Vector2.RIGHT.rotated(
		TAU * angle_ratio + _random.randf_range(-0.3, 0.3)
	)
	var start_distance := _random.randf_range(MIN_START_RADIUS, MAX_START_RADIUS)
	var travel_distance := _random.randf_range(MIN_TRAVEL_DISTANCE, MAX_TRAVEL_DISTANCE)
	var splatter_scale := _random.randf_range(MIN_SCALE, MAX_SCALE)

	splatter.texture = texture
	splatter.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	splatter.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	splatter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	splatter.size = texture.get_size()
	splatter.pivot_offset = splatter.size * 0.5
	splatter.position = origin + direction * start_distance - splatter.pivot_offset
	splatter.rotation = _random.randf_range(-PI, PI)
	splatter.scale = Vector2.ONE * splatter_scale * 0.45
	splatter.z_index = 10
	add_child(splatter)

	var final_position := origin + direction * travel_distance - splatter.pivot_offset
	var final_scale := Vector2.ONE * splatter_scale
	var tween := create_tween()
	tween.set_parallel()
	tween.tween_property(splatter, "position", final_position, SPREAD_SECONDS)
	tween.tween_property(splatter, "scale", final_scale, SPREAD_SECONDS)
	tween.chain().tween_interval(HOLD_SECONDS)
	tween.chain().set_parallel()
	tween.tween_property(splatter, "modulate:a", 0.0, FADE_SECONDS)
	tween.tween_property(splatter, "scale", final_scale * 1.08, FADE_SECONDS)
	tween.chain().tween_callback(splatter.queue_free)


func _get_random_splatter_texture() -> Texture2D:
	return SPLATTER_TEXTURES[_random.randi_range(0, SPLATTER_TEXTURES.size() - 1)]
