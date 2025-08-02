// ===== SHADER RETRO PIXEL ART 16/32 BITS =====
// Emula as limitações gráficas dos anos 90/2000
// Redução de cores, dithering, scanlines, aberração cromática

shader_type canvas_item;

// Parâmetros de controle
uniform float pixel_size: hint_range(1.0, 8.0) = 2.0;
uniform int color_depth: hint_range(2, 256) = 32;
uniform bool enable_dithering = true;
uniform bool enable_scanlines = true;
uniform bool enable_chromatic_aberration = false;
uniform float scanline_intensity: hint_range(0.0, 1.0) = 0.3;
uniform float dither_strength: hint_range(0.0, 1.0) = 0.5;
uniform float chromatic_aberration_strength: hint_range(0.0, 0.01) = 0.002;

// Paleta de cores estilo 16-bit
uniform vec4 palette_color_1: source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 palette_color_2: source_color = vec4(0.33, 0.33, 0.33, 1.0);
uniform vec4 palette_color_3: source_color = vec4(0.66, 0.66, 0.66, 1.0);
uniform vec4 palette_color_4: source_color = vec4(1.0, 1.0, 1.0, 1.0);

// Matriz de dithering Bayer 4x4
const mat4 bayer_matrix = mat4(
    vec4(0.0, 8.0, 2.0, 10.0),
    vec4(12.0, 4.0, 14.0, 6.0),
    vec4(3.0, 11.0, 1.0, 9.0),
    vec4(15.0, 7.0, 13.0, 5.0)
) / 16.0;

vec3 reduce_color_depth(vec3 color, int depth) {
    float levels = float(depth);
    return floor(color * levels) / levels;
}

float get_dither_value(vec2 screen_pos) {
    int x = int(screen_pos.x) % 4;
    int y = int(screen_pos.y) % 4;
    return bayer_matrix[x][y];
}

vec3 apply_dithering(vec3 color, vec2 screen_pos, float strength) {
    float dither = get_dither_value(screen_pos);
    return color + (dither - 0.5) * strength * 0.1;
}

vec3 apply_scanlines(vec3 color, vec2 screen_pos, float intensity) {
    float line = sin(screen_pos.y * 3.14159 * 2.0);
    return color * (1.0 - intensity * 0.5 * (1.0 - line));
}

vec4 apply_chromatic_aberration(sampler2D tex, vec2 uv, float strength) {
    vec2 offset = vec2(strength, 0.0);
    float r = texture(tex, uv - offset).r;
    float g = texture(tex, uv).g;
    float b = texture(tex, uv + offset).b;
    float a = texture(tex, uv).a;
    return vec4(r, g, b, a);
}

void fragment() {
    vec2 pixelated_uv = floor(UV * SCREEN_PIXEL_SIZE / pixel_size) * pixel_size / SCREEN_PIXEL_SIZE;
    
    vec4 tex_color;
    if (enable_chromatic_aberration) {
        tex_color = apply_chromatic_aberration(TEXTURE, pixelated_uv, chromatic_aberration_strength);
    } else {
        tex_color = texture(TEXTURE, pixelated_uv);
    }
    
    vec3 color = tex_color.rgb;
    
    // Reduzir profundidade de cor
    color = reduce_color_depth(color, color_depth);
    
    // Aplicar dithering
    if (enable_dithering) {
        color = apply_dithering(color, SCREEN_UV * SCREEN_PIXEL_SIZE, dither_strength);
        color = clamp(color, 0.0, 1.0);
    }
    
    // Aplicar scanlines
    if (enable_scanlines) {
        color = apply_scanlines(color, SCREEN_UV * SCREEN_PIXEL_SIZE, scanline_intensity);
    }
    
    COLOR = vec4(color, tex_color.a);
}
