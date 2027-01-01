shader_type canvas_item;

// Coordenadas normalizadas da pose de impacto. A lâmina e a empunhadura
// compartilham a mesma transformação rígida. Joelhos e pés ficam no piso.
uniform float reach;
uniform float lean;
uniform float breeze;
uniform float defeat;
uniform vec2 support;
vec2 pivot(vec2 p, vec2 joint, float angle) {
	float s = sin(angle);
	float c = cos(angle);
	vec2 v = p-joint;
	return joint+vec2(c*v.x-s*v.y,s*v.x+c*v.y);
}
void vertex(){
	vec2 p = UV;
	float blade = 1.0-smoothstep(0.612,0.646,p.x+p.y*0.50);
	float arms = (1.0-smoothstep(0.52,0.78,p.x))*(1.0-smoothstep(0.54,0.65,p.y+p.x*0.40));
	float grip = max(blade,arms);
	float chest = max(grip,1.0-smoothstep(0.35,0.77,p.y));
	float handle = (1.0-smoothstep(0.405,0.62,p.x))*(1.0-smoothstep(0.39,0.44,p.y));
	vec2 q = pivot(p,vec2(0.289,0.44),0.195*handle);
	q = pivot(q,vec2(0.68,0.225),reach*grip);
	q = pivot(q,vec2(0.68,0.54),lean*chest);
	q -= support*grip;
	q.x += breeze*smoothstep(0.77,1.0,p.x)*sin(3.14*p.y);
	q = pivot(q,vec2(0.53,0.91),-defeat*0.31);
	VERTEX = q;
}
