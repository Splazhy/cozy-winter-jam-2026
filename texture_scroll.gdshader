shader_type canvas_item;

uniform vec2 speed = vec2(0.0, 0.1);
uniform float alpha = 1.0;

void fragment() {
	COLOR = texture(TEXTURE, mod(UV + TIME * speed, 1.0));
	COLOR.a = min(COLOR.a, alpha);
}
