# ===== SISTEMA DE NEBLINA RETRO 16/32 BITS =====
# Sistema dedicado para efeitos de neblina atmosférica
# Neblina dinâmica com múltiplas camadas, efeito de paralaxe e sistema de vento

extends Node2D
class_name RetroFogSystem

# ================================================================
#             GERENCIADOR DE NEBLINA ATMOSFÉRICA
# Cria uma neblina 2D dinâmica com múltiplas camadas, efeito
# de paralaxe simulado e um sistema de vento global.
# ================================================================

# --- CONFIGURAÇÕES DA NEBLINA (ajuste no Inspetor) ---

@export_group("Aparência Geral")
# Número de camadas de neblina para criar profundidade.
@export_range(1, 10) var num_layers: int = 5
# Densidade base das partículas. Mais partículas = neblina mais densa.
@export_range(50, 1000) var base_density: int = 400
# Cor base da neblina. A transparência será controlada por camada.
@export var fog_color: Color = Color(0.8, 0.85, 0.9)

@export_group("Movimento e Vento")
# Força do vento lateral. Valores mais altos = vento mais forte.
@export_range(0, 100) var wind_strength: float = 20.0
# Com que frequência (em segundos) o vento muda de direção.
@export_range(1.0, 20.0) var wind_change_interval: float = 8.0
# Força com que a neblina sobe.
@export_range(-50, 50) var upward_drift: float = -15.0
# Fator de paralaxe. 0 = sem paralaxe; 1 = todas as camadas se movem igualmente.
@export_range(0.0, 1.0) var parallax_factor: float = 0.5

@export_group("Área e Controle")
# Área onde a neblina será emitida (x, y, largura, altura)
@export var fog_area: Rect2 = Rect2(100, 100, 600, 300)
# Se a neblina deve ser ativada automaticamente
@export var auto_start_fog: bool = false

# ===== ENUMERAÇÕES E CONSTANTES =====

# Enumeração dos tipos de neblina
enum FogType {
	LIGHT,   # Neblina leve - efeito visual apenas
	HEAVY    # Neblina pesada - limita visibilidade
}

# ===== VARIÁVEIS INTERNAS =====

# Variáveis internas da neblina
var _procedural_particle_texture: Texture2D
var _global_wind_vector: Vector2 = Vector2.ZERO
var _wind_timer: Timer

# Variáveis do sistema de visibilidade
var _current_fog_type: FogType = FogType.LIGHT
var _player_position: Vector2 = Vector2.ZERO
var _player_visibility_radius: float = 150.0  # Aumentado para maior visibilidade
var _random_visibility_points: Array[Vector2] = []
var _visibility_update_timer: float = 0.0
var _dynamic_visibility_points: Dictionary = {}  # Para pontos que seguem objetos

# Sistema de overlay para visibilidade
var _visibility_layer: CanvasLayer
var _visibility_masks: Array[TextureRect] = []

# Estado da neblina
var _fog_active: bool = false

# ===== FUNÇÕES PRINCIPAIS =====

func _ready():
	print("🌫️ Sistema de Neblina Retro inicializado!")
	_procedural_particle_texture = _create_procedural_particle_texture()
	
	# Só ativar neblina se auto_start_fog estiver habilitado
	if auto_start_fog:
		show_fog()
	else:
		_setup_wind_timer()  # Configurar timer mesmo sem neblina ativa

func _process(delta):
	_update_fog_particles(delta)
	_update_visibility_system(delta)

# ===== FUNÇÕES DE CRIAÇÃO DE NEBLINA =====

# Cria neblina atmosférica leve (apenas efeito visual)
func create_light_atmospheric_fog():
	print("🌫️ Criando neblina atmosférica leve...")
	
	_current_fog_type = FogType.LIGHT
	
	# Limpar neblina existente primeiro
	clear_fog()
	
	# Configurar para neblina leve
	fog_color = Color(0.9, 0.9, 0.95, 0.3)  # Cor mais clara e transparente
	num_layers = 2  # Mais camadas para efeito mais suave
	base_density = 100  # Mais partículas menores
	wind_strength = 15.0  # Vento mais suave
	
	# Remover overlay de visibilidade se existir
	_clear_visibility_system()
	
	# Ativar a neblina GPU
	await show_fog()
	
	debug_fog_settings()
	print("✅ Neblina atmosférica leve ativada!")

