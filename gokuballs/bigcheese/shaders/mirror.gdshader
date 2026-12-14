shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D reflect_tex : source_color, filter_linear;
uniform vec4 tint : source_color = vec4(0.86, 0.93, 1.0, 1.0);
uniform float strength = 0.94;
uniform float smudge = 0.12;

float hash(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = vec2(1.0 - SCREEN_UV.x, SCREEN_UV.y);
	vec3 col = texture(reflect_tex, uv).rgb * tint.rgb;
	float dirt = hash(floor(UV * 60.0)) * smudge;
	float streak = smoothstep(0.0, 1.0, sin(UV.x * 7.0 + UV.y * 3.0) * 0.5 + 0.5) * 0.04;
	float edge = smoothstep(0.0, 0.07, min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y)));
	col = mix(col, vec3(0.45, 0.55, 0.65), dirt + streak);
	ALBEDO = col * strength * mix(0.55, 1.0, edge);
}
