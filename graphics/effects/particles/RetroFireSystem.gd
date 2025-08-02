# ===== SISTEMA DE EFEITOS DE FOGO RETRO 16/32 BITS =====
# Especializado em efeitos de fogo com limitações gráficas dos anos 90/2000
# Pixels simples, paleta limitada, poucos elementos

extends Node2D
class_name RetroFireSystem

# ===== CONSTANTES E CONFIGURAÇÕES =====
const MAX_FIRE_PARTICLES = 10000  # Aumentado para suportar mais efeitos
const FIRE_PIXEL_SIZE = 2  # Tamanho dos pixels das partículas de fogo

# Paleta de cores específica para efeitos de fogo
const FIRE_COLORS = [Color.RED, Color.ORANGE, Color.YELLOW, Color.WHITE]
const EXPLOSION_COLORS = [
	Color(0.8, 0.1, 0.1, 1.0),  # Vermelho intenso
	Color(1.0, 0.3, 0.1, 1.0),  # Laranja vibrante  
	Color(1.0, 0.8, 0.2, 1.0),  # Amarelo dourado
	Color(1.0, 1.0, 0.9, 1.0)   # Branco quente
]

# Tipos de efeitos de fogo
enum FireEffect {
	FIRE_BURST,      # Explosão de fogo
	FIRE_TRAIL,      # Rastro de fogo
	FIRE_BREATH,     # Baforada de fogo
	FIRE_SPARK,      # Faíscas de fogo
	FIRE_EXPLOSION,  # Explosão com fogo
	FIRE_FLAME       # Chamas dançantes
}

# Estrutura de uma partícula de fogo (herda funcionalidades básicas)
class FireParticle:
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
	var heat_intensity: float = 1.0  # Intensidade do calor para efeitos específicos
	
	func _init(pos: Vector2, vel: Vector2 = Vector2.ZERO, life: float = 1.0):
		position = pos
		velocity = vel
		life_time = life
		max_life = life
		color = Color.WHITE
		heat_intensity = randf_range(0.7, 1.0)
	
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
		
		# Fade out com base na intensidade do calor
		var alpha = (life_time / max_life) * fade_rate * heat_intensity
		color.a = clamp(alpha, 0.0, 1.0)
		
		# Mudança de cor baseada na vida restante (vermelho -> laranja -> amarelo -> branco)
		var life_ratio = life_time / max_life
		if life_ratio > 0.8:
			color = FIRE_COLORS[0].lerp(FIRE_COLORS[1], (1.0 - life_ratio) * 5.0)
		elif life_ratio > 0.5:
			color = FIRE_COLORS[1].lerp(FIRE_COLORS[2], (0.8 - life_ratio) * 3.33)
		elif life_ratio > 0.2:
			color = FIRE_COLORS[2].lerp(FIRE_COLORS[3], (0.5 - life_ratio) * 3.33)
		else:
			color = FIRE_COLORS[3]
		
		color.a = alpha

# ===== SISTEMA PRINCIPAL =====
var active_fire_particles: Array[FireParticle] = []
var world_bounds: Rect2 = Rect2(-1000, -1000, 2000, 2000)
var max_particles: int = MAX_FIRE_PARTICLES  # Usar limite maior por padrão

func _ready():
	print("🔥 Sistema de Efeitos de Fogo Retro inicializado!")
	print("📊 Limite de partículas: %d" % max_particles)

func _process(delta):
	update_fire_particles(delta)
	
	# Debug opcional - mostrar contagem de partículas a cada segundo
	if Engine.get_process_frames() % 60 == 0:  # A cada 60 frames (aprox. 1 segundo)
		if active_fire_particles.size() > 10:  # Só mostrar se tiver muitas partículas
			print("🔥 Partículas ativas: %d/%d" % [active_fire_particles.size(), max_particles])

# ===== FUNÇÕES PRINCIPAIS =====

# Emitir efeito de fogo
func emit_fire_effect(effect_type: FireEffect, pos: Vector2, intensity: float = 1.0):
	match effect_type:
		FireEffect.FIRE_BURST:
			_create_fire_burst(pos, intensity)
		FireEffect.FIRE_TRAIL:
			_create_fire_trail(pos, intensity)
		FireEffect.FIRE_BREATH:
			_create_fire_breath(pos, intensity)
		FireEffect.FIRE_SPARK:
			_create_fire_spark(pos, intensity)
		FireEffect.FIRE_EXPLOSION:
			_create_fire_explosion(pos, intensity)
		FireEffect.FIRE_FLAME:
			_create_fire_flame(pos, intensity)

# Atualizar todas as partículas de fogo
func update_fire_particles(delta: float):
	# Otimização: processar em lotes para melhor performance
	var particles_to_remove: Array[int] = []
	
	# Atualizar partículas ativas
	for i in range(active_fire_particles.size()):
		var particle = active_fire_particles[i]
		particle.update(delta)
		
		# Marcar partículas mortas ou fora dos limites para remoção
		if not particle.alive or not world_bounds.has_point(particle.position):
			particles_to_remove.append(i)
	
	# Remover partículas marcadas (de trás para frente para evitar problemas de índice)
	for i in range(particles_to_remove.size() - 1, -1, -1):
		active_fire_particles.remove_at(particles_to_remove[i])
	
	# Limitar número máximo de partículas
	if active_fire_particles.size() > max_particles:
		var excess = active_fire_particles.size() - max_particles
		for i in range(excess):
			active_fire_particles.remove_at(0)