# Cria neblina atmosférica pesada (limita visibilidade)
func create_heavy_atmospheric_fog():
	print("🌫️ Criando neblina atmosférica pesada...")

	_current_fog_type = FogType.HEAVY
	
	# Limpar neblina existente primeiro
	clear_fog()
	
	# Configurar para neblina pesada
	fog_color = Color(0.4, 0.4, 0.45, 0.8)  # Cor mais escura e opaca
	num_layers = 8  # Mais camadas para efeito mais denso
	base_density = 600  # Densidade aumentada com partículas menores
	wind_strength = 30.0  # Vento mais forte
	
	# Gerar pontos de visibilidade aleatórios
	_generate_random_visibility_points()
	
	# Configurar posição padrão do jogador se não foi definida
	if _player_position == Vector2.ZERO:
		var viewport_size = get_viewport().get_visible_rect().size
		_player_position = viewport_size * 0.5  # Centro da tela
	
	# Ativar a neblina GPU
	await show_fog()
	
	# Aguardar um frame e aplicar sistema de visibilidade
	await get_tree().process_frame
	_apply_visibility_mask_to_fog()
	
	debug_fog_settings()
	print("✅ Neblina atmosférica pesada ativada com pontos de visibilidade!")

	# Debug final para verificar se tudo está funcionando
	print("🔍 Debug final - Status da neblina pesada:")
	print("  Camadas GPU criadas: ", get_children().filter(func(child): return child is GPUParticles2D).size())
	print("  Pontos de visibilidade: ", _random_visibility_points.size())
	
	# Teste automático dos pontos
	if _random_visibility_points.size() > 0:
		print("🧪 Sistema de visibilidade aplicado à neblina!")

# ===== CONTROLE DE NEBLINA =====

# Ativa a neblina (cria as camadas de fog)
func show_fog():
	# Sempre regenerar as camadas para aplicar novas configurações
	await _generate_all_fog_layers()
	_setup_wind_timer()
	_fog_active = true
	print("🌫️ Neblina ativada!")

# Desativa a neblina (remove as camadas de fog)
func clear_fog():
	if not _fog_active:
		return
	
	print("🧹 Limpando névoa atmosférica...")
	
	# Remove todas as camadas de fog GPU e timers
	for child in get_children():
		if child is GPUParticles2D or child is Timer:
			child.queue_free()
	
	# Limpar sistema de visibilidade
	_clear_visibility_system()
	
	_fog_active = false
	_current_fog_type = FogType.LIGHT
	print("🌫️ Névoa desativada e limpa!")

# Verifica se a neblina está ativa
func is_fog_active() -> bool:
	return _fog_active

# Verifica o tipo atual de neblina
func get_fog_type() -> FogType:
	return _current_fog_type

# Alternar entre neblina leve e pesada
func toggle_fog_intensity():
	if not _fog_active:
		create_light_atmospheric_fog()
		return
	
	if _current_fog_type == FogType.LIGHT:
		create_heavy_atmospheric_fog()
	else:
		create_light_atmospheric_fog()

# ===== FUNÇÕES DE CONFIGURAÇÃO INICIAL =====

func _generate_all_fog_layers():
	# Limpa camadas antigas se o script for executado novamente
	for child in get_children():
		if child is GPUParticles2D:
			child.queue_free()
	
	# Aguardar um frame para garantir que as partículas antigas foram removidas
	await get_tree().process_frame

	for i in range(num_layers):
		# Calcula uma interpolação linear para a camada atual (0=fundo, 1=frente)
		var progress = float(i) / max(1, num_layers - 1)
		_create_fog_layer(i, progress)

func _create_fog_layer(layer_index: int, progress: float):
	var particles = GPUParticles2D.new()
	add_child(particles)

	# --- Define a profundidade e a ordem de renderização ---
	particles.z_index = -num_layers + layer_index

	var particle_material = ParticleProcessMaterial.new()
	particles.process_material = particle_material
	particles.texture = _procedural_particle_texture
	particles.amount = base_density * lerp(0.8, 1.4, progress) # Mais partículas com variação maior
	particles.lifetime = randf_range(15.0, 25.0)  # Partículas duram mais tempo

	# --- Aparência baseada na profundidade ---
	# Camadas de fundo são menores e mais transparentes
	var base_alpha = lerp(0.3, 0.7, progress) # (Fundo -> Frente)
	particle_material.color = Color(fog_color.r, fog_color.g, fog_color.b, base_alpha)
	particle_material.color_ramp = _create_color_ramp(particle_material.color)
	
	particle_material.scale_min = lerp(2.0, 6.0, progress) # Partículas menores e mais realistas
	particle_material.scale_max = lerp(4.0, 10.0, progress)
	particle_material.scale_curve = _create_scale_curve()

	# --- Emissão e movimento inicial ---
	particle_material.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	# Usar área limitada ao invés da largura da viewport
	particle_material.emission_box_extents = Vector3(fog_area.size.x * 0.5, fog_area.size.y * 0.5, 1)
	
	# Posicionar o sistema de partículas no centro da área definida
	particles.position = fog_area.position + fog_area.size * 0.5
	
	particle_material.initial_velocity_min = lerp(10.0, 25.0, progress)
	particle_material.initial_velocity_max = lerp(20.0, 40.0, progress)
	particle_material.direction = Vector3(0, -1, 0)
	particle_material.spread = 90.0  # Aumentar spread para bordas mais suaves
	
	# Configurações adicionais para bordas arredondadas
	particle_material.angular_velocity_min = -20.0  # Rotação lenta
	particle_material.angular_velocity_max = 20.0
	particle_material.radial_velocity_min = 5.0     # Movimento radial suave
	particle_material.radial_velocity_max = 15.0
	
	# Para neblina pesada, aplicar sistema de visibilidade simples
	if _current_fog_type == FogType.HEAVY:
		# Usar uma textura de gradiente para simular os pontos de visibilidade
		particles.material = _create_simple_visibility_material()
	
	particles.emitting = true

