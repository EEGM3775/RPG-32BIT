# Background 2.5D - Ambiente Urbano/Cidade
# Cria texturas para ambientes de cidade com arquitetura retro

extends Background2D5System
class_name CityBackgroundGenerator

# --- Paletas Específicas da Cidade ---
const PALETTE_ASPHALT = [
	Color("#1A1A1A"),  # Asfalto muito escuro
	Color("#2C2C2C"),  # Asfalto escuro
	Color("#3D3D3D"),  # Asfalto médio
	Color("#4F4F4F"),  # Asfalto claro
	Color("#606060")   # Asfalto highlight
]

const PALETTE_CONCRETE = [
	Color("#404040"),  # Concreto escuro
	Color("#555555"),  # Concreto médio
	Color("#6A6A6A"),  # Concreto claro
	Color("#7F7F7F"),  # Concreto highlight
	Color("#949494")   # Concreto brilhante
]

const PALETTE_BRICK = [
	Color("#8B4513"),  # Tijolo escuro
	Color("#A0522D"),  # Tijolo médio
	Color("#CD853F"),  # Tijolo claro
	Color("#DEB887"),  # Tijolo highlight
	Color("#F5DEB3")   # Tijolo brilhante
]

const PALETTE_METAL = [
	Color("#2F4F4F"),  # Metal oxidado
	Color("#456464"),  # Metal escuro
	Color("#5A7A7A"),  # Metal médio
	Color("#708F8F"),  # Metal claro
	Color("#85A4A4")   # Metal brilhante
]

# --- Variações de Cidade ---
enum CityStyle {
	DOWNTOWN,      # Centro da cidade - prédios altos
	RESIDENTIAL,   # Área residencial - casas
	INDUSTRIAL,    # Zona industrial - fábricas
	COMMERCIAL,    # Área comercial - lojas
	PLAZA,         # Praças e áreas abertas
	ALLEY,         # Becos e ruelas
	ROOFTOP,       # Telhados (elevação alta)
	UNDERGROUND    # Metrô/esgoto (subsolo)
}

