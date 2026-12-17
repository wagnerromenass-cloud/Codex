shader_type canvas_item;
uniform float motion = 1.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() {
	vec2 uv = UV;
	float banner = smoothstep(0.12,0.37,uv.y)*(1.0-smoothstep(0.37,0.41,uv.y));
	float band = 1.0-smoothstep(0.018,0.035,abs(fract((uv.x-0.284)*4.1+0.5)-0.5)/4.1);
	float sway = sin(TIME*2.3+uv.y*22.0+uv.x*8.0);
	float ivy = smoothstep(0.015,0.17,COLOR.g-COLOR.r);
	uv.x += motion*sway*(banner*band*0.004+ivy*0.0018);
	COLOR = texture(TEXTURE,uv)*tint;
	COLOR.a *= 1.0 - smoothstep(0.45,0.715,UV.y);
}
