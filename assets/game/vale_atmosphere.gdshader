shader_type canvas_item;
render_mode unshaded;

uniform sampler2D cloud_pattern : repeat_enable, filter_linear;
// Only this map-sized pass samples the already lit world; the HUD is drawn later.
uniform sampler2D scene_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec2 camera_origin;
uniform vec2 camera_extent;
uniform vec2 traveler;
uniform vec4 fog_color : source_color;
uniform float haze;
uniform float tunnel;
uniform float elapsed;
uniform bool fine_wisps = true;
uniform bool torchlit;
uniform vec2 torch_origin;
uniform float torch_radius = 112.0;
uniform float torch_strength = 1.0;
uniform float torch_edge_strength = 1.0;
uniform float sky_strength;
uniform float daylight;
uniform float horror = 0.0;
uniform float grade_strength = 0.16;
uniform float grade_contrast = 1.035;
uniform float grade_saturation = 1.055;
uniform float grade_warmth = 0.012;
uniform float volumetric_strength = 1.0;
uniform bool fine_glow = true;
uniform vec2 screen_min;
uniform vec2 screen_max;
float luminance(vec3 c) { return dot(c, vec3(0.2126, 0.7152, 0.0722)); }
float hash_pixel(vec2 p) { return fract(sin(dot(p,vec2(12.9898,78.233))) * 43758.5453); }
vec3 glow_sample(vec2 uv) {
	vec3 c = texture(scene_texture, clamp(uv,screen_min,screen_max)).rgb;
	float value = max(c.r, max(c.g,c.b));
	float saturation = value - min(c.r,min(c.g,c.b));
	return c * smoothstep(0.66,0.94,value) * smoothstep(0.19,0.52,saturation);
}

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
	float fire_distance = length((land - torch_origin) * vec2(1.0, 1.08));
	// A small lit core fades smoothly into the surrounding original palette.
	float halo = 1.0 - smoothstep(torch_radius * 0.20, torch_radius, fire_distance);
	float illumination = torchlit ? halo * torch_strength : 0.0;
	float perimeter = torchlit ? smoothstep(torch_radius * 0.52, torch_radius * 1.18, fire_distance) * torch_edge_strength : 0.0;
	float air = haze * (banks * 0.62 + drift * 0.38) * mix(0.38, 1.0, clearing);
	// Clear the fog locally instead of placing a dark veil over the flame.
	air *= mix(1.0, 0.42, illumination);
	float edge = length((uv - 0.5) * vec2(1.36, 1.04));
	float shade = smoothstep(0.23, 0.80, edge) * (0.15 + 0.12 * tunnel) * mix(1.0, 0.58, illumination);
	vec3 edge_color = vec3(0.025, 0.038, 0.062);
	float lit_dust = illumination * banks * 0.025;
	float shaft = 0.0;
	if (sky_strength > 0.0) {
		float angle = dot(land + camera_origin * 0.83, vec2(0.091, -0.052));
		float opening = smoothstep(0.60, 0.94, cos(angle + distant * 0.8));
		float ray_pattern = pow(max(0.0, cos(angle * 2.2 + distant * 3.1)), 10.0);
		float ray_variation = 0.86 + 0.14 * texture(cloud_pattern, far_uv * 1.7 + vec2(elapsed * 0.006, 0.0)).r;
		shaft = sky_strength * opening * smoothstep(0.43, 0.72, distant) * (0.041 + 0.053 * daylight)
			* volumetric_strength * (0.78 + ray_pattern * 0.22) * ray_variation;
	}
	vec3 sky_tint = mix(vec3(0.47, 0.60, 0.82), vec3(0.90, 0.79, 0.58), daylight);
	float alpha = air + shade + lit_dust + shaft;
	vec3 tint = edge_color * shade + fog_color.rgb * air + vec3(0.92, 0.62, 0.34) * lit_dust + sky_tint * shaft;
	// No global exposure boost or gamma lift: retain the 1.9.2 colours.
	// Add a little warm midtone contrast only near the actual flame. Highlights
	// naturally receive less boost, avoiding a pale, washed-out white circle.
	vec3 scene = clamp(texture(scene_texture, SCREEN_UV).rgb, vec3(0.0), vec3(1.0));
	// Chromatic stress is confined to the periphery in corrupted regions.
	float stress = horror * smoothstep(0.52, 0.77, edge);
	vec2 shift = SCREEN_PIXEL_SIZE * vec2(1.0, 0.0);
	if (stress > 0.015) {
		scene.r = mix(scene.r, texture(scene_texture, clamp(SCREEN_UV+shift,screen_min,screen_max)).r,stress*0.22);
		scene.b = mix(scene.b, texture(scene_texture, clamp(SCREEN_UV-shift,screen_min,screen_max)).b,stress*0.18);
	}
	vec3 exposed = scene + scene * (1.0 - scene) * vec3(0.34, 0.23, 0.12) * illumination;
	vec3 composite = mix(exposed, tint / max(alpha, 0.001), clamp(alpha, 0.0, 1.0));
	// In dark areas, retain contrast at the edge of the torch's reach. Daylight
	// has no additional vignette, and extinguishing restores exactly the base.
	composite *= 1.0 - 0.19 * perimeter;
	// Desaturate non-red pigments, preserve blood and spell chroma.
	float red = smoothstep(0.045,0.25,composite.r-max(composite.g,composite.b));
	composite = mix(composite,vec3(luminance(composite)),(0.045+horror*0.18)*(1.0-red*0.85));
	composite *= mix(vec3(1.0),vec3(0.94,0.98,1.045),horror*(1.0-red));
	// Subtle regional film grade: contrast and saturation are applied around
	// middle grey so the original pixel-art palette and highlight detail survive.
	float grade_luma = luminance(composite);
	vec3 graded = mix(vec3(grade_luma), composite, grade_saturation);
	graded = (graded - vec3(0.5)) * grade_contrast + vec3(0.5);
	graded += vec3(grade_warmth, grade_warmth * 0.28, -grade_warmth * 0.42);
	composite = mix(composite, graded, clamp(grade_strength, 0.0, 0.35));
	// A selective nearest-neighbor bloom adds highlights without blurring the scene.
	if (fine_glow) {
		vec2 p = SCREEN_PIXEL_SIZE * 2.0;
		vec3 halo_color = glow_sample(SCREEN_UV+vec2(p.x,0.0))+glow_sample(SCREEN_UV-vec2(p.x,0.0))
			+glow_sample(SCREEN_UV+vec2(0.0,p.y))+glow_sample(SCREEN_UV-vec2(0.0,p.y));
		composite += halo_color*0.029;
	}
	// Stable pixel-sized grain, renewed slowly rather than flashing every frame.
	float grain = hash_pixel(floor((land+camera_origin)*2.0)+floor(elapsed*5.0)*17.0)-0.5;
	composite += grain * (0.012+horror*0.022);
	COLOR = vec4(clamp(composite, vec3(0.0), vec3(1.0)), 1.0);
}
