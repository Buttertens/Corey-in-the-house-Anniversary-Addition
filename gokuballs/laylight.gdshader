shader_type spatial;

uniform sampler2D birbpic : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec2 bigness = vec2(22.0, 14.0);
uniform float glowjuice = 0.34;
uniform float birbjuice = 1.0;
uniform float birbfat = 4.5;

float hashbrown(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float mushy(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hashbrown(i), hashbrown(i + vec2(1.0, 0.0)), f.x), mix(hashbrown(i + vec2(0.0, 1.0)), hashbrown(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	vec2 p = (UV - 0.5) * bigness;
	p.y = -p.y;
	vec2 cellid = floor(p / 1.1);
	vec2 cell = fract(p / 1.1) - 0.5;
	float leady = smoothstep(0.455, 0.475, max(abs(cell.x), abs(cell.y)));
	vec3 glassy = mix(vec3(0.95, 0.5, 0.13), vec3(0.96, 0.74, 0.36), hashbrown(cellid));
	float diamondy = abs(cell.x) + abs(cell.y);
	glassy = mix(glassy, glassy * vec3(1.05, 1.08, 1.2), 1.0 - step(0.3, diamondy));
	leady = max(leady, 1.0 - smoothstep(0.012, 0.024, abs(diamondy - 0.3)));
	vec2 edgy = bigness * 0.5 - abs(p);
	float rimdist = min(edgy.x, edgy.y);
	if (rimdist < 1.4) {
		glassy = vec3(0.07, 0.15, 0.5);
		vec2 innards = bigness - 2.8;
		vec2 gappy = innards / (2.0 * round(innards / 2.8));
		vec2 sidey = (fract(p / gappy) - 0.5) * gappy / 1.4;
		float sealy = length(vec2(edgy.x < edgy.y ? sidey.y : sidey.x, (rimdist - 0.7) / 1.4));
		if (max(edgy.x, edgy.y) < 1.4) {
			sealy = length((edgy - 0.7) / 1.4);
		}
		glassy = mix(glassy, vec3(0.95, 0.62, 0.2), 1.0 - smoothstep(0.3, 0.31, sealy));
		glassy = mix(glassy, vec3(0.98, 0.92, 0.75), 1.0 - smoothstep(0.17, 0.18, sealy));
		leady = 1.0 - smoothstep(0.03, 0.05, abs(rimdist - 1.4));
		leady = max(leady, 1.0 - smoothstep(0.015, 0.03, abs(sealy - 0.3)));
		leady = max(leady, 1.0 - smoothstep(0.012, 0.025, abs(sealy - 0.17)));
	}
	glassy *= 0.78 + 0.3 * mushy(p * 2.3) + 0.14 * mushy(p * 9.0);
	vec3 shiny = mix(glassy * glowjuice, vec3(0.012), leady);
	vec2 q = p / birbfat;
	vec4 birb = texture(birbpic, vec2(q.x * 0.5 + 0.5, 0.5 - q.y * 0.5));
	float wheel = length(q);
	float inny = 1.0 - smoothstep(0.985, 0.995, wheel);
	shiny = mix(shiny, vec3(0.012), 1.0 - smoothstep(1.02, 1.03, wheel));
	shiny = mix(shiny, birb.rgb * birbjuice, inny);
	ALBEDO = vec3(0.02);
	EMISSION = shiny;
	ROUGHNESS = 0.4;
	SPECULAR = 0.1;
}
