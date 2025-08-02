// ===== SHADER DE ÁGUA 2.5D RETRO =====
// Efeito de água estilo 16/32 bits com ondulação e reflexos

shader_type canvas_item;

uniform float wave_speed: hint_range(0.1, 5.0) = 1.0;
uniform float wave_amplitude: hint_range(0.001, 0.1) = 0.02;
uniform float wave_frequency: hint_range(1.0, 20.0) = 5.0;
uniform vec4 water_tint: source_color = vec4(0.2, 0.6, 1.0, 0.7);
uniform float reflection_strength: hint_range(0.0, 1.0) = 0.3;
uniform bool enable_foam: hint_default(true);
uniform float foam_threshold: hint_range(0.0, 1.0) = 0.7;

// Função de onda senoidal
vec2 wave_distortion(vec2 uv, float time) {
    float wave1 = sin(uv.x * wave_frequency + time * wave_speed) * wave_amplitude;
    float wave2 = cos(uv.y * wave_frequency * 0.7 + time * wave_speed * 0.8) * wave_amplitude * 0.5;
    return vec2(wave1, wave2);
}

// Padrão de espuma
float foam_pattern(vec2 uv, float time) {
    vec2 foam_uv = uv * 8.0 + time * 0.5;
    return smoothstep(foam_threshold, 1.0, 
           sin(foam_uv.x) * cos(foam_uv.y) * 0.5 + 0.5);
}

void fragment() {
    vec2 distorted_uv = UV + wave_distortion(UV, TIME);
    
    // Cor base da água
    vec4 water_color = texture(TEXTURE, distorted_uv) * water_tint;
    
    // Reflexo simples (invertido verticalmente)
    vec2 reflection_uv = vec2(distorted_uv.x, 1.0 - distorted_uv.y);
    vec4 reflection = texture(TEXTURE, reflection_uv) * reflection_strength;
    
    // Misturar água e reflexo
    vec3 final_color = mix(water_color.rgb, reflection.rgb, reflection_strength);
    
    // Adicionar espuma nas bordas
    if (enable_foam) {
        float foam = foam_pattern(UV, TIME);
        final_color = mix(final_color, vec3(1.0), foam * 0.3);
    }
    
    COLOR = vec4(final_color, water_color.a);
}
