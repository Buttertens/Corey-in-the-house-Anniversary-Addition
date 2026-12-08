shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 paint : source_color = vec4(0.93, 0.91, 0.86, 1.0);
uniform float howbig = 1.0;
uniform float halfy = 20.0;
uniform float oomph = 1.0;

void fragment() {
	float boil = floor(TIME * 9.0);
	vec2 p = (UV - 0.5) * 2.0 * halfy;
	float r = length(p);
	float a = atan(p.y, p.x);
	float px = max(length(fwidth(p)) * 0.6, 0.01);
	float ink = 0.0;
	for (int i = 0; i < 4; i++) {
		float n = float(i);
		float wob = sin(a * (5.0 + n * 2.0) + boil * (1.1 + n)) * 0.09 + sin(a * (17.0 + n * 5.0) - boil * 2.3) * 0.04;
		float gap = smoothstep(-0.75, -0.55, sin(a * (2.0 + n) + n * 2.1 + boil * 0.7));
		float d = abs(r + wob - howbig + 0.24 * (n - 1.5));
		ink = max(ink, (1.0 - smoothstep(0.055 - px, 0.055 + px, d)) * gap);
	}
	ALBEDO = paint.rgb;
	ALPHA = ink * oomph;
}