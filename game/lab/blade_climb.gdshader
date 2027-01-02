shader_type canvas_item;
// O antebraço distante conserva a articulação sob a barba.
uniform float shoulder;
uniform float spine;
uniform float flutter;
uniform int part;
vec2 turn(vec2 p, vec2 center, float angle) {
	vec2 r = p-center;
	return center+vec2(r.x*cos(angle)-r.y*sin(angle),r.x*sin(angle)+r.y*cos(angle));
}
void vertex() {
	vec2 p = UV*vec2(768.,512.);
	float arm = part==2 ? 1.0 : 0.0;
	if(part==1) arm = smoothstep(132.,249.,p.y);
	float trunk = part==0 ? 1.-smoothstep(183.,354.,p.y) : 1.;
	vec2 q = turn(p,vec2(612.,148.),shoulder*arm);
	q = turn(q,vec2(599.,317.),spine*trunk);
	q.x += flutter*smoothstep(655.,768.,p.x)*sin(p.y*0.016);
	VERTEX = q;
}
void fragment() {
	vec2 p = UV*vec2(768.,512.);
	float x = p.x;
	// Contorno inferior da cruzeta, luvas e bracelete, até a ombreira.
	float edge = 561.0-0.46*x;
	if (x>390.) edge = 383.-0.37*(x-390.);
	if (x>428.) edge = 369.-0.98*(x-428.);
	if (x>454.) edge = 309.-0.40*(x-454.);
	if (x>492.) edge = 294.-0.33*(x-492.);
	if (x>560.) edge = 260.-0.71*(x-560.);
	if (x>626.) edge = 213.-1.89*(x-626.);
	float top = 490.-0.53*x;
	if (x>550.) top = 199.-0.85*(x-550.);
	if (x>600.) top = 156.+0.12*(x-600.);
	bool weapon = x<649. && p.y<=edge && (x<439. || p.y>top);
	bool back = x<535. && p.y<top+1. && p.y>max(131.,129.+(x-498.)*1.17) && x>428.;
	if (part==0 && (weapon || back)) discard;
	if (part==1 && !back) discard;
	if (part==2 && !weapon) discard;
}
