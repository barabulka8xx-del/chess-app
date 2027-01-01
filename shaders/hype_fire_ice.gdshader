shader_type canvas_item;
uniform float fill = 0.5;
uniform float pulse_speed = 2.0;
void fragment() {
	vec2 uv = UV;
	float edge = smoothstep(fill-0.025, fill+0.025, uv.y);
	vec3 ice = vec3(0.12,0.62,1.0);
	vec3 fire = vec3(1.0,0.20,0.035);
	vec3 col = mix(ice,fire,uv.y);
	float flame = sin(uv.x*32.0 + TIME*pulse_speed*2.0 + uv.y*18.0)*0.08;
	col += flame * vec3(0.8,0.35,0.1);
	float alpha = step(1.0-uv.y,fill) * (0.72 + 0.28*sin(TIME*pulse_speed+uv.x*12.0));
	COLOR = vec4(col,alpha);
}