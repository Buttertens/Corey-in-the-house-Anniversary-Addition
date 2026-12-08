shader_type spatial;
render_mode shadows_disabled, fog_disabled;

uniform float pilly = 0.0;
uniform vec4 paint : source_color = vec4(1.0);

varying vec3 localpos;
varying flat vec4 tint;

void vertex() {
	localpos = VERTEX;
	tint = COLOR * paint;
}

void fragment() {
	vec3 col = tint.rgb;
	if (pilly > 0.5) {
		col = localpos.y > 0.0 ? tint.rgb : vec3(0.92);
		if (abs(localpos.y) < 0.02) {
			col *= 0.4;
		}
	}
	ALBEDO = col;
	ROUGHNESS = 0.22;
	SPECULAR = 0.7;
}
