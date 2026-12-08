shader_type canvas_item;
render_mode unshaded, blend_disabled;

// Resolve framebuffer rounding to the four authored sRGB byte values.
const vec3 INKS[4] = vec3[4](
	vec3(252.0, 244.0, 52.0) / 255.0,
	vec3(1.0),
	vec3(156.0, 89.0, 209.0) / 255.0,
	vec3(44.0) / 255.0
);

void fragment() {
	vec3 sample_rgb = texture(TEXTURE, UV).rgb;
	vec3 ink = INKS[0];
	float best = 4.0;
	for (int i = 0; i < 4; i++) {
		vec3 difference = sample_rgb - INKS[i];
		float distance_squared = dot(difference, difference);
		if (distance_squared < best) {
			best = distance_squared;
			ink = INKS[i];
		}
	}
	COLOR = vec4(ink, 1.0);
}
