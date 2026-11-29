shader_type canvas_item;

const vec2 BACKGROUND_PIXELS = vec2(384.0, 216.0);

float hash_cell(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

float soft_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = smoothstep(vec2(0.0), vec2(1.0), fract(point));
	float top = mix(hash_cell(cell), hash_cell(cell + vec2(1.0, 0.0)), blend.x);
	float bottom = mix(hash_cell(cell + vec2(0.0, 1.0)), hash_cell(cell + vec2(1.0)), blend.x);
	return mix(top, bottom, blend.y);
}

float mist_band(vec2 pixel, float height, float drift, float seed) {
	float x = pixel.x * 5.0 - drift;
	float center = height + (soft_noise(vec2(x, seed)) - 0.5) * 0.13;
	float falloff = 1.0 - smoothstep(0.012, 0.083, abs(pixel.y - center));
	float density = soft_noise(vec2(x, pixel.y * 12.0 + seed));
	return falloff * smoothstep(0.28, 0.78, density);
}

void fragment() {
	vec2 pixel = floor(UV * BACKGROUND_PIXELS) / BACKGROUND_PIXELS;
	float distant = mist_band(pixel, 0.57, TIME * 0.07, 2.4);
	float near = mist_band(pixel, 0.79, TIME * 0.14, 7.1);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.65, 0.75, 0.77), distant * 0.19);
	COLOR.rgb = mix(COLOR.rgb, vec3(0.49, 0.68, 0.71), near * 0.26);
}
