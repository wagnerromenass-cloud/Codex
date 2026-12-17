shader_type canvas_item;

// O tecido avermelhado recebe um deslocamento pequeno dentro de cada quadro.
// O metal, a cabeça, o contorno alfa e o apoio permanecem fixos.
void fragment() {
	vec2 cell = fract(UV*4.0);
	float red = smoothstep(0.07,0.23,COLOR.r-max(COLOR.b,COLOR.g));
	float cloth = red*smoothstep(0.22,0.76,cell.y)*(1.0-smoothstep(0.46,0.59,cell.x));
	float ripple = sin(cell.y*11.0+TIME*3.5+cell.x*3.0);
	vec4 sample_color = texture(TEXTURE,UV+vec2(ripple*0.002,0.0004)*cloth);
	COLOR.rgb = mix(COLOR.rgb,sample_color.rgb,cloth*sample_color.a)*(1.0+cloth*ripple*0.10);
}
