# ===== SISTEMA DE PARTÍCULAS RETRO 16/32 BITS =====
# Efeitos de partículas com limitações gráficas dos anos 90/2000
# Pixels simples, paleta limitada, poucos elementos
# 
# NOTA: Para efeitos de fogo, use o RetroFireSystem.gd
# Este sistema foca em outros efeitos como magia, água, poeira, etc.

extends Node2D
class_name RetroParticleSystem

# ===== CONSTANTES E CONFIGURAÇÕES =====
const MAX_PARTICLES = 64  # Limitação típica dos anos 90
const PARTICLE_PIXEL_SIZE = 2  # Tamanho dos pixels das partículas

# Paleta de cores das partículas (limitada)
const PARTICLE_COLORS = {
	"water": [Color.BLUE, Color.CYAN, Color.WHITE, Color.LIGHT_BLUE],
	"earth": [Color.BROWN, Color.SADDLE_BROWN, Color.DARK_GOLDENROD, Color.YELLOW],
	"magic": [Color.PURPLE, Color.MAGENTA, Color.CYAN, Color.WHITE],
	"blood": [Color.DARK_RED, Color.RED, Color.CRIMSON],
	"poison": [Color.GREEN, Color.LIME, Color.YELLOW_GREEN],
	"ice": [Color.LIGHT_BLUE, Color.CYAN, Color.WHITE, Color.LIGHT_CYAN],
	"lightning": [Color.YELLOW, Color.WHITE, Color.LIGHT_YELLOW],
	"smoke": [Color.GRAY, Color.DARK_GRAY, Color.LIGHT_GRAY, Color.WHITE],
	"dust": [Color.BEIGE, Color.LIGHT_GRAY, Color.TAN],
	"light_fog": [Color(0.9, 0.9, 0.95, 0.3), Color(0.85, 0.85, 0.9, 0.25), Color(0.8, 0.8, 0.85, 0.2), Color.WHITE],
	"heavy_fog": [Color(0.6, 0.6, 0.65, 0.6), Color(0.55, 0.55, 0.6, 0.55), Color(0.5, 0.5, 0.55, 0.5), Color(0.7, 0.7, 0.75, 0.65)]
}

# Tipos de efeitos de partículas
enum ParticleEffect {
	MAGIC_SPARKLE,   # Faíscas mágicas
	BLOOD_SPLASH,    # Respingo de sangue
	DUST_CLOUD,      # Nuvem de poeira
	WATER_SPLASH,    # Respingo de água
	HEALING_AURA,    # Aura de cura
	POISON_CLOUD,    # Nuvem venenosa
	ICE_SHARDS,      # Fragmentos de gelo
	LIGHTNING_BOLT,  # Raio elétrico
	SMOKE_PUFF,      # Baforada de fumaça
	LEVEL_UP,        # Efeito de level up
	ITEM_COLLECT,    # Coleta de item
	TELEPORT,        # Teletransporte
	SHIELD_BREAK,    # Quebra de escudo
	LIGHT_FOG,       # Neblina leve
	HEAVY_FOG        # Neblina pesada
}

# Estrutura de uma partícula
class RetroParticle:
	var position: Vector2
	var velocity: Vector2
	var acceleration: Vector2
	var life_time: float
	var max_life: float
	var color: Color
	var size: float = 1.0
	var gravity: float = 0.0
	var fade_rate: float = 1.0
	var bounce_factor: float = 0.0
	var alive: bool = true
	
	func _init(pos: Vector2, vel: Vector2 = Vector2.ZERO, life: float = 1.0):
		position = pos
		velocity = vel
		life_time = life
		max_life = life
		color = Color.WHITE
	
	func update(delta: float):
		if not alive:
			return
		
		# Atualizar física
		velocity += acceleration * delta
		velocity.y += gravity * delta
		position += velocity * delta
		
		# Atualizar vida
		life_time -= delta
		if life_time <= 0:
			alive = false
			return
		
		# Fade out
		var alpha = (life_time / max_life) * fade_rate
		color.a = clamp(alpha, 0.0, 1.0)

# ===== SISTEMA PRINCIPAL =====
var active_particles: Array[RetroParticle] = []
var world_bounds: Rect2 = Rect2(-1000, -1000, 2000, 2000)

# Definir um valor padrão para max_particles
var max_particles: int = 64: set = set_max_particles

# Referência para o sistema de neblina separado
var fog_system: RetroFogSystem

func set_max_particles(value: int):
	if value > 0:
		max_particles = value

func _ready():
	print("✨ Sistema de Partículas Retro inicializado!")

func _process(delta):
	update_particles(delta)

# ===== FUNÇÕES PRINCIPAIS =====

