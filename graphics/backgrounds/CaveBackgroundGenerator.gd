# Background 2.5D - Ambiente de Caverna
# Cria texturas para ambientes subterrâneos

extends Background2D5System
class_name CaveBackgroundGenerator

# --- Paletas Específicas da Caverna ---
const PALETTE_CAVE_WALL = [
	Color("#0F0F0F"),  # Rocha muito escura
	Color("#1F1F1F"),  # Rocha escura
	Color("#2F2F2F"),  # Rocha média
	Color("#3F3F3F"),  # Rocha clara
	Color("#4F4F4F")   # Rocha highlight
]

const PALETTE_CAVE_FLOOR = [
	Color("#1A1A1A"),  # Solo caverna escuro
	Color("#2D2D2D"),  # Solo pedregoso
	Color("#404040"),  # Solo médio
	Color("#535353"),  # Solo claro
	Color("#666666")   # Solo highlight
]

const PALETTE_STALACTITES = [
	Color("#2A2A2A"),  # Estalactite escura
	Color("#3A3A3A"),  # Estalactite média
	Color("#4A4A4A"),  # Estalactite clara
	Color("#5A5A5A"),  # Estalactite brilhante
	Color("#6A6A6A")   # Estalactite highlight
]

const PALETTE_CRYSTALS = [
	Color("#1A1A2A"),  # Cristal base escuro
	Color("#2A2A4A"),  # Cristal azul escuro
	Color("#3A3A6A"),  # Cristal azul médio
	Color("#4A4A8A"),  # Cristal azul claro
	Color("#5A5AAA")   # Cristal azul brilhante
]

const PALETTE_UNDERGROUND_WATER = [
	Color("#0A0A1A"),  # Água subterrânea escura
	Color("#1A1A2A"),  # Água profunda
	Color("#2A2A3A"),  # Água média
	Color("#3A3A4A"),  # Água clara
	Color("#4A4A5A")   # Água highlight
]

# --- Variações de Caverna ---
enum CaveStyle {
	NARROW_TUNNEL,   # Túnel estreito
	LARGE_CHAMBER,   # Câmara grande
	CRYSTAL_CAVE,    # Caverna de cristais
	UNDERGROUND_LAKE, # Lago subterrâneo
	LAVA_TUBE,       # Tubo de lava (sem lava ativa)
	ICE_CAVE,        # Caverna de gelo
	COLLAPSED_AREA,  # Área com desmoronamento
	DEEP_ABYSS       # Abismo profundo
}

