shader_type canvas_item;

uniform vec4 line_color : source_color = vec4(0.05, 0.02, 0.03, 1.0);
uniform float width = 1.5;
uniform float fade = 1.0;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 px = TEXTURE_PIXEL_SIZE * width;
	float a = 0.0;
	for (int i = 0; i < 8; i++) {
		float ang = float(i) * 0.785398;
		a = max(a, texture(TEXTURE, UV + vec2(cos(ang), sin(ang)) * px).a);
	}
	vec4 outc = vec4(line_color.rgb, a);
	vec4 res = mix(outc, c, c.a);
	res.a *= fade;
	COLOR = res;
}
