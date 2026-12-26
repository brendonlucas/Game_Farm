shader_type canvas_item;
render_mode unshaded;
uniform sampler2D regions : filter_linear, repeat_disable;
uniform vec2 native_size = vec2(836.0,470.0);
uniform float wind = 1.0;
uniform float sun = 0.0;
uniform float storm = 0.0;

void fragment() {
    vec2 p = UV * native_size;
    vec3 mask = texture(regions, UV).rgb;
    // Each region travels at its own speed: distant cloud layer, canopy and water.
    float sky_shift = sin(TIME * 0.075 + p.y * 0.006) * 13.0 + sin(TIME * 0.12) * 3.0;
    float foliage_shift = sin(TIME * 1.5 * wind + p.y * 0.035 + p.x * 0.015) * 2.4 * wind;
    vec2 displacement = vec2(sky_shift * mask.r + foliage_shift * mask.g, sin(TIME * 1.3 + p.x * 0.03) * mask.g * 0.9);
    // Keep native pixel edges crisp while animating.
    displacement = floor(displacement + vec2(0.5));
    vec2 uv = clamp(UV + displacement / native_size, vec2(0.0), vec2(1.0));
    vec4 col = texture(TEXTURE, uv);
    float ripple = pow(max(0.0, sin(p.y * 0.48 + p.x * 0.105 - TIME * 3.0)), 10.0);
    float flow = sin(p.y * 0.19 - TIME * 4.5 + p.x * 0.08);
    col.rgb += mask.b * (ripple * vec3(0.10, 0.15, 0.18) + flow * 0.013);
    float glow = exp(-dot((p-vec2(590.0,14.0))/vec2(115.0,75.0), (p-vec2(590.0,14.0))/vec2(115.0,75.0)));
    col.rgb += vec3(0.09,0.075,0.025) * glow * sun * (0.84 + 0.16*sin(TIME*0.35));
    col.rgb *= mix(vec3(1.0), vec3(0.68,0.72,0.82), storm);
    COLOR = col;
}
