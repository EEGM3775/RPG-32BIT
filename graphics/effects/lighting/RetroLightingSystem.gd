# ===== SISTEMA DE ILUMINAÇÃO RETRO 16/32 BITS =====
# Simula limitações de iluminação dos jogos clássicos
# Paleta limitada, sombras simples, efeitos de torch/lanterna

extends Node2D
class_name RetroLightingSystem

# ===== CONSTANTES E CONFIGURAÇÕES =====
const MAX_LIGHTS = 16  # Limitação típica dos anos 90
const LIGHT_PALETTE_SIZE = 8  # Apenas 8 tons de luz

# Paleta de cores de luz estilo 16-bit
const LIGHT_PALETTE = [
	Color(0.0, 0.0, 0.0, 1.0),     # Preto total
	Color(0.2, 0.1, 0.0, 1.0),     # Marrom escuro
	Color(0.4, 0.2, 0.0, 1.0),     # Marrom
	Color(0.6, 0.4, 0.1, 1.0),     # Laranja escuro
	Color(0.8, 0.6, 0.2, 1.0),     # Laranja
	Color(1.0, 0.8, 0.4, 1.0),     # Amarelo alaranjado
	Color(1.0, 0.9, 0.6, 1.0),     # Amarelo claro
	Color(1.0, 1.0, 0.8, 1.0)      # Branco quente
]

# Tipos de luz
enum LightType {
	TORCH,        # Luz de tocha (tremulante)
	LANTERN,      # Lanterna (estável)
	CANDLE,       # Vela (pequena, tremulante)
	FIRE,         # Fogo (intensa, tremulante)
	CRYSTAL,      # Cristal mágico (pulsante)
	MOONLIGHT,    # Luz da lua (fraca, azulada)
	LIGHTNING,    # Raio (flash rápido)
	MAGIC_ORB     # Orbe mágico (colorida)
}

# Estrutura de uma luz
class RetroLight:
	var position: Vector2
	var light_type: LightType
	var intensity: float = 1.0
	var radius: float = 100.0
	var color_index: int = 7  # Índice na paleta
	var flicker_enabled: bool = true
	var flicker_speed: float = 5.0
	var flicker_amount: float = 0.2
	var enabled: bool = true
	var time_offset: float = 0.0
	
	func _init(pos: Vector2, type: LightType):
		position = pos
		light_type = type
		time_offset = randf() * TAU
		_configure_light_type()
	
	func _configure_light_type():
		match light_type:
			LightType.TORCH:
				radius = 120.0
				intensity = 0.8
				color_index = 6  # Amarelo quente
				flicker_enabled = true
				flicker_speed = 8.0
				flicker_amount = 0.3
			
			LightType.LANTERN:
				radius = 150.0
				intensity = 1.0
				color_index = 7  # Branco quente
				flicker_enabled = false
			
			LightType.CANDLE:
				radius = 60.0
				intensity = 0.4
				color_index = 5  # Amarelo alaranjado
				flicker_enabled = true
				flicker_speed = 12.0
				flicker_amount = 0.5
			
			LightType.FIRE:
				radius = 200.0
				intensity = 1.2
				color_index = 4  # Laranja
				flicker_enabled = true
				flicker_speed = 15.0
				flicker_amount = 0.4
			
			LightType.CRYSTAL:
				radius = 100.0
				intensity = 0.6
				color_index = 3  # Laranja escuro (pode ser customizado)
				flicker_enabled = true
				flicker_speed = 3.0
				flicker_amount = 0.6
			
			LightType.MOONLIGHT:
				radius = 300.0
				intensity = 0.3
				color_index = 2  # Marrom (representando azul escuro)
				flicker_enabled = false
			
			LightType.LIGHTNING:
				radius = 500.0
				intensity = 2.0
				color_index = 7  # Branco intenso
				flicker_enabled = false
			
			LightType.MAGIC_ORB:
				radius = 80.0
				intensity = 0.7
				color_index = 6  # Amarelo mágico
				flicker_enabled = true
				flicker_speed = 2.0
				flicker_amount = 0.3

# ===== SISTEMA PRINCIPAL =====
var active_lights: Array[RetroLight] = []
var light_map_texture: ImageTexture
var light_map_image: Image
var ambient_light_level: float = 0.1
var enable_palette_limiting: bool = true

