# ===== SISTEMA DE SOMBRAS RETRO 16/32 BITS =====
# Sombras simples e eficientes estilo anos 90/2000
# Paleta limitada, formas geométricas básicas, performance otimizada

extends Node2D
class_name RetroShadowSystem

# ===== CONSTANTES E CONFIGURAÇÕES =====
var MAX_SHADOWS = 32  # Limitação típica dos anos 90 (configurável)
const SHADOW_RESOLUTION = Vector2(160, 120)  # Resolução baixa para efeito retro

# Configurações de sombra
var shadow_color: Color = Color(0.0, 0.0, 0.0, 0.5)
var shadow_offset_base: Vector2 = Vector2(4, 6)  # Offset base das sombras
var shadow_scale_factor: float = 0.8  # Fator de escala das sombras
var enable_dynamic_shadows: bool = true
var main_light_direction: Vector2 = Vector2(0.3, 0.7).normalized()

# Tipos de sombra
enum ShadowType {
	SIMPLE_OFFSET,    # Sombra simples com offset
	PERSPECTIVE,      # Sombra com perspectiva
	BLOB,            # Sombra circular simples
	STRETCHED,       # Sombra esticada
	PIXELATED        # Sombra pixelizada retro
}

# Estrutura de uma sombra
class RetroShadow:
	var owner_node: Node2D
	var shadow_type: ShadowType
	var size: Vector2
	var offset: Vector2
	var color: Color
	var enabled: bool = true
	var is_dynamic: bool = false
	var custom_shape: PackedVector2Array = []
	
	func _init(node: Node2D, type: ShadowType = ShadowType.SIMPLE_OFFSET):
		owner_node = node
		shadow_type = type
		color = Color(0.0, 0.0, 0.0, 0.4)
		
		# Determinar tamanho baseado no node
		if node.has_method("get_rect"):
			var rect = node.get_rect()
			size = rect.size
		else:
			size = Vector2(32, 48)  # Tamanho padrão para personagens
	
	func get_shadow_position() -> Vector2:
		if not owner_node:
			return Vector2.ZERO
		return owner_node.global_position + offset
	
	func get_shadow_points() -> PackedVector2Array:
		var pos = get_shadow_position()
		
		match shadow_type:
			ShadowType.SIMPLE_OFFSET:
				return _get_simple_offset_points(pos)
			ShadowType.PERSPECTIVE:
				return _get_perspective_points(pos)
			ShadowType.BLOB:
				return _get_blob_points(pos)
			ShadowType.STRETCHED:
				return _get_stretched_points(pos)
			ShadowType.PIXELATED:
				return _get_pixelated_points(pos)
			_:
				return _get_simple_offset_points(pos)
	
	func _get_simple_offset_points(pos: Vector2) -> PackedVector2Array:
		var half_size = size * 0.5
		return PackedVector2Array([
			pos + Vector2(-half_size.x, -half_size.y),
			pos + Vector2(half_size.x, -half_size.y),
			pos + Vector2(half_size.x, half_size.y),
			pos + Vector2(-half_size.x, half_size.y)
		])
	
	func _get_perspective_points(pos: Vector2) -> PackedVector2Array:
		var half_size = size * 0.5
		var perspective_factor = 0.3
		
		return PackedVector2Array([
			pos + Vector2(-half_size.x, -half_size.y * perspective_factor),
			pos + Vector2(half_size.x, -half_size.y * perspective_factor),
			pos + Vector2(half_size.x * 1.2, half_size.y),
			pos + Vector2(-half_size.x * 1.2, half_size.y)
		])
	
	func _get_blob_points(pos: Vector2) -> PackedVector2Array:
		var points = PackedVector2Array()
		var radius = max(size.x, size.y) * 0.3
		var segments = 8  # Poucos segmentos para look retro
		
		for i in range(segments):
			var angle = (TAU / segments) * i
			var point = pos + Vector2(cos(angle), sin(angle)) * radius
			points.append(point)
		
		return points
	
	func _get_stretched_points(pos: Vector2) -> PackedVector2Array:
		var half_size = size * 0.5
		var stretch = 1.5
		
		return PackedVector2Array([
			pos + Vector2(-half_size.x, -half_size.y),
			pos + Vector2(half_size.x, -half_size.y),
			pos + Vector2(half_size.x * stretch, half_size.y * stretch),
			pos + Vector2(-half_size.x * stretch, half_size.y * stretch)
		])
	
	func _get_pixelated_points(pos: Vector2) -> PackedVector2Array:
		# Criar sombra "pixelizada" com bordas em degrau
		var half_size = size * 0.5
		var pixel_size = 4.0
		
		var points = PackedVector2Array()
		
		# Criar contorno pixelizado
		var steps_x = int(size.x / pixel_size)
		var steps_y = int(size.y / pixel_size)
		
		# Lado superior
		for i in range(steps_x + 1):
			var x = pos.x - half_size.x + i * pixel_size
			points.append(Vector2(x, pos.y - half_size.y))
		
		# Lado direito
		for i in range(1, steps_y + 1):
			var y = pos.y - half_size.y + i * pixel_size
			points.append(Vector2(pos.x + half_size.x, y))
		
		# Lado inferior (reverso)
		for i in range(steps_x, -1, -1):
			var x = pos.x - half_size.x + i * pixel_size
			points.append(Vector2(x, pos.y + half_size.y))
		
		# Lado esquerdo (reverso)
		for i in range(steps_y - 1, 0, -1):
			var y = pos.y - half_size.y + i * pixel_size
			points.append(Vector2(pos.x - half_size.x, y))
		
		return points

