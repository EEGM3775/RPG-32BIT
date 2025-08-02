# Background 2.5D - Ambiente de Pantano
# Cria texturas para ambientes pantanosos com água e lama

extends Background2D5System
class_name SwampBackgroundGenerator

# --- Paletas Específicas do Pantano ---
const PALETTE_SWAMP_WATER = [
	Color("#0F2A0F"),  # Água pantanosa muito escura
	Color("#1E3A1E"),  # Água suja escura
	Color("#2D4A2D"),  # Água lamacenta
	Color("#3C5A3C"),  # Água turva
	Color("#4B6B4B")   # Água highlight
]

const PALETTE_MUD = [
	Color("#2D1F1A"),  # Lama muito escura
	Color("#3E2A20"),  # Lama escura
	Color("#4F3526"),  # Lama média
	Color("#60402C"),  # Lama clara
	Color("#714B32")   # Lama highlight
]

const PALETTE_DECAY = [
	Color("#1A1A0F"),  # Decomposição escura
	Color("#2A2A1A"),  # Matéria orgânica
	Color("#3A3A25"),  # Folhas podres
	Color("#4A4A30"),  # Decomposição média
	Color("#5A5A3B")   # Decomposição clara
]

const PALETTE_MOSS_SWAMP = [
	Color("#2D4A1F"),  # Musgo pantanoso escuro
	Color("#3E5B30"),  # Musgo úmido
	Color("#4F6C41"),  # Musgo normal
	Color("#607D52"),  # Musgo claro
	Color("#718E63")   # Musgo highlight
]

const PALETTE_DEAD_VEGETATION = [
	Color("#3E2A1A"),  # Vegetação morta escura
	Color("#4F3B2B"),  # Galhos secos
	Color("#604C3C"),  # Troncos caídos
	Color("#715D4D"),  # Madeira apodrecida
	Color("#826E5E")   # Madeira highlight
]

# --- Variações de Pantano ---
enum SwampStyle {
	DEEP_SWAMP,      # Pantano profundo - muita água
	MUD_FLATS,       # Planícies de lama
	OVERGROWN,       # Pantano com vegetação densa
	DEAD_ZONE,       # Área morta - sem vida
	MISTY_SWAMP,     # Pantano nebuloso
	ROOT_MAZE,       # Labirinto de raízes
	TOXIC_POOLS,     # Poças tóxicas
	FLOATING_LOGS    # Troncos flutuantes
}

