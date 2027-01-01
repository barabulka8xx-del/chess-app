shader_type canvas_item;
uniform vec4 aura_color : source_color = vec4(0.55, 0.25, 1.0, 1.0);
uniform float pulse_speed = 2.0;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float edge = 1.0 - tex.a;
	float pulse = 0.65 + 0.35 * sin(TIME * pulse_speed);
	COLOR = vec4(aura_color.rgb, edge * pulse * aura_color.a);
}