# Desenhar partículas de fogo
func _draw():
	for particle in active_fire_particles:
		if particle.alive and particle.color.a > 0:
			var rect = Rect2(
				particle.position - Vector2(FIRE_PIXEL_SIZE, FIRE_PIXEL_SIZE) * particle.size * 0.5,
				Vector2(FIRE_PIXEL_SIZE, FIRE_PIXEL_SIZE) * particle.size
			)
			draw_rect(rect, particle.color)

# ===== FUNÇÕES UTILITÁRIAS =====

# Adicionar partícula de fogo ao sistema
func _add_fire_particle(particle: FireParticle):
	if active_fire_particles.size() < max_particles:
		active_fire_particles.append(particle)
		queue_redraw()  # Forçar redesenho

# Limpar todas as partículas de fogo
func clear_all_fire_particles():
	active_fire_particles.clear()
	queue_redraw()

# ===== EFEITOS ESPECÍFICOS DE FOGO =====

# Burst pequeno de fogo (explosão rápida)
func _create_fire_burst(pos: Vector2, intensity: float):
	var particle_count = int(8 * intensity)
	
	for i in range(particle_count):
		var angle = (TAU / particle_count) * i + randf_range(-0.2, 0.2)
		var speed = randf_range(50, 150) * intensity
		var velocity = Vector2(cos(angle), sin(angle)) * speed
		
		var particle = FireParticle.new(pos, velocity, randf_range(0.5, 1.5))
		particle.color = FIRE_COLORS[randi() % FIRE_COLORS.size()]
		particle.gravity = 20.0
		particle.size = randf_range(0.8, 1.5)
		particle.fade_rate = 0.8
		
		_add_fire_particle(particle)

# Rastro de fogo usando a nova classe ProceduralFireTrail
func _create_fire_trail(pos: Vector2, intensity: float):
	var fire_trail = ProceduralFireTrail.new()
	fire_trail.position = pos
	
	# Ajustar parâmetros baseado na intensidade
	fire_trail.width = 50.0 * intensity
	fire_trail.flame_height = 40.0 * intensity
	fire_trail.flame_lifetime = 0.6 * intensity
	fire_trail.density = int(100 * intensity)
	fire_trail.active = true
	
	# Adicionar à cena
	get_parent().add_child(fire_trail)
	
	# Auto-remover após um tempo
	var timer = Timer.new()
	timer.wait_time = 2.0
	timer.one_shot = true
	timer.timeout.connect(func(): fire_trail.queue_free())
	fire_trail.add_child(timer)
	timer.start()

