shader_type canvas_item;
render_mode unshaded;

uniform sampler2D cloud_pattern : repeat_enable, filter_linear;
uniform vec2 camera_origin;
uniform vec2 camera_extent;
uniform vec2 traveler;
uniform vec4 fog_color : source_color;
uniform float haze;
uniform float tunnel;
uniform float elapsed;
uniform bool fine_wisps = true;
uniform bool torchlit;
uniform float sky_strength;
uniform float daylight;

void fragment() {
	vec2 uv = UV;
	vec2 land = uv * camera_extent;
	// The nearer bank travels faster and follows less of the camera movement.
	vec2 far_uv = (land + camera_origin) * vec2(0.0033, 0.0074);
	vec2 near_uv = (land + camera_origin * 0.58) * vec2(0.0052, 0.0115);
	float distant = texture(cloud_pattern, far_uv + vec2(-elapsed * 0.014, elapsed * 0.003)).r;
	float nearby = texture(cloud_pattern, near_uv + vec2(-elapsed * 0.027, -elapsed * 0.007)).r;
	float wisps = 0.5;
	if (fine_wisps) {
		wisps = texture(cloud_pattern, near_uv * 2.14 + vec2(elapsed * 0.014, 0.37)).r;
	}
	float banks = smoothstep(0.37, 0.73, distant + (wisps - 0.5) * 0.23);
	float drift = smoothstep(0.43, 0.78, nearby);
	float distance_to_traveler = length((land - traveler) * vec2(1.0, 1.2));
	float clearing = smoothstep(17.0, 95.0, distance_to_traveler);
	float air = haze * (banks * 0.62 + drift * 0.38) * mix(0.38, 1.0, clearing);
	float edge = length((uv - 0.5) * vec2(1.36, 1.04));
	float shade = smoothstep(0.23, 0.80, edge) * (0.21 + 0.10 * tunnel);
	vec3 edge_color = vec3(0.025, 0.038, 0.062);
	float lit_dust = torchlit ? (1.0 - smoothstep(10.0, 68.0, distance_to_traveler)) * banks * 0.08 : 0.0;
	float shaft = 0.0;
	if (sky_strength > 0.0) {
		float angle = dot(land + camera_origin * 0.83, vec2(0.091, -0.052));
		float opening = smoothstep(0.60, 0.94, cos(angle + distant * 0.8));
		shaft = sky_strength * opening * smoothstep(0.43, 0.72, distant) * (0.041 + 0.053 * daylight);
	}
	vec3 sky_tint = mix(vec3(0.47, 0.60, 0.82), vec3(0.90, 0.79, 0.58), daylight);
	float alpha = air + shade + lit_dust + shaft;
	vec3 tint = edge_color * shade + fog_color.rgb * air + vec3(0.92, 0.62, 0.34) * lit_dust + sky_tint * shaft;
	COLOR = vec4(tint / max(alpha, 0.001), alpha);
}