# ===== SISTEMA PRINCIPAL =====
var active_shadows: Array[RetroShadow] = []
var light_sources: Array[Vector2] = []  # Posições das fontes de luz

func _ready():
	print("🌑 Sistema de Sombras Retro inicializado!")

func _draw():
	for shadow in active_shadows:
		if shadow.enabled and shadow.owner_node:
			_draw_shadow(shadow)

# ===== FUNÇÕES PRINCIPAIS =====

# Adicionar sombra a um objeto
func add_shadow(node: Node2D, shadow_type: ShadowType = ShadowType.SIMPLE_OFFSET) -> RetroShadow:
	if active_shadows.size() >= MAX_SHADOWS:
		print("⚠️ Limite máximo de sombras atingido (%d)" % MAX_SHADOWS)
		return null
	
	var shadow = RetroShadow.new(node, shadow_type)
	shadow.offset = shadow_offset_base
	active_shadows.append(shadow)
	
	# Conectar para remover sombra quando node for removido
	if node.has_signal("tree_exiting"):
		var callable = _on_node_removed.bind(shadow)
		if not node.tree_exiting.is_connected(callable):
			node.tree_exiting.connect(callable)
	
	queue_redraw()
	return shadow

# Remover sombra
func remove_shadow(shadow: RetroShadow):
	active_shadows.erase(shadow)
	queue_redraw()

# Remover sombra quando node é removido
func _on_node_removed(shadow: RetroShadow):
	remove_shadow(shadow)

# Desenhar uma sombra específica
func _draw_shadow(shadow: RetroShadow):
	var points = shadow.get_shadow_points()
	if points.size() < 3:
		return
	
	# Aplicar redução de cor estilo retro
	var final_color = _quantize_color(shadow.color)
	
	match shadow.shadow_type:
		ShadowType.BLOB:
			# Desenhar como polígono suave
			draw_colored_polygon(points, final_color)
		ShadowType.PIXELATED:
			# Desenhar pixel por pixel para efeito retro
			_draw_pixelated_shadow(points, final_color)
		_:
			# Desenhar como polígono normal
			draw_colored_polygon(points, final_color)

