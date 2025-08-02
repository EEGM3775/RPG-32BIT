# Background Generator - Sistema Legado Compatível com Background 2.5D
# Este script mantém compatibilidade com o sistema antigo e integra com o novo sistema 2.5D
# RECOMENDADO: Use o novo sistema Background2D5System para projetos novos

extends Node
class_name BackgroundGenerator

# --- Compatibilidade com Sistema Legado ---
# Paletas mantidas para compatibilidade
const PALETTE_GRASS = [
	Color("#1B5E20"),  # Verde muito escuro (sombra)
	Color("#2E7D32"),  # Verde escuro
	Color("#388E3C"),  # Verde médio
	Color("#4CAF50"),  # Verde claro
	Color("#66BB6A")   # Verde highlight
]

const PALETTE_DIRT = [
	Color("#3E2723"),  # Marrom muito escuro
	Color("#5D4037"),  # Marrom escuro
	Color("#6D4C41"),  # Marrom médio
	Color("#8D6E63"),  # Marrom claro
	Color("#A1887F")   # Marrom highlight
]

const PALETTE_STONE = [
	Color("#37474F"),  # Cinza muito escuro
	Color("#455A64"),  # Cinza escuro
	Color("#546E7A"),  # Cinza médio
	Color("#607D8B"),  # Cinza claro
	Color("#78909C")   # Cinza highlight
]

const PALETTE_WATER = [
	Color("#0D47A1"),  # Azul muito escuro
	Color("#1565C0"),  # Azul escuro
	Color("#1976D2"),  # Azul médio
	Color("#1E88E5"),  # Azul claro
	Color("#42A5F5")   # Azul highlight
]

const COLOR_OUTLINE = Color("#212121")
const TILE_SIZE = 64

# --- AVISO: Sistema Atualizado Disponível ---
# Para novos projetos, recomenda-se usar:
# - Background2D5System (sistema principal)
# - CityBackgroundGenerator (ambientes urbanos)
# - ForestBackgroundGenerator (florestas)
# - SwampBackgroundGenerator (pantanos)
# - CaveBackgroundGenerator (cavernas)
# - DesertBackgroundGenerator (desertos)
# - DungeonBackgroundGenerator (masmorras)
# - ExtremeBackgroundGenerator (montanha/neve/lava)

## --- Funções Públicas da Fábrica de Backgrounds ---

# Função estática principal para criar tiles de background
static func create_background_tile(terrain_type: String = "grass", tile_size: int = TILE_SIZE) -> ImageTexture:
	match terrain_type:
		"grass":
			return create_grass_tile(tile_size)
		"dirt":
			return create_dirt_tile(tile_size)
		"stone":
			return create_stone_tile(tile_size)
		"water":
			return create_water_tile(tile_size)
		"mixed":
			return create_mixed_terrain_tile(tile_size)
		_:
			return create_grass_tile(tile_size)  # Fallback

# Função para criar um background completo tileável
static func create_complete_background(world_size: Vector2, terrain_types: Array = ["grass"]) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "RetroBackground"
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var terrain_type = terrain_types[randi() % terrain_types.size()]
			var tile_sprite = _create_background_sprite(pos, terrain_type)
			background_node.add_child(tile_sprite)
	
	print("🎨 Background completo ", world_size, " renderizado processualmente.")
	return background_node

## --- Funções de Geração de Tiles Específicos ---

# Cria tile de grama com variações orgânicas
static func create_grass_tile(tile_size: int) -> ImageTexture:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	for y in range(tile_size):
		for x in range(tile_size):
			var noise = _get_organic_noise(x, y, tile_size)
			var grass_level = _get_grass_density(x, y, tile_size)
			
			var color_index = int(clamp(grass_level * PALETTE_GRASS.size(), 0, PALETTE_GRASS.size() - 1))
			var base_color = PALETTE_GRASS[color_index]
			
			# Adiciona variação com ruído
			if noise > 0.7:
				base_color = base_color.lightened(0.1)
			elif noise < 0.3:
				base_color = base_color.darkened(0.1)
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona detalhes de grama
	_add_grass_details(image, tile_size)
	
	return ImageTexture.create_from_image(image)

# Cria tile de terra com textura realista
static func create_dirt_tile(tile_size: int) -> ImageTexture:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	for y in range(tile_size):
		for x in range(tile_size):
			var _noise = _get_organic_noise(x, y, tile_size)
			var dirt_variation = _get_dirt_pattern(x, y, tile_size)
			
			var color_index = int(clamp(dirt_variation * PALETTE_DIRT.size(), 0, PALETTE_DIRT.size() - 1))
			var base_color = PALETTE_DIRT[color_index]
			
			# Padrão de terra com textura
			if (x + y) % 4 == 0:
				base_color = base_color.darkened(0.05)
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona pedras pequenas
	_add_dirt_details(image, tile_size)
	
	return ImageTexture.create_from_image(image)

