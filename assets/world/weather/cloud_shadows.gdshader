shader_type canvas_item;
render_mode unshaded, blend_mix;

// A máscara tem repetição contínua. A posição vem do mundo, não da tela.
uniform sampler2D cloud_mask : filter_linear, repeat_enable;
uniform vec2 drift_a = vec2(0.0);
uniform vec2 drift_b = vec2(0.0);
uniform float opacity : hint_range(0.0, 0.48) = 0.0;
uniform vec4 shadow_color : source_color = vec4(0.10, 0.14, 0.16, 1.0);
varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// Dois estratos com formatos, tamanhos e velocidades diferentes.
	vec2 uv_a = world_pos / vec2(920.0, 720.0) - drift_a;
	vec2 uv_b = world_pos / vec2(1360.0, 1000.0) - drift_b + vec2(0.37, 0.61);
	float a = smoothstep(0.04, 0.82, texture(cloud_mask, uv_a).r);
	float b = smoothstep(0.04, 0.82, texture(cloud_mask, uv_b).g) * 0.82;
	// Não soma opacidades nas interseções: o cenário nunca fica escuro demais.
	float mask = max(a, b);
	COLOR = vec4(shadow_color.rgb, mask * opacity);
}
