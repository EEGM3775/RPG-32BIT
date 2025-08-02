# Background 2.5D - Ambiente de Deserto
# Cria texturas para ambientes áridos e arenosos

extends Background2D5System
class_name DesertBackgroundGenerator

# --- Paletas Específicas do Deserto ---
const PALETTE_SAND = [
	Color("#8D5524"),  # Areia escura
	Color("#A66633"),  # Areia média escura
	Color("#BF7F42"),  # Areia média
	Color("#D89951"),  # Areia clara
	Color("#F2B360")   # Areia dourada
]

const PALETTE_DUNES = [
	Color("#7A4A1F"),  # Duna sombra
	Color("#8D5524"),  # Duna escura
	Color("#A66633"),  # Duna média
	Color("#BF7F42"),  # Duna iluminada
	Color("#D89951")   # Duna highlight
]

const PALETTE_ROCKS = [
	Color("#4A3E36"),  # Rocha desértica escura
	Color("#5D4F45"),  # Rocha média
	Color("#706054"),  # Rocha clara
	Color("#837163"),  # Rocha iluminada
	Color("#968272")   # Rocha highlight
]

const PALETTE_OASIS = [
	Color("#1B4F3B"),  # Água oásis escura
	Color("#2E6B4F"),  # Água oásis média
	Color("#418763"),  # Água oásis clara
	Color("#54A377"),  # Água oásis brilhante
	Color("#67BF8B")   # Água oásis highlight
]

const PALETTE_CACTUS = [
	Color("#2D5016"),  # Verde cactus escuro
	Color("#3E6B22"),  # Verde cactus médio
	Color("#4F862E"),  # Verde cactus claro
	Color("#60A13A"),  # Verde cactus brilhante
	Color("#71BC46")   # Verde cactus highlight
]

# --- Variações de Deserto ---
enum DesertStyle {
	SAND_DUNES,      # Dunas de areia
	ROCKY_DESERT,    # Deserto rochoso
	OASIS,           # Oásis com água
	SALT_FLATS,      # Planícies de sal
	CANYON_FLOOR,    # Chão de canyon
	BADLANDS,        # Terras áridas
	SANDSTORM_AREA,  # Área de tempestade de areia
	ANCIENT_RUINS    # Ruínas antigas no deserto
}

