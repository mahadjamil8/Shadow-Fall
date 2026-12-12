shader_type canvas_item;

uniform float speed = 4.0;
uniform float intensity = 0.35;

void fragment() {
    float wave = sin(TIME * speed
        + UV.x * 12.0 + UV.y * 8.0);

    COLOR.rgb *= 1.0 + wave * intensity;
}
