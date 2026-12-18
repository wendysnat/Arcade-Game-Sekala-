shader_type canvas_item;

uniform float speed : hint_range(0.1, 4.0) = 0.9;
uniform float width : hint_range(0.02, 0.4) = 0.14;
uniform float strength : hint_range(0.0, 1.0) = 0.28;

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float band = fract(TIME * speed * 0.45);
	float diag = UV.x * 0.72 + UV.y * 0.28;
	float dist = abs(diag - (band * 1.6 - 0.3));
	float shine = smoothstep(width, 0.0, dist) * strength;
	COLOR = vec4(tex.rgb + vec3(1.0, 0.92, 0.65) * shine, tex.a);
}