# Configurações de performance
var update_frequency: float = 60.0  # FPS da iluminação
var light_resolution: Vector2 = Vector2(320, 240)  # Resolução da luz (baixa para efeito retro)

func _ready():
	# Criar textura de light map
	light_map_image = Image.create(int(light_resolution.x), int(light_resolution.y), false, Image.FORMAT_RGBA8)
	light_map_texture = ImageTexture.new()
	
	# Timer para atualização da iluminação
	var timer = Timer.new()
	timer.wait_time = 1.0 / update_frequency
	timer.autostart = true
	timer.timeout.connect(_update_lighting)
	add_child(timer)
	
	print("🔥 Sistema de Iluminação Retro inicializado!")

# ===== FUNÇÕES PRINCIPAIS =====

# Adicionar nova luz
func add_light(pos: Vector2, type: LightType) -> RetroLight:
	if active_lights.size() >= MAX_LIGHTS:
		print("⚠️ Limite máximo de luzes atingido (%d)" % MAX_LIGHTS)
		return null
	
	var new_light = RetroLight.new(pos, type)
	active_lights.append(new_light)
	
	print("💡 Luz adicionada: %s em %s" % [LightType.keys()[type], pos])
	return new_light

# Remover luz
func remove_light(light: RetroLight):
	active_lights.erase(light)

# Atualizar todas as luzes
func _update_lighting():
	if light_map_image == null:
		return
	
	# Limpar light map
	light_map_image.fill(Color(ambient_light_level, ambient_light_level, ambient_light_level, 1.0))
	
	# Processar cada luz ativa
	for light in active_lights:
		if light.enabled:
			_render_light(light)
	
	# Atualizar textura
	light_map_texture.set_image(light_map_image)

# Renderizar uma luz específica
func _render_light(light: RetroLight):
	var current_intensity = light.intensity
	
	# Aplicar flicker se habilitado
	if light.flicker_enabled:
		var time = Time.get_ticks_msec() * 0.001  # Converter para segundos
		var flicker = sin(time * light.flicker_speed + light.time_offset)
		current_intensity *= (1.0 + flicker * light.flicker_amount)
		current_intensity = clamp(current_intensity, 0.0, 2.0)
	
	# Converter posição do mundo para coordenadas da light map
	var light_pos = world_to_lightmap_pos(light.position)
	var light_radius = light.radius * (light_resolution.x / 1024.0)  # Escalar raio
	
	# Renderizar círculo de luz
	_render_light_circle(light_pos, light_radius, current_intensity, light.color_index)

# Converter posição do mundo para light map
func world_to_lightmap_pos(world_pos: Vector2) -> Vector2:
	# Assumindo que o mundo é 1024x768 e light map é menor
	var scale_factor = light_resolution / Vector2(1024, 768)
	return world_pos * scale_factor

# Renderizar círculo de luz na light map
func _render_light_circle(center: Vector2, radius: float, intensity: float, color_index: int):
	var light_color = LIGHT_PALETTE[color_index] * intensity
	
	var min_x = max(0, int(center.x - radius))
	var max_x = min(int(light_resolution.x), int(center.x + radius))
	var min_y = max(0, int(center.y - radius))
	var max_y = min(int(light_resolution.y), int(center.y + radius))
	
	for x in range(min_x, max_x):
		for y in range(min_y, max_y):
			var distance = Vector2(x, y).distance_to(center)
			if distance <= radius:
				# Calcular falloff da luz
				var falloff = 1.0 - (distance / radius)
				falloff = smoothstep(0.0, 1.0, falloff)
				
				# Obter cor atual do pixel
				var current_color = light_map_image.get_pixel(x, y)
				
				# Aplicar luz aditiva
				var final_color = current_color + (light_color * falloff)
				
				# Limitar à paleta se habilitado
				if enable_palette_limiting:
					final_color = _snap_to_palette(final_color)
				
				light_map_image.set_pixel(x, y, final_color)

# Ajustar cor à paleta limitada
func _snap_to_palette(color: Color) -> Color:
	var best_color = LIGHT_PALETTE[0]
	var best_distance = 999.0
	
	for palette_color in LIGHT_PALETTE:
		var distance = _color_distance(color, palette_color)
		if distance < best_distance:
			best_distance = distance
			best_color = palette_color
	
	return best_color

