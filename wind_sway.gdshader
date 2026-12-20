shader_type spatial;

global uniform float wind_strength;

uniform vec4 albedo_color : source_color = vec4(0.4, 0.7, 0.3, 1.0);
uniform sampler2D albedo_texture : source_color, filter_linear_mipmap;
uniform bool use_texture = false;
uniform float sway_speed = 2.0;
uniform float max_sway = 0.08;
uniform float height_start = 0.0; // increase if tree trunks are swaying too much at the base

void vertex() {
	// Only sway vertices above height_start so bases/trunks stay planted
	float weight = max(0.0, VERTEX.y - height_start);
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float wave = sin(TIME * sway_speed + world_pos.x * 3.0 + world_pos.z * 2.5);
	VERTEX.x += wave * max_sway * wind_strength * weight;
	VERTEX.z += cos(TIME * sway_speed * 0.8 + world_pos.z * 3.0) * (max_sway * 0.5) * wind_strength * weight;
}

void fragment() {
	vec3 base = albedo_color.rgb;
	if (use_texture) {
		base *= texture(albedo_texture, UV).rgb;
	}
	ALBEDO = base;
	ROUGHNESS = 0.85;
}