# --- Função Principal para Criar Cidade ---
static func create_city_background(city_style: CityStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "CityBackground_" + CityStyle.keys()[city_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_city_tile_sprite(city_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🏙️ Background Cidade criado: ", CityStyle.keys()[city_style])
	return background_node

# --- Criação de Tiles da Cidade ---
static func _create_city_tile_sprite(city_style: CityStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_city_tile_texture(city_style, elevation, transition)
	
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

static func _create_city_tile_texture(city_style: CityStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplica padrão base baseado no estilo da cidade
	match city_style:
		CityStyle.DOWNTOWN:
			_apply_downtown_pattern(image)
		CityStyle.RESIDENTIAL:
			_apply_residential_pattern(image)
		CityStyle.INDUSTRIAL:
			_apply_industrial_pattern(image)
		CityStyle.COMMERCIAL:
			_apply_commercial_pattern(image)
		CityStyle.PLAZA:
			_apply_plaza_pattern(image)
		CityStyle.ALLEY:
			_apply_alley_pattern(image)
		CityStyle.ROOFTOP:
			_apply_rooftop_pattern(image)
		CityStyle.UNDERGROUND:
			_apply_underground_pattern(image)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.CITY], elevation)
	
	# Aplica transições
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.CITY], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões Específicos de Cada Área da Cidade ---

static func _apply_downtown_pattern(image: Image) -> void:
	# Padrão de concreto com linhas de estrutura
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var base_color = PALETTE_CONCRETE[1]
			
			# Linhas estruturais verticais e horizontais
			if x % 16 == 0 or y % 16 == 0:
				base_color = PALETTE_CONCRETE[0]  # Linhas escuras
			elif (x + y) % 8 == 0:
				base_color = PALETTE_CONCRETE[2]  # Variação média
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona detalhes urbanos
	_add_urban_details(image, PALETTE_METAL)

static func _apply_residential_pattern(image: Image) -> void:
	# Padrão de tijolo com variações
	var brick_size = 8
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var brick_x = int(x / brick_size)
			var brick_y = int(y / brick_size)
			var offset = (brick_y % 2) * int(brick_size / 2)
			
			var adjusted_x = (x + offset) % TILE_SIZE
			var brick_id = int(adjusted_x / brick_size) + brick_y * 8
			
			var color_index = brick_id % PALETTE_BRICK.size()
			var base_color = PALETTE_BRICK[color_index]
			
			# Bordas dos tijolos
			if x % brick_size == 0 or y % brick_size == 0:
				base_color = PALETTE_BRICK[0]
			
			image.set_pixel(x, y, base_color)

static func _apply_industrial_pattern(image: Image) -> void:
	# Padrão metálico com chapas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var base_color = PALETTE_METAL[1]
			
			# Chapas metálicas 16x16
			if (x % 16 < 2) or (y % 16 < 2):
				base_color = PALETTE_METAL[0]  # Bordas das chapas
			elif (x + y) % 4 == 0:
				base_color = PALETTE_METAL[2]  # Textura metálica
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona parafusos
	_add_metal_details(image)

static func _apply_commercial_pattern(image: Image) -> void:
	# Padrão misto de concreto e tijolo
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			# Metade tijolo, metade concreto
			if x < TILE_SIZE / 2:
				var color_index = (x + y * 2) % PALETTE_BRICK.size()
				image.set_pixel(x, y, PALETTE_BRICK[color_index])
			else:
				var color_index = (x + y) % PALETTE_CONCRETE.size()
				image.set_pixel(x, y, PALETTE_CONCRETE[color_index])

static func _apply_plaza_pattern(image: Image) -> void:
	# Padrão de ladrilhos de praça
	var tile_size = 8
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var tile_x = int(x / tile_size)
			var tile_y = int(y / tile_size)
			
			# Padrão xadrez de ladrilhos
			var is_light = (tile_x + tile_y) % 2 == 0
			var base_color = PALETTE_CONCRETE[3] if is_light else PALETTE_CONCRETE[1]
			
			# Bordas dos ladrilhos
			if x % tile_size == 0 or y % tile_size == 0:
				base_color = PALETTE_CONCRETE[0]
			
			image.set_pixel(x, y, base_color)

static func _apply_alley_pattern(image: Image) -> void:
	# Padrão de asfalto sujo com manchas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var base_color = PALETTE_ASPHALT[1]
			
			# Manchas e sujeira
			var noise = _get_urban_noise(x, y)
			if noise > 0.7:
				base_color = PALETTE_ASPHALT[0]  # Manchas escuras
			elif noise < 0.3:
				base_color = PALETTE_ASPHALT[2]  # Áreas mais claras
			
			image.set_pixel(x, y, base_color)

static func _apply_rooftop_pattern(image: Image) -> void:
	# Padrão de telhas ou material de telhado
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			# Telhas em padrão escalonado
			var tile_offset = (y / 4) % 2 * 2
			var tile_pattern = (x + tile_offset) % 8
			
			var color_index = clamp(int(tile_pattern / 2), 0, PALETTE_BRICK.size() - 1)
			var base_color = PALETTE_BRICK[color_index]
			
			# Bordas das telhas
			if tile_pattern % 4 == 0:
				base_color = base_color.darkened(0.2)
			
			image.set_pixel(x, y, base_color)

static func _apply_underground_pattern(image: Image) -> void:
	# Padrão de túnel/esgoto
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var base_color = PALETTE_CONCRETE[0]  # Muito escuro
			
			# Padrão de azulejos de metrô
			if (x % 8 == 0) or (y % 8 == 0):
				base_color = PALETTE_CONCRETE[1]
			elif (x + y) % 16 == 0:
				base_color = PALETTE_CONCRETE[2]
			
			image.set_pixel(x, y, base_color)

# --- Funções de Detalhes Urbanos ---

static func _add_urban_details(image: Image, palette: Array) -> void:
	# Adiciona detalhes como grades de ventilação, marcas no chão
	for i in range(3):
		var x = randi() % (TILE_SIZE - 4) + 2
		var y = randi() % (TILE_SIZE - 4) + 2
		
		# Grade de ventilação pequena
		image.set_pixel(x, y, palette[0])
		image.set_pixel(x + 1, y, palette[1])
		image.set_pixel(x, y + 1, palette[1])
		image.set_pixel(x + 1, y + 1, palette[0])

static func _add_metal_details(image: Image) -> void:
	# Adiciona parafusos nos cantos das chapas
	var positions = [
		Vector2(7, 7), Vector2(23, 7), Vector2(39, 7), Vector2(55, 7),
		Vector2(7, 23), Vector2(23, 23), Vector2(39, 23), Vector2(55, 23),
		Vector2(7, 39), Vector2(23, 39), Vector2(39, 39), Vector2(55, 39),
		Vector2(7, 55), Vector2(23, 55), Vector2(39, 55), Vector2(55, 55)
	]
	
	for pos in positions:
		if pos.x < TILE_SIZE and pos.y < TILE_SIZE:
			image.set_pixel(int(pos.x), int(pos.y), PALETTE_METAL[0])

static func _get_urban_noise(x: int, y: int) -> float:
	# Gera ruído para efeitos urbanos (sujeira, manchas)
	var noise = sin(x * 0.3) * cos(y * 0.4) + sin(x * 0.7) * cos(y * 0.2)
	return (noise + 1.0) * 0.5
