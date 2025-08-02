// ===== SHADER CRT/TV RETRO =====
// Simula tela CRT dos anos 90/2000
// Curvatura, bloom, ruído, distorção

shader_type canvas_item;

uniform float curvature: hint_range(0.0, 0.1) = 0.02;
uniform float bloom_intensity: hint_range(0.0, 2.0) = 0.5;
uniform float noise_amount: hint_range(0.0, 1.0) = 0.1;
uniform float vignette_strength: hint_range(0.0, 1.0) = 0.3;
uniform float time_scale: hint_range(0.1, 5.0) = 1.0;
uniform bool enable_interlacing: hint_default(true);
uniform float rgb_shift: hint_range(0.0, 0.01) = 0.003;

// Função de ruído
float random(vec2 st) {
    return fract(sin(dot(st.xy, vec2(12.9898, 78.233))) * 43758.5453123);
}

// Curvatura CRT
vec2 curve_screen(vec2 uv) {
    uv = uv * 2.0 - 1.0;
    vec2 offset = abs(uv.yx) / vec2(curvature, curvature);
    uv = uv + uv * offset * offset;
    uv = uv * 0.5 + 0.5;
    return uv;
}

// Efeito de vinheta
float vignette(vec2 uv) {
    uv *= 1.0 - uv.yx;
    float vig = uv.x * uv.y * 15.0;
    return pow(vig, vignette_strength);
}

void fragment() {
    vec2 curved_uv = curve_screen(UV);
    
    // Verificar se está dentro da tela curvada
    if (curved_uv.x < 0.0 || curved_uv.x > 1.0 || curved_uv.y < 0.0 || curved_uv.y > 1.0) {
        COLOR = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }
    
    // RGB shift para simular aberração cromática CRT
    vec2 shift = vec2(rgb_shift, 0.0);
    float r = texture(TEXTURE, curved_uv - shift).r;
    float g = texture(TEXTURE, curved_uv).g;
    float b = texture(TEXTURE, curved_uv + shift).b;
    float a = texture(TEXTURE, curved_uv).a;
    
    vec3 color = vec3(r, g, b);
    
    // Interlacing (linhas entrelaçadas)
    if (enable_interlacing) {
        float line = sin(curved_uv.y * SCREEN_PIXEL_SIZE.y * 2.0);
        color *= 0.85 + 0.15 * line;
    }
    
    // Ruído temporal
    float noise = random(curved_uv + TIME * time_scale) * noise_amount;
    color += noise * 0.1;
    
    // Bloom simples
    vec3 bloom_color = color * bloom_intensity;
    color = mix(color, bloom_color, 0.3);
    
    // Vinheta
    color *= vignette(curved_uv);
    
    COLOR = vec4(color, a);
}
