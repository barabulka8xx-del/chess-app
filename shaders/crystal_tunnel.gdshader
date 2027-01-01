shader_type canvas_item;
uniform vec4 crystal_color : source_color = vec4(0.12, 0.62, 1.0, 1.0);
uniform float speed = 0.22;
void fragment() {
	vec2 p = UV - vec2(0.5);
	float a = atan(p.y, p.x);
	float d = max(length(p), 0.025);
	float rays = abs(sin(a * 11.0 + TIME * speed));
	float facets = smoothstep(0.42, 0.95, rays);
	float tunnel = 1.0 - smoothstep(0.12, 0.95, d);
	vec3 col = mix(vec3(0.015,0.035,0.11), crystal_color.rgb, facets * tunnel);
	col += crystal_color.rgb * pow(1.0-d, 4.0) * 0.32;
	COLOR = vec4(col, 0.95);
}