# Classe para rastro de fogo procedural (estilo 16/32 bits)
class ProceduralFireTrail:
	extends Node2D
	
	# --- CONFIGURAÇÕES DO RASTRO DE FOGO ---
	# Ajuste estes valores no Inspetor para customizar seu fogo!
	
	# Liga ou desliga a emissão de fogo. Você pode animar esta propriedade.
	var active: bool = true
	
	# A largura da base do rastro de fogo.
	var width: float = 200.0
	
	# A altura média que as chamas alcançarão.
	var flame_height: float = 60.0
	
	# O tempo de vida de cada partícula de chama em segundos.
	var flame_lifetime: float = 0.8
	
	# A quantidade de partículas. Aumente para um fogo mais denso e intenso.
	var density: int = 150
	
	# Cores usadas no gradiente da chama.
	var color_base: Color = Color("ffffb3") # Amarelo-branco superquente
	var color_mid: Color = Color("ff8000")  # Laranja intenso
	var color_tip: Color = Color("e53935")  # Vermelho escuro
	
	# --- VARIÁVEIS INTERNAS ---
	# Referência ao nó de partículas que criaremos.
	var _particles_node: CPUParticles2D
	
	# Chamado quando o nó entra na árvore da cena.
	func _ready() -> void:
		_setup_fire_particles()
	
	# A cada quadro, verificamos se o efeito deve estar ativo.
	func _process(_delta: float) -> void:
		if not _particles_node:
			return
		
		# Controla a emissão de partículas com base na variável `active`.
		if active and not _particles_node.emitting:
			_particles_node.emitting = true
		elif not active and _particles_node.emitting:
			_particles_node.emitting = false
	
	# Função principal que cria e configura nosso sistema de partículas de fogo.
	func _setup_fire_particles() -> void:
		_particles_node = CPUParticles2D.new()
		add_child(_particles_node)

		# --- Configurações Gerais ---
		_particles_node.amount = density
		_particles_node.lifetime = flame_lifetime
		_particles_node.one_shot = false # O fogo é contínuo.
		_particles_node.speed_scale = 1.0
		_particles_node.explosiveness = 0.1 # Emissão suave e contínua.

		# --- Forma da Emissão: A Chave para a Linha de Fogo ---
		# Usamos uma caixa para que as partículas emitam de uma linha horizontal.
		_particles_node.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_particles_node.emission_rect_extents = Vector2(width / 2, 1)

		# --- Direção e Movimento ---
		_particles_node.direction = Vector2(0, -1) # As chamas sobem.
		_particles_node.spread = 15.0 # Uma pequena variação no ângulo para não ficar muito reto.
		_particles_node.gravity = Vector2.ZERO # Vamos controlar o movimento com velocidade e aceleração.
		
		# A velocidade inicial determina a altura da chama.
		_particles_node.initial_velocity_min = flame_height / flame_lifetime * 0.6
		_particles_node.initial_velocity_max = flame_height / flame_lifetime * 1.4
		
		# As chamas perdem força (desaceleram) à medida que sobem.
		_particles_node.linear_accel_min = -30.0
		_particles_node.linear_accel_max = -10.0

		# --- Aparência: Cor e Tamanho ---
		
		# Gradiente de cor: de quente (base) a frio (ponta).
		var color_gradient = Gradient.new()
		color_gradient.offsets = [0.0, 0.4, 1.0]
		color_gradient.colors = [color_base, color_mid, Color(color_tip, 0.0)] # Desaparece no final.
		_particles_node.color_ramp = color_gradient
		
		# Curva de tamanho: as chamas começam pequenas, crescem e depois diminuem.
		var scale_curve = Curve.new()
		# Ponto 1: Começa com 20% do tamanho.
		scale_curve.add_point(Vector2(0.0, 0.2), 0, 0, Curve.TANGENT_LINEAR)
		# Ponto 2: Atinge o tamanho máximo em 30% da vida.
		scale_curve.add_point(Vector2(0.3, 1.0), 0, 0, Curve.TANGENT_LINEAR)
		# Ponto 3: Diminui até zero no final.
		scale_curve.add_point(Vector2(1.0, 0.0), 0, 0, Curve.TANGENT_LINEAR)
		
		_particles_node.scale_amount_min = 8.0 # Tamanho base das partículas.
		_particles_node.scale_amount_max = 16.0
		_particles_node.scale_amount_curve = scale_curve	# --- API Pública ---
	# Funções para controlar o rastro de fogo a partir de outros scripts.
	
	# Inicia a emissão do rastro de fogo.
	func start() -> void:
		active = true
	
	# Para a emissão de fogo. As partículas existentes desaparecerão naturalmente.
	func stop() -> void:
		active = false

# Baforada de fogo usando a nova classe ProceduralFireBreath
func _create_fire_breath(pos: Vector2, intensity: float, direction: Vector2 = Vector2.RIGHT):
	var fire_breath = ProceduralFireBreath.new()
	fire_breath.position = pos
	
	# Ajustar parâmetros baseado na intensidade
	fire_breath.duration = 1.0 * intensity
	fire_breath.cone_angle = 30.0 + (20.0 * intensity)  # Cone entre 30-50 graus
	fire_breath.power = 200.0 * intensity
	fire_breath.density = int(150 * intensity)
	
	# Adicionar à cena
	get_parent().add_child(fire_breath)
	
	# Disparar a baforada na direção especificada
	fire_breath.fire(direction)