# Cria tile de pedra com padrão de tijolos
static func create_stone_tile(tile_size: int) -> ImageTexture:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var brick_size = 8
	
	for y in range(tile_size):
		for x in range(tile_size):
			var _brick_x = int(x * 0.125)  # x / brick_size
			var brick_y = int(y * 0.125)   # y / brick_size
			var offset = (brick_y % 2) * int(brick_size * 0.5)  # Padrão alternado
			
			var adjusted_x = (x + offset) % tile_size
			var brick_id = int(adjusted_x * 0.125) + int(y * 0.125) * 8
			
			var color_index = brick_id % PALETTE_STONE.size()
			var base_color = PALETTE_STONE[color_index]
			
			# Bordas dos tijolos
			if x % brick_size == 0 or y % brick_size == 0:
				base_color = PALETTE_STONE[0]  # Outline escuro
			
			image.set_pixel(x, y, base_color)
	
	return ImageTexture.create_from_image(image)

# Cria tile de água com animação simulada
static func create_water_tile(tile_size: int) -> ImageTexture:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	for y in range(tile_size):
		for x in range(tile_size):
			var wave = sin((x + y) * 0.2) * 0.3
			var ripple = cos(x * 0.15) * sin(y * 0.15) * 0.2
			var water_depth = wave + ripple + 0.5
			
			var color_index = int(clamp(water_depth * PALETTE_WATER.size(), 0, PALETTE_WATER.size() - 1))
			var base_color = PALETTE_WATER[color_index]
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona reflexos
	_add_water_reflections(image, tile_size)
	
	return ImageTexture.create_from_image(image)

# Cria tile misto com transições entre terrenos
static func create_mixed_terrain_tile(tile_size: int) -> ImageTexture:
	var image = Image.create(tile_size, tile_size, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	var center_x = tile_size * 0.5
	var center_y = tile_size * 0.5

	for y in range(tile_size):
		for x in range(tile_size):
			var distance_from_center = sqrt((x - center_x) * (x - center_x) + (y - center_y) * (y - center_y))
			var normalized_distance = distance_from_center / (tile_size * 0.7)
			
			var color: Color
			if normalized_distance < 0.3:
				# Centro: grama
				color = PALETTE_GRASS[2]
			elif normalized_distance < 0.6:
				# Transição: grama escura
				color = PALETTE_GRASS[1]
			else:
				# Borda: terra
				color = PALETTE_DIRT[1]
			
			# Adiciona ruído para transição orgânica
			var noise = _get_organic_noise(x, y, tile_size)
			if noise > 0.8:
				color = color.lightened(0.1)
			elif noise < 0.2:
				color = color.darkened(0.1)
			
			image.set_pixel(x, y, color)
	
	return ImageTexture.create_from_image(image)

## --- Funções Auxiliares Privadas ---

# Gera ruído orgânico para variações naturais
static func _get_organic_noise(x: int, y: int, scale: int) -> float:
	var noise_x = float(x) / scale * 6.28
	var noise_y = float(y) / scale * 6.28
	return (sin(noise_x) * cos(noise_y) + sin(noise_x * 2.3) * cos(noise_y * 1.7)) * 0.5 + 0.5

# Calcula densidade de grama baseada na posição
static func _get_grass_density(x: int, y: int, _scale: int) -> float:
	var density = sin(x * 0.1) * cos(y * 0.1) * 0.3 + 0.5
	var variation = sin(x * 0.3 + y * 0.2) * 0.2
	return clamp(density + variation, 0.0, 1.0)

# Calcula padrão de variação da terra
static func _get_dirt_pattern(x: int, y: int, _scale: int) -> float:
	var pattern = (x + y * 3) % 7 / 6.0
	var noise = sin(x * 0.2) * cos(y * 0.25) * 0.2
	return clamp(pattern + noise, 0.0, 1.0)

# Adiciona detalhes específicos da grama
static func _add_grass_details(image: Image, tile_size: int) -> void:
	# Pequenos tufos de grama
	for i in range(8):
		var x = randi() % tile_size
		var y = randi() % tile_size
		if x > 0 and x < tile_size - 1 and y > 0 and y < tile_size - 1:
			image.set_pixel(x, y, PALETTE_GRASS[4])  # Highlight
			image.set_pixel(x, y + 1, PALETTE_GRASS[3])

# Adiciona detalhes específicos da terra
static func _add_dirt_details(image: Image, tile_size: int) -> void:
	# Pequenas pedras
	for i in range(5):
		var x = randi() % tile_size
		var y = randi() % tile_size
		if x > 1 and x < tile_size - 2 and y > 1 and y < tile_size - 2:
			image.set_pixel(x, y, PALETTE_STONE[1])
			image.set_pixel(x + 1, y, PALETTE_STONE[0])

# Adiciona reflexos na água
static func _add_water_reflections(image: Image, tile_size: int) -> void:
	# Pontos de luz na água
	for i in range(6):
		var x = randi() % tile_size
		var y = randi() % tile_size
		if x > 0 and x < tile_size - 1 and y > 0 and y < tile_size - 1:
			image.set_pixel(x, y, PALETTE_WATER[4])  # Highlight

# Cria sprite individual para um tile
static func _create_background_sprite(position: Vector2, terrain_type: String) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = create_background_tile(terrain_type, TILE_SIZE)
	
	sprite.texture = texture
	sprite.position = position
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	return sprite