# Emitir efeito de partículas
func emit_effect(effect_type: ParticleEffect, pos: Vector2, intensity: float = 1.0):
	match effect_type:
		ParticleEffect.MAGIC_SPARKLE:
			_create_magic_sparkle(pos, intensity)
		ParticleEffect.BLOOD_SPLASH:
			_create_blood_splash(pos, intensity)
		ParticleEffect.DUST_CLOUD:
			_create_dust_cloud(pos, intensity)
		ParticleEffect.WATER_SPLASH:
			_create_water_splash(pos, intensity)
		ParticleEffect.HEALING_AURA:
			_create_healing_aura(pos, intensity)
		ParticleEffect.POISON_CLOUD:
			_create_poison_cloud(pos, intensity)
		ParticleEffect.ICE_SHARDS:
			_create_ice_shards(pos, intensity)
		ParticleEffect.LIGHTNING_BOLT:
			_create_lightning_bolt(pos, intensity)
		ParticleEffect.SMOKE_PUFF:
			_create_smoke_puff(pos, intensity)
		ParticleEffect.LEVEL_UP:
			_create_level_up_effect(pos, intensity)
		ParticleEffect.ITEM_COLLECT:
			_create_item_collect_effect(pos, intensity)
		ParticleEffect.TELEPORT:
			_create_teleport_effect(pos, intensity)
		ParticleEffect.SHIELD_BREAK:
			_create_shield_break_effect(pos, intensity)


# Atualizar todas as partículas
func update_particles(delta: float):
	# Atualizar partículas ativas
	for i in range(active_particles.size() - 1, -1, -1):
		var particle = active_particles[i]
		particle.update(delta)
		
		# Remover partículas mortas ou fora dos limites
		if not particle.alive or not world_bounds.has_point(particle.position):
			active_particles.remove_at(i)
	
	# Limitar número máximo de partículas
	if active_particles.size() > max_particles:
		var excess = active_particles.size() - max_particles
		for i in range(excess):
			active_particles.remove_at(0)

# Desenhar partículas
func _draw():
	for particle in active_particles:
		if particle.alive and particle.color.a > 0:
			var rect = Rect2(
				particle.position - Vector2(PARTICLE_PIXEL_SIZE, PARTICLE_PIXEL_SIZE) * particle.size * 0.5,
				Vector2(PARTICLE_PIXEL_SIZE, PARTICLE_PIXEL_SIZE) * particle.size
			)
			draw_rect(rect, particle.color)

# ===== FUNÇÕES UTILITÁRIAS =====

# Adicionar partícula ao sistema
func _add_particle(particle: RetroParticle):
	if active_particles.size() < max_particles:
		active_particles.append(particle)
		queue_redraw()  # Forçar redesenho

# Limpar todas as partículas
func clear_all_particles():
	active_particles.clear()
	queue_redraw()

# ===== EFEITOS ESPECÍFICOS =====

# Faíscas mágicas
func _create_magic_sparkle(pos: Vector2, intensity: float):
	var particle_count = int(12 * intensity)
	var colors = PARTICLE_COLORS["magic"]
	
	for i in range(particle_count):
		var offset = Vector2(randf_range(-20, 20), randf_range(-20, 20))
		var velocity = Vector2(randf_range(-30, 30), randf_range(-50, -10))
		
		var particle = RetroParticle.new(pos + offset, velocity, randf_range(1.0, 2.0))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = -10.0  # Flutuam para cima
		particle.size = randf_range(0.5, 1.0)
		
		_add_particle(particle)

# Respingo de sangue
func _create_blood_splash(pos: Vector2, intensity: float):
	var particle_count = int(6 * intensity)
	var colors = PARTICLE_COLORS["blood"]
	
	for i in range(particle_count):
		var angle = randf_range(-PI/3, PI/3)  # Arco frontal
		var speed = randf_range(80, 200) * intensity
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = RetroParticle.new(pos, velocity, randf_range(2.0, 4.0))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = 150.0  # Cai rapidamente
		particle.size = randf_range(1.0, 2.0)
		particle.bounce_factor = 0.3
		
		_add_particle(particle)

# Nuvem de poeira
func _create_dust_cloud(pos: Vector2, intensity: float):
	var particle_count = int(15 * intensity)
	var colors = PARTICLE_COLORS["dust"]
	
	for i in range(particle_count):
		var offset = Vector2(randf_range(-10, 10), randf_range(-5, 5))
		var velocity = Vector2(randf_range(-20, 20), randf_range(-30, 0))
		
		var particle = RetroParticle.new(pos + offset, velocity, randf_range(2.0, 4.0))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = 5.0
		particle.size = randf_range(1.0, 2.5)
		particle.fade_rate = 0.3
		
		_add_particle(particle)

