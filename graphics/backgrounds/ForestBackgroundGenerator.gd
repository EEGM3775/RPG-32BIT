# Background 2.5D - Ambiente de Floresta
# Cria texturas para ambientes florestais com vegetação densa

extends Background2D5System
class_name ForestBackgroundGenerator

# --- Paletas Específicas da Floresta ---
const PALETTE_FOREST_FLOOR = [
	Color("#2D4A2D"),  # Solo florestal escuro
	Color("#3E5E3E"),  # Terra com folhas
	Color("#4F6F4F"),  # Solo médio
	Color("#607A60"),  # Solo claro
	Color("#718571")   # Solo highlight
]

const PALETTE_THICK_GRASS = [
	Color("#1B5E20"),  # Verde muito escuro
	Color("#2E7D32"),  # Verde escuro
	Color("#388E3C"),  # Verde médio
	Color("#4CAF50"),  # Verde claro
	Color("#66BB6A")   # Verde highlight
]

const PALETTE_MOSS = [
	Color("#33691E"),  # Musgo escuro
	Color("#558B2F"),  # Musgo médio
	Color("#689F38"),  # Musgo claro
	Color("#7CB342"),  # Musgo brilhante
	Color("#8BC34A")   # Musgo highlight
]

const PALETTE_AUTUMN = [
	Color("#BF360C"),  # Laranja escuro
	Color("#E64A19"),  # Laranja médio
	Color("#FF5722"),  # Laranja claro
	Color("#FF7043"),  # Laranja brilhante
	Color("#FF8A65")   # Laranja highlight
]

const PALETTE_BARK = [
	Color("#3E2723"),  # Casca escura
	Color("#5D4037"),  # Casca média
	Color("#6D4C41"),  # Casca clara
	Color("#8D6E63"),  # Casca highlight
	Color("#A1887F")   # Casca brilhante
]

# --- Variações de Floresta ---
enum ForestStyle {
	DENSE_FOREST,    # Floresta densa - muita vegetação
	CLEARING,        # Clareira - área aberta
	FOREST_PATH,     # Trilha na floresta
	ANCIENT_GROVE,   # Bosque antigo - árvores gigantes
	AUTUMN_FOREST,   # Floresta no outono
	MOSS_FOREST,     # Floresta com muito musgo
	FOREST_EDGE,     # Borda da floresta
	CANOPY_LEVEL     # Nível das copas (elevação alta)
}