# Desenhar sombra pixelizada
func _draw_pixelated_shadow(points: PackedVector2Array, color: Color):
	if points.size() < 3:
		return
	
	# Encontrar bounding box
	var min_pos = points[0]
	var max_pos = points[0]
	
	for point in points:
		min_pos.x = min(min_pos.x, point.x)
		min_pos.y = min(min_pos.y, point.y)
		max_pos.x = max(max_pos.x, point.x)
		max_pos.y = max(max_pos.y, point.y)
	
	# Desenhar pixels individuais
	var pixel_size = 4.0
	var steps_x = int((max_pos.x - min_pos.x) / pixel_size)
	var steps_y = int((max_pos.y - min_pos.y) / pixel_size)
	
	for x in range(steps_x):
		for y in range(steps_y):
			var pixel_pos = min_pos + Vector2(x * pixel_size, y * pixel_size)
			
			# Verificar se pixel está dentro do polígono
			if _point_in_polygon(pixel_pos, points):
				var rect = Rect2(pixel_pos, Vector2(pixel_size, pixel_size))
				draw_rect(rect, color)

# Verificar se ponto está dentro de polígono (ray casting)
func _point_in_polygon(point: Vector2, polygon: PackedVector2Array) -> bool:
	var inside = false
	var j = polygon.size() - 1
	
	for i in range(polygon.size()):
		var vi = polygon[i]
		var vj = polygon[j]
		
		if ((vi.y > point.y) != (vj.y > point.y)) and \
		   (point.x < (vj.x - vi.x) * (point.y - vi.y) / (vj.y - vi.y) + vi.x):
			inside = not inside
		
		j = i
	
	return inside

# Quantizar cor para efeito retro
func _quantize_color(color: Color) -> Color:
	var levels = 8.0  # 8 níveis de intensidade
	
	return Color(
		round(color.r * levels) / levels,
		round(color.g * levels) / levels,
		round(color.b * levels) / levels,
		round(color.a * levels) / levels
	)

# ===== SISTEMA DE LUZ DINÂMICA =====

# Adicionar fonte de luz
func add_light_source(position: Vector2):
	light_sources.append(position)
	if enable_dynamic_shadows:
		_update_dynamic_shadows()

# Remover fonte de luz
func remove_light_source(position: Vector2):
	light_sources.erase(position)
	if enable_dynamic_shadows:
		_update_dynamic_shadows()

# Atualizar sombras dinâmicas
func _update_dynamic_shadows():
	for shadow in active_shadows:
		if shadow.is_dynamic and shadow.owner_node:
			_calculate_dynamic_shadow_offset(shadow)
	queue_redraw()

# Calcular offset dinâmico da sombra baseado nas fontes de luz
func _calculate_dynamic_shadow_offset(shadow: RetroShadow):
	if light_sources.is_empty():
		shadow.offset = shadow_offset_base
		return
	
	# Encontrar luz mais próxima
	var obj_pos = shadow.owner_node.global_position
	var closest_light = light_sources[0]
	var min_distance = obj_pos.distance_to(closest_light)
	
	for light_pos in light_sources:
		var distance = obj_pos.distance_to(light_pos)
		if distance < min_distance:
			min_distance = distance
			closest_light = light_pos
	
	# Calcular direção da sombra (oposta à luz)
	var light_direction = (obj_pos - closest_light).normalized()
	var shadow_length = min(50.0, min_distance * 0.1)  # Sombra proporcional à distância
	
	shadow.offset = light_direction * shadow_length

# ===== PRESETS DE SOMBRAS =====

# Sombra de personagem
func add_character_shadow(character: Node2D) -> RetroShadow:
	var shadow = add_shadow(character, ShadowType.PERSPECTIVE)
	if shadow:
		shadow.size = Vector2(32, 16)  # Sombra achatada
		shadow.color = Color(0.0, 0.0, 0.0, 0.4)
		shadow.is_dynamic = true
	return shadow

# Sombra de objeto
func add_object_shadow(object: Node2D, size: Vector2) -> RetroShadow:
	var shadow = add_shadow(object, ShadowType.SIMPLE_OFFSET)
	if shadow:
		shadow.size = size
		shadow.color = Color(0.0, 0.0, 0.0, 0.3)
		shadow.offset = Vector2(4, 8)
	return shadow