# Respingo de água
func _create_water_splash(pos: Vector2, intensity: float):
	var particle_count = int(10 * intensity)
	var colors = PARTICLE_COLORS["water"]
	
	for i in range(particle_count):
		var angle = randf_range(-PI/2, 0)  # Para cima
		var speed = randf_range(100, 300) * intensity
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = RetroParticle.new(pos, velocity, randf_range(1.0, 2.5))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = 200.0
		particle.size = randf_range(0.8, 1.5)
		
		_add_particle(particle)

# Aura de cura
func _create_healing_aura(pos: Vector2, intensity: float):
	var particle_count = int(8 * intensity)
	
	for i in range(particle_count):
		var angle = (TAU / particle_count) * i
		var radius = randf_range(20, 40)
		var start_pos = pos + Vector2(cos(angle), sin(angle)) * radius
		var velocity = Vector2(0, -30)  # Para cima lentamente
		
		var particle = RetroParticle.new(start_pos, velocity, randf_range(3.0, 5.0))
		particle.color = Color.GREEN if randf() > 0.5 else Color.WHITE
		particle.gravity = -20.0  # Flutuam
		particle.size = randf_range(0.5, 1.0)
		
		_add_particle(particle)

# Nuvem venenosa
func _create_poison_cloud(pos: Vector2, intensity: float):
	var particle_count = int(12 * intensity)
	var colors = PARTICLE_COLORS["poison"]
	
	for i in range(particle_count):
		var offset = Vector2(randf_range(-15, 15), randf_range(-10, 10))
		var velocity = Vector2(randf_range(-10, 10), randf_range(-20, 0))
		
		var particle = RetroParticle.new(pos + offset, velocity, randf_range(3.0, 6.0))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = -5.0  # Flutuam ligeiramente
		particle.size = randf_range(1.5, 3.0)
		particle.fade_rate = 0.4
		
		_add_particle(particle)

# Fragmentos de gelo
func _create_ice_shards(pos: Vector2, intensity: float):
	var particle_count = int(8 * intensity)
	var colors = PARTICLE_COLORS["ice"]
	
	for i in range(particle_count):
		var angle = randf() * TAU
		var speed = randf_range(150, 300) * intensity
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = RetroParticle.new(pos, velocity, randf_range(1.5, 3.0))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = 100.0
		particle.size = randf_range(0.8, 1.8)
		particle.bounce_factor = 0.6
		
		_add_particle(particle)

# Raio elétrico
func _create_lightning_bolt(pos: Vector2, intensity: float):
	var particle_count = int(6 * intensity)
	var colors = PARTICLE_COLORS["lightning"]
	
	for i in range(particle_count):
		var offset = Vector2(randf_range(-5, 5), randf_range(-30, 30))
		var velocity = Vector2(randf_range(-50, 50), randf_range(-100, 100))
		
		var particle = RetroParticle.new(pos + offset, velocity, randf_range(0.1, 0.3))
		particle.color = colors[randi() % colors.size()]
		particle.size = randf_range(1.0, 2.0)
		particle.fade_rate = 3.0  # Fade rápido
		
		_add_particle(particle)

# Baforada de fumaça
func _create_smoke_puff(pos: Vector2, intensity: float):
	var particle_count = int(10 * intensity)
	var colors = PARTICLE_COLORS["smoke"]
	
	for i in range(particle_count):
		var offset = Vector2(randf_range(-8, 8), randf_range(-5, 5))
		var velocity = Vector2(randf_range(-20, 20), randf_range(-40, -10))
		
		var particle = RetroParticle.new(pos + offset, velocity, randf_range(2.0, 4.0))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = -10.0  # Fumaça sobe
		particle.size = randf_range(2.0, 4.0)
		particle.fade_rate = 0.5
		
		_add_particle(particle)

# Efeito de level up
func _create_level_up_effect(pos: Vector2, intensity: float):
	var particle_count = int(16 * intensity)
	
	for i in range(particle_count):
		var angle = (TAU / particle_count) * i
		var speed = randf_range(50, 150)
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = RetroParticle.new(pos, velocity, randf_range(2.0, 4.0))
		particle.color = Color.GOLD if randf() > 0.3 else Color.YELLOW
		particle.gravity = -30.0  # Sobem majestosamente
		particle.size = randf_range(1.0, 2.0)
		
		_add_particle(particle)

# Efeito de coleta de item
func _create_item_collect_effect(pos: Vector2, intensity: float):
	var particle_count = int(8 * intensity)
	
	for i in range(particle_count):
		var angle = randf() * TAU
		var speed = randf_range(30, 80)
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = RetroParticle.new(pos, velocity, randf_range(1.0, 2.0))
		particle.color = Color.CYAN if randf() > 0.5 else Color.WHITE
		particle.gravity = -50.0
		particle.size = randf_range(0.5, 1.0)
		
		_add_particle(particle)

