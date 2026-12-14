shader_type canvas_item;
render_mode unshaded, blend_mix;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D cached_blur_texture : source_color, filter_linear;
uniform vec4 glass_color : source_color = vec4(0.486, 0.455, 0.671, 0.52);
uniform float glass_alpha : hint_range(0.0, 1.0) = 0.52;
uniform float blur_lod : hint_range(0.0, 5.0) = 1.4;
uniform bool enable_blur = true;
uniform bool use_cached_blur = false;

void fragment() {
    vec3 backdrop = COLOR.rgb;
    if (enable_blur) {
        backdrop = textureLod(screen_texture, SCREEN_UV, blur_lod).rgb;
    } else if (use_cached_blur) {
        backdrop = texture(cached_blur_texture, SCREEN_UV).rgb;
    }
    COLOR = vec4(mix(backdrop, glass_color.rgb, glass_alpha), glass_color.a);
}