# --- Função Principal para Criar Deserto ---
static func create_desert_background(desert_style: DesertStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "DesertBackground_" + DesertStyle.keys()[desert_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_desert_tile_sprite(desert_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🏜️ Background Deserto criado: ", DesertStyle.keys()[desert_style])
	return background_node

# --- Criação de Tiles do Deserto ---
static func _create_desert_tile_sprite(desert_style: DesertStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_desert_tile_texture(desert_style, elevation, transition)
	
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

static func _create_desert_tile_texture(desert_style: DesertStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplica padrão base baseado no estilo do deserto
	match desert_style:
		DesertStyle.SAND_DUNES:
			_apply_sand_dunes_pattern(image)
		DesertStyle.ROCKY_DESERT:
			_apply_rocky_desert_pattern(image)
		DesertStyle.OASIS:
			_apply_oasis_pattern(image)
		DesertStyle.SALT_FLATS:
			_apply_salt_flats_pattern(image)
		DesertStyle.CANYON_FLOOR:
			_apply_canyon_floor_pattern(image)
		DesertStyle.BADLANDS:
			_apply_badlands_pattern(image)
		DesertStyle.SANDSTORM_AREA:
			_apply_sandstorm_area_pattern(image)
		DesertStyle.ANCIENT_RUINS:
			_apply_ancient_ruins_pattern(image)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.DESERT], elevation)
	
	# Aplica transições
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.DESERT], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões Específicos de Cada Área do Deserto ---

static func _apply_sand_dunes_pattern(image: Image) -> void:
	# Dunas com ondulações suaves
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var dune_height = _get_dune_height(x, y)
			var color_index = clamp(int(dune_height * PALETTE_DUNES.size()), 0, PALETTE_DUNES.size() - 1)
			var base_color = PALETTE_DUNES[color_index]
			
			# Adiciona efeito de vento na areia
			var wind_effect = sin(x * 0.3 + y * 0.1) * 0.1
			if wind_effect > 0:
				base_color = base_color.lightened(wind_effect)
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona trilhas de vento
	_add_wind_trails(image)

static func _apply_rocky_desert_pattern(image: Image) -> void:
	# Deserto com afloramentos rochosos
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var is_rock = _is_rock_formation(x, y)
			
			if is_rock:
				# Formação rochosa
				var rock_type = (x + y * 2) % PALETTE_ROCKS.size()
				image.set_pixel(x, y, PALETTE_ROCKS[rock_type])
			else:
				# Areia entre as rochas
				var sand_variation = (x * 3 + y) % PALETTE_SAND.size()
				image.set_pixel(x, y, PALETTE_SAND[sand_variation])
	
	# Adiciona erosão nas rochas
	_add_rock_erosion(image)

static func _apply_oasis_pattern(image: Image) -> void:
	# Oásis com água no centro
	var oasis_center_x = TILE_SIZE / 2
	var oasis_center_y = TILE_SIZE / 2
	var water_radius = TILE_SIZE / 4
	var vegetation_radius = TILE_SIZE / 3
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_center = sqrt((x - oasis_center_x) * (x - oasis_center_x) + (y - oasis_center_y) * (y - oasis_center_y))
			
			if distance_from_center < water_radius:
				# Água do oásis
				var water_depth = 1.0 - (distance_from_center / water_radius)
				var color_index = clamp(int(water_depth * PALETTE_OASIS.size()), 0, PALETTE_OASIS.size() - 1)
				image.set_pixel(x, y, PALETTE_OASIS[color_index])
			elif distance_from_center < vegetation_radius:
				# Vegetação ao redor
				var vegetation_density = 1.0 - ((distance_from_center - water_radius) / (vegetation_radius - water_radius))
				var color_index = clamp(int(vegetation_density * PALETTE_CACTUS.size()), 0, PALETTE_CACTUS.size() - 1)
				image.set_pixel(x, y, PALETTE_CACTUS[color_index])
			else:
				# Areia circundante
				var sand_distance = distance_from_center - vegetation_radius
				var color_index = clamp(int(sand_distance * 0.1), 0, PALETTE_SAND.size() - 1)
				image.set_pixel(x, y, PALETTE_SAND[color_index])

static func _apply_salt_flats_pattern(image: Image) -> void:
	# Planícies de sal com cristalizações
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var salt_pattern = _get_salt_crystallization(x, y)
			var base_color = Color.WHITE
			
			# Variações de sal
			if salt_pattern > 0.8:
				base_color = Color.WHITE  # Sal puro
			elif salt_pattern > 0.5:
				base_color = Color.WHITE.darkened(0.1)  # Sal sujo
			elif salt_pattern > 0.2:
				base_color = PALETTE_SAND[4].lerp(Color.WHITE, 0.7)  # Areia salgada
			else:
				base_color = PALETTE_SAND[3]  # Areia normal
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona padrões de cristalização
	_add_salt_crystals(image)

static func _apply_canyon_floor_pattern(image: Image) -> void:
	# Chão de canyon com sedimentos estratificados
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			# Camadas sedimentares
			var layer = int(y / 8) % 3
			var base_color: Color
			
			match layer:
				0:
					base_color = PALETTE_ROCKS[1]  # Camada rochosa
				1:
					base_color = PALETTE_SAND[2]   # Camada arenosa
				2:
					base_color = PALETTE_ROCKS[3]  # Camada clara
				_:
					base_color = PALETTE_SAND[1]
			
			# Adiciona erosão horizontal
			var erosion = sin(x * 0.4) * 0.1
			if erosion > 0:
				base_color = base_color.lightened(erosion)
			
			image.set_pixel(x, y, base_color)

static func _apply_badlands_pattern(image: Image) -> void:
	# Terras áridas com solo rachado
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var crack_pattern = _get_crack_pattern(x, y)
			var base_color = PALETTE_SAND[1]  # Solo árido
			
			# Rachaduras no solo
			if crack_pattern > 0.9:
				base_color = PALETTE_ROCKS[0]  # Rachadura profunda
			elif crack_pattern > 0.7:
				base_color = PALETTE_SAND[0]   # Rachadura superficial
			
			# Variação de aridez
			var dryness = sin(x * 0.2) * cos(y * 0.3)
			if dryness > 0.5:
				base_color = base_color.darkened(0.1)
			
			image.set_pixel(x, y, base_color)

static func _apply_sandstorm_area_pattern(image: Image) -> void:
	# Área afetada por tempestade de areia
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var storm_intensity = _get_storm_intensity(x, y)
			var base_color = PALETTE_SAND[2]
			
			# Efeito de areia em movimento
			base_color = base_color.lerp(Color.YELLOW, storm_intensity * 0.2)
			
			# Variação por vento
			var wind_direction = sin(x * 0.8 + y * 0.2)
			if wind_direction > 0.3:
				base_color = base_color.lightened(0.1)
			
			image.set_pixel(x, y, base_color)

static func _apply_ancient_ruins_pattern(image: Image) -> void:
	# Ruínas antigas parcialmente enterradas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var is_ruin = _is_ruin_fragment(x, y)
			
			if is_ruin:
				# Fragmento de ruína
				var ruin_age = (x + y * 4) % 5
				var base_color = PALETTE_ROCKS[2].darkened(ruin_age * 0.1)
				image.set_pixel(x, y, base_color)
			else:
				# Areia cobrindo as ruínas
				var burial_level = _get_burial_level(x, y)
				var color_index = clamp(int(burial_level * PALETTE_SAND.size()), 0, PALETTE_SAND.size() - 1)
				image.set_pixel(x, y, PALETTE_SAND[color_index])

# --- Funções de Detalhes do Deserto ---

static func _add_wind_trails(image: Image) -> void:
	# Adiciona trilhas deixadas pelo vento
	for i in range(4):
		var start_x = randi() % TILE_SIZE
		var start_y = randi() % (TILE_SIZE / 2)
		
		# Trilha diagonal do vento
		for j in range(8):
			var trail_x = start_x + j
			var trail_y = start_y + j / 2
			
			if trail_x < TILE_SIZE and trail_y < TILE_SIZE:
				image.set_pixel(trail_x, trail_y, PALETTE_SAND[0])

static func _add_rock_erosion(image: Image) -> void:
	# Adiciona marcas de erosão nas rochas
	for i in range(6):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		if _is_rock_formation(x, y):
			# Marca de erosão
			image.set_pixel(x, y, PALETTE_ROCKS[0])

static func _add_salt_crystals(image: Image) -> void:
	# Adiciona cristais de sal
	for i in range(8):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Cristal de sal
		image.set_pixel(x, y, Color.WHITE)
		if x + 1 < TILE_SIZE:
			image.set_pixel(x + 1, y, Color.WHITE.darkened(0.1))

# --- Funções de Cálculo do Deserto ---

static func _get_dune_height(x: int, y: int) -> float:
	var height = sin(x * 0.1) * cos(y * 0.15) * 0.4 + 0.5
	var ripples = sin(x * 0.6) * cos(y * 0.4) * 0.2
	return clamp(height + ripples, 0.0, 1.0)

static func _is_rock_formation(x: int, y: int) -> bool:
	var rock_noise = sin(x * 0.3) * cos(y * 0.4) + sin(x * 0.7) * cos(y * 0.5)
	return rock_noise > 0.4

static func _get_salt_crystallization(x: int, y: int) -> float:
	var crystallization = cos(x * 0.2) * sin(y * 0.25) * 0.4 + 0.5
	var patches = sin(x * 0.8) * cos(y * 0.6) * 0.3
	return clamp(crystallization + patches, 0.0, 1.0)

static func _get_crack_pattern(x: int, y: int) -> float:
	var main_crack = abs(sin(x * 0.1) * cos(y * 0.1))
	var small_cracks = sin(x * 0.5) * cos(y * 0.7) * 0.3
	return clamp(main_crack + small_cracks, 0.0, 1.0)

static func _get_storm_intensity(x: int, y: int) -> float:
	var intensity = sin(x * 0.12) * cos(y * 0.08) * 0.4 + 0.6
	var gusts = sin(x * 0.9) * cos(y * 0.3) * 0.2
	return clamp(intensity + gusts, 0.0, 1.0)

static func _is_ruin_fragment(x: int, y: int) -> bool:
	var ruin_pattern = sin(x * 0.25) * cos(y * 0.3) + sin(x * 0.6) * cos(y * 0.8)
	return ruin_pattern > 0.6

static func _get_burial_level(x: int, y: int) -> float:
	var burial = cos(x * 0.15) * sin(y * 0.2) * 0.3 + 0.4
	var drifts = sin(x * 0.4) * cos(y * 0.5) * 0.3
	return clamp(burial + drifts, 0.0, 1.0)
