shader_type canvas_item;
uniform vec4 eclipse_color : source_color = vec4(0.32, 0.015, 0.055, 1.0);
uniform vec4 rim_color : source_color = vec4(1.0, 0.12, 0.22, 1.0);
uniform float speed = 0.12;
void fragment() {
	vec2 p = UV - vec2(0.72, 0.42);
	float d = length(p);
	float corona = exp(-abs(d - 0.22) * 28.0);
	float rays = 0.5 + 0.5 * sin(atan(p.y, p.x) * 18.0 + TIME * speed * 8.0);
	float branches = smoothstep(0.93, 1.0, sin(UV.x * 38.0 + sin(UV.y * 15.0) * 3.0));
	vec3 col = mix(eclipse_color.rgb, rim_color.rgb, corona * (0.45 + rays * 0.55));
	col += vec3(0.20, 0.015, 0.035) * branches;
	COLOR = vec4(col, 0.94);
}