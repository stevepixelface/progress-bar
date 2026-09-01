shader_type canvas_item;

uniform float progress_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float pulse_amount : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	float strength = (progress_intensity * 0.0025) + (pulse_amount * 0.011);
	float wave_x = sin((UV.y * 24.0) + (TIME * 4.0));
	float wave_y = cos((UV.x * 20.0) - (TIME * 3.5));
	vec2 offset = vec2(wave_x, wave_y) * strength;
	COLOR = texture(TEXTURE, clamp(UV + offset, vec2(0.0), vec2(1.0)));
}