func _setup_wind_timer():
	_wind_timer = Timer.new()
	_wind_timer.wait_time = wind_change_interval
	_wind_timer.autostart = true
	_wind_timer.connect("timeout", _update_wind)
	add_child(_wind_timer)
	_update_wind() # Define o vento inicial

# ===== FUNÇÕES HELPER PARA CRIAR RECURSOS =====

func _create_procedural_particle_texture() -> Texture2D:
	# Criar textura procedural com bordas arredondadas
	var size = 64  # Tamanho da textura
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	var center = Vector2(size / 2.0, size / 2.0)
	var max_radius = size / 2.0
	
	# Preencher a imagem com gradiente radial suave
	for x in range(size):
		for y in range(size):
			var pixel_pos = Vector2(x, y)
			var distance = pixel_pos.distance_to(center)
			var normalized_distance = distance / max_radius
			
			# Criar gradiente radial suave com múltiplas transições
			var alpha = 1.0
			if normalized_distance <= 0.3:
				# Centro sólido
				alpha = 1.0
			elif normalized_distance <= 0.6:
				# Transição suave do centro para meio
				alpha = smoothstep(0.3, 0.6, normalized_distance)
				alpha = 1.0 - alpha * 0.4  # De 1.0 para 0.6
			elif normalized_distance <= 0.9:
				# Transição suave do meio para borda
				alpha = smoothstep(0.6, 0.9, normalized_distance)
				alpha = 0.6 - alpha * 0.5  # De 0.6 para 0.1
			else:
				# Fade final para transparente
				alpha = smoothstep(0.9, 1.0, normalized_distance)
				alpha = 0.1 - alpha * 0.1  # De 0.1 para 0.0
			
			# Aplicar suavização adicional para bordas ultra-arredondadas
			alpha = smoothstep(0.0, 1.0, alpha)
			
			var color = Color(1.0, 1.0, 1.0, alpha)
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

func _create_scale_curve() -> CurveTexture:
	var curve = Curve.new()
	# Curva otimizada para bordas arredondadas
	curve.add_point(Vector2(0, 0.1))     # Começa muito pequeno
	curve.add_point(Vector2(0.2, 0.6))   # Cresce rapidamente
	curve.add_point(Vector2(0.5, 1.0))   # Pico no meio
	curve.add_point(Vector2(0.8, 0.7))   # Diminui gradualmente
	curve.add_point(Vector2(1.0, 0.0))   # Termina invisível para bordas suaves
	
	# Configurar tangentes para transições ultra-suaves
	curve.set_point_left_tangent(0, 0)
	curve.set_point_right_tangent(0, 2.0)
	curve.set_point_left_tangent(2, 0)
	curve.set_point_right_tangent(2, 0)
	curve.set_point_left_tangent(4, -3.0)
	curve.set_point_right_tangent(4, 0)
	
	var tex = CurveTexture.new()
	tex.curve = curve
	return tex

func _create_color_ramp(start_color: Color) -> GradientTexture1D:
	var gradient = Gradient.new()
	# Criar gradiente com mais pontos para transições suaves
	gradient.add_point(0.0, start_color)
	gradient.add_point(0.2, Color(start_color.r, start_color.g, start_color.b, start_color.a * 0.9))
	gradient.add_point(0.5, Color(start_color.r, start_color.g, start_color.b, start_color.a * 0.6))
	gradient.add_point(0.8, Color(start_color.r, start_color.g, start_color.b, start_color.a * 0.2))
	gradient.add_point(1.0, Color(start_color.r, start_color.g, start_color.b, 0))
	var tex = GradientTexture1D.new()
	tex.gradient = gradient
	return tex

# Sistema de visibilidade simplificado - usa camadas de overlay ao invés de shaders
func _create_simple_visibility_material() -> CanvasItemMaterial:
	var fog_material = CanvasItemMaterial.new()
	fog_material.blend_mode = CanvasItemMaterial.BLEND_MODE_MIX
	return fog_material

# ===== SISTEMA DE VENTO =====

