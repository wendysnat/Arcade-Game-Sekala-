shader_type canvas_item;

uniform int rays : hint_range(4, 32) = 16;
uniform float speed : hint_range(-1.0, 1.0) = 0.08;
uniform vec4 color_a : source_color = vec4(1.0, 0.92, 0.62, 1.0);
uniform vec4 color_b : source_color = vec4(0.98, 0.80, 0.38, 1.0);

void fragment() {
	vec2 centered = UV - vec2(0.5);
	float angle = atan(centered.y, centered.x) + TIME * speed;
	float ray = step(0.5, fract(angle / (6.2831853 / float(rays))));
	float dist = length(centered);
	vec4 col = mix(color_a, color_b, ray * 0.65);
	col.rgb = mix(col.rgb, color_b.rgb * 0.92, smoothstep(0.15, 0.85, dist));
	COLOR = col;
}
