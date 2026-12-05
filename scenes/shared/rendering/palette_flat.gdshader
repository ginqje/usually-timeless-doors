shader_type spatial;
render_mode unshaded, fog_disabled, shadows_disabled;

uniform vec4 ink : source_color = vec4(1.0);

void fragment() {
	ALBEDO = ink.rgb;
}