# Classe para baforada de fogo procedural (estilo 16/32 bits)
# Perfeito para dragões, feitiços ou ataques especiais.
class ProceduralFireBreath:
	extends Node2D
	
	# --- CONFIGURAÇÕES DA BAFORADA ---
	# Ajuste estes valores no Inspetor para customizar seu ataque de fogo.
	
	# A duração total do efeito, do início ao fim da dissipação.
	var duration: float = 1.2
	
	# O ângulo do cone de fogo em graus. 0 = linha reta, 180 = semicírculo.
	var cone_angle: float = 25.0
	
	# A "força" da baforada, determinando o quão longe o fogo viaja.
	var power: float = 250.0
	
	# A quantidade de partículas de fogo. Mais partículas = fogo mais denso.
	var density: int = 500
	
	# Cores da chama.
	var color_core: Color = Color("ffffd6") # Núcleo branco-amarelado
	var color_mid: Color = Color("ff9a2b")  # Laranja de transição
	var color_edge: Color = Color("d42f2f")  # Vermelho escuro das bordas
	
	# --- VARIÁVEIS INTERNAS ---
	var _particles_node: CPUParticles2D
	
	# Função principal que é chamada para disparar a baforada de fogo.
	func fire(direction: Vector2 = Vector2.RIGHT) -> void:
		# Remove qualquer efeito antigo que ainda possa existir.
		if _particles_node:
			_particles_node.queue_free()
	
		# Cria e configura o sistema de partículas para a nova baforada.
		_create_fire_breath_particles()
		
		# Aponta o efeito na direção desejada.
		self.rotation = direction.angle()
		
		# Dispara as partículas!
		_particles_node.emitting = true
		
		# O nó de partículas emite um sinal "finished" quando todas as partículas desaparecem.
		# Conectamos esse sinal para que o nó da baforada se autodestrua, limpando a cena.
		# Esta é a maneira mais limpa de gerenciar efeitos de "um só tiro".
		_particles_node.finished.connect(queue_free)
	
	# Cria e configura o nó CPUParticles2D para o nosso efeito.
	func _create_fire_breath_particles() -> void:
		_particles_node = CPUParticles2D.new()
		add_child(_particles_node)
	
		# --- Configurações Gerais ---
		_particles_node.amount = density
		_particles_node.lifetime = duration * 0.8 # As partículas vivem um pouco menos que o efeito total.
		_particles_node.one_shot = true # Essencial para um efeito de "um só tiro".
		_particles_node.speed_scale = 1.0
		_particles_node.explosiveness = 0.8 # Emite a maioria das partículas de uma vez.
		
		# --- Emissão e Direção ---
		_particles_node.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINT # O fogo sai de um ponto.
		_particles_node.direction = Vector2(1, 0) # Direção base (será rotacionada pelo nó pai).
		_particles_node.spread = cone_angle
		
		# --- Movimento (a chave para o efeito "rolante") ---
		_particles_node.gravity = Vector2.ZERO
		_particles_node.initial_velocity_min = power * 0.8
		_particles_node.initial_velocity_max = power * 1.2
		
		# Usamos "damping" para simular a resistência do ar. Isso faz com que a nuvem
		# de fogo perca velocidade e "billow" (ondular) em vez de voar em linha reta.
		_particles_node.damping_min = 160.0
		_particles_node.damping_max = 240.0
		
		# --- Aparência e Rotação (a chave para a textura) ---
		# Fazer as partículas girarem é o nosso truque para quebrar a aparência de "quadrados"
		# e criar uma textura de fogo mais orgânica e caótica.
		_particles_node.angle_min = 0.0
		_particles_node.angle_max = 360.0
		_particles_node.angular_velocity_min = 60.0
		_particles_node.angular_velocity_max = 100.0
		
		# Gradiente de cor: do núcleo quente às bordas frias que se dissipam.
		var color_gradient = Gradient.new()
		color_gradient.offsets = [0.0, 0.3, 0.7, 1.0]
		color_gradient.colors = [color_core, color_mid, color_edge, Color(color_edge, 0.0)]
		_particles_node.color_ramp = color_gradient
	
		# Curva de escala: as partículas explodem em tamanho e depois encolhem.
		var scale_curve = Curve.new()
		# Começa invisível.
		scale_curve.add_point(Vector2(0.0, 0.0), 0, 0)
		# Expande rapidamente para o tamanho máximo.
		scale_curve.add_point(Vector2(0.25, 1.0), 0, 0)
		# Encolhe lentamente até desaparecer.
		scale_curve.add_point(Vector2(1.0, 0.2), 0, 0)
		
		_particles_node.scale_amount_min = 2 # Tamanho base das partículas de fogo.
		_particles_node.scale_amount_max = 5
		_particles_node.scale_amount_curve = scale_curve

# Chamas dançantes usando a nova classe ProceduralFlame
func _create_fire_flame(pos: Vector2, intensity: float):
	var fire_flame = ProceduralFlame.new()
	fire_flame.position = pos
	
	# Ajustar parâmetros baseado na intensidade
	fire_flame.flame_height = 80.0 * intensity
	fire_flame.base_width = 15.0 * intensity
	fire_flame.intensity = int(40 + (30 * intensity))  # Entre 40-70 partículas
	fire_flame.liveliness = 120.0 + (60.0 * intensity)  # Vivacidade entre 120-180
	
	# Adicionar à cena
	get_parent().add_child(fire_flame)
	
	print("🔥 Chama dançante criada na posição %s com intensidade %.1f" % [pos, intensity])