# Calcular distância entre duas cores
func _color_distance(color1: Color, color2: Color) -> float:
	var dr = color1.r - color2.r
	var dg = color1.g - color2.g
	var db = color1.b - color2.b
	return sqrt(dr * dr + dg * dg + db * db)

# ===== EFEITOS ESPECIAIS =====

# Efeito de raio realístico
func create_lightning_flash(pos: Vector2, duration: float = 0.2):
	print("⚡ Criando raio realístico no sistema de iluminação: %s" % pos)
	
	# Criar luz de raio
	var lightning = add_light(pos, LightType.LIGHTNING)
	if lightning:
		lightning.intensity = 3.0
	
	# Criar efeito visual do raio
	_create_lightning_visual_effect(pos, duration)
	
	# Remover luz após duração
	var timer = Timer.new()
	timer.wait_time = duration
	timer.one_shot = true
	timer.timeout.connect(func(): 
		if lightning in active_lights:
			remove_light(lightning)
		timer.queue_free()
	)
	add_child(timer)
	timer.start()

# Criar efeito visual de raio integrado ao sistema
func _create_lightning_visual_effect(pos: Vector2, duration: float):
	# Criar container para o raio
	var lightning_container = Node2D.new()
	lightning_container.name = "SystemLightning"
	lightning_container.position = pos
	add_child(lightning_container)
	
	# Criar múltiplos raios com diferentes intensidades
	for i in range(3):
		var lightning_sprite = Sprite2D.new()
		lightning_sprite.name = "LightningBolt" + str(i)
		lightning_sprite.texture = _create_system_lightning_texture()
		lightning_sprite.position = Vector2((randf() - 0.5) * 40, (randf() - 0.5) * 60)
		lightning_sprite.rotation = (randf() - 0.5) * 0.6
		lightning_sprite.scale = Vector2(1.0 + i * 0.3, 1.0 + i * 0.2)
		
		# Cores progressivas para cada raio
		match i:
			0:  # Raio principal - branco intenso
				lightning_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
			1:  # Raio secundário - azul elétrico
				lightning_sprite.modulate = Color(0.5, 0.8, 1.0, 0.8)
			2:  # Raio terciário - roxo elétrico
				lightning_sprite.modulate = Color(0.8, 0.5, 1.0, 0.6)
		
		lightning_container.add_child(lightning_sprite)
	
	# Criar glow elétrico ao redor
	var glow_sprite = Sprite2D.new()
	glow_sprite.name = "LightningGlow"
	glow_sprite.texture = _create_system_lightning_glow()
	glow_sprite.modulate = Color(0.8, 0.9, 1.0, 0.4)
	glow_sprite.scale = Vector2(1.5, 1.5)
	lightning_container.add_child(glow_sprite)
	
	# Animação realística de raio
	_animate_lightning_effect(lightning_container, duration)

# Criar textura de raio procedural para o sistema
func _create_system_lightning_texture() -> ImageTexture:
	var image = Image.create(64, 128, false, Image.FORMAT_RGBA8)
	
	# Gerar padrão de raio em zigue-zague
	var lightning_points = []
	var start_x = 32
	var current_x = start_x
	
	# Criar pontos do raio com variação natural
	for y in range(0, 128, 8):
		var offset = (randf() - 0.5) * 30
		current_x = clamp(start_x + offset, 5, 59)
		lightning_points.append(Vector2(current_x, y))
	
	# Desenhar linhas principais do raio
	for i in range(lightning_points.size() - 1):
		var point_a = lightning_points[i]
		var point_b = lightning_points[i + 1]
		_draw_system_lightning_line(image, point_a, point_b, 3)  # Linha principal
		_draw_system_lightning_line(image, point_a, point_b, 1)  # Núcleo brilhante
	
	# Adicionar ramificações secundárias
	for i in range(3):
		var main_point = lightning_points[int(randf() * (lightning_points.size() - 5)) + 2]
		var branch_end = main_point + Vector2((randf() - 0.5) * 40, randf() * 30 + 10)
		branch_end.x = clamp(branch_end.x, 0, 63)
		branch_end.y = clamp(branch_end.y, 0, 127)
		_draw_system_lightning_line(image, main_point, branch_end, 2)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