# --- Função Principal para Criar Floresta ---
static func create_forest_background(forest_style: ForestStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "ForestBackground_" + ForestStyle.keys()[forest_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_forest_tile_sprite(forest_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🌲 Background Floresta criado: ", ForestStyle.keys()[forest_style])
	return background_node

# --- Criação de Tiles da Floresta ---
static func _create_forest_tile_sprite(forest_style: ForestStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_forest_tile_texture(forest_style, elevation, transition)
	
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

static func _create_forest_tile_texture(forest_style: ForestStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplica padrão base baseado no estilo da floresta
	match forest_style:
		ForestStyle.DENSE_FOREST:
			_apply_dense_forest_pattern(image)
		ForestStyle.CLEARING:
			_apply_clearing_pattern(image)
		ForestStyle.FOREST_PATH:
			_apply_forest_path_pattern(image)
		ForestStyle.ANCIENT_GROVE:
			_apply_ancient_grove_pattern(image)
		ForestStyle.AUTUMN_FOREST:
			_apply_autumn_forest_pattern(image)
		ForestStyle.MOSS_FOREST:
			_apply_moss_forest_pattern(image)
		ForestStyle.FOREST_EDGE:
			_apply_forest_edge_pattern(image)
		ForestStyle.CANOPY_LEVEL:
			_apply_canopy_level_pattern(image)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.FOREST], elevation)
	
	# Aplica transições
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.FOREST], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões Específicos de Cada Área da Floresta ---

static func _apply_dense_forest_pattern(image: Image) -> void:
	# Solo coberto por folhas e galhos
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var base_color = PALETTE_FOREST_FLOOR[1]
			
			# Variação orgânica do solo
			var noise = _get_forest_noise(x, y)
			if noise > 0.8:
				base_color = PALETTE_FOREST_FLOOR[0]  # Áreas mais escuras
			elif noise > 0.6:
				base_color = PALETTE_FOREST_FLOOR[2]  # Variação média
			elif noise < 0.2:
				base_color = PALETTE_THICK_GRASS[1]   # Patches de grama
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona folhas e galhos caídos
	_add_forest_debris(image)

static func _apply_clearing_pattern(image: Image) -> void:
	# Grama alta em clareira
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var grass_density = _get_grass_density(x, y)
			var color_index = int(clamp(grass_density * PALETTE_THICK_GRASS.size(), 0, PALETTE_THICK_GRASS.size() - 1))
			var base_color = PALETTE_THICK_GRASS[color_index]
			
			# Variação de luz solar
			var light_variation = sin(x * 0.2) * cos(y * 0.15) * 0.1
			if light_variation > 0:
				base_color = base_color.lightened(light_variation)
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona flores e plantas pequenas
	_add_clearing_plants(image)

static func _apply_forest_path_pattern(image: Image) -> void:
	# Trilha no meio com vegetação nas bordas
	var path_width = TILE_SIZE / 3
	var path_center = TILE_SIZE / 2
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_path = abs(x - path_center)
			
			if distance_from_path < path_width / 2:
				# Trilha de terra batida
				var path_variation = (x + y * 3) % 4
				var color_index = clamp(path_variation, 0, PALETTE_FOREST_FLOOR.size() - 1)
				image.set_pixel(x, y, PALETTE_FOREST_FLOOR[color_index])
			else:
				# Vegetação nas bordas
				var vegetation_density = distance_from_path / float(TILE_SIZE)
				var color_index = int(clamp(vegetation_density * PALETTE_THICK_GRASS.size(), 0, PALETTE_THICK_GRASS.size() - 1))
				image.set_pixel(x, y, PALETTE_THICK_GRASS[color_index])

static func _apply_ancient_grove_pattern(image: Image) -> void:
	# Solo antigo com raízes expostas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var base_color = PALETTE_FOREST_FLOOR[0]  # Solo muito escuro
			
			# Padrão de raízes
			var root_pattern = sin(x * 0.3) * cos(y * 0.2) + sin(x * 0.1) * cos(y * 0.4)
			if root_pattern > 0.5:
				base_color = PALETTE_BARK[2]  # Raízes expostas
			elif root_pattern > 0.2:
				base_color = PALETTE_FOREST_FLOOR[1]  # Solo médio
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona musgo antigo
	_add_ancient_moss(image)

static func _apply_autumn_forest_pattern(image: Image) -> void:
	# Solo coberto por folhas de outono
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			# Mix de cores de outono
			var leaf_type = (x + y * 2) % 7
			var base_color: Color
			
			match leaf_type:
				0, 1:
					base_color = PALETTE_AUTUMN[1]  # Folhas laranja
				2, 3:
					base_color = PALETTE_AUTUMN[3]  # Folhas amarelas
				4:
					base_color = PALETTE_FOREST_FLOOR[2]  # Solo visível
				_:
					base_color = PALETTE_THICK_GRASS[0]  # Grama seca
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona folhas esparsas
	_add_autumn_leaves(image)

static func _apply_moss_forest_pattern(image: Image) -> void:
	# Solo coberto por musgo espesso
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var moss_thickness = _get_moss_density(x, y)
			var color_index = int(clamp(moss_thickness * PALETTE_MOSS.size(), 0, PALETTE_MOSS.size() - 1))
			var base_color = PALETTE_MOSS[color_index]
			
			# Variação úmida
			var humidity = sin(x * 0.4) * cos(y * 0.3)
			if humidity > 0.3:
				base_color = base_color.darkened(0.1)  # Áreas mais úmidas
			
			image.set_pixel(x, y, base_color)

static func _apply_forest_edge_pattern(image: Image) -> void:
	# Transição entre floresta e campo aberto
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var forest_density = float(x) / TILE_SIZE  # Gradiente horizontal
			
			if forest_density < 0.3:
				# Lado campo - grama clara
				image.set_pixel(x, y, PALETTE_THICK_GRASS[3])
			elif forest_density < 0.7:
				# Transição - mix de vegetação
				var mix_type = (x + y) % 3
				var base_color = PALETTE_THICK_GRASS[2] if mix_type == 0 else PALETTE_FOREST_FLOOR[2]
				image.set_pixel(x, y, base_color)
			else:
				# Lado floresta - solo escuro
				image.set_pixel(x, y, PALETTE_FOREST_FLOOR[1])

static func _apply_canopy_level_pattern(image: Image) -> void:
	# Nível das copas das árvores
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			# Folhagem densa
			var foliage_density = _get_foliage_density(x, y)
			var color_index = int(clamp(foliage_density * PALETTE_THICK_GRASS.size(), 0, PALETTE_THICK_GRASS.size() - 1))
			var base_color = PALETTE_THICK_GRASS[color_index]
			
			# Gaps entre folhas (luz solar)
			var light_gap = sin(x * 0.8) * cos(y * 0.6)
			if light_gap > 0.7:
				base_color = base_color.lightened(0.3)  # Raios de sol
			
			image.set_pixel(x, y, base_color)

# --- Funções de Detalhes da Floresta ---

static func _add_forest_debris(image: Image) -> void:
	# Adiciona galhos e folhas caídas
	for i in range(8):
		var x = randi() % (TILE_SIZE - 2) + 1
		var y = randi() % (TILE_SIZE - 2) + 1
		
		# Galho pequeno
		image.set_pixel(x, y, PALETTE_BARK[1])
		if x + 1 < TILE_SIZE:
			image.set_pixel(x + 1, y, PALETTE_BARK[2])

static func _add_clearing_plants(image: Image) -> void:
	# Adiciona pequenas plantas e flores
	for i in range(5):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Flor ou planta pequena
		image.set_pixel(x, y, PALETTE_THICK_GRASS[4])  # Highlight verde

static func _add_ancient_moss(image: Image) -> void:
	# Adiciona patches de musgo antigo
	for i in range(6):
		var center_x = randi() % TILE_SIZE
		var center_y = randi() % TILE_SIZE
		
		# Patch circular de musgo
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				var px = center_x + dx
				var py = center_y + dy
				
				if px >= 0 and px < TILE_SIZE and py >= 0 and py < TILE_SIZE:
					var distance = sqrt(dx * dx + dy * dy)
					if distance < 2.0:
						image.set_pixel(px, py, PALETTE_MOSS[2])

static func _add_autumn_leaves(image: Image) -> void:
	# Adiciona folhas individuais de outono
	for i in range(12):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		var leaf_color_index = randi() % PALETTE_AUTUMN.size()
		image.set_pixel(x, y, PALETTE_AUTUMN[leaf_color_index])

# --- Funções de Cálculo ---

static func _get_forest_noise(x: int, y: int) -> float:
	var noise = sin(x * 0.2) * cos(y * 0.3) + sin(x * 0.5) * cos(y * 0.4)
	return (noise + 1.0) * 0.5

static func _get_grass_density(x: int, y: int) -> float:
	var density = sin(x * 0.15) * cos(y * 0.12) * 0.4 + 0.5
	var variation = sin(x * 0.4 + y * 0.3) * 0.3
	return clamp(density + variation, 0.0, 1.0)

static func _get_moss_density(x: int, y: int) -> float:
	var density = cos(x * 0.1) * sin(y * 0.15) * 0.3 + 0.6
	var patches = sin(x * 0.8) * cos(y * 0.7) * 0.2
	return clamp(density + patches, 0.0, 1.0)

static func _get_foliage_density(x: int, y: int) -> float:
	var density = sin(x * 0.25) * cos(y * 0.2) * 0.3 + 0.7
	var wind_effect = sin(x * 0.6 + y * 0.1) * 0.1
	return clamp(density + wind_effect, 0.0, 1.0)
