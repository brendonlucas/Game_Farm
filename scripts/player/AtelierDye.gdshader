shader_type canvas_item;

// Tint only the blue fabric of the supported original sheets.
uniform vec4 fabric_color : source_color = vec4(0.50, 0.30, 0.24, 1.0);
uniform bool dye_enabled = false;

void fragment() {
	vec3 p = texture(TEXTURE, UV).rgb;
	if (dye_enabled && p.b > p.g * 1.12 && p.g > p.r * 1.13 && p.b > 0.12) {
		vec3 dyed = clamp(fabric_color.rgb * (p.b / 0.48), vec3(0.0), vec3(1.0));
		COLOR.rgb *= dyed / max(p, vec3(0.001));
	}
}
