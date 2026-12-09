shader_type spatial;
render_mode depth_test_disabled;

uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform vec4 albedo_color : source_color = vec4(1.0);

// Gloss & highlight controls
uniform float roughness_value : hint_range(0.0, 1.0) = 0.08;
uniform float specular_value : hint_range(0.0, 1.0) = 0.85;
uniform float clearcoat_value : hint_range(0.0, 1.0) = 0.6;
uniform float gloss_ripple : hint_range(0.0, 0.5) = 0.08;

// Jiggle & squash-stretch controls
uniform float jiggle_strength : hint_range(0.0, 3.0) = 1.0;
uniform float squash_stretch : hint_range(0.0, 1.0) = 0.25;
uniform vec3 jiggle_offset_world = vec3(0.0);

// Global Y height weighting (x = min global Y, y = max global Y)
uniform vec2 global_y_range = vec2(0.0, 2.0);
uniform float invert_global_y : hint_range(0.0, 1.0) = 0.0;

// Optional extra mask (vertex color R)
uniform float use_vertex_color_mask : hint_range(0.0, 1.0) = 0.0;

varying float v_wobble_mag;

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;

	float denom = max(0.0001, global_y_range.y - global_y_range.x);
	float y_factor = clamp((world_pos.y - global_y_range.x) / denom, 0.0, 1.0);
	y_factor = mix(y_factor, 1.0 - y_factor, invert_global_y);

	float vert_mask = mix(1.0, COLOR.r, use_vertex_color_mask);
	float mask = y_factor * vert_mask;

	vec3 local_offset = (inverse(MODEL_MATRIX) * vec4(jiggle_offset_world, 0.0)).xyz * jiggle_strength * mask;

	float mag = length(local_offset);
	v_wobble_mag = mag;

	if (mag > 0.0001 && squash_stretch > 0.0001) {
		vec3 axis = local_offset / mag;
		float along = dot(VERTEX, axis);
		vec3 perp = VERTEX - axis * along;
		float stretch = 1.0 + mag * squash_stretch * mask;
		float squash = 1.0 / sqrt(max(0.1, stretch));
		VERTEX = axis * (along * stretch) + perp * squash;
	}

	VERTEX += local_offset;
}

void fragment() {
	vec4 tex = texture(albedo_texture, UV);
	ALBEDO = tex.rgb * albedo_color.rgb;
	ALPHA = tex.a * albedo_color.a;

	ROUGHNESS = roughness_value;
	SPECULAR = specular_value;
	CLEARCOAT = clearcoat_value;
	CLEARCOAT_ROUGHNESS = max(0.02, roughness_value * 0.5);

	if (gloss_ripple > 0.0001 && v_wobble_mag > 0.0001) {
		float wave = sin(UV.x * 18.0 + TIME * 10.0) * cos(UV.y * 18.0 - TIME * 8.0);
		NORMAL = normalize(NORMAL + vec3(wave, wave * 0.5, -wave) * gloss_ripple * clamp(v_wobble_mag * 4.0, 0.0, 1.0));
	}
}