# Sombra de edifício
func add_building_shadow(building: Node2D, size: Vector2) -> RetroShadow:
	var shadow = add_shadow(building, ShadowType.STRETCHED)
	if shadow:
		shadow.size = size
		shadow.color = Color(0.0, 0.0, 0.0, 0.6)
		shadow.offset = Vector2(8, 12)
		shadow.is_dynamic = true
	return shadow

# Sombra de árvore
func add_tree_shadow(tree: Node2D) -> RetroShadow:
	var shadow = add_shadow(tree, ShadowType.BLOB)
	if shadow:
		shadow.size = Vector2(40, 40)
		shadow.color = Color(0.0, 0.0, 0.0, 0.3)
		shadow.offset = Vector2(6, 10)
		shadow.is_dynamic = true
	return shadow

# Sombra pixelizada (para efeito especial)
func add_pixelated_shadow(node: Node2D, size: Vector2) -> RetroShadow:
	var shadow = add_shadow(node, ShadowType.PIXELATED)
	if shadow:
		shadow.size = size
		shadow.color = Color(0.0, 0.0, 0.0, 0.5)
		shadow.offset = Vector2(4, 6)
	return shadow

# ===== EFEITOS ESPECIAIS =====

# Criar sombra múltipla (várias fontes de luz)
func create_multiple_shadows(node: Node2D, light_positions: Array[Vector2]):
	for i in range(min(light_positions.size(), 3)):  # Máximo 3 sombras
		var shadow = add_shadow(node, ShadowType.SIMPLE_OFFSET)
		if shadow:
			var light_dir = (node.global_position - light_positions[i]).normalized()
			shadow.offset = light_dir * 30.0
			shadow.color = Color(0.0, 0.0, 0.0, 0.2)  # Mais transparente

# Animar sombra (para efeitos de luz piscante)
func animate_shadow_intensity(shadow: RetroShadow, duration: float = 2.0):
	if not shadow:
		return
	
	var tween = create_tween()
	var original_alpha = shadow.color.a
	
	tween.set_loops()
	tween.tween_method(
		func(alpha): shadow.color.a = alpha; queue_redraw(),
		original_alpha,
		original_alpha * 0.3,
		duration * 0.5
	)
	tween.tween_method(
		func(alpha): shadow.color.a = alpha; queue_redraw(),
		original_alpha * 0.3,
		original_alpha,
		duration * 0.5
	)

# ===== CONFIGURAÇÕES GLOBAIS =====

# Definir direção principal da luz
func set_main_light_direction(direction: Vector2):
	main_light_direction = direction.normalized()
	shadow_offset_base = main_light_direction * 20.0
	_update_dynamic_shadows()

# Configurar hora do dia (afeta intensidade das sombras)
func set_time_of_day(hour: int):  # 0-23
	var intensity = 1.0
	
	if hour >= 6 and hour <= 18:  # Dia
		intensity = 0.6
	elif hour >= 19 and hour <= 21:  # Crepúsculo
		intensity = 0.8
	else:  # Noite
		intensity = 0.3
	
	# Aplicar intensidade a todas as sombras
	for shadow in active_shadows:
		shadow.color.a = min(shadow.color.a, intensity)
	
	queue_redraw()

# ===== FUNÇÕES UTILITÁRIAS =====

# Obter estatísticas do sistema
func get_shadow_stats() -> Dictionary:
	return {
		"active_shadows": active_shadows.size(),
		"max_shadows": MAX_SHADOWS,
		"light_sources": light_sources.size(),
		"dynamic_shadows_enabled": enable_dynamic_shadows
	}

# Limpar todas as sombras
func clear_all_shadows():
	active_shadows.clear()
	queue_redraw()

# Configurar qualidade das sombras
func set_shadow_quality(high_quality: bool):
	if high_quality:
		MAX_SHADOWS = 64
		shadow_color.a = 0.6
	else:
		MAX_SHADOWS = 16
		shadow_color.a = 0.4
	
	print("🌑 Qualidade das sombras: %s" % ("Alta" if high_quality else "Baixa"))
