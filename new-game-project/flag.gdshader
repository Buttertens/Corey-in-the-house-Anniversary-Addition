shader_type spatial;
render_mode cull_disabled;

uniform vec3 ketchup : source_color = vec3(0.7, 0.07, 0.13);
uniform vec3 blueberry : source_color = vec3(0.09, 0.12, 0.33);
uniform vec3 mayo : source_color = vec3(0.96, 0.95, 0.91);

float pointything(vec2 p, float r, float rf) {
	const vec2 kay = vec2(0.809016994375, -0.587785252292);
	const vec2 jay = vec2(-0.809016994375, -0.587785252292);
	p.x = abs(p.x);
	p -= 2.0 * max(dot(kay, p), 0.0) * kay;
	p -= 2.0 * max(dot(jay, p), 0.0) * jay;
	p.x = abs(p.x);
	p.y -= r;
	vec2 ba = rf * vec2(-kay.y, kay.x) - vec2(0.0, 1.0);
	float h = clamp(dot(p, ba) / dot(ba, ba), 0.0, r);
	return length(p - ba * h) * sign(p.y * ba.x - p.x * ba.y);
}

void vertex() {
	VERTEX.z += sin(UV.x * 21.0 + TIME * 0.9) * 0.025 * UV.x + sin(UV.y * 9.0 + UV.x * 13.0 + TIME * 0.6) * 0.012;
}

void fragment() {
	vec2 hoisty = vec2(UV.x * 1.9, UV.y);
	float stripo = floor(UV.y * 13.0);
	vec3 crayon = mod(stripo, 2.0) < 0.5 ? ketchup : mayo;
	if (hoisty.x < 0.76 && hoisty.y < 7.0 / 13.0) {
		crayon = blueberry;
		float besty = 100.0;
		for (int i = 0; i < 9; i++) {
			float yippee = 0.054 + float(i) * 0.054;
			bool evenrow = i % 2 == 0;
			int howmany = evenrow ? 6 : 5;
			float scoot = evenrow ? 0.063 : 0.126;
			for (int j = 0; j < 6; j++) {
				if (j >= howmany) {
					break;
				}
				vec2 q = hoisty - vec2(scoot + float(j) * 0.126, yippee);
				q.y = -q.y;
				besty = min(besty, pointything(q, 0.0308, 0.382));
			}
		}
		float fuzz = fwidth(besty) * 0.8;
		crayon = mix(mayo, crayon, smoothstep(-fuzz, fuzz, besty));
	}
	float rumple = sin(UV.x * 55.0 + sin(UV.y * 6.0) * 1.7) * 0.5 + 0.5;
	ALBEDO = crayon * (0.86 + rumple * 0.14);
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
}
