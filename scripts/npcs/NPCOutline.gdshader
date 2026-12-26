shader_type canvas_item;
render_mode unshaded;
uniform vec4 frame_uv = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec4 edge_color : source_color = vec4(1.0, 0.92, 0.63, 0.85);
uniform float outline_step = 1.0;
varying vec4 tint;
void vertex() { tint = COLOR; }
bool inside_frame(vec2 uv, vec2 px) {
	vec2 lo = frame_uv.xy + px * 0.5;
	vec2 hi = frame_uv.zw - px * 0.5;
	return !any(lessThan(uv, lo - px * 0.01)) && !any(greaterThan(uv, hi + px * 0.01));
}
void fragment() {
	vec4 base = texture(TEXTURE, UV);
	float a = 0.0;
	for (int x = -1; x <= 1; x++) {
		for (int y = -1; y <= 1; y++) {
			vec2 sample_uv = UV + vec2(float(x), float(y)) * TEXTURE_PIXEL_SIZE * outline_step;
			if (inside_frame(sample_uv, TEXTURE_PIXEL_SIZE)) { a = max(a, texture(TEXTURE, sample_uv).a); }
		}
	}
	float edge = a * (1.0 - base.a) * edge_color.a;
	float out_alpha = base.a + edge;
	vec3 rgb = (base.rgb * base.a + edge_color.rgb * edge) / max(out_alpha, 0.0001);
	COLOR = vec4(rgb, out_alpha) * tint;
}