# --- Função Principal para Criar Pantano ---
static func create_swamp_background(swamp_style: SwampStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "SwampBackground_" + SwampStyle.keys()[swamp_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_swamp_tile_sprite(swamp_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🌿 Background Pantano criado: ", SwampStyle.keys()[swamp_style])
	return background_node

# --- Criação de Tiles do Pantano ---
static func _create_swamp_tile_sprite(swamp_style: SwampStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_swamp_tile_texture(swamp_style, elevation, transition)
	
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

static func _create_swamp_tile_texture(swamp_style: SwampStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplica padrão base baseado no estilo do pantano
	match swamp_style:
		SwampStyle.DEEP_SWAMP:
			_apply_deep_swamp_pattern(image)
		SwampStyle.MUD_FLATS:
			_apply_mud_flats_pattern(image)
		SwampStyle.OVERGROWN:
			_apply_overgrown_pattern(image)
		SwampStyle.DEAD_ZONE:
			_apply_dead_zone_pattern(image)
		SwampStyle.MISTY_SWAMP:
			_apply_misty_swamp_pattern(image)
		SwampStyle.ROOT_MAZE:
			_apply_root_maze_pattern(image)
		SwampStyle.TOXIC_POOLS:
			_apply_toxic_pools_pattern(image)
		SwampStyle.FLOATING_LOGS:
			_apply_floating_logs_pattern(image)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.SWAMP], elevation)
	
	# Aplica transições
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.SWAMP], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões Específicos de Cada Área do Pantano ---

static func _apply_deep_swamp_pattern(image: Image) -> void:
	# Água pantanosa com ilhas de lama
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var water_depth = _get_swamp_water_depth(x, y)
			
			if water_depth > 0.6:
				# Água profunda
				var color_index = clamp(int(water_depth * PALETTE_SWAMP_WATER.size()), 0, PALETTE_SWAMP_WATER.size() - 1)
				image.set_pixel(x, y, PALETTE_SWAMP_WATER[color_index])
			else:
				# Ilhas de lama
				var mud_type = int(water_depth * PALETTE_MUD.size())
				mud_type = clamp(mud_type, 0, PALETTE_MUD.size() - 1)
				image.set_pixel(x, y, PALETTE_MUD[mud_type])
	
	# Adiciona bolhas e detritos
	_add_swamp_bubbles(image)

static func _apply_mud_flats_pattern(image: Image) -> void:
	# Planícies de lama com poças ocasionais
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var mud_consistency = _get_mud_consistency(x, y)
			var base_color: Color
			
			if mud_consistency > 0.8:
				# Lama seca (mais sólida)
				base_color = PALETTE_MUD[3]
			elif mud_consistency > 0.5:
				# Lama normal
				base_color = PALETTE_MUD[2]
			elif mud_consistency > 0.2:
				# Lama molhada
				base_color = PALETTE_MUD[1]
			else:
				# Poças de água suja
				base_color = PALETTE_SWAMP_WATER[1]
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona pegadas e rastros
	_add_mud_tracks(image)

static func _apply_overgrown_pattern(image: Image) -> void:
	# Vegetação densa com água entre ela
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var vegetation_density = _get_vegetation_density(x, y)
			
			if vegetation_density > 0.7:
				# Vegetação densa
				image.set_pixel(x, y, PALETTE_MOSS_SWAMP[3])
			elif vegetation_density > 0.4:
				# Vegetação média
				image.set_pixel(x, y, PALETTE_MOSS_SWAMP[2])
			elif vegetation_density > 0.2:
				# Vegetação esparsa
				image.set_pixel(x, y, PALETTE_MOSS_SWAMP[1])
			else:
				# Água entre a vegetação
				image.set_pixel(x, y, PALETTE_SWAMP_WATER[2])
	
	# Adiciona plantas aquáticas
	_add_aquatic_plants(image)

static func _apply_dead_zone_pattern(image: Image) -> void:
	# Área morta com decomposição
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var decay_level = _get_decay_level(x, y)
			var color_index = clamp(int(decay_level * PALETTE_DECAY.size()), 0, PALETTE_DECAY.size() - 1)
			var base_color = PALETTE_DECAY[color_index]
			
			# Adiciona manchas de morte
			var death_spots = sin(x * 0.5) * cos(y * 0.4)
			if death_spots > 0.6:
				base_color = base_color.darkened(0.3)
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona ossos e detritos
	_add_death_debris(image)

static func _apply_misty_swamp_pattern(image: Image) -> void:
	# Pantano com névoa - cores mais suaves
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var mist_intensity = _get_mist_intensity(x, y)
			var base_color = PALETTE_SWAMP_WATER[1]
			
			# Efeito de névoa
			base_color = base_color.lightened(mist_intensity * 0.3)
			
			# Variação de água vs lama
			var terrain_type = sin(x * 0.2) * cos(y * 0.3)
			if terrain_type > 0.3:
				base_color = base_color.lerp(PALETTE_MUD[2], 0.5)
			
			image.set_pixel(x, y, base_color)

static func _apply_root_maze_pattern(image: Image) -> void:
	# Labirinto de raízes de mangue
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var is_root = _is_root_area(x, y)
			
			if is_root:
				# Raízes de mangue
				var root_thickness = (x + y * 2) % 4
				var color_index = clamp(root_thickness, 0, PALETTE_DEAD_VEGETATION.size() - 1)
				image.set_pixel(x, y, PALETTE_DEAD_VEGETATION[color_index])
			else:
				# Água entre as raízes
				image.set_pixel(x, y, PALETTE_SWAMP_WATER[0])

static func _apply_toxic_pools_pattern(image: Image) -> void:
	# Poças tóxicas com cores alteradas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var toxicity = _get_toxicity_level(x, y)
			var base_color = PALETTE_SWAMP_WATER[1]
			
			# Efeito tóxico - adiciona verde/amarelo
			if toxicity > 0.5:
				base_color = base_color.lerp(Color.GREEN, toxicity * 0.4)
			
			# Bolhas tóxicas
			var bubble_chance = sin(x * 0.8) * cos(y * 0.7)
			if bubble_chance > 0.8:
				base_color = base_color.lightened(0.2)
			
			image.set_pixel(x, y, base_color)

static func _apply_floating_logs_pattern(image: Image) -> void:
	# Troncos flutuando na água
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var is_log = _is_log_area(x, y)
			
			if is_log:
				# Tronco flutuante
				var log_section = (x * 3 + y) % PALETTE_DEAD_VEGETATION.size()
				image.set_pixel(x, y, PALETTE_DEAD_VEGETATION[log_section])
			else:
				# Água pantanosa
				var water_variation = (x + y) % PALETTE_SWAMP_WATER.size()
				image.set_pixel(x, y, PALETTE_SWAMP_WATER[water_variation])

# --- Funções de Detalhes do Pantano ---

static func _add_swamp_bubbles(image: Image) -> void:
	# Adiciona bolhas de gás do pântano
	for i in range(6):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Bolha pequena
		image.set_pixel(x, y, PALETTE_SWAMP_WATER[4])
		if x + 1 < TILE_SIZE and y + 1 < TILE_SIZE:
			image.set_pixel(x + 1, y + 1, PALETTE_SWAMP_WATER[3])

static func _add_mud_tracks(image: Image) -> void:
	# Adiciona pegadas na lama
	for i in range(4):
		var start_x = randi() % (TILE_SIZE - 8)
		var start_y = randi() % (TILE_SIZE - 8)
		
		# Sequência de pegadas
		for j in range(3):
			var track_x = start_x + j * 3
			var track_y = start_y + j * 2
			
			if track_x < TILE_SIZE and track_y < TILE_SIZE:
				image.set_pixel(track_x, track_y, PALETTE_MUD[0])

static func _add_aquatic_plants(image: Image) -> void:
	# Adiciona plantas aquáticas pequenas
	for i in range(8):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Planta aquática
		image.set_pixel(x, y, PALETTE_MOSS_SWAMP[4])

static func _add_death_debris(image: Image) -> void:
	# Adiciona detritos de morte
	for i in range(5):
		var x = randi() % (TILE_SIZE - 2) + 1
		var y = randi() % (TILE_SIZE - 2) + 1
		
		# Osso ou detrito
		image.set_pixel(x, y, Color.WHITE.darkened(0.7))
		image.set_pixel(x + 1, y, Color.WHITE.darkened(0.8))

# --- Funções de Cálculo do Pantano ---

static func _get_swamp_water_depth(x: int, y: int) -> float:
	var depth = sin(x * 0.15) * cos(y * 0.2) * 0.4 + 0.5
	var ripples = sin(x * 0.8) * cos(y * 0.6) * 0.2
	return clamp(depth + ripples, 0.0, 1.0)

static func _get_mud_consistency(x: int, y: int) -> float:
	var consistency = cos(x * 0.1) * sin(y * 0.15) * 0.4 + 0.5
	var variation = sin(x * 0.4) * cos(y * 0.3) * 0.3
	return clamp(consistency + variation, 0.0, 1.0)

static func _get_vegetation_density(x: int, y: int) -> float:
	var density = sin(x * 0.12) * cos(y * 0.18) * 0.4 + 0.5
	var clumps = sin(x * 0.5) * cos(y * 0.4) * 0.3
	return clamp(density + clumps, 0.0, 1.0)

static func _get_decay_level(x: int, y: int) -> float:
	var decay = cos(x * 0.2) * sin(y * 0.25) * 0.3 + 0.4
	var spots = sin(x * 0.7) * cos(y * 0.8) * 0.4
	return clamp(decay + spots, 0.0, 1.0)

static func _get_mist_intensity(x: int, y: int) -> float:
	var mist = sin(x * 0.08) * cos(y * 0.06) * 0.5 + 0.5
	var swirls = sin(x * 0.3) * cos(y * 0.2) * 0.2
	return clamp(mist + swirls, 0.0, 1.0)

static func _is_root_area(x: int, y: int) -> bool:
	var root_pattern = sin(x * 0.3) * cos(y * 0.2) + sin(x * 0.1) * cos(y * 0.4)
	return root_pattern > 0.2

static func _get_toxicity_level(x: int, y: int) -> float:
	var toxicity = sin(x * 0.25) * cos(y * 0.3) * 0.4 + 0.3
	var concentration = sin(x * 0.6) * cos(y * 0.5) * 0.3
	return clamp(toxicity + concentration, 0.0, 1.0)

static func _is_log_area(x: int, y: int) -> bool:
	# Padrão horizontal de troncos
	var log_y = y / 16  # Divisão em faixas
	var log_offset = (log_y % 2) * 8
	var adjusted_x = (x + log_offset) % TILE_SIZE
	
	return (adjusted_x / 8) % 3 == 1  # Um terço da área são troncos