# Classe para chamas procedurais dançantes (estilo 16/32 bits)
# O efeito simula as "línguas" dançantes do fogo, tudo via código.
class ProceduralFlame:
	extends Node2D
	
	# --- CONFIGURAÇÕES DA CHAMA ---
	# Ajuste estes valores no Inspetor para diferentes tipos de fogo.
	
	# A altura média que as chamas alcançarão.
	var flame_height: float = 100.0
	
	# A largura da base de onde as chamas emergem.
	var base_width: float = 20.0
	
	# Controla a quantidade de "línguas" de chama. Mais alto = fogo mais denso.
	var intensity: int = 50
	
	# A "vivacidade" da chama. Valores mais altos fazem as chamas dançarem mais rápido.
	var liveliness: float = 150.0
	
	# Cores da chama.
	var color_core: Color = Color("ffffb3") # Amarelo-branco
	var color_mid: Color = Color("ff8000")  # Laranja
	var color_edge: Color = Color("e53935")  # Vermelho
	
	# --- VARIÁVEIS INTERNAS ---
	var _flame_particles: CPUParticles2D
	var _ember_particles: CPUParticles2D # Partículas para as brasas
	
	# Chamado quando o nó entra na árvore da cena.
	func _ready() -> void:
		_setup_flame_system()
		_setup_ember_system()
	
	# Cria o sistema de partículas principal para as "línguas" de fogo.
	func _setup_flame_system() -> void:
		_flame_particles = CPUParticles2D.new()
		add_child(_flame_particles)
	
		# --- Configurações Gerais ---
		_flame_particles.emitting = true
		_flame_particles.amount = intensity
		_flame_particles.lifetime = flame_height / 100.0 # Vida útil proporcional à altura.
		_flame_particles.one_shot = false
		_flame_particles.speed_scale = 1.0
		_flame_particles.explosiveness = 0.05
	
		# --- Emissão ---
		_flame_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_flame_particles.emission_rect_extents = Vector2(base_width / 2.0, 1)
	
		# --- Movimento (O Segredo da Dança) ---
		_flame_particles.direction = Vector2(0, -1) # Movimento base para cima.
		_flame_particles.spread = 10.0
		_flame_particles.gravity = Vector2(0, -20) # Um pouco de gravidade negativa para acelerar para cima.
		
		_flame_particles.initial_velocity_min = 40.0
		_flame_particles.initial_velocity_max = 60.0
		
		# Esta é a chave para a dança! Aceleração tangencial força as partículas
		# a se curvarem para os lados enquanto sobem, criando as "línguas" sinuosas.
		_flame_particles.tangential_accel_min = liveliness * 0.5
		_flame_particles.tangential_accel_max = liveliness * 1.5
	
		# --- Aparência ---
		# Gradiente de cor do núcleo quente para as bordas frias.
		var flame_gradient = Gradient.new()
		flame_gradient.offsets = [0.0, 0.5, 1.0]
		flame_gradient.colors = [color_core, color_mid, Color(color_edge, 0.0)]
		_flame_particles.color_ramp = flame_gradient
	
		# A curva de escala simula a forma da língua de fogo:
		# nasce, engorda no meio e afina na ponta.
		var scale_curve = Curve.new()
		scale_curve.add_point(Vector2(0.0, 0.0)) # Começa invisível.
		scale_curve.add_point(Vector2(0.3, 1.0)) # Atinge o tamanho máximo.
		scale_curve.add_point(Vector2(1.0, 0.2)) # Diminui, mas não some abruptamente.
		
		_flame_particles.scale_amount_min = 12.0 # Tamanho base da labareda.
		_flame_particles.scale_amount_max = 18.0
		_flame_particles.scale_amount_curve = scale_curve
	
	# Cria um sistema secundário para as pequenas brasas que se desprendem.
	func _setup_ember_system() -> void:
		_ember_particles = CPUParticles2D.new()
		add_child(_ember_particles)
		
		_ember_particles.emitting = true
		_ember_particles.amount = int(intensity / 4.0) # Menos brasas que chamas.
		_ember_particles.lifetime = 1.5
		_ember_particles.one_shot = false
		
		_ember_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		_ember_particles.emission_rect_extents = Vector2(base_width / 2.0, 1)
	
		# Brasas sobem mais lentamente e de forma mais errática.
		_ember_particles.direction = Vector2(0, -1)
		_ember_particles.spread = 45.0
		_ember_particles.gravity = Vector2(0, -15)
		_ember_particles.initial_velocity_min = 15.0
		_ember_particles.initial_velocity_max = 25.0
		
		# As brasas também dançam, mas de forma diferente das chamas principais.
		_ember_particles.tangential_accel_min = liveliness / 6.0
		_ember_particles.tangential_accel_max = liveliness / 3.0
		
		# Cor: Laranja que desaparece.
		var ember_gradient = Gradient.new()
		ember_gradient.colors = [color_mid, Color(color_edge, 0.0)]
		ember_gradient.offsets = [0.0, 1.0]
		_ember_particles.color_ramp = ember_gradient
		
		# As brasas são pequenas e encolhem até desaparecer.
		_ember_particles.scale_amount_min = 2.0
		_ember_particles.scale_amount_max = 4.0
	
	# --- API Pública ---
	# Funções para controlar a chama a partir de outros scripts.
	
	# Liga a chama.
	func ignite() -> void:
		_flame_particles.emitting = true
		_ember_particles.emitting = true
	
	# Desliga a chama.
	func extinguish() -> void:
		_flame_particles.emitting = false
		_ember_particles.emitting = false
	
	# Ajusta a intensidade da chama dinamicamente.
	func set_intensity(new_intensity: int) -> void:
		intensity = new_intensity
		_flame_particles.amount = intensity
		_ember_particles.amount = int(intensity / 4.0)

# Faíscas de fogo usando a nova classe ProceduralSpark
func _create_fire_spark(pos: Vector2, intensity: float):
	var fire_spark = ProceduralSpark.new()
	fire_spark.position = pos
	
	# Ajustar parâmetros baseado na intensidade
	var amount = int(8 + (12 * intensity))  # Entre 8-20 faíscas
	var direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var spread = 60.0 + (30.0 * intensity)  # Spread entre 60-90 graus
	var power = 150.0 + (100.0 * intensity)  # Força entre 150-250
	
	fire_spark.gravity_strength = 400.0 + (200.0 * intensity)  # Gravidade variável
	
	# Adicionar à cena
	get_parent().add_child(fire_spark)
	
	# Disparar as faíscas
	fire_spark.spark(amount, direction, spread, power)