# --- Função Principal para Criar Caverna ---
static func create_cave_background(cave_style: CaveStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "CaveBackground_" + CaveStyle.keys()[cave_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_cave_tile_sprite(cave_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🗻 Background Caverna criado: ", CaveStyle.keys()[cave_style])
	return background_node

# --- Criação de Tiles da Caverna ---
static func _create_cave_tile_sprite(cave_style: CaveStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_cave_tile_texture(cave_style, elevation, transition)
	
	sprite.texture = texture
	sprite.position = position
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Aplica offset de profundidade
	var depth_y_offset = _get_depth_offset(elevation)
	sprite.position.y += depth_y_offset
	
	# Adiciona sombra para elevações
	if elevation != ElevationType.GROUND_LEVEL:
		_add_elevation_shadow(sprite, elevation)
	
	return sprite

static func _create_cave_tile_texture(cave_style: CaveStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplica padrão base baseado no estilo da caverna
	match cave_style:
		CaveStyle.NARROW_TUNNEL:
			_apply_narrow_tunnel_pattern(image)
		CaveStyle.LARGE_CHAMBER:
			_apply_large_chamber_pattern(image)
		CaveStyle.CRYSTAL_CAVE:
			_apply_crystal_cave_pattern(image)
		CaveStyle.UNDERGROUND_LAKE:
			_apply_underground_lake_pattern(image)
		CaveStyle.LAVA_TUBE:
			_apply_lava_tube_pattern(image)
		CaveStyle.ICE_CAVE:
			_apply_ice_cave_pattern(image)
		CaveStyle.COLLAPSED_AREA:
			_apply_collapsed_area_pattern(image)
		CaveStyle.DEEP_ABYSS:
			_apply_deep_abyss_pattern(image)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.CAVE], elevation)
	
	# Aplica transições
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.CAVE], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões Específicos de Cada Área da Caverna ---

static func _apply_narrow_tunnel_pattern(image: Image) -> void:
	# Túnel estreito com paredes rochosas
	var tunnel_width = TILE_SIZE / 3
	var tunnel_center = TILE_SIZE / 2
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_center = abs(x - tunnel_center)
			
			if distance_from_center < tunnel_width / 2:
				# Solo do túnel
				var floor_variation = (x + y * 2) % PALETTE_CAVE_FLOOR.size()
				image.set_pixel(x, y, PALETTE_CAVE_FLOOR[floor_variation])
			else:
				# Paredes do túnel
				var wall_depth = distance_from_center - tunnel_width / 2
				var color_index = clamp(int(wall_depth * 0.5), 0, PALETTE_CAVE_WALL.size() - 1)
				image.set_pixel(x, y, PALETTE_CAVE_WALL[color_index])

static func _apply_large_chamber_pattern(image: Image) -> void:
	# Câmara grande com solo rochoso
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var floor_pattern = _get_cave_floor_pattern(x, y)
			var color_index = clamp(int(floor_pattern * PALETTE_CAVE_FLOOR.size()), 0, PALETTE_CAVE_FLOOR.size() - 1)
			image.set_pixel(x, y, PALETTE_CAVE_FLOOR[color_index])
	
	# Adiciona pedras e detritos
	_add_cave_debris(image)

static func _apply_crystal_cave_pattern(image: Image) -> void:
	# Caverna com formações de cristal
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var is_crystal_area = _is_crystal_formation(x, y)
			
			if is_crystal_area:
				# Área de cristais
				var crystal_type = (x + y * 3) % PALETTE_CRYSTALS.size()
				image.set_pixel(x, y, PALETTE_CRYSTALS[crystal_type])
			else:
				# Solo normal da caverna
				var floor_variation = (x * 2 + y) % PALETTE_CAVE_FLOOR.size()
				image.set_pixel(x, y, PALETTE_CAVE_FLOOR[floor_variation])
	
	# Adiciona reflexos dos cristais
	_add_crystal_reflections(image)

static func _apply_underground_lake_pattern(image: Image) -> void:
	# Lago subterrâneo com bordas rochosas
	var lake_center_x = TILE_SIZE / 2
	var lake_center_y = TILE_SIZE / 2
	var lake_radius = TILE_SIZE / 3
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_center = sqrt((x - lake_center_x) * (x - lake_center_x) + (y - lake_center_y) * (y - lake_center_y))
			
			if distance_from_center < lake_radius:
				# Água subterrânea
				var water_depth = 1.0 - (distance_from_center / lake_radius)
				var color_index = clamp(int(water_depth * PALETTE_UNDERGROUND_WATER.size()), 0, PALETTE_UNDERGROUND_WATER.size() - 1)
				image.set_pixel(x, y, PALETTE_UNDERGROUND_WATER[color_index])
			else:
				# Solo rochoso ao redor
				var shore_distance = distance_from_center - lake_radius
				var color_index = clamp(int(shore_distance * 0.1), 0, PALETTE_CAVE_FLOOR.size() - 1)
				image.set_pixel(x, y, PALETTE_CAVE_FLOOR[color_index])

static func _apply_lava_tube_pattern(image: Image) -> void:
	# Tubo de lava resfriado - rocha vulcânica
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var lava_pattern = _get_lava_tube_pattern(x, y)
			var base_color = PALETTE_CAVE_FLOOR[0]  # Muito escuro
			
			# Textura vulcânica
			if lava_pattern > 0.8:
				base_color = PALETTE_CAVE_FLOOR[2]  # Rocha mais clara
			elif lava_pattern > 0.5:
				base_color = PALETTE_CAVE_FLOOR[1]  # Rocha média
			
			# Adiciona rugosidade vulcânica
			var roughness = sin(x * 0.8) * cos(y * 0.6)
			if roughness > 0.5:
				base_color = base_color.darkened(0.2)
			
			image.set_pixel(x, y, base_color)

static func _apply_ice_cave_pattern(image: Image) -> void:
	# Caverna de gelo com tons azulados
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var ice_thickness = _get_ice_thickness(x, y)
			var base_color = PALETTE_CAVE_FLOOR[2]
			
			# Adiciona tons azulados para simular gelo
			base_color = base_color.lerp(Color.CYAN, ice_thickness * 0.3)
			
			# Reflexos no gelo
			var reflection = sin(x * 0.5) * cos(y * 0.4)
			if reflection > 0.7:
				base_color = base_color.lightened(0.2)
			
			image.set_pixel(x, y, base_color)

static func _apply_collapsed_area_pattern(image: Image) -> void:
	# Área com desmoronamento - pedras espalhadas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var debris_density = _get_debris_density(x, y)
			var color_index: int
			
			if debris_density > 0.7:
				# Pedras grandes
				color_index = 0
			elif debris_density > 0.4:
				# Pedras médias
				color_index = 1
			elif debris_density > 0.2:
				# Pedras pequenas
				color_index = 2
			else:
				# Solo entre as pedras
				color_index = 3
			
			image.set_pixel(x, y, PALETTE_CAVE_FLOOR[color_index])

static func _apply_deep_abyss_pattern(image: Image) -> void:
	# Abismo profundo - gradiente muito escuro
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_edge = min(min(x, TILE_SIZE - x), min(y, TILE_SIZE - y))
			var darkness = 1.0 - (float(distance_from_edge) / (TILE_SIZE * 0.5))
			darkness = clamp(darkness, 0.0, 1.0)
			
			var color_index = clamp(int(darkness * PALETTE_CAVE_WALL.size()), 0, PALETTE_CAVE_WALL.size() - 1)
			var base_color = PALETTE_CAVE_WALL[color_index]
			
			# Escurece ainda mais para simular profundidade
			base_color = base_color.darkened(darkness * 0.5)
			
			image.set_pixel(x, y, base_color)

# --- Funções de Detalhes da Caverna ---

static func _add_cave_debris(image: Image) -> void:
	# Adiciona pedras e detritos no chão
	for i in range(8):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Pedra no chão
		image.set_pixel(x, y, PALETTE_CAVE_WALL[1])
		if x + 1 < TILE_SIZE:
			image.set_pixel(x + 1, y, PALETTE_CAVE_WALL[0])

static func _add_crystal_reflections(image: Image) -> void:
	# Adiciona pontos brilhantes nos cristais
	for i in range(5):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Verifica se é área de cristal
		if _is_crystal_formation(x, y):
			image.set_pixel(x, y, PALETTE_CRYSTALS[4])  # Highlight

# --- Funções de Cálculo da Caverna ---

static func _get_cave_floor_pattern(x: int, y: int) -> float:
	var pattern = sin(x * 0.2) * cos(y * 0.3) * 0.3 + 0.5
	var variation = sin(x * 0.7) * cos(y * 0.5) * 0.2
	return clamp(pattern + variation, 0.0, 1.0)

static func _is_crystal_formation(x: int, y: int) -> bool:
	var crystal_noise = sin(x * 0.4) * cos(y * 0.3) + sin(x * 0.8) * cos(y * 0.6)
	return crystal_noise > 0.5

static func _get_lava_tube_pattern(x: int, y: int) -> float:
	var pattern = cos(x * 0.15) * sin(y * 0.2) * 0.4 + 0.5
	var texture = sin(x * 0.9) * cos(y * 0.7) * 0.3
	return clamp(pattern + texture, 0.0, 1.0)

static func _get_ice_thickness(x: int, y: int) -> float:
	var thickness = sin(x * 0.1) * cos(y * 0.12) * 0.4 + 0.6
	var frost = sin(x * 0.6) * cos(y * 0.8) * 0.2
	return clamp(thickness + frost, 0.0, 1.0)

static func _get_debris_density(x: int, y: int) -> float:
	var density = cos(x * 0.3) * sin(y * 0.4) * 0.4 + 0.5
	var clumping = sin(x * 0.8) * cos(y * 0.9) * 0.3
	return clamp(density + clumping, 0.0, 1.0)