# Gera ou atualiza o vento em intervalos de tempo.
func _update_wind():
	# Gera uma nova direção horizontal para o vento.
	var wind_direction = randf_range(-1.0, 1.0)
	_global_wind_vector = Vector2(wind_direction * wind_strength, 0)

# Atualiza a gravidade de cada camada de partícula a cada quadro.
func _update_fog_particles(_delta):
	if Engine.is_editor_hint():
		return # Não executa no editor

	for child in get_children():
		if child is GPUParticles2D:
			# Acessa o material do nó de partícula
			var particle_material = child.process_material as ParticleProcessMaterial
			if particle_material:
				# Calcula o progresso da camada (0 = fundo, 1 = frente)
				var layer_progress = float(child.z_index + num_layers) / max(1, num_layers)
				# Aplica o efeito de paralaxe: camadas de fundo são menos afetadas pelo vento
				var parallax_effect = lerp(parallax_factor, 1.0, layer_progress)
				var wind_for_this_layer = _global_wind_vector * parallax_effect
				
				# Define a gravidade final combinando vento e subida
				particle_material.gravity = Vector3(wind_for_this_layer.x, upward_drift, 0)

# ===== SISTEMA DE VISIBILIDADE =====

# Aplica máscara de visibilidade diretamente nas partículas de neblina
func _apply_visibility_mask_to_fog():
	print("� Aplicando máscara de visibilidade nas partículas...")
	
	# Criar textura de máscara baseada nos pontos de visibilidade
	var mask_texture = _create_visibility_mask_texture()
	
	# Aplicar a máscara a todas as camadas de neblina
	for child in get_children():
		if child is GPUParticles2D:
			# Usar shader customizado para aplicar a máscara
			var shader_material = ShaderMaterial.new()
			shader_material.shader = _create_visibility_shader()
			shader_material.set_shader_parameter("visibility_mask", mask_texture)
			shader_material.set_shader_parameter("fog_opacity", 0.8)
			
			child.material = shader_material

# Cria uma textura de máscara baseada nos pontos de visibilidade
func _create_visibility_mask_texture() -> ImageTexture:
	var viewport_size = get_viewport().get_visible_rect().size
	var image = Image.create(int(viewport_size.x), int(viewport_size.y), false, Image.FORMAT_RGBA8)
	
	# Preencher com branco (neblina visível)
	image.fill(Color.WHITE)
	
	# Criar círculos pretos nos pontos de visibilidade (neblina invisível)
	_draw_visibility_circles_on_image(image)
	
	var texture = ImageTexture.create_from_image(image)
	return texture

# Desenha círculos nos pontos de visibilidade na imagem
func _draw_visibility_circles_on_image(image: Image):
	# Círculo para o jogador (maior raio)
	_draw_circle_on_image(image, _player_position, _player_visibility_radius)
	
	# Círculos para pontos aleatórios (raio aumentado)
	for point in _random_visibility_points:
		_draw_circle_on_image(image, point, 90.0)  # Aumentado de 60 para 90

	# Círculos para pontos dinâmicos (seguem objetos)
	for point_data in _dynamic_visibility_points.values():
		_draw_circle_on_image(image, point_data.position, point_data.radius)

# Desenha um círculo em uma posição específica na imagem
func _draw_circle_on_image(image: Image, center: Vector2, radius: float):
	var image_size = image.get_size()
	var start_x = max(0, int(center.x - radius))
	var end_x = min(image_size.x - 1, int(center.x + radius))
	var start_y = max(0, int(center.y - radius))
	var end_y = min(image_size.y - 1, int(center.y + radius))
	
	for x in range(start_x, end_x + 1):
		for y in range(start_y, end_y + 1):
			var dist = Vector2(x, y).distance_to(center)
			if dist <= radius:
				# Gradiente radial mais suave com múltiplas transições
				var alpha = dist / radius
				# Usar smoothstep duplo para bordas ainda mais suaves
				alpha = smoothstep(0.0, 0.6, alpha)
				alpha = smoothstep(0.2, 1.0, alpha)
				
				# Quanto mais próximo do centro, mais transparente a neblina
				var color = Color(alpha, alpha, alpha, 1.0)
				image.set_pixel(x, y, color)

# Cria o shader que aplica a máscara de visibilidade
func _create_visibility_shader() -> Shader:
	var shader = Shader.new()
	shader.code = """
shader_type canvas_item;

uniform sampler2D visibility_mask;
uniform float fog_opacity : hint_range(0.0, 1.0) = 0.8;

void fragment() {
	// Obter cor original da partícula
	vec4 particle_color = texture(TEXTURE, UV);
	
	// Obter valor da máscara na posição da tela
	vec2 screen_uv = SCREEN_UV;
	vec4 mask_value = texture(visibility_mask, screen_uv);
	
	// Aplicar máscara: onde a máscara é escura (pontos de visibilidade), 
	// a neblina fica transparente
	float visibility_factor = mask_value.r;
	
	// Combinar cor da partícula com a máscara
	COLOR = particle_color;
	COLOR.a *= visibility_factor * fog_opacity;
}
"""
	return shader