# Desenhar linha de raio com gradiente elétrico
func _draw_system_lightning_line(image: Image, start: Vector2, end: Vector2, thickness: int):
	var distance = start.distance_to(end)
	var direction = (end - start).normalized()
	
	for i in range(int(distance)):
		var pos = start + direction * i
		
		# Desenhar pixels com gradiente
		for dx in range(-thickness, thickness + 1):
			for dy in range(-thickness, thickness + 1):
				var pixel_pos = Vector2(pos.x + dx, pos.y + dy)
				if pixel_pos.x >= 0 and pixel_pos.x < 64 and pixel_pos.y >= 0 and pixel_pos.y < 128:
					var dist_from_center = sqrt(dx * dx + dy * dy)
					var intensity = max(0, 1.0 - dist_from_center / thickness)
					
					if thickness == 1:  # Núcleo - branco puro
						image.set_pixel(pixel_pos.x, pixel_pos.y, Color(1, 1, 1, intensity))
					else:  # Bordas - azul elétrico
						image.set_pixel(pixel_pos.x, pixel_pos.y, Color(0.6, 0.8, 1.0, intensity * 0.8))

# Criar textura de brilho elétrico
func _create_system_lightning_glow() -> ImageTexture:
	var image = Image.create(128, 128, false, Image.FORMAT_RGBA8)
	var center = Vector2(64, 64)
	
	for x in range(128):
		for y in range(128):
			var distance = Vector2(x, y).distance_to(center)
			var intensity = max(0, 1.0 - (distance / 64.0))
			intensity = pow(intensity, 0.5)  # Curva suave
			
			# Cor azul elétrica para o glow
			var color = Color(0.4, 0.7, 1.0, intensity * 0.3)
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

# Animar efeito de raio com múltiplas fases
func _animate_lightning_effect(container: Node2D, duration: float):
	var tween = create_tween()
	
	# Fase 1: Flash inicial intenso
	tween.tween_property(container, "modulate:a", 1.0, 0.05)
	tween.tween_property(container, "scale", Vector2(1.2, 1.2), 0.05)
	
	# Fase 2: Redução rápida
	tween.tween_property(container, "modulate:a", 0.3, 0.1)
	tween.tween_property(container, "scale", Vector2(0.8, 0.8), 0.1)
	
	# Fase 3: Segundo flash menor
	tween.tween_property(container, "modulate:a", 0.8, 0.05)
	tween.tween_property(container, "scale", Vector2(1.0, 1.0), 0.05)
	
	# Fase 4: Desaparecimento gradual
	tween.tween_property(container, "modulate:a", 0.0, duration - 0.25)
	tween.tween_callback(container.queue_free)

# Efeito de fogo piscante
func create_fire_effect(pos: Vector2, size: float = 1.0):
	var fire = add_light(pos, LightType.FIRE)
	if fire:
		fire.radius *= size
		fire.flicker_speed = 10.0 + randf() * 10.0
		fire.flicker_amount = 0.6
	return fire

# Tocha de parede aprimorada
func create_wall_torch(pos: Vector2) -> RetroLight:
	print("🔥 Criando tocha de parede aprimorada: %s" % pos)
	
	var torch = add_light(pos, LightType.TORCH)
	if torch:
		# Configurar para tocha de parede
		torch.flicker_speed = 6.0 + randf() * 4.0
		torch.flicker_amount = 0.25
	
	# Criar efeito visual da tocha
	_create_torch_visual_effect(pos)
	
	return torch

# Criar efeito visual de tocha integrado
func _create_torch_visual_effect(pos: Vector2):
	# Criar container para a tocha
	var torch_container = Node2D.new()
	torch_container.name = "SystemTorch"
	torch_container.position = pos
	add_child(torch_container)
	
	# Sprite da tocha (base)
	var torch_sprite = Sprite2D.new()
	torch_sprite.name = "TorchBase"
	torch_sprite.texture = _create_torch_base_texture()
	torch_sprite.scale = Vector2(0.3, 0.5)
	torch_sprite.modulate = Color(0.8, 0.4, 0.2)  # Marrom da madeira
	torch_container.add_child(torch_sprite)
	
	# Chama da tocha
	var flame_sprite = Sprite2D.new()
	flame_sprite.name = "TorchFlame"
	flame_sprite.texture = _create_flame_texture()
	flame_sprite.position = Vector2(0, -20)  # Acima da base
	flame_sprite.scale = Vector2(0.4, 0.6)
	flame_sprite.modulate = Color(1.0, 0.7, 0.2, 0.8)  # Laranja da chama
	torch_container.add_child(flame_sprite)
	
	# Luz ambiente da tocha
	var torch_light = Sprite2D.new()
	torch_light.name = "TorchGlow"
	torch_light.texture = _create_torch_glow_texture()
	torch_light.modulate = Color(1.0, 0.8, 0.4, 0.5)  # Amarelo quente
	torch_light.scale = Vector2(1.2, 1.2)
	torch_container.add_child(torch_light)
	
	# Animação da chama tremulando
	_animate_torch_flame(flame_sprite, torch_light)

