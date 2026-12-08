shader_type spatial;

uniform int subject = 0;
uniform vec2 canvassize = vec2(2.0, 1.3);
uniform float aging = 1.0;
uniform float seed = 0.0;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031 + seed * 0.013);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash(i);
	float b = hash(i + vec2(1.0, 0.0));
	float c = hash(i + vec2(0.0, 1.0));
	float d = hash(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 5; i++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}

float sdseg(vec2 p, vec2 a, vec2 b) {
	vec2 pa = p - a;
	vec2 ba = b - a;
	float h = clamp(dot(pa, ba) / dot(ba, ba), 0.0, 1.0);
	return length(pa - ba * h);
}

float voronoiedge(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	float d1 = 8.0;
	float d2 = 8.0;
	for (int y = -1; y <= 1; y++) {
		for (int x = -1; x <= 1; x++) {
			vec2 g = vec2(float(x), float(y));
			vec2 o = vec2(hash(i + g), hash(i + g + 17.0));
			float d = length(g + o - f);
			if (d < d1) {
				d2 = d1;
				d1 = d;
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return d2 - d1;
}

float strokefield(vec2 phys) {
	float angle = fbm(phys * 2.0) * 6.2831;
	vec2 dir = vec2(cos(angle), sin(angle));
	vec2 perp = vec2(-dir.y, dir.x);
	return noise(vec2(dot(phys, dir) * 7.0, dot(phys, perp) * 48.0));
}

vec3 landupper(vec2 uv, float aspect) {
	vec2 p = vec2(uv.x * aspect, uv.y);
	vec2 sun = vec2(0.68 * aspect, 0.5);
	float horizon = 0.36;
	float t = clamp((uv.y - horizon) / (1.0 - horizon), 0.0, 1.0);
	vec3 sky = mix(vec3(1.0, 0.8, 0.5), vec3(0.88, 0.6, 0.4), smoothstep(0.0, 0.3, t));
	sky = mix(sky, vec3(0.22, 0.36, 0.52), smoothstep(0.25, 1.0, t));
	float sd = length(p - sun);
	sky += vec3(1.0, 0.75, 0.4) * exp(-sd * 5.0) * 0.7;
	float cloud = fbm(vec2(p.x * 2.2, p.y * 6.5) + vec2(3.1, 0.0));
	float cloudmask = smoothstep(0.52, 0.72, cloud) * smoothstep(0.48, 0.8, uv.y);
	vec3 cloudcol = mix(vec3(0.5, 0.38, 0.42), vec3(1.0, 0.72, 0.48), exp(-sd * 2.5));
	cloudcol = mix(cloudcol, vec3(1.0, 0.92, 0.75), smoothstep(0.7, 0.85, cloud) * exp(-sd * 3.0));
	sky = mix(sky, cloudcol, cloudmask * 0.9);
	sky = mix(sky, vec3(1.0, 0.97, 0.86), 1.0 - smoothstep(0.03, 0.045, sd));
	vec3 col = sky;
	float far = horizon + 0.07 + 0.16 * fbm(vec2(uv.x * 3.5, 0.5));
	float farmask = 1.0 - smoothstep(far - 0.003, far + 0.003, uv.y);
	vec3 farcol = mix(vec3(0.62, 0.52, 0.6), sky, clamp(0.35 + 0.25 * (uv.y - horizon) / 0.2, 0.0, 1.0));
	col = mix(col, farcol, farmask);
	float mid = horizon + 0.02 + 0.12 * fbm(vec2(uv.x * 5.0 + 4.0, 1.5)) * (1.0 - smoothstep(0.35, 0.95, uv.x));
	float midmask = 1.0 - smoothstep(mid - 0.003, mid + 0.003, uv.y);
	vec3 midcol = mix(vec3(0.2, 0.26, 0.24), vec3(0.42, 0.36, 0.3), fbm(p * 12.0));
	midcol += vec3(0.5, 0.3, 0.1) * (1.0 - smoothstep(0.0, 0.02, mid - uv.y)) * 0.5;
	col = mix(col, midcol, midmask);
	return col;
}

vec3 landscape(vec2 uv, float aspect) {
	float horizon = 0.36;
	vec2 p = vec2(uv.x * aspect, uv.y);
	vec2 sun = vec2(0.68 * aspect, 0.5);
	vec3 col = landupper(uv, aspect);
	if (uv.y < horizon) {
		float ripple = (noise(vec2(uv.x * 4.0, uv.y * 140.0)) - 0.5) * 0.02;
		vec2 r = vec2(uv.x + ripple, 2.0 * horizon - uv.y);
		col = landupper(r, aspect) * vec3(0.72, 0.75, 0.8);
		float glint = smoothstep(0.75, 0.95, noise(vec2(uv.x * 60.0, uv.y * 300.0)));
		col += vec3(1.0, 0.8, 0.5) * glint * 0.35 * exp(-abs(uv.x - 0.68) * 8.0);
	}
	float shore = 0.13 + 0.07 * smoothstep(0.55, 1.0, uv.x) + 0.03 * fbm(vec2(uv.x * 9.0, 3.0));
	float shoremask = (1.0 - smoothstep(shore - 0.004, shore + 0.004, uv.y)) * smoothstep(0.4, 0.5, uv.x);
	vec3 shorecol = mix(vec3(0.16, 0.14, 0.08), vec3(0.36, 0.3, 0.14), fbm(p * 14.0));
	col = mix(col, shorecol, shoremask);
	vec2 cowp = p - vec2(0.8 * aspect, 0.155);
	float cow = length(cowp / vec2(0.018, 0.008));
	col = mix(col, vec3(0.3, 0.16, 0.08), 1.0 - smoothstep(0.9, 1.1, cow));
	float hill = 0.16 + 0.34 * (1.0 - smoothstep(0.0, 0.48, uv.x)) + 0.04 * fbm(vec2(uv.x * 12.0, 7.0));
	float hillmask = 1.0 - smoothstep(hill - 0.004, hill + 0.004, uv.y);
	vec3 hillcol = mix(vec3(0.1, 0.12, 0.06), vec3(0.3, 0.28, 0.12), fbm(p * 10.0));
	hillcol += vec3(0.55, 0.35, 0.1) * (1.0 - smoothstep(0.0, 0.035, hill - uv.y)) * 0.6;
	col = mix(col, hillcol, hillmask);
	float trunk = sdseg(p, vec2(0.19 * aspect, 0.34), vec2(0.21 * aspect, 0.62)) - 0.012 * (1.4 - (uv.y - 0.34) * 2.0);
	float branch = sdseg(p, vec2(0.2 * aspect, 0.52), vec2(0.3 * aspect, 0.64)) - 0.005;
	col = mix(col, vec3(0.12, 0.08, 0.05), 1.0 - smoothstep(0.0, 0.004, min(trunk, branch)));
	vec2 crown = vec2(0.22 * aspect, 0.68);
	vec2 cq = (p - crown) * vec2(1.0, 1.15);
	float blob = length(cq) - 0.2 - (fbm(p * 7.0) - 0.5) * 0.18 - (fbm(p * 22.0) - 0.5) * 0.06;
	float holes = smoothstep(0.62, 0.66, fbm(p * 16.0 + 4.0)) * smoothstep(-0.12, -0.04, blob);
	float leafmask = (1.0 - smoothstep(0.0, 0.006, blob)) * (1.0 - holes);
	float lit = clamp(dot(normalize(cq + vec2(0.0001)), normalize(sun - crown)) * 0.5 + 0.5, 0.0, 1.0);
	vec3 leafcol = mix(vec3(0.07, 0.11, 0.05), vec3(0.32, 0.34, 0.12), fbm(p * 30.0) * 0.7 + lit * 0.4);
	leafcol += vec3(0.6, 0.4, 0.1) * smoothstep(0.75, 1.0, lit) * smoothstep(-0.05, 0.0, blob) * 0.8;
	col = mix(col, leafcol, leafmask);
	vec2 figp = p - vec2(0.34 * aspect, 0.37);
	float figure = min(length(figp / vec2(0.006, 0.02)), length((figp - vec2(0.0, 0.026)) / vec2(0.006, 0.006)));
	col = mix(col, vec3(0.45, 0.12, 0.08), 1.0 - smoothstep(0.9, 1.1, figure));
	return col;
}

vec3 seascape(vec2 uv, float aspect) {
	vec2 p = vec2(uv.x * aspect, uv.y);
	vec2 moon = vec2(0.28 * aspect, 0.74);
	float horizon = 0.42;
	float t = clamp((uv.y - horizon) / (1.0 - horizon), 0.0, 1.0);
	vec3 sky = mix(vec3(0.16, 0.22, 0.3), vec3(0.02, 0.04, 0.09), t);
	float md = length(p - moon);
	sky += vec3(0.55, 0.6, 0.65) * exp(-md * 4.0) * 0.6;
	float cloud = fbm(vec2(p.x * 2.0, p.y * 5.0) + vec2(8.0, 2.0));
	float cmask = smoothstep(0.5, 0.75, cloud) * smoothstep(horizon, horizon + 0.15, uv.y);
	vec3 ccol = mix(vec3(0.06, 0.07, 0.1), vec3(0.78, 0.8, 0.82), exp(-md * 3.0) * smoothstep(0.5, 0.8, cloud));
	sky = mix(sky, ccol, cmask);
	sky += step(0.996, hash(floor(p * 300.0))) * (1.0 - cmask) * t * 0.8;
	sky = mix(sky, vec3(1.0, 0.98, 0.88), 1.0 - smoothstep(0.035, 0.042, md));
	vec3 col = sky;
	if (uv.y < horizon) {
		float depth = (horizon - uv.y) / horizon;
		vec3 sea = mix(vec3(0.1, 0.16, 0.2), vec3(0.02, 0.05, 0.07), depth);
		float wave = fbm(vec2(p.x * 6.0, uv.y * 80.0 * (1.3 - depth)));
		sea += vec3(0.25, 0.35, 0.38) * smoothstep(0.6, 0.8, wave) * (0.4 + depth * 0.6);
		float spread = 0.03 + depth * 0.25;
		float path = 1.0 - smoothstep(0.0, spread, abs(p.x - moon.x));
		float sparkle = smoothstep(0.55, 0.9, noise(vec2(p.x * 70.0, uv.y * 260.0)));
		sea += vec3(0.85, 0.85, 0.75) * path * sparkle * 0.9;
		col = sea;
	}
	float x0 = 0.64 * aspect;
	vec2 sp = p - vec2(x0, 0.36);
	float hullw = 0.17 - (0.05 - sp.y) * 1.2;
	float hull = step(0.0, sp.y) * step(sp.y, 0.05) * step(abs(sp.x + 0.01), hullw);
	hull = max(hull, step(0.08, sp.x) * step(sp.x, 0.16) * step(0.0, sp.y) * step(sp.y, 0.075));
	vec3 shipcol = vec3(0.04, 0.03, 0.03);
	shipcol += vec3(0.2, 0.18, 0.15) * step(0.03, sp.y) * step(sp.y, 0.036);
	col = mix(col, shipcol, hull);
	for (int i = 0; i < 3; i++) {
		float mx = -0.09 + float(i) * 0.085;
		float mh = 0.3 + ((i == 1) ? 0.05 : 0.0) - ((i == 2) ? 0.03 : 0.0);
		float mast = step(abs(sp.x - mx), 0.0025) * step(0.03, sp.y) * step(sp.y, mh);
		for (int k = 0; k < 3; k++) {
			float y0 = 0.08 + float(k) * mh * 0.27;
			float y1 = y0 + mh * 0.24;
			float sw = 0.065 * (1.0 - float(k) * 0.24);
			float bulge = sw * (1.0 + 0.15 * sin((sp.y - y0) / (y1 - y0) * 3.14159));
			float sail = step(y0, sp.y) * step(sp.y, y1) * step(abs(sp.x - mx), bulge);
			float shade = clamp(0.5 - (sp.x - mx) / bulge * 0.5, 0.0, 1.0);
			vec3 sailcol = mix(vec3(0.12, 0.13, 0.16), vec3(0.78, 0.8, 0.78), shade * 0.9);
			col = mix(col, sailcol, sail);
		}
		col = mix(col, vec3(0.05, 0.04, 0.03), mast);
		float rig = min(sdseg(sp, vec2(mx, mh), vec2(-0.19, 0.05)), sdseg(sp, vec2(mx, mh), vec2(0.15, 0.07)));
		col = mix(col, vec3(0.05, 0.05, 0.06), (1.0 - smoothstep(0.0008, 0.0018, rig)) * 0.8);
	}
	float flag = step(0.0, sp.x - 0.0) * step(sp.x, 0.03) * step(0.345, sp.y) * step(sp.y, 0.36 - sp.x * 0.3);
	col = mix(col, vec3(0.6, 0.08, 0.06), flag);
	float foam = step(abs(sp.y), 0.008) * step(abs(sp.x), 0.21) * smoothstep(0.4, 0.7, noise(vec2(sp.x * 200.0, sp.y * 400.0)));
	col = mix(col, vec3(0.75, 0.8, 0.8), foam * 0.8);
	return col;
}

void fragment() {
	vec2 uv = vec2(UV.x, 1.0 - UV.y);
	float aspect = canvassize.x / canvassize.y;
	vec2 phys = uv * canvassize;
	float stroke = strokefield(phys);
	vec3 col;
	if (subject == 3) {
		vec2 inner = (uv - vec2(0.09, 0.14)) / vec2(0.82, 0.76);
		vec3 paper = vec3(0.9, 0.85, 0.72) - fbm(phys * 6.0) * 0.08;
		paper = mix(paper, vec3(0.7, 0.55, 0.35), smoothstep(0.7, 0.8, fbm(phys * 9.0 + 5.0)) * 0.45 * aging);
		col = paper;
		if (inner.x > 0.0 && inner.x < 1.0 && inner.y > 0.0 && inner.y < 1.0) {
			float l = dot(seascape(inner, aspect * 0.82 / 0.76), vec3(0.3, 0.59, 0.11));
			l = clamp(l * 2.4 + 0.05, 0.0, 1.0);
			vec2 hp = phys * 75.0;
			float aa = fwidth(hp.x) * 1.5;
			float a1 = abs(fract(hp.x + hp.y) - 0.5);
			float a2 = abs(fract(hp.x - hp.y) - 0.5);
			float a3 = abs(fract(hp.y * 1.4) - 0.5);
			float w1 = (0.85 - l) * 0.45;
			float w2 = (0.55 - l) * 0.55;
			float w3 = (0.3 - l) * 1.2;
			float ink = 1.0 - smoothstep(w1, w1 + aa, a1);
			ink = max(ink, 1.0 - smoothstep(w2, w2 + aa, a2));
			ink = max(ink, 1.0 - smoothstep(w3, w3 + aa, a3));
			col = mix(paper, vec3(0.16, 0.11, 0.07), ink * 0.92);
		}
		vec2 plate = abs(uv - 0.5) - vec2(0.44, 0.41);
		float platemark = abs(max(plate.x, plate.y));
		col *= 1.0 - (1.0 - smoothstep(0.0015, 0.004, platemark)) * 0.18;
		float caption = step(abs(uv.y - 0.08), 0.007) * step(abs(uv.x - 0.5), 0.22) * step(0.45, noise(vec2(uv.x * 260.0, 1.0)));
		float subcaption = step(abs(uv.y - 0.055), 0.004) * step(abs(uv.x - 0.5), 0.12) * step(0.5, noise(vec2(uv.x * 300.0, 7.0)));
		col = mix(col, vec3(0.2, 0.14, 0.09), max(caption, subcaption) * 0.85);
		ALBEDO = col;
		ROUGHNESS = 0.85;
	} else {
		vec2 wob = vec2(noise(phys * 30.0), noise(phys * 30.0 + 11.0)) - 0.5;
		float angle = fbm(phys * 2.0) * 6.2831;
		vec2 dir = vec2(cos(angle), sin(angle));
		vec2 suv = uv + wob * 0.003 + dir * (stroke - 0.5) * 0.003;
		if (subject == 0) {
			col = landscape(suv, aspect);
		} else {
			col = seascape(suv, aspect);
		}
		col *= 0.96 + stroke * 0.07;
		float crack = 1.0 - smoothstep(0.0, 0.04, voronoiedge(phys * 16.0));
		col *= 1.0 - crack * 0.18 * aging;
		col *= mix(vec3(1.0), vec3(1.0, 0.88, 0.66), 0.4 * aging);
		col = pow(max(col, vec3(0.0)), vec3(1.08));
		float edge = min(min(uv.x, 1.0 - uv.x), min(uv.y, 1.0 - uv.y));
		col *= mix(0.7, 1.0, smoothstep(0.0, 0.05, edge));
		ALBEDO = col;
		ROUGHNESS = 0.55 + stroke * 0.15 + crack * 0.2;
		float e = 0.004;
		float hx = strokefield(phys + vec2(e, 0.0)) - stroke;
		float hy = strokefield(phys + vec2(0.0, e)) - stroke;
		NORMAL_MAP = vec3(0.5 - hx * 0.8, 0.5 + hy * 0.8, 1.0);
		NORMAL_MAP_DEPTH = 0.25;
	}
}
