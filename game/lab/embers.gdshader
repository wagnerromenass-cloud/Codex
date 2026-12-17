shader_type canvas_item;
render_mode unshaded, blend_add;

void fragment() {
	vec2 p = vec2(UV.x - 0.5, 1.0 - UV.y);
	float t = TIME * 5.0;
	float y = p.y;
	float x = p.x + y * (0.065 * sin(14.0*y - t) + 0.04*sin(20.0*y - 1.3*t));
	float tongue = 0.48 + 0.09 * sin(26.0*x + t) + 0.09 * cos(42.0*x - t);
	float heat = 1.0 - length(vec2(x * 4.0, y/tongue));
	float glow = exp(-length(vec2(p.x, y-0.12)) * 7.0);
	float fire = smoothstep(-0.12,0.15,heat);
	vec3 tint = mix(vec3(1.0,0.22,0.01),vec3(1.0,0.95,0.45),smoothstep(0.0,0.7,heat));
	COLOR = vec4(tint, (fire + glow*0.55) * smoothstep(0.0,0.08,y));
}
