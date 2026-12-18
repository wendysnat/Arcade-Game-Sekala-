shader_type canvas_item;

uniform float intensity : hint_range(0.0, 1.0) = 0.28;
uniform float softness : hint_range(0.1, 1.0) = 0.55;
uniform vec4 tint : source_color = vec4(0.18, 0.08, 0.03, 1.0);

void fragment() {
	vec2 uv = UV - vec2(0.5);
	float dist = length(uv * vec2(1.15, 1.0));
	float v = smoothstep(0.32, 0.32 + softness, dist);
	COLOR = vec4(tint.rgb, v * intensity);
}
