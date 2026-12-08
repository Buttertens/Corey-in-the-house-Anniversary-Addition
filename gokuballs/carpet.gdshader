shader_type spatial;

uniform vec4 emerald : source_color = vec4(0.1, 0.36, 0.23, 1.0);
uniform vec4 deepgreen : source_color = vec4(0.05, 0.2, 0.13, 1.0);
uniform vec4 gold : source_color = vec4(0.8, 0.62, 0.25, 1.0);
uniform vec4 oak : source_color = vec4(0.52, 0.34, 0.16, 1.0);
uniform vec4 rose : source_color = vec4(0.6, 0.16, 0.14, 1.0);
uniform vec2 halfsize = vec2(6.5, 5.0);
uniform float cellsize = 1.6;

varying vec3 localpos;

void vertex() {
	localpos = VERTEX;
}

void fragment() {
	vec2 p = localpos.xz;
	vec2 inset = halfsize - abs(p);
	float edge = min(inset.x, inset.y);
	vec3 col = emerald.rgb;
	if (edge < 0.25) {
		col = oak.rgb;
	} else if (edge < 0.33) {
		col = gold.rgb;
	} else if (edge < 0.85) {
		float t = inset.x < inset.y ? p.y : p.x;
		float s = abs(fract(t / 0.6) - 0.5);
		float v = abs(edge - 0.59) / 0.26;
		float shape = s + v * 0.5;
		col = deepgreen.rgb;
		col = mix(col, gold.rgb, 1.0 - step(0.4, shape));
		col = mix(col, rose.rgb, 1.0 - step(0.14, shape));
	} else if (edge < 0.93) {
		col = gold.rgb;
	} else {
		vec2 c = fract(p / cellsize + 0.5) - 0.5;
		float diamond = abs(c.x) + abs(c.y);
		float ring = step(0.4, diamond) * (1.0 - step(0.47, diamond));
		float rosette = 1.0 - step(0.12, length(c));
		float petals = clamp((1.0 - step(0.05, abs(c.x))) + (1.0 - step(0.05, abs(c.y))), 0.0, 1.0);
		petals *= 1.0 - step(0.3, length(c));
		float leaf = 1.0 - step(0.07, length(abs(c) - vec2(0.18)));
		col = mix(col, oak.rgb, petals * 0.8);
		col = mix(col, gold.rgb, max(ring, leaf * 0.9));
		col = mix(col, rose.rgb, rosette);
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
}
