shader_type canvas_item;
uniform vec4 aura_color : source_color = vec4(0.55,0.25,1.0,1.0);
uniform float pulse_speed = 2.0;
uniform float star_light = 0.0;
void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	float edge = 1.0 - tex.a;
	float pulse = 0.65 + 0.35*sin(TIME*pulse_speed);
	float star = pow(max(0.0,sin((UV.x+UV.y)*48.0+TIME*2.5)),18.0)*star_light;
	vec3 color = aura_color.rgb + vec3(star);
	COLOR = vec4(color, clamp((edge*pulse+star)*aura_color.a,0.0,1.0));
}