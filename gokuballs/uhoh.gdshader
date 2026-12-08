shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, fog_disabled;

uniform vec4 paint : source_color = vec4(0.93, 0.91, 0.86, 1.0);
uniform float filly = 0.0;
uniform float boxy = 0.0;
uniform float smack = 0.0;
uniform vec2 chonk = vec2(4.0);

float inky(float d, float fat, float px) {
	return 1.0 - smoothstep(fat - px, fat + px, abs(d));
}

void fragment() {
	float boil = floor(TIME * 7.0);
	vec2 p = (UV - 0.5) * chonk;
	float px = max(length(fwidth(p)) * 0.6, 0.01);
	float outy = 0.0;
	float inny = 0.0;
	float far = 0.0;
	if (boxy > 0.5) {
		vec2 halfy = chonk * 0.5 - 0.28;
		vec2 wob = vec2(sin(p.y * 1.3 + boil * 1.7) * 0.07 + sin(p.y * 3.1 - boil) * 0.03, sin(p.x * 1.9 + boil * 2.3) * 0.06);
		vec2 q = abs(p + wob) - halfy;
		float d = max(q.x, q.y);
		outy = max(inky(d, 0.055, px), inky(d + 0.13 + wob.x, 0.03, px) * 0.8);
		inny = step(d, -0.1);
		far = (p.y / chonk.y) + 0.5;
	} else {
		float r = length(p);
		float a = atan(p.y, p.x);
		float big = chonk.x * 0.5 - 0.22;
		float wob = sin(a * 3.0 + boil * 1.3) * 0.07 + sin(a * 7.0 - boil * 2.1) * 0.03;
		float d = r - big - wob;
		outy = max(inky(d, 0.055, px), inky(d + 0.12 + sin(a * 2.0 + boil) * 0.08, 0.03, px) * 0.8);
		inny = step(d, -0.1);
		far = (p.x / chonk.x) + 0.5;
	}
	float slanty = p.x * 0.8 + p.y * 0.62 + sin(p.y * 1.1 + boil * 1.1) * 0.12 + sin(p.x * 2.3 - boil) * 0.05;
	float zig = abs(fract(slanty * 1.25) - 0.5) / 1.25;
	float scrawl = 1.0 - smoothstep(0.05 + smack * 0.2 - px, 0.05 + smack * 0.2 + px, zig);
	float done = step(far + sin(slanty * 9.0) * 0.015, filly);
	ALBEDO = paint.rgb;
	ALPHA = clamp(max(outy, scrawl * inny * done * 0.85), 0.0, 1.0) * paint.a;
}