# Remove a camada de overlay de visibilidade (agora não há overlay)
func _clear_visibility_overlay():
	# Não há mais overlay para limpar, apenas resetar materiais das partículas
	for child in get_children():
		if child is GPUParticles2D:
			child.material = null  # Remove shader de visibilidade

# Funções antigas que não são mais necessárias (removidas para evitar duplicatas)

# Gera pontos aleatórios de visibilidade que se movem com o vento
func _generate_random_visibility_points():
	print("🎯 Gerando pontos de visibilidade...")
	_random_visibility_points.clear()
	var viewport_size = get_viewport().get_visible_rect().size

	# Gerar mais pontos para melhor visibilidade (5-8 pontos)
	var num_points = randi_range(5, 8)
	print("  Viewport: ", viewport_size)
	print("  Gerando ", num_points, " pontos...")
	
	for i in range(num_points):
		var point = Vector2(
			randf_range(0, viewport_size.x),
			randf_range(0, viewport_size.y)
		)
		_random_visibility_points.append(point)
		print("  Ponto ", i, ": ", point)
	
	print("✅ ", _random_visibility_points.size(), " pontos de visibilidade gerados!")

# Atualiza a posição do jogador para o sistema de visibilidade
func set_player_position(pos: Vector2):
	_player_position = pos

# Configura o raio de visibilidade ao redor do jogador
func set_player_visibility_radius(radius: float):
	_player_visibility_radius = radius

# Remove o sistema de visibilidade
func _clear_visibility_system():
	_random_visibility_points.clear()
	_dynamic_visibility_points.clear()  # Limpar pontos dinâmicos também
	_clear_visibility_overlay()

# Atualiza o sistema de visibilidade para neblina pesada
func _update_visibility_system(delta: float):
	if _current_fog_type != FogType.HEAVY or not _fog_active:
		return
	
	_visibility_update_timer += delta
	
	# Atualizar posições dos pontos de visibilidade com base no vento
	if _visibility_update_timer >= 0.05:  # Atualizar mais frequentemente (50ms)
		var update_delta = _visibility_update_timer  # Usar o tempo acumulado
		_visibility_update_timer = 0.0
		
		# Mover pontos aleatórios com o vento (mais influenciados pelo vento)
		for i in range(_random_visibility_points.size()):
			var wind_effect = _global_wind_vector * update_delta * 10.0  # Aumentado significativamente
			_random_visibility_points[i] += wind_effect

			# Manter pontos dentro da área visível
			var viewport_size = get_viewport().get_visible_rect().size
			_random_visibility_points[i].x = wrapf(_random_visibility_points[i].x, -100, viewport_size.x + 100)
			_random_visibility_points[i].y = wrapf(_random_visibility_points[i].y, -100, viewport_size.y + 100)

		# Atualizar pontos dinâmicos (que seguem objetos)
		_update_dynamic_visibility_points()
		
		# Ocasionalmente adicionar/remover pontos de visibilidade
		if randf() < 0.03:  # 3% de chance por frame (aumentado)
			if _random_visibility_points.size() < 25 and randf() > 0.4:  # Mais pontos permitidos
				# Adicionar novo ponto
				var viewport_size = get_viewport().get_visible_rect().size
				var new_point = Vector2(
					randf_range(0, viewport_size.x),
					randf_range(0, viewport_size.y)
				)
				_random_visibility_points.append(new_point)
			elif _random_visibility_points.size() > 5:
				_random_visibility_points.remove_at(randi() % _random_visibility_points.size())
		
		# Recriar e aplicar máscara de visibilidade
		_apply_visibility_mask_to_fog()
		
		# Debug do movimento do vento
		if _random_visibility_points.size() > 0:
			print("🌬️ Vento aplicado: ", _global_wind_vector, " | Efeito: ", _global_wind_vector * update_delta * 10.0)

# ===== FUNÇÕES DE CONTROLE DE VISIBILIDADE =====

# Atualiza pontos dinâmicos que seguem objetos
func _update_dynamic_visibility_points():
	var current_delta = get_process_delta_time()
	
	for point_id in _dynamic_visibility_points.keys():
		var point_data = _dynamic_visibility_points[point_id]
		
		# Verificar se o objeto ainda existe
		if not is_instance_valid(point_data.target_object):
			_dynamic_visibility_points.erase(point_id)
			continue
		
		# Atualizar posição baseada no objeto alvo
		if point_data.target_object.has_method("get_global_position"):
			point_data.position = point_data.target_object.get_global_position()
		elif point_data.target_object.has_method("get_position"):
			point_data.position = point_data.target_object.get_position()
		elif "global_position" in point_data.target_object:
			point_data.position = point_data.target_object.global_position
		elif "position" in point_data.target_object:
			point_data.position = point_data.target_object.position
		
		# Aplicar offset se especificado
		point_data.position += point_data.offset
		
		# Aplicar influência do vento se habilitada (corrigido)
		if point_data.affected_by_wind:
			var wind_drift = _global_wind_vector * current_delta * 5.0  # Aumentado para movimento mais visível
			point_data.position += wind_drift

