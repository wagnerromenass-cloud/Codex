shader_type canvas_item;
// No primeiro arco a ponta ultrapassa a célula, acima da capa vizinha.
uniform int pose;
void fragment() {
	if ((pose==2 && UV.x>0.755 && UV.y>0.12) ||
		(pose==3 && UV.x<0.795 && UV.y<0.12)) { discard; }
}