# Criar textura da base da tocha
func _create_torch_base_texture() -> ImageTexture:
	var image = Image.create(32, 64, false, Image.FORMAT_RGBA8)
	var brown_color = Color(0.4, 0.2, 0.1)
	var dark_brown = Color(0.2, 0.1, 0.05)
	
	# Desenhar haste da tocha
	for x in range(12, 20):
		for y in range(10, 64):
			# Adicionar textura de madeira
			var noise_factor = sin(y * 0.3) * 0.1
			var color = brown_color.lightened(noise_factor)
			if x == 12 or x == 19:  # Bordas mais escuras
				color = dark_brown
			image.set_pixel(x, y, color)
	
	# Desenhar suporte metálico
	for x in range(8, 24):
		for y in range(8, 15):
			var metal_color = Color(0.6, 0.6, 0.5)
			if x < 10 or x > 21 or y < 10 or y > 12:
				metal_color = metal_color.darkened(0.3)
			image.set_pixel(x, y, metal_color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

# Criar textura da chama
func _create_flame_texture() -> ImageTexture:
	var image = Image.create(24, 32, false, Image.FORMAT_RGBA8)
	var center_x = 12
	
	# Desenhar formato de chama
	for y in range(32):
		var width_factor = 1.0 - (float(y) / 32.0)  # Mais largo na base
		var width = int(8 * width_factor) + 2
		
		for x in range(center_x - width, center_x + width):
			if x >= 0 and x < 24:
				var distance_from_center = abs(x - center_x)
				var intensity = 1.0 - (float(distance_from_center) / width)
				
				# Cor da chama: vermelho na base, amarelo no topo
				var flame_color: Color
				if y < 16:  # Base vermelha
					flame_color = Color(1.0, 0.3, 0.1, intensity)
				else:  # Topo amarelo
					flame_color = Color(1.0, 0.8, 0.2, intensity)
				
				image.set_pixel(x, 31 - y, flame_color)  # Inverter Y
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

# Criar textura do brilho da tocha
func _create_torch_glow_texture() -> ImageTexture:
	var image = Image.create(80, 80, false, Image.FORMAT_RGBA8)
	var center = Vector2(40, 40)
	
	for x in range(80):
		for y in range(80):
			var distance = Vector2(x, y).distance_to(center)
			var intensity = max(0, 1.0 - (distance / 40.0))
			intensity = pow(intensity, 0.7)  # Curva suave
			
			# Cor quente da tocha
			var color = Color(1.0, 0.7, 0.3, intensity * 0.4)
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

# Animar chama da tocha
func _animate_torch_flame(flame: Sprite2D, glow: Sprite2D):
	var tween = create_tween()
	tween.set_loops()
	
	# Animação da chama
	tween.parallel().tween_property(flame, "scale:x", 0.35, 0.3)
	tween.parallel().tween_property(flame, "scale:y", 0.65, 0.3)
	tween.parallel().tween_property(flame, "modulate:a", 0.7, 0.3)
	
	tween.parallel().tween_property(flame, "scale:x", 0.45, 0.4)
	tween.parallel().tween_property(flame, "scale:y", 0.55, 0.4)
	tween.parallel().tween_property(flame, "modulate:a", 0.9, 0.4)
	
	# Animação do brilho
	tween.parallel().tween_property(glow, "modulate:a", 0.3, 0.5)
	tween.parallel().tween_property(glow, "scale", Vector2(1.0, 1.0), 0.5)
	
	tween.parallel().tween_property(glow, "modulate:a", 0.6, 0.6)
	tween.parallel().tween_property(glow, "scale", Vector2(1.3, 1.3), 0.6)

# Lanterna do jogador
func create_player_lantern(player_node: Node2D) -> RetroLight:
	var lantern = add_light(player_node.global_position, LightType.LANTERN)
	if lantern:
		# Conectar para seguir o jogador
		if player_node.has_signal("position_changed"):
			player_node.position_changed.connect(_update_player_lantern.bind(lantern))
	return lantern

func _update_player_lantern(lantern: RetroLight, new_pos: Vector2):
	lantern.position = new_pos

# ===== SISTEMA DE SOMBRAS SIMPLES =====

# Criar sombra simples de objeto
func create_object_shadow(object_pos: Vector2, object_size: Vector2, light_pos: Vector2) -> void:
	# Calcular direção da sombra
	var shadow_direction = (object_pos - light_pos).normalized()
	var shadow_length = 50.0  # Comprimento fixo para simplicidade
	
	# Criar "sombra" como área mais escura
	var shadow_end = object_pos + shadow_direction * shadow_length
	_render_shadow_line(object_pos, shadow_end, object_size.x)

func _render_shadow_line(start: Vector2, end: Vector2, width: float):
	# Renderizar linha de sombra na light map
	var steps = int(start.distance_to(end))
	var step_vector = (end - start) / steps
	
	for i in range(steps):
		var pos = start + step_vector * i
		var lightmap_pos = world_to_lightmap_pos(pos)
		
		# Escurecer área
		_darken_area(lightmap_pos, width / 2.0, 0.3)

func _darken_area(center: Vector2, radius: float, darkness: float):
	var min_x = max(0, int(center.x - radius))
	var max_x = min(int(light_resolution.x), int(center.x + radius))
	var min_y = max(0, int(center.y - radius))
	var max_y = min(int(light_resolution.y), int(center.y + radius))
	
	for x in range(min_x, max_x):
		for y in range(min_y, max_y):
			var distance = Vector2(x, y).distance_to(center)
			if distance <= radius:
				var current_color = light_map_image.get_pixel(x, y)
				var darkened = current_color * (1.0 - darkness)
				light_map_image.set_pixel(x, y, darkened)

# ===== FUNÇÕES UTILITÁRIAS =====

# Limpar todos os efeitos visuais do sistema
func clear_all_visual_effects():
	print("🧹 Limpando efeitos visuais do sistema de iluminação...")
	var effects_to_remove = []
	
	# Encontrar todos os efeitos visuais
	for child in get_children():
		if child.name in ["SystemLightning", "SystemTorch", "SystemLantern"]:
			effects_to_remove.append(child)
	
	# Remover efeitos
	for effect in effects_to_remove:
		effect.queue_free()
	
	# Limpar também as luzes ativas
	active_lights.clear()
	
	print("✅ %d efeitos visuais removidos" % effects_to_remove.size())

# Obter textura de light map para aplicar em shaders
func get_light_map_texture() -> Texture2D:
	return light_map_texture

# Configurar nível de luz ambiente
func set_ambient_light(level: float):
	ambient_light_level = clamp(level, 0.0, 1.0)

# Listar todas as luzes ativas
func list_active_lights():
	print("💡 Luzes ativas (%d/%d):" % [active_lights.size(), MAX_LIGHTS])
	for i in range(active_lights.size()):
		var light = active_lights[i]
		print("  %d. %s em %s (intensidade: %.2f)" % [
			i + 1,
			LightType.keys()[light.light_type],
			light.position,
			light.intensity
		])

# ===== PRESETS DE AMBIENTES =====

# Configurar iluminação para caverna
func setup_cave_lighting():
	set_ambient_light(0.05)  # Muito escuro
	print("🕳️ Iluminação de caverna configurada")

# Configurar iluminação para cidade
func setup_city_lighting():
	set_ambient_light(0.3)  # Luz moderada
	print("🏙️ Iluminação de cidade configurada")

# Configurar iluminação para floresta
func setup_forest_lighting():
	set_ambient_light(0.2)  # Luz filtrada
	print("🌲 Iluminação de floresta configurada")

# Configurar iluminação para masmorra
func setup_dungeon_lighting():
	set_ambient_light(0.02)  # Quase preto
	print("🏰 Iluminação de masmorra configurada")