# Adiciona um ponto de visibilidade que segue um objeto específico
func add_dynamic_visibility_point(target_object: Node, radius: float = 80.0, offset: Vector2 = Vector2.ZERO, affected_by_wind: bool = false) -> String:
	if _current_fog_type != FogType.HEAVY:
		print("❌ Neblina pesada não está ativa!")
		return ""
	
	# Gerar ID único para o ponto
	var point_id = "dynamic_" + str(Time.get_unix_time_from_system()) + "_" + str(randi())
	
	# Obter posição inicial do objeto
	var initial_position = Vector2.ZERO
	if target_object.has_method("get_global_position"):
		initial_position = target_object.get_global_position()
	elif target_object.has_method("get_position"):
		initial_position = target_object.get_position()
	elif "global_position" in target_object:
		initial_position = target_object.global_position
	elif "position" in target_object:
		initial_position = target_object.position
	
	# Criar dados do ponto dinâmico
	var point_data = {
		"target_object": target_object,
		"position": initial_position + offset,
		"radius": radius,
		"offset": offset,
		"affected_by_wind": affected_by_wind
	}
	
	_dynamic_visibility_points[point_id] = point_data
	
	# Atualizar máscara imediatamente
	_apply_visibility_mask_to_fog()
	
	print("🎯 Ponto dinâmico adicionado: ", point_id, " seguindo objeto: ", target_object.name)
	return point_id

# Remove um ponto de visibilidade dinâmico específico
func remove_dynamic_visibility_point(point_id: String):
	if _dynamic_visibility_points.has(point_id):
		_dynamic_visibility_points.erase(point_id)
		_apply_visibility_mask_to_fog()
		print("🗑️ Ponto dinâmico removido: ", point_id)
	else:
		print("❌ Ponto dinâmico não encontrado: ", point_id)

# Remove todos os pontos dinâmicos de um objeto específico
func remove_all_dynamic_points_for_object(target_object: Node):
	var points_to_remove = []
	for point_id in _dynamic_visibility_points.keys():
		var point_data = _dynamic_visibility_points[point_id]
		if point_data.target_object == target_object:
			points_to_remove.append(point_id)
	
	for point_id in points_to_remove:
		_dynamic_visibility_points.erase(point_id)
	
	if points_to_remove.size() > 0:
		_apply_visibility_mask_to_fog()
		print("🗑️ Removidos ", points_to_remove.size(), " pontos dinâmicos do objeto: ", target_object.name)

# Atualiza as propriedades de um ponto dinâmico existente
func update_dynamic_visibility_point(point_id: String, radius: float = -1, offset: Vector2 = Vector2.INF, affected_by_wind: bool = false):
	if not _dynamic_visibility_points.has(point_id):
		print("❌ Ponto dinâmico não encontrado: ", point_id)
		return
	
	var point_data = _dynamic_visibility_points[point_id]
	
	if radius > 0:
		point_data.radius = radius
	
	if offset != Vector2.INF:
		point_data.offset = offset
	
	point_data.affected_by_wind = affected_by_wind
	
	_apply_visibility_mask_to_fog()
	print("🔧 Ponto dinâmico atualizado: ", point_id)

# Lista todos os pontos dinâmicos ativos
func list_dynamic_visibility_points():
	print("📋 Pontos dinâmicos ativos:")
	for point_id in _dynamic_visibility_points.keys():
		var point_data = _dynamic_visibility_points[point_id]
		print("  ", point_id, ":")
		print("    Objeto: ", point_data.target_object.name)
		print("    Posição: ", point_data.position)
		print("    Raio: ", point_data.radius)
		print("    Offset: ", point_data.offset)
		print("    Afetado pelo vento: ", point_data.affected_by_wind)

# Função para configurar múltiplos pontos de visibilidade personalizados
func set_custom_visibility_points(points: Array[Vector2]):
	if _current_fog_type == FogType.HEAVY:
		_random_visibility_points = points.duplicate()
		_apply_visibility_mask_to_fog()

