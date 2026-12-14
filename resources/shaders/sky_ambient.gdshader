shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform bool dark_grade = false;
uniform bool motion_enabled = true;

void fragment() {
    vec4 base = texture(TEXTURE, UV);
    if (dark_grade) {
        base.rgb *= vec3(0.62, 0.64, 0.80);
        float dusk = (1.0 - smoothstep(0.0, 1.0, UV.y)) * 0.35;
        base.rgb = mix(base.rgb, vec3(0.118, 0.125, 0.220), dusk);
    }
    if (motion_enabled) {
        float beam_x = 0.705;
        float beam_y = 0.20 + 0.035 * sin(TIME * 0.16);
        float beam = exp(-pow((UV.x - beam_x) / 0.010, 2.0)) * exp(-pow((UV.y - beam_y) / 0.22, 2.0));
        base.rgb += vec3(0.12, 0.09, 0.17) * beam * 0.20;
    }
    COLOR = base;
}
