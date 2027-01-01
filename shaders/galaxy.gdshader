shader_type canvas_item;
uniform vec4 nebula_a : source_color = vec4(0.10,0.30,0.22,1.0);
uniform vec4 nebula_b : source_color = vec4(0.40,0.18,0.68,1.0);
uniform float speed = 0.025;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1,311.7))) * 43758.5453); }
void fragment() {
	vec2 uv = UV;
	float cloud = sin(uv.x*8.0 + TIME*speed*5.0) * cos(uv.y*6.0 - TIME*speed*3.0);
	vec3 col = mix(nebula_a.rgb, nebula_b.rgb, cloud*0.25+0.5);
	vec2 cell = floor(uv*vec2(95.0,60.0));
	float star = step(0.996, hash(cell));
	col += vec3(star * (0.65 + 0.35*sin(TIME*2.0+hash(cell)*6.28)));
	COLOR = vec4(col,1.0);
}