# Adiciona pontos de visibilidade completamente fixos (não afetados pelo vento)
func add_fixed_visibility_points(points: Array[Vector2], radius: float = 90.0):
	if _current_fog_type != FogType.HEAVY:
		print("❌ Neblina pesada não está ativa!")
		return
	
	print("📍 Adicionando ", points.size(), " pontos fixos de visibilidade...")
	
	for i in range(points.size()):
		var point_pos = points[i]
		
		# Criar um objeto invisível para cada ponto fixo
		var fixed_marker = Node2D.new()
		fixed_marker.name = "FixedVisibilityPoint_" + str(i)
		fixed_marker.position = point_pos
		add_child(fixed_marker)
		
		# Adicionar como ponto dinâmico que NÃO é afetado pelo vento
		var point_id = add_dynamic_visibility_point(fixed_marker, radius, Vector2.ZERO, false)
		print("  Ponto fixo ", i, " criado em: ", point_pos, " (ID: ", point_id, ")")
	
	print("✅ Pontos fixos adicionados com sucesso!")

# Remove todos os pontos fixos de visibilidade
func clear_fixed_visibility_points():
	var fixed_points_to_remove = []
	
	# Encontrar todos os pontos fixos
	for point_id in _dynamic_visibility_points.keys():
		var point_data = _dynamic_visibility_points[point_id]
		if point_data.target_object.name.begins_with("FixedVisibilityPoint_"):
			fixed_points_to_remove.append(point_id)
	
	# Remover pontos fixos
	for point_id in fixed_points_to_remove:
		var point_data = _dynamic_visibility_points[point_id]
		point_data.target_object.queue_free()  # Remove o marcador
		_dynamic_visibility_points.erase(point_id)
	
	if fixed_points_to_remove.size() > 0:
		_apply_visibility_mask_to_fog()
		print("🗑️ Removidos ", fixed_points_to_remove.size(), " pontos fixos de visibilidade")

# Lista todos os pontos fixos ativos
func list_fixed_visibility_points():
	print("📋 Pontos fixos de visibilidade:")
	var fixed_count = 0
	
	for point_id in _dynamic_visibility_points.keys():
		var point_data = _dynamic_visibility_points[point_id]
		if point_data.target_object.name.begins_with("FixedVisibilityPoint_"):
			fixed_count += 1
			print("  ", point_data.target_object.name, " -> ", point_data.position, " (raio: ", point_data.radius, ")")
	
	print("  Total: ", fixed_count, " pontos fixos")

# Função para adicionar um ponto de visibilidade temporário
func add_temporary_visibility_point(pos: Vector2, duration: float = 5.0):
	if _current_fog_type != FogType.HEAVY:
		return
	
	_random_visibility_points.append(pos)
	_apply_visibility_mask_to_fog()
	
	# Criar timer para remover o ponto
	var timer = Timer.new()
	timer.wait_time = duration
	timer.one_shot = true
	timer.connect("timeout", func(): 
		var index = _random_visibility_points.find(pos)
		if index >= 0:
			_random_visibility_points.remove_at(index)
			_apply_visibility_mask_to_fog()
		timer.queue_free()
	)
	add_child(timer)
	timer.start()

# Função de teste para verificar se os pontos estão funcionando
func test_visibility_points():
	if _current_fog_type != FogType.HEAVY:
		print("❌ Neblina pesada não está ativa!")
		return
	
	print("🧪 Teste de pontos de visibilidade:")
	print("  Pontos ativos: ", _random_visibility_points.size())
	print("  Posição do jogador: ", _player_position)
	
	# Limpar pontos existentes
	_random_visibility_points.clear()
	
	# Adicionar alguns pontos de teste bem visíveis
	var viewport_size = get_viewport().get_visible_rect().size

	# Atualizar overlay imediatamente
	_apply_visibility_mask_to_fog()
	print("✅ Pontos de teste adicionados e overlay atualizado!")

# Função para criar pontos de visibilidade em posições específicas
func create_visibility_point_at(world_pos: Vector2):
	if _current_fog_type != FogType.HEAVY:
		print("❌ Neblina pesada não está ativa!")
		return
	
	_random_visibility_points.append(world_pos)
	_apply_visibility_mask_to_fog()
	print("📍 Ponto de visibilidade criado em: ", world_pos)

# ===== FUNÇÕES DE DEBUG =====

# Função de debug para verificar valores das variáveis
func debug_fog_settings():
	print("🔍 Debug - Configurações da Neblina:")
	print("  Tipo: ", "LEVE" if _current_fog_type == FogType.LIGHT else "PESADA")
	print("  Ativa: ", _fog_active)
	print("  Cor: ", fog_color)
	print("  Camadas: ", num_layers)
	print("  Densidade: ", base_density)
	print("  Força do Vento: ", wind_strength)
	print("  Vetor do Vento Atual: ", _global_wind_vector)
	print("  Área: ", fog_area)
	print("  Filhos GPUParticles2D: ", get_children().filter(func(child): return child is GPUParticles2D).size())
	if _current_fog_type == FogType.HEAVY:
		print("  Pontos de Visibilidade: ", _random_visibility_points.size())
		print("  Pontos Dinâmicos: ", _dynamic_visibility_points.size())
		print("  Posição do Jogador: ", _player_position)
		print("  Raio de Visibilidade: ", _player_visibility_radius)
		if _random_visibility_points.size() > 0:
			print("  Primeiro ponto de visibilidade: ", _random_visibility_points[0])