# Classe para faíscas procedurais (estilo 16/32 bits)
# O efeito é ideal para colisões de armas, ricochetes de projéteis ou destroços dexplosões.
class ProceduralSpark:
	extends Node2D
	
	# --- CONFIGURAÇÕES DAS FAÍSCAS ---
	# Ajuste no Inspetor para diferentes tipos de faíscas.
	
	# Cor inicial, mais brilhante, da faísca.
	var color_hot: Color = Color("ffae5d") # Laranja claro
	# Cor final, mais fria, antes de desaparecer.
	var color_cool: Color = Color("e53935") # Vermelho
	
	# Força da gravidade que afeta as faíscas.
	var gravity_strength: float = 600.0
	
	# --- VARIÁVEIS INTERNAS ---
	var _particles_node: CPUParticles2D
	
	# Chamado quando o nó entra na árvore da cena.
	func _ready() -> void:
		# Prepara o sistema de partículas assim que o nó é criado.
		_setup_particle_system()
	
	# A função principal para disparar um conjunto de faíscas.
	func spark(amount: int, direction: Vector2, spread_degrees: float, power: float) -> void:
		if not _particles_node:
			push_warning("Nó de partículas ainda não está pronto.")
			return
			
		# Aponta o emissor na direção do impacto.
		self.rotation = direction.angle()
	
		# Configura os parâmetros da emissão.
		_particles_node.amount = amount
		_particles_node.spread = spread_degrees
		_particles_node.initial_velocity_min = power * 0.8
		_particles_node.initial_velocity_max = power * 1.2
		
		# Reinicia e dispara as partículas.
		_particles_node.restart()
		_particles_node.emitting = true
		
		# O nó se autodestruirá quando todas as faíscas desaparecerem.
		# Conectamos o sinal "finished" à função "queue_free".
		if not _particles_node.finished.is_connected(queue_free):
			_particles_node.finished.connect(queue_free)
	
	# Configura o nó de partículas com todas as propriedades necessárias.
	func _setup_particle_system() -> void:
		_particles_node = CPUParticles2D.new()
		add_child(_particles_node)
	
		# --- Configurações Gerais ---
		_particles_node.emitting = false # Só emite quando a função spark() é chamada.
		_particles_node.lifetime = 0.6
		_particles_node.lifetime_randomness = 0.5
		_particles_node.one_shot = true # Essencial para um efeito de impacto.
		_particles_node.speed_scale = 1.0
		_particles_node.explosiveness = 1.0 # Todas as faíscas de uma vez!
		
		# --- O truque da forma ---
		# Nós não podemos desenhar um polígono customizado em CPUParticles2D.
		# Então, usamos um truque clássico: esticamos as partículas para que
		# pareçam lascas ou fragmentos em vez de quadrados.
		# O nó de partículas em si é escalado, não as partículas individuais.
		_particles_node.scale = Vector2(1, 0.2)
		
		# --- Emissão e Movimento ---
		_particles_node.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINT
		_particles_node.direction = Vector2(1, 0) # Direção base.
		
		# A gravidade puxa as partículas para baixo (direção positiva em Y).
		_particles_node.gravity = Vector2(0, gravity_strength)
		
		# --- Rotação (para o efeito de "caco") ---
		# Rotação aleatória inicial e contínua é crucial para o dinamismo.
		_particles_node.angle_min = 0.0
		_particles_node.angle_max = 720.0
		_particles_node.angular_velocity_min = 260.0
		_particles_node.angular_velocity_max = 460.0
		
		# --- Aparência (Cor e Tamanho) ---
		var color_gradient = Gradient.new()
		color_gradient.colors = [color_hot, color_cool, Color(color_cool, 0.0)]
		color_gradient.offsets = [0.0, 0.5, 1.0]
		_particles_node.color_ramp = color_gradient
	
		# As faíscas começam com tamanho máximo e encolhem até desaparecer.
		var scale_curve = Curve.new()
		scale_curve.add_point(Vector2(0.0, 1.0), 0, 0)
		scale_curve.add_point(Vector2(1.0, 0.0), 0, 0)
		_particles_node.scale_amount_min = 3.0 # Tamanho base das faíscas.
		_particles_node.scale_amount_max = 7.0
		_particles_node.scale_amount_curve = scale_curve

# Explosão procedural inspirada em jogos de 16/32 bits
func _create_fire_explosion(pos: Vector2, intensity: float):
	print("🔥💥 Criando explosão em %s com intensidade %.1f" % [pos, intensity])
	
	var explosion = ProceduralExplosion.new()
	explosion.position = pos
	
	# Ajustar parâmetros baseado na intensidade (melhorados para mais partículas visíveis)
	explosion.duration = 0.7 * intensity
	explosion.explosion_size = 120.0 * intensity
	explosion.core_lobes = int(max(10, 20 * intensity))  # Mínimo de 16 lóbulos, máximo baseado na intensidade
	
	print("📊 Explosão: duração=%.2f, tamanho=%.1f, lóbulos=%d" % [explosion.duration, explosion.explosion_size, explosion.core_lobes])
	
	# Cores vibrantes como nos jogos retrô
	explosion.color_core = Color(1.0, 0.93, 0.6, 1.0)  # Amarelo muito claro
	explosion.color_mid = Color(1.0, 0.51, 0.24, 1.0)  # Laranja ardente
	explosion.color_outer = Color(0.85, 0.31, 0.23, 1.0)  # Vermelho profundo
	explosion.color_shockwave = Color(1.0, 0.71, 0.41, 1.0)  # Laranja claro para onda de choque
	
	# Adicionar à cena
	get_parent().add_child(explosion)
	print("✅ Explosão adicionada à cena!")

