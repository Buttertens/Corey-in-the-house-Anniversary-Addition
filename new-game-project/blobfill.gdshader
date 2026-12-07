shader_type canvas_item;

uniform sampler2D smudgemap : filter_linear;
uniform float fillo = 0.0;
uniform vec2 wideboi = vec2(0.4567, 0.9892);
uniform vec2 talboi = vec2(0.5363, 0.7363);
uniform vec2 pixelpile = vec2(1200.0, 675.0);

void fragment() {
	vec4 jimbo = texture(TEXTURE, UV);
	vec2 smudge = texture(smudgemap, UV).rg;
	float ploink = floor(TIME * 7.0);
	vec2 dinky = UV * pixelpile;
	float scooch = smoothstep(0.28, 0.42, smudge.g);
	float glowy = min(jimbo.r, min(jimbo.g, jimbo.b));
	float milky = smoothstep(0.5, 0.82, glowy);
	float wibble = (UV.y - talboi.x) / (talboi.y - talboi.x);
	float wobbo = sin(wibble * 8.0 + ploink * 1.7) * 5.0 + sin(wibble * 21.0 - ploink * 2.3) * 2.5 + sin(wibble * 47.0 + ploink * 0.9) * 1.2;
	float longboi = (wideboi.y - wideboi.x) * pixelpile.x;
	float cliffy = wideboi.x * pixelpile.x - 12.0 + fillo * (longboi + 30.0) + wobbo;
	float yawn = cliffy - dinky.x;
	float blanket = smoothstep(0.0, 1.5, yawn);
	float doodly = sin((dinky.x * 0.85 + dinky.y * 0.55) + sin(dinky.y * 0.11 + ploink * 0.6) * 3.0);
	float clumpus = sin(dinky.x * 0.031 + dinky.y * 0.07 + ploink * 0.4) * 0.5 + 0.5;
	vec3 froggy = vec3(0.36, 0.86, 0.3);
	vec3 swampy = vec3(0.16, 0.64, 0.18);
	vec3 goop = mix(swampy, froggy, smoothstep(-0.4, 0.6, doodly) * 0.7 + clumpus * 0.3);
	float crusty = 1.0 - smoothstep(1.5, 4.5, yawn);
	goop = mix(goop, vec3(0.08, 0.38, 0.1), crusty * 0.85);
	float soaky = scooch * milky * blanket;
	COLOR = vec4(mix(jimbo.rgb, goop, soaky), jimbo.a);
}
