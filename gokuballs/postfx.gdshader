shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_linear_mipmap;
uniform float aberration = 0.008;
uniform float vignette = 0.6;
uniform float grain = 0.07;
uniform float halo = 0.1;

float rand(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 off = (uv - 0.5) * aberration;
	float r = texture(screen, uv + off).r;
	float g = texture(screen, uv).g;
	float b = texture(screen, uv - off).b;
	vec3 col = vec3(r, g, b);
	vec3 soft = textureLod(screen, uv, 5.0).rgb;
	float smudge = 0.6 + 0.4 * sin(uv.x * 23.0 + uv.y * 17.0) * sin(uv.y * 11.0 - uv.x * 7.0);
	col += soft * soft * halo * smudge;
	float d = length((uv - 0.5) * vec2(1.5, 1.0));
	col *= 1.0 - smoothstep(0.35, 1.1, d) * vignette;
	col += (rand(uv * 731.0 + fract(TIME)) - 0.5) * grain;
	COLOR = vec4(col, 1.0);
}
