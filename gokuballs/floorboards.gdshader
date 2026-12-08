shader_type spatial;

uniform vec4 woodlight : source_color = vec4(0.44, 0.26, 0.13, 1.0);
uniform vec4 wooddark : source_color = vec4(0.26, 0.14, 0.07, 1.0);
uniform float boardwidth = 0.45;
uniform float boardlength = 3.0;

varying vec3 worldpos;

float hash(float n) {
	return fract(sin(n * 127.1) * 43758.5453);
}

void vertex() {
	worldpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float row = floor(worldpos.z / boardwidth);
	float shift = hash(row) * boardlength;
	float column = floor((worldpos.x + shift) / boardlength);
	float id = hash(row * 17.0 + column * 3.1);
	float across = fract(worldpos.z / boardwidth);
	float along = fract((worldpos.x + shift) / boardlength);
	float seam = smoothstep(0.0, 0.04, across) * (1.0 - smoothstep(0.96, 1.0, across));
	seam *= smoothstep(0.0, 0.006, along) * (1.0 - smoothstep(0.994, 1.0, along));
	float grain = sin(worldpos.x * 9.0 + sin(worldpos.z * 23.0 + id * 6.0) * 1.5 + id * 10.0) * 0.5 + 0.5;
	vec3 wood = mix(wooddark.rgb, woodlight.rgb, id * 0.6 + grain * 0.4);
	ALBEDO = wood * mix(0.35, 1.0, seam);
	ROUGHNESS = mix(0.5, 0.05, seam);
	METALLIC = 0.1;
}
