shader_type spatial;

uniform vec4 paper : source_color = vec4(0.91, 0.86, 0.73, 1.0);
uniform vec4 lattice : source_color = vec4(0.78, 0.62, 0.32, 1.0);
uniform vec4 accent : source_color = vec4(0.62, 0.17, 0.15, 1.0);
uniform vec4 dado : source_color = vec4(0.8, 0.74, 0.6, 1.0);
uniform float tiles = 1.4;
uniform float railheight = 1.4;

varying vec3 worldpos;

void vertex() {
	worldpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = vec2(worldpos.x + worldpos.z, worldpos.y) * tiles;
	vec2 diag = vec2(uv.x + uv.y, uv.x - uv.y);
	vec2 cell = fract(diag);
	float edge = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
	float linemask = 1.0 - smoothstep(0.02, 0.045, edge);
	vec2 mid = abs(cell - 0.5);
	float gem = 1.0 - smoothstep(0.08, 0.1, mid.x + mid.y);
	vec3 col = mix(paper.rgb, lattice.rgb, linemask * 0.8);
	col = mix(col, accent.rgb, gem);
	if (worldpos.y < railheight) {
		float panel = step(0.06, fract(uv.x * 0.35));
		col = dado.rgb * mix(0.8, 1.0, panel);
	}
	ALBEDO = col;
	ROUGHNESS = 0.35;
}
