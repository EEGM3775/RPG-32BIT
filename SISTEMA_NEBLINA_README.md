# 🌫️ Sistema de Neblina Atmosférica - RPG 32BIT

## Visão Geral

O sistema de neblina atmosférica oferece dois tipos distintos de neblina para criar diferentes experiências de gameplay:

### 🌤️ Neblina Leve (Light Fog)
- **Efeito visual apenas**: O jogador pode ver todo o mapa
- **Atmosfera**: Adiciona profundidade visual e atmosfera ao ambiente
- **Performance**: Otimizada para dispositivos menos potentes
- **Uso**: Ideal para florestas, planícies e áreas abertas

### 🌫️ Neblina Pesada (Heavy Fog)
- **Visibilidade limitada**: Só é possível ver ao redor do jogador e pontos específicos
- **Gameplay**: Afeta diretamente a jogabilidade, criando tensão e mistério
- **Pontos de visibilidade**: Sistema dinâmico de "buracos" na neblina que se movem com o vento
- **Uso**: Ideal para pântanos, cavernas, montanhas e dungeons

## 🚀 Como Usar

### Configuração Básica

```gdscript
# 1. Adicionar o sistema ao seu nó
var particle_system = RetroParticleSystem.new()
add_child(particle_system)

# 2. Ativar neblina leve
particle_system.create_light_atmospheric_fog()

# 3. Ou ativar neblina pesada
particle_system.set_player_position(player.global_position)
particle_system.create_heavy_atmospheric_fog()
```

### Configuração da Posição do Jogador (Neblina Pesada)

```gdscript
# Atualizar a posição do jogador em _process ou _physics_process
func _process(delta):
    if particle_system:
        particle_system.set_player_position(player.global_position)
```

### Personalizando o Raio de Visibilidade

```gdscript
# Definir raio de visibilidade do jogador (em pixels)
particle_system.set_player_visibility_radius(150.0)  # Padrão: 100.0

# Para cavernas (visibilidade reduzida)
particle_system.set_player_visibility_radius(80.0)

# Para áreas abertas (visibilidade aumentada)
particle_system.set_player_visibility_radius(200.0)
```

## 🎮 Funcionalidades Avançadas

### Pontos de Visibilidade Temporários

```gdscript
# Adicionar ponto de visibilidade que dura 5 segundos
particle_system.add_temporary_visibility_point(torch_position, 5.0)

# Uso com tochas ou magias
func _on_torch_lit(torch_pos: Vector2):
    particle_system.add_temporary_visibility_point(torch_pos, 30.0)

func _on_spell_cast(spell_pos: Vector2):
    particle_system.add_temporary_visibility_point(spell_pos, 8.0)
```

### Pontos de Visibilidade Personalizados

```gdscript
# Definir pontos específicos de visibilidade
var important_locations = [
    Vector2(100, 200),  # Entrada da caverna
    Vector2(500, 300),  # Altar mágico
    Vector2(800, 150)   # Saída secreta
]
particle_system.set_custom_visibility_points(important_locations)
```

### Ajustar Intensidade da Neblina

```gdscript
# Valores de 0.5 (menos opaco) a 0.95 (muito opaco)
particle_system.adjust_heavy_fog_intensity(0.8)

# Para diferentes ambientes:
# Pântano: 0.85
# Caverna: 0.9
# Montanha: 0.95
# Neblina matinal: 0.6
```

### Alternar Tipos de Neblina

```gdscript
# Alternar entre leve e pesada
particle_system.toggle_fog_intensity()

# Verificar tipo atual
if particle_system.get_fog_type() == RetroParticleSystem.FogType.HEAVY:
    print("Neblina pesada ativa!")
```

## 🎨 Configurações no Inspetor

### Aparência Geral
- **num_layers**: Número de camadas (3-7 recomendado)
- **base_density**: Densidade das partículas (150-300)
- **fog_color**: Cor base da neblina

### Movimento e Vento
- **wind_strength**: Força do vento (15-25)
- **wind_change_interval**: Frequência de mudança do vento (8s)
- **upward_drift**: Movimento vertical da neblina (-15)
- **parallax_factor**: Efeito de paralaxe (0.5)

### Área e Controle
- **fog_area**: Área de emissão da neblina
- **auto_start_fog**: Iniciar automaticamente

## 🌍 Configuração por Ambiente

```gdscript
func setup_environment_fog(environment: String):
    match environment:
        "forest":
            particle_system.create_light_atmospheric_fog()
        
        "swamp":
            particle_system.create_heavy_atmospheric_fog()
            particle_system.adjust_heavy_fog_intensity(0.8)
        
        "cave":
            particle_system.create_heavy_atmospheric_fog()
            particle_system.adjust_heavy_fog_intensity(0.9)
            particle_system.set_player_visibility_radius(80.0)
        
        "mountain":
            particle_system.create_heavy_atmospheric_fog()
            particle_system.adjust_heavy_fog_intensity(0.95)
```

## 🎯 Dicas de Uso

### Para Neblina Leve:
- Use em áreas onde quer manter a navegação fácil
- Ideal para criar atmosfera sem afetar gameplay
- Boa para cutscenes e momentos cinematográficos

### Para Neblina Pesada:
- Use para criar tensão e mistério
- Esconda inimigos e armadilhas
- Force o jogador a explorar cuidadosamente
- Combine com pontos de luz (tochas, magias) para gameplay interessante

### Performance:
- Neblina leve: 3-5 camadas, densidade 120-180
- Neblina pesada: 5-7 camadas, densidade 200-300
- Ajuste conforme a capacidade do dispositivo

## 🎲 Integração com Eventos do Jogo

```gdscript
# Sistema de descoberta
func _on_area_discovered(area_pos: Vector2):
    if particle_system.get_fog_type() == RetroParticleSystem.FogType.HEAVY:
        particle_system.add_temporary_visibility_point(area_pos, 60.0)

# Sistema de iluminação
func _on_lantern_equipped():
    particle_system.set_player_visibility_radius(180.0)

func _on_lantern_unequipped():
    particle_system.set_player_visibility_radius(100.0)

# Sistema de clima
func _on_weather_changed(weather: String):
    match weather:
        "foggy":
            particle_system.create_heavy_atmospheric_fog()
        "clear":
            particle_system.create_light_atmospheric_fog()
        "storm":
            particle_system.clear_fog()
```

## 🔧 Função Estática Conveniente

```gdscript
# Configuração rápida usando função estática
RetroParticleSystem.setup_atmospheric_fog(
    parent_node, 
    RetroParticleSystem.FogType.HEAVY, 
    player.global_position
)
```

## ⚡ Otimizações

- O sistema usa GPUParticles2D para performance
- Shaders customizados para o sistema de visibilidade
- Limite automático de partículas para manter FPS estável
- Sistema de pooling para pontos de visibilidade temporários

## 🐛 Troubleshooting

**Neblina não aparece:**
- Verifique se `auto_start_fog` está ativado ou chame `show_fog()` manualmente
- Confirme que `fog_area` está configurada corretamente

**Performance baixa:**
- Reduza `num_layers` e `base_density`
- Use neblina leve ao invés de pesada em dispositivos fracos

**Visibilidade não funciona na neblina pesada:**
- Verifique se `set_player_position()` está sendo chamado regularmente
- Confirme que a posição do jogador está dentro da área de jogo

## 🎊 Exemplo Completo

Veja `examples/FogSystemExample.gd` para um exemplo completo de implementação com controles de teclado e diferentes configurações de ambiente.
