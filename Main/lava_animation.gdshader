shader_type canvas_item;

uniform float speed = 1.5;
uniform float strength = 0.006;
uniform float lava_start = 0.75;
uniform float lava_end = 0.91;

void fragment() {
	vec2 uv = UV;
	vec4 original = texture(TEXTURE, UV);

	float mask = smoothstep(lava_start, lava_start + 0.03, UV.y);
	mask *= 1.0 - smoothstep(lava_end - 0.02, lava_end, UV.y);

	float wave = sin(UV.y * 80.0 + TIME * speed);

	uv.x += wave * strength * mask;
	uv.x = clamp(uv.x, 0.0, 1.0);

	vec4 lava = texture(TEXTURE, uv);

	float glow = sin(UV.x * 25.0 - TIME * speed);
	lava.rgb *= 1.0 + glow * 0.08 * mask;

	COLOR = mix(original, lava, mask);
}