# Efeito de teletransporte
func _create_teleport_effect(pos: Vector2, intensity: float):
	var particle_count = int(20 * intensity)
	var colors = PARTICLE_COLORS["magic"]
	
	for i in range(particle_count):
		var height = randf_range(0, 60)
		var angle = randf() * TAU
		var radius = randf_range(10, 30)
		var start_pos = pos + Vector2(cos(angle), sin(angle)) * radius
		start_pos.y -= height
		
		var velocity = Vector2(0, randf_range(20, 60))  # Para baixo
		
		var particle = RetroParticle.new(start_pos, velocity, randf_range(1.0, 2.5))
		particle.color = colors[randi() % colors.size()]
		particle.gravity = 0.0
		particle.size = randf_range(0.8, 1.5)
		
		_add_particle(particle)

# Efeito de quebra de escudo
func _create_shield_break_effect(pos: Vector2, intensity: float):
	var particle_count = int(12 * intensity)
	
	for i in range(particle_count):
		var angle = randf() * TAU
		var speed = randf_range(100, 250) * intensity
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = RetroParticle.new(pos, velocity, randf_range(1.0, 2.0))
		particle.color = Color.LIGHT_BLUE if randf() > 0.5 else Color.WHITE
		particle.gravity = 80.0
		particle.size = randf_range(1.0, 2.5)
		particle.bounce_factor = 0.4
		
		_add_particle(particle)

# ===== INTEGRAÇÃO COM SISTEMA DE NEBLINA =====
# As funções de neblina foram movidas para RetroFogSystem.gd
# Estas são funções wrapper para compatibilidade

# Referência para compatibilidade (agora usa RetroFogSystem)
enum FogType {
	LIGHT,   # Neblina leve - efeito visual apenas
	HEAVY    # Neblina pesada - limita visibilidade
}

# Inicializa o sistema de neblina se necessário
func _ensure_fog_system():
	if not fog_system:
		fog_system = RetroFogSystem.new()
		fog_system.name = "RetroFogSystem"
		add_child(fog_system)

# Wrapper para neblina atmosférica leve
func create_light_atmospheric_fog():
	_ensure_fog_system()
	await fog_system.create_light_atmospheric_fog()

# Wrapper para neblina atmosférica pesada
func create_heavy_atmospheric_fog():
	_ensure_fog_system()
	await fog_system.create_heavy_atmospheric_fog()

# Wrapper para configurar posição do jogador
func set_player_position(pos: Vector2):
	_ensure_fog_system()
	fog_system.set_player_position(pos)

# Wrapper para configurar raio de visibilidade
func set_player_visibility_radius(radius: float):
	_ensure_fog_system()
	fog_system.set_player_visibility_radius(radius)

# Wrapper para alternar intensidade da neblina
func toggle_fog_intensity():
	_ensure_fog_system()
	fog_system.toggle_fog_intensity()

# Wrapper para teste de pontos de visibilidade
func test_visibility_points():
	_ensure_fog_system()
	fog_system.test_visibility_points()

# Wrapper para criar ponto de visibilidade
func create_visibility_point_at(world_pos: Vector2):
	_ensure_fog_system()
	fog_system.create_visibility_point_at(world_pos)

# Wrapper para limpar neblina
func clear_fog():
	if fog_system:
		fog_system.clear_fog()

# Wrapper para verificar se neblina está ativa
func is_fog_active() -> bool:
	if fog_system:
		return fog_system.is_fog_active()
	return false

# Wrapper para obter tipo de neblina
func get_fog_type() -> FogType:
	if fog_system:
		return fog_system.get_fog_type() as FogType
	return FogType.LIGHT

# Função estática para uso global (compatibilidade com código existente)
static func emit_particles(parent: Node, pos: Vector2, effect_type: ParticleEffect, intensity: float = 1.0):
	var particle_system = parent.get_node_or_null("RetroParticleSystem")
	if not particle_system:
		particle_system = RetroParticleSystem.new()
		particle_system.name = "RetroParticleSystem"
		parent.add_child(particle_system)
	
	particle_system.emit_effect(effect_type, pos, intensity)

# Função estática para configurar neblina rapidamente
	# Função estática para configurar neblina rapidamente
# Função estática para configurar neblina rapidamente
static func setup_atmospheric_fog(parent: Node, fog_type: FogType, player_pos: Vector2 = Vector2.ZERO):
	# Usar diretamente o RetroFogSystem
	var fog_node = parent.get_node_or_null("RetroFogSystem")
	if not fog_node:
		fog_node = RetroFogSystem.new()
		fog_node.name = "RetroFogSystem"
		parent.add_child(fog_node)
	
	if fog_type == FogType.LIGHT:
		fog_node.create_light_atmospheric_fog()
	else:
		fog_node.set_player_position(player_pos)
		fog_node.create_heavy_atmospheric_fog()
	
	return fog_node