# Função específica para debugar movimento dos pontos
func debug_visibility_movement():
	if _current_fog_type != FogType.HEAVY:
		print("❌ Neblina pesada não está ativa!")
		return
	
	print("🌬️ Debug - Movimento dos Pontos de Visibilidade:")
	print("  Vetor do Vento: ", _global_wind_vector)
	print("  Força do Vento: ", wind_strength)
	print("  Pontos Aleatórios: ", _random_visibility_points.size())
	
	for i in range(min(3, _random_visibility_points.size())):
		print("    Ponto ", i, ": ", _random_visibility_points[i])
	
	print("  Pontos Dinâmicos: ", _dynamic_visibility_points.size())
	for point_id in _dynamic_visibility_points.keys():
		var point_data = _dynamic_visibility_points[point_id]
		print("    ", point_id, " -> ", point_data.position, " (afetado pelo vento: ", point_data.affected_by_wind, ")")

# Força a atualização das configurações de neblina (para debug)
func force_update_fog_settings():
	if not _fog_active:
		return
		
	print("🔧 Forçando atualização das configurações...")
	
	# Atualizar todas as camadas de partículas existentes
	for child in get_children():
		if child is GPUParticles2D:
			var particle_material = child.process_material as ParticleProcessMaterial
			if particle_material:
				# Atualizar cor
				var progress = float(child.z_index + num_layers) / max(1, num_layers)
				var base_alpha = lerp(0.3, 0.7, progress)
				particle_material.color = Color(fog_color.r, fog_color.g, fog_color.b, base_alpha)
				
				# Atualizar densidade
				child.amount = base_density * lerp(0.8, 1.4, progress)
				
				print("  Camada atualizada: z_index=", child.z_index, " color=", particle_material.color, " amount=", child.amount)

# ===== FUNÇÕES ESTÁTICAS PARA INTEGRAÇÃO =====

# Função estática para configurar neblina rapidamente
static func setup_atmospheric_fog(parent: Node, fog_type: FogType, player_pos: Vector2 = Vector2.ZERO):
	var fog_system = parent.get_node_or_null("RetroFogSystem")
	if not fog_system:
		fog_system = RetroFogSystem.new()
		fog_system.name = "RetroFogSystem"
		parent.add_child(fog_system)
	
	if fog_type == FogType.LIGHT:
		fog_system.create_light_atmospheric_fog()
	else:
		fog_system.set_player_position(player_pos)
		fog_system.create_heavy_atmospheric_fog()
	
	return fog_system

# ===== EXEMPLOS DE USO =====

# Exemplo: Como adicionar um ponto de visibilidade que segue um personagem
# fog_system.add_dynamic_visibility_point(player_node, 120.0, Vector2(0, -10), true)
#
# Exemplo: Como adicionar múltiplos pontos para uma equipe
# for character in team_members:
#     fog_system.add_dynamic_visibility_point(character, 80.0, Vector2.ZERO, false)
#
# Exemplo: Como criar um efeito de lanterna que segue o mouse
# var lantern_point = fog_system.add_dynamic_visibility_point(mouse_follower, 150.0, Vector2.ZERO, true)
#
# Exemplo: Como configurar um NPC com visibilidade que diminui com o tempo
# var npc_point = fog_system.add_dynamic_visibility_point(npc, 60.0)
# # Depois use um Tween para diminuir o raio gradualmente
# var tween = create_tween()
# tween.tween_method(func(radius): fog_system.update_dynamic_visibility_point(npc_point, radius), 60.0, 20.0, 5.0)
#
# Exemplo: Como adicionar pontos fixos de visibilidade (não se movem)
# var pontos_fixos = [
#     Vector2(200, 150),  # Tocha na entrada
#     Vector2(500, 300),  # Fogueira no centro
#     Vector2(800, 450)   # Lanterna na saída
# ]
# fog_system.add_fixed_visibility_points(pontos_fixos, 100.0)
#
# Exemplo: Como criar pontos de visibilidade temporários
# fog_system.add_temporary_visibility_point(Vector2(400, 250), 15.0)  # Dura 15 segundos
#
# Exemplo: Como definir pontos aleatórios customizados (substituem os automáticos)
# var pontos_personalizados = [Vector2(100, 100), Vector2(300, 200), Vector2(500, 150)]
# fog_system.set_custom_visibility_points(pontos_personalizados)
