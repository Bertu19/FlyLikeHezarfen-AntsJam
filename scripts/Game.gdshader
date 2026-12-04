shader_type canvas_item;
void fragment() {
	vec4 col = texture(TEXTURE, UV);
	if (col.r > 0.8 && col.g < 0.2 && col.b > 0.8) {
		discard;
	}
	COLOR = col;
}