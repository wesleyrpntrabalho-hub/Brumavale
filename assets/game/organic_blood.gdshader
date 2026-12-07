shader_type canvas_item;
// Quantized pigment and wet glints; no UV displacement of the base sprite.
uniform float seed = 0.0;
uniform float intensity : hint_range(0.0, 1.0) = 0.65;
uniform float freshness : hint_range(0.0, 1.0) = 1.0;
uniform float opacity = 1.0;
float grain(vec2 p) {
	return fract(sin(dot(p, vec2(17.13, 49.71)) + seed) * 43758.5453);
}
void fragment() {
	vec2 pixel = floor(UV * vec2(20.0, 12.0));
	vec2 q = (pixel + 0.5) / vec2(20.0, 12.0) * 2.0 - 1.0;
	float noise = grain(pixel);
	float shape = 1.0 - length(q * vec2(1.0, 1.12)) + (noise - 0.5) * 0.44;
	float body = step(0.12, shape);
	float fleck = step(0.93, noise) * step(-0.25, shape);
	float pulse = 0.82 + 0.18 * sin(TIME * 2.1 + seed);
	vec3 dark = mix(vec3(0.15, 0.035, 0.043), vec3(0.45, 0.045, 0.065), freshness);
	vec3 wet = vec3(0.85, 0.22, 0.24);
	float glint = step(0.88, noise) * body * freshness * pulse;
	COLOR = vec4(mix(dark, wet, glint * 0.62), max(body, fleck * 0.65) * intensity * opacity);
}
