shader_type spatial;
render_mode cull_disabled;

uniform vec4 plopspots[8];
uniform float clocky = 0.0;
uniform sampler2D behind : hint_screen_texture, filter_linear_mipmap, repeat_disable;
uniform vec3 murk : source_color = vec3(0.05, 0.11, 0.035);
varying vec3 wpos;

float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float blur(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}

float tall(vec2 p) {
	float h = blur(p * 1.3 + vec2(TIME * 0.5, TIME * 0.12)) * 0.5 + blur(p * 3.1 - vec2(TIME * 0.35, TIME * 0.3)) * 0.28 + blur(p * 7.0 + vec2(TIME * 0.9, 0.0)) * 0.1;
	for (int i = 0; i < 8; i++) {
		float age = clocky - plopspots[i].z;
		if (age > 0.0 && age < 2.5) {
			float d = distance(p, plopspots[i].xy);
			h += sin((d - age * 3.2) * 9.0) * exp(-abs(d - age * 3.2) * 2.2) * exp(-age * 1.5) * plopspots[i].w;
		}
	}
	return h;
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float e = 0.04;
	float h = tall(wpos.xz);
	vec2 g = vec2(tall(wpos.xz + vec2(e, 0.0)) - h, tall(wpos.xz + vec2(0.0, e)) - h) / e;
	vec3 n = normalize(vec3(-g.x * 0.12, 1.0, -g.y * 0.12));
	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
	vec3 under = textureLod(behind, SCREEN_UV + g * 0.006, 1.0).rgb;
	vec2 sw = wpos.xz + (vec2(blur(wpos.xz * 1.7 + 3.0), blur(wpos.xz * 1.7 + 17.0)) - 0.5) * 1.6;
	float sn = blur(sw * 0.55 + vec2(TIME * 0.07, 0.0)) * 0.6 + blur(sw * 1.9 + vec2(TIME * 0.05, 4.0)) * 0.27 + blur(sw * 5.3) * 0.13;
	float scum = smoothstep(0.6, 0.78, sn);
	float fres = pow(1.0 - max(dot(NORMAL, VIEW), 0.0), 4.0);
	ALBEDO = mix(murk, vec3(0.16, 0.21, 0.08), scum * 0.55);
	EMISSION = under * vec3(0.35, 0.5, 0.25) * (1.0 - scum * 0.7) * (1.0 - fres);
	ROUGHNESS = mix(0.14, 0.5, scum);
	SPECULAR = 0.7;
}