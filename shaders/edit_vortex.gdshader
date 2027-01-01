shader_type canvas_item;
uniform vec4 vortex_color : source_color = vec4(0.72,0.22,1.0,1.0);
uniform float strength = 1.0;
void fragment() {
	vec2 p = UV - vec2(0.5);
	float radius = length(p);
	float angle = atan(p.y,p.x);
	float spiral = sin(angle*7.0 - radius*38.0 + TIME*3.0);
	float ring = exp(-abs(radius-(0.18+0.025*sin(TIME*2.0)))*24.0);
	float sparks = step(0.985, fract(sin(floor(angle*42.0)*91.7+floor(radius*90.0)*17.3)*43758.5));
	float alpha = clamp((ring*0.8 + max(spiral,0.0)*0.16 + sparks*0.8)*strength,0.0,1.0);
	COLOR = vec4(vortex_color.rgb,alpha);
}