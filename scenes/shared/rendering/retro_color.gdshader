shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform bool quantize = false;
uniform bool dither = false;
uniform float levels = 32.0;

const int BAYER[16] = int[16](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);

void fragment() {
	vec3 rgb = texture(TEXTURE, UV).rgb;
	float steps = levels - 1.0;
	if (dither) {
		ivec2 cell = ivec2(floor(UV / TEXTURE_PIXEL_SIZE)) % 4;
		rgb += (float(BAYER[cell.y * 4 + cell.x]) - 7.5) / (16.0 * steps);
	}
	if (quantize) {
		rgb = floor(rgb * steps + 0.5) / steps;
	}
	COLOR = vec4(clamp(rgb, 0.0, 1.0), 1.0);
}
