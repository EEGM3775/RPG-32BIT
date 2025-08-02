# Sistemas de Partículas Retro

Este diretório contém sistemas especializados de partículas para efeitos visuais retro de 16/32 bits.

## Arquivos

### RetroParticleSystem.gd
Sistema principal de partículas para efeitos gerais:
- ✨ Efeitos mágicos (faíscas, aura de cura)
- 💧 Efeitos de água (respingo, splash)
- 🌪️ Efeitos atmosféricos (poeira, fumaça, neblina)
- ⚡ Efeitos elétricos (raios)
- 🧊 Efeitos de gelo (fragmentos)
- 🩸 Efeitos de sangue
- ☠️ Efeitos venenosos
- 🎉 Efeitos de UI (level up, coleta de itens, teletransporte)

### RetroFireSystem.gd
Sistema especializado para efeitos de fogo:
- 🔥 Explosão de fogo (FIRE_BURST)
- 🔥 Rastro de fogo (FIRE_TRAIL)
- 🔥 Baforada de fogo (FIRE_BREATH)
- ✨ Faíscas de fogo (FIRE_SPARK)
- 💥 Explosão com fogo (FIRE_EXPLOSION)

### RetroFogSystem.gd
Sistema de neblina atmosférica (referenciado pelos outros sistemas):
- 🌫️ Neblina leve
- 🌫️ Neblina pesada
- 👁️ Sistema de visibilidade

## Como Usar

### Exemplo Básico
```gdscript
# Usar sistema de partículas gerais
var particle_system = RetroParticleSystem.new()
add_child(particle_system)
particle_system.emit_effect(RetroParticleSystem.ParticleEffect.MAGIC_SPARKLE, position)

# Usar sistema de fogo
var fire_system = RetroFireSystem.new()
add_child(fire_system)
fire_system.emit_fire_effect(RetroFireSystem.FireEffect.FIRE_BURST, position)
```

### Usando Funções Estáticas (Mais Simples)
```gdscript
# Efeito de fogo
RetroFireSystem.emit_fire(self, position, RetroFireSystem.FireEffect.FIRE_BREATH)

# Efeito mágico
RetroParticleSystem.emit_particles(self, position, RetroParticleSystem.ParticleEffect.HEALING_AURA)
```

### Exemplo Completo
Veja `examples/ParticleSystemsExample.gd` para um exemplo completo de como usar ambos os sistemas juntos.

## Características Técnicas

### Limitações Retro
- Máximo de 64 partículas por sistema
- Pixels de 2x2 para partículas
- Paletas de cores limitadas
- Física simples (gravidade, velocidade, fade)

### Performance
- Sistemas independentes para melhor modularização
- Pooling automático de partículas
- Limpeza automática de partículas mortas
- Limitação de partículas para manter performance

## Migração

Se você estava usando efeitos de fogo do `RetroParticleSystem`, agora deve usar o `RetroFireSystem`:
```gdscript
# Antes - FIRE_BURST
particle_system.emit_effect(RetroParticleSystem.ParticleEffect.FIRE_BURST, pos)

# Depois - FIRE_BURST
fire_system.emit_fire_effect(RetroFireSystem.FireEffect.FIRE_BURST, pos)
```

Se você estava usando `EXPLOSION` do `RetroParticleSystem`, agora deve usar:
```gdscript
# Antes - EXPLOSION (removido)
particle_system.emit_effect(RetroParticleSystem.ParticleEffect.EXPLOSION, pos)

# Depois - Use FIRE_EXPLOSION para explosões com fogo
fire_system.emit_fire_effect(RetroFireSystem.FireEffect.FIRE_EXPLOSION, pos)

# Ou SMOKE_PUFF para explosões de fumaça apenas
particle_system.emit_effect(RetroParticleSystem.ParticleEffect.SMOKE_PUFF, pos)
```

## Notas de Desenvolvimento

- O sistema de fogo foi extraído para melhor organização e especialização
- Cada sistema tem suas próprias paletas de cores otimizadas
- Os sistemas podem ser usados independentemente ou juntos
- Compatibilidade mantida através de funções estáticas
