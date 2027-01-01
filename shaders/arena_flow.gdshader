shader_type canvas_item;
uniform vec4 glow_color : source_color = vec4(0.35, 0.18, 0.8, 1.0);
uniform float speed = 0.18;
void fragment() {
	vec2 uv = UV;
	float wave = sin((uv.x * 7.0 + uv.y * 3.0) + TIME * speed);
	float rays = smoothstep(0.72, 1.0, wave * 0.5 + 0.5);
	COLOR = vec4(glow_color.rgb, rays * 0.22);
}
