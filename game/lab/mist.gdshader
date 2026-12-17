shader_type canvas_item;
varying vec4 tint;
uniform bool cascade;
void vertex() { tint = COLOR; }
void fragment() {
	vec2 uv = UV;
	float cloud = (1.0-smoothstep(0.01,0.24,uv.y))*sin(TIME*0.19+uv.y*10.0);
	uv.x += 0.006*cloud*sin(uv.x*3.14159);
	float fog = 0.04+0.035*sin(TIME*0.31+uv.x*22.0+uv.y*16.0);
	COLOR = mix(texture(TEXTURE,uv)*tint,vec4(0.71,0.76,0.83,1.0),fog);
	if (cascade) {
		float mask = smoothstep(0.24,0.58,COLOR.b-COLOR.r)*smoothstep(0.34,0.65,COLOR.g);
		float stream = sin(uv.y*116.0 - TIME*5.0 + sin(uv.x*740.0));
		COLOR.rgb += vec3(0.07,0.10,0.12)*mask*stream;
	}
}