# Classe da explosão procedural (inspirada em jogos de 16/32 bits)
class ProceduralExplosion:
	extends Node2D
	
	# Configurações da explosão
	var duration: float = 0.7
	var explosion_size: float = 120.0
	var core_lobes: int = 8
	var color_core: Color = Color("ffec99") # Amarelo muito claro
	var color_mid: Color = Color("ff833d")  # Laranja ardente
	var color_outer: Color = Color("da4e3a") # Vermelho profundo
	var color_shockwave: Color = Color("ffb469") # Laranja claro para a onda de choque
	
	# Variáveis internas
	var _progress: float = 0.0
	var _lobe_params: Array = []
	
	func _ready() -> void:
		randomize()
		_generate_lobe_parameters()
		_setup_particle_systems()
		_start_animation_tween()
	
	func _process(_delta: float) -> void:
		queue_redraw()
	
	func _draw() -> void:
		if _progress <= 0.0:
			return
		
		_draw_shockwave()
		_draw_glow_and_core()
	
	func _generate_lobe_parameters() -> void:
		_lobe_params.clear()
		for i in range(core_lobes):
			var angle = randf() * TAU
			var distance_factor = randf_range(0.3, 1.0)
			var size_factor = randf_range(0.5, 1.0)
			_lobe_params.append({
				"angle": angle,
				"distance": distance_factor,
				"size": size_factor
			})
	
	func _setup_particle_systems() -> void:
		# Partículas de Faíscas (configurações melhoradas para mais visibilidade)
		var sparks = CPUParticles2D.new()
		sparks.amount = 5000 # Limite aumentado para efeito retrô
		sparks.lifetime = duration * 0.6 # Duração reduzida para efeito retrô
		sparks.one_shot = true # Partículas de fogo são emitidas uma vez
		sparks.speed_scale = 1.5 # Aumentar velocidade para efeito retrô
		sparks.explosiveness = 0.9 # Explosividade alta para efeito retrô
		sparks.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE # Forma de emissão esférica
		sparks.emission_sphere_radius = 10.0 # Raio de emissão pequeno para efeito retrô
		
		sparks.direction = Vector2(0, 0) # Direção inicial das partículas
		sparks.spread = 180.0 # Espalhamento de 180 graus
		sparks.gravity = Vector2.ZERO # Sem gravidade para efeito retrô
		sparks.initial_velocity_min = 200.0 # Velocidade inicial mínima
		sparks.initial_velocity_max = 300.0 # Velocidade inicial máxima
		
		sparks.linear_accel_min = -200.0 # Aceleração linear mínima
		sparks.linear_accel_max = -200.0 # Aceleração linear máxima
		
		var spark_gradient = Gradient.new() # Gradiente de cor para faíscas
		spark_gradient.colors = [Color.WHITE, color_mid, Color(color_outer, 0.0)] # Cores do gradiente
		spark_gradient.offsets = [0.0, 0.3, 1.0] # Definindo offsets do gradiente
		sparks.color_ramp = spark_gradient # Aplicando o gradiente de cor
		
		add_child(sparks) # Adicionando o sistema de partículas de faíscas à cena
		sparks.emitting = true # Iniciando emissão de partículas de faíscas
		
		# Partículas de Brasas
		var embers = CPUParticles2D.new()
		embers.amount = 2000 # Limite aumentado para efeito retrô
		embers.lifetime = duration # Duração das brasas
		embers.one_shot = true # Partículas de brasas são emitidas uma vez
		embers.speed_scale = 1.0 # Escala de velocidade para brasas
		embers.explosiveness = 0.7 # Explosividade média para brasas
		embers.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE # Forma de emissão esférica
		embers.emission_sphere_radius = 20.0 # Raio de emissão pequeno para efeito retrô
		
		embers.direction = Vector2(0, 1) # Direção inicial das brasas
		embers.spread = 180.0 # Espalhamento de 180 graus
		embers.gravity = Vector2(0, -30) # Gravidade para simular queda das brasas
		embers.initial_velocity_min = 40.0 # Velocidade inicial mínima das brasas
		embers.initial_velocity_max = 80.0 # Velocidade inicial máxima das brasas
		
		var ember_gradient = Gradient.new() # Gradiente de cor para brasas
		ember_gradient.colors = [color_mid, Color(color_outer, 0.5), Color(color_outer, 0.0)] # Cores do gradiente
		ember_gradient.offsets = [0.0, 0.5, 1.0] # Definindo offsets do gradiente
		embers.color_ramp = ember_gradient # Aplicando o gradiente de cor
		
		var ember_scale_curve = Curve.new() # Curva de escala para brasas
		ember_scale_curve.add_point(Vector2(0, 0.5)) # Início da curva
		ember_scale_curve.add_point(Vector2(0.3, 1.0)) # Aumento inicial da escala
		ember_scale_curve.add_point(Vector2(1.0, 0)) # Finalização da curva
		embers.scale_amount_curve = ember_scale_curve # Aplicando a curva de escala
		embers.scale_amount_min = 2.0 # Escala mínima das brasas
		embers.scale_amount_max = 5.0 # Escala máxima das brasas
		
		add_child(embers) # Adicionando o sistema de partículas de brasas à cena
		embers.emitting = true # Iniciando emissão de partículas de brasas
	
	func _start_animation_tween() -> void:
		var tween = create_tween()
		tween.tween_property(self, "_progress", 1.0, duration).from(0.0).set_ease(Tween.EASE_OUT)
		tween.tween_callback(queue_free)
	
	func _draw_shockwave() -> void:
		var shockwave_progress = _progress * 2.0
		if shockwave_progress > 1.0:
			return
		
		var current_radius = explosion_size * 0.8 * shockwave_progress
		var current_alpha = 1.0 - shockwave_progress
		var shockwave_color = Color(color_shockwave, current_alpha)
		
		draw_arc(Vector2.ZERO, current_radius, 0, TAU, 32, shockwave_color, 4.0, true)
	
	func _draw_glow_and_core() -> void:
		var size_progress = sin(_progress * PI)
		var alpha_progress = 1.0 - ease(_progress, 0.5)
		var current_base_size = explosion_size * size_progress

		# 1. Desenha o brilho externo (Glow) pixelizado
		var glow_color = Color(color_outer, 0.3 * alpha_progress)
		_draw_pixelated_circle(Vector2.ZERO, current_base_size * 1.2, glow_color)

		# 2. Desenha os lóbulos de fogo pixelizados
		for params in _lobe_params:
			var lobe_size = current_base_size * params.size * 0.5
			var lobe_distance = current_base_size * params.distance * 0.4
			var lobe_pos = Vector2.RIGHT.rotated(params.angle) * lobe_distance

			_draw_pixelated_circle(lobe_pos, lobe_size, Color(color_outer, 0.7 * alpha_progress))
			_draw_pixelated_circle(lobe_pos, lobe_size * 0.7, Color(color_mid, 0.8 * alpha_progress))
			_draw_pixelated_circle(lobe_pos, lobe_size * 0.4, Color(color_core, 0.9 * alpha_progress))
	
	# Função para desenhar círculos pixelizados (estilo retrô 16/32 bits)
	func _draw_pixelated_circle(center: Vector2, radius: float, color: Color):
		if radius <= 0:
			return
		
		# Tamanho dos "pixels" da explosão (maior = mais pixelizado)
		var pixel_size = max(2, int(radius * 0.1))  # Ajusta o nível de pixelização baseado no tamanho
		
		# Desenhar a explosão usando retângulos para simular pixels grandes
		var steps = max(8, int(radius / pixel_size))  # Número de "pixels" ao redor do círculo
		
		for i in range(steps):
			var angle = (TAU / steps) * i
			var distance = radius + randf_range(-pixel_size, pixel_size)  # Variação para bordas irregulares
			var pos = center + Vector2(cos(angle), sin(angle)) * distance
			
			# Desenhar "pixel" como retângulo
			var pixel_rect = Rect2(
				pos - Vector2(pixel_size, pixel_size) * 0.5,
				Vector2(pixel_size, pixel_size)
			)
			draw_rect(pixel_rect, color)
		
		# Preencher o centro com pixels menores para dar volume
		if radius > pixel_size * 2:
			var inner_steps = max(4, steps / 2)
			var inner_radius = radius * 0.6
			var inner_pixel_size = pixel_size * 0.7
			
			for i in range(inner_steps):
				var angle = (TAU / inner_steps) * i + randf_range(-0.2, 0.2)
				var distance = inner_radius + randf_range(-inner_pixel_size, inner_pixel_size)
				var pos = center + Vector2(cos(angle), sin(angle)) * distance
				
				var inner_rect = Rect2(
					pos - Vector2(inner_pixel_size, inner_pixel_size) * 0.5,
					Vector2(inner_pixel_size, inner_pixel_size)
				)
				draw_rect(inner_rect, color.lightened(0.2))  # Centro um pouco mais claro

# ===== FUNÇÕES ESTÁTICAS PARA USO GLOBAL =====

# Função estática para uso global
static func emit_fire(parent: Node, pos: Vector2, effect_type: FireEffect, intensity: float = 1.0):
	var fire_system = parent.get_node_or_null("RetroFireSystem")
	if not fire_system:
		fire_system = RetroFireSystem.new()
		fire_system.name = "RetroFireSystem"
		parent.add_child(fire_system)
	
	fire_system.emit_fire_effect(effect_type, pos, intensity)

# Configurar sistema de fogo rapidamente
static func setup_fire_system(parent: Node) -> RetroFireSystem:
	var fire_system = parent.get_node_or_null("RetroFireSystem")
	if not fire_system:
		fire_system = RetroFireSystem.new()
		fire_system.name = "RetroFireSystem"
		parent.add_child(fire_system)
	
	return fire_system
