# Sistema de Background 2.5D para RPG Top-Down
# Coordena todos os tipos de ambiente e elevações
# Autor: Sistema de Design Retro

extends Node
class_name Background2D5System

# --- Enums para Organização ---
enum BiomeType {
	CITY,
	FOREST,
	SWAMP,
	CAVE,
	DESERT,
	DUNGEON,
	MOUNTAIN,
	SNOW,
	LAVA
}

enum ElevationType {
	GROUND_LEVEL,    # Nível do solo (0)
	ELEVATED_LOW,    # Elevação baixa (+1)
	ELEVATED_HIGH,   # Elevação alta (+2)
	UNDERGROUND,     # Subterrâneo (-1)
	DEEP_UNDERGROUND # Subterrâneo profundo (-2)
}

enum TransitionType {
	NONE,
	RAMP_UP,
	RAMP_DOWN,
	STAIRS_UP,
	STAIRS_DOWN,
	LADDER_UP,
	LADDER_DOWN,
	CLIFF_EDGE,
	BRIDGE
}

# --- Constantes do Sistema ---
const TILE_SIZE = 64
const DEPTH_OFFSET = 8  # Pixels de offset para simular profundidade
const SHADOW_ALPHA = 0.3
const HIGHLIGHT_ALPHA = 0.2

# --- Paletas Principais de Cada Bioma ---
const BIOME_PALETTES = {
	BiomeType.CITY: [
		Color("#2C2C2C"),  # Asfalto escuro
		Color("#404040"),  # Concreto
		Color("#555555"),  # Pedra urbana
		Color("#6A6A6A"),  # Metal
		Color("#808080")   # Highlight urbano
	],
	BiomeType.FOREST: [
		Color("#1B5E20"),  # Verde floresta escuro
		Color("#2E7D32"),  # Verde musgo
		Color("#388E3C"),  # Verde folhagem
		Color("#4CAF50"),  # Verde claro
		Color("#66BB6A")   # Verde highlight
	],
	BiomeType.SWAMP: [
		Color("#1B3B1B"),  # Verde pantanoso escuro
		Color("#2D4A2D"),  # Verde lama
		Color("#3E5E3E"),  # Verde murcho
		Color("#4F6F4F"),  # Verde água suja
		Color("#607A60")   # Verde highlight pantano
	],
	BiomeType.CAVE: [
		Color("#1A1A1A"),  # Preto caverna
		Color("#2D2D2D"),  # Cinza rocha escuro
		Color("#404040"),  # Cinza pedra
		Color("#535353"),  # Cinza claro
		Color("#666666")   # Highlight mineral
	],
	BiomeType.DESERT: [
		Color("#8D5524"),  # Areia escura
		Color("#A66633"),  # Areia média
		Color("#BF7F42"),  # Areia clara
		Color("#D89951"),  # Areia highlight
		Color("#F2B360")   # Areia brilhante
	],
	BiomeType.DUNGEON: [
		Color("#0F0F0F"),  # Preto profundo
		Color("#1F1F1F"),  # Cinza muito escuro
		Color("#2F2F2F"),  # Cinza escuro
		Color("#3F3F3F"),  # Cinza médio
		Color("#4F4F4F")   # Cinza highlight
	],
	BiomeType.MOUNTAIN: [
		Color("#37474F"),  # Rocha escura
		Color("#455A64"),  # Pedra montanha
		Color("#546E7A"),  # Granito
		Color("#607D8B"),  # Rocha clara
		Color("#78909C")   # Highlight rochoso
	],
	BiomeType.SNOW: [
		Color("#B0BEC5"),  # Neve suja
		Color("#CFD8DC"),  # Neve normal
		Color("#ECEFF1"),  # Neve limpa
		Color("#F5F5F5"),  # Neve brilhante
		Color("#FFFFFF")   # Neve pura
	],
	BiomeType.LAVA: [
		Color("#1A0A00"),  # Rocha vulcânica
		Color("#330F00"),  # Magma escuro
		Color("#661A00"),  # Lava média
		Color("#CC3300"),  # Lava brilhante
		Color("#FF6600")   # Lava incandescente
	]
}

# --- Função Principal para Criar Background Completo ---
static func create_biome_background(biome: BiomeType, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "Background2D5_" + BiomeType.keys()[biome]
	
	# Calcula quantidade de tiles necessários
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_biome_tile_sprite(biome, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🎨 Background 2.5D ", BiomeType.keys()[biome], " criado: ", world_size)
	return background_node

# --- Função para Criar Tile Individual com Elevação ---
static func _create_biome_tile_sprite(biome: BiomeType, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_biome_tile_texture(biome, elevation, transition)
	
	sprite.texture = texture
	sprite.position = position
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Aplica offset de profundidade para efeito 2.5D
	var depth_y_offset = _get_depth_offset(elevation)
	sprite.position.y += depth_y_offset
	
	# Adiciona sombra para elevações
	if elevation != ElevationType.GROUND_LEVEL:
		_add_elevation_shadow(sprite, elevation)
	
	return sprite

# --- Função para Criar Textura do Tile ---
static func _create_biome_tile_texture(biome: BiomeType, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var palette = BIOME_PALETTES[biome]
	
	# Aplica padrão base do bioma
	_apply_biome_base_pattern(image, palette, biome)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, palette, elevation)
	
	# Aplica transições se necessário
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, palette, transition)
	
	# Adiciona variações específicas do bioma
	_apply_biome_specific_details(image, palette, biome)
	
	return ImageTexture.create_from_image(image)

# --- Funções Auxiliares ---
static func _get_elevation_at(x: int, y: int, elevation_map: Array) -> ElevationType:
	if elevation_map.is_empty():
		return ElevationType.GROUND_LEVEL
	
	if y < elevation_map.size() and x < elevation_map[y].size():
		return elevation_map[y][x]
	
	return ElevationType.GROUND_LEVEL

static func _get_transition_at(x: int, y: int, elevation_map: Array) -> TransitionType:
	# Lógica simplificada - verificar diferenças de elevação entre tiles adjacentes
	var current_elevation = _get_elevation_at(x, y, elevation_map)
	var right_elevation = _get_elevation_at(x + 1, y, elevation_map)
	var down_elevation = _get_elevation_at(x, y + 1, elevation_map)
	
	if right_elevation > current_elevation or down_elevation > current_elevation:
		return TransitionType.RAMP_UP
	elif right_elevation < current_elevation or down_elevation < current_elevation:
		return TransitionType.RAMP_DOWN
	
	return TransitionType.NONE

static func _get_depth_offset(elevation: ElevationType) -> float:
	match elevation:
		ElevationType.ELEVATED_HIGH:
			return -DEPTH_OFFSET * 2
		ElevationType.ELEVATED_LOW:
			return -DEPTH_OFFSET
		ElevationType.GROUND_LEVEL:
			return 0
		ElevationType.UNDERGROUND:
			return DEPTH_OFFSET
		ElevationType.DEEP_UNDERGROUND:
			return DEPTH_OFFSET * 2
		_:
			return 0

static func _add_elevation_shadow(sprite: Sprite2D, elevation: ElevationType) -> void:
	# Cria sombra simples para simular elevação
	var shadow = Sprite2D.new()
	shadow.texture = sprite.texture
	shadow.modulate = Color(0, 0, 0, SHADOW_ALPHA)
	shadow.position = Vector2(2, 2)  # Offset da sombra
	shadow.z_index = sprite.z_index - 1
	sprite.add_child(shadow)

# Estas funções serão implementadas nos arquivos específicos de cada bioma
static func _apply_biome_base_pattern(image: Image, palette: Array, biome: BiomeType) -> void:
	# Implementação básica - será sobrescrita pelos biomas específicos
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var color_index = (x + y) % palette.size()
			image.set_pixel(x, y, palette[color_index])

static func _apply_elevation_effects(image: Image, palette: Array, elevation: ElevationType) -> void:
	# Adiciona efeitos visuais baseados na elevação
	match elevation:
		ElevationType.ELEVATED_HIGH, ElevationType.ELEVATED_LOW:
			# Adiciona highlights nas bordas superiores
			for x in range(TILE_SIZE):
				for y in range(3):  # Primeiras 3 linhas
					var current_color = image.get_pixel(x, y)
					image.set_pixel(x, y, current_color.lightened(HIGHLIGHT_ALPHA))
		
		ElevationType.UNDERGROUND, ElevationType.DEEP_UNDERGROUND:
			# Escurece a imagem toda
			for x in range(TILE_SIZE):
				for y in range(TILE_SIZE):
					var current_color = image.get_pixel(x, y)
					var darkness = 0.3 if elevation == ElevationType.UNDERGROUND else 0.5
					image.set_pixel(x, y, current_color.darkened(darkness))

static func _apply_transition_effects(image: Image, palette: Array, transition: TransitionType) -> void:
	# Adiciona efeitos visuais para transições
	match transition:
		TransitionType.RAMP_UP:
			# Adiciona gradiente ascendente
			for y in range(TILE_SIZE):
				var intensity = float(y) / TILE_SIZE
				for x in range(TILE_SIZE):
					var current_color = image.get_pixel(x, y)
					image.set_pixel(x, y, current_color.lightened(intensity * 0.2))
		
		TransitionType.RAMP_DOWN:
			# Adiciona gradiente descendente
			for y in range(TILE_SIZE):
				var intensity = 1.0 - (float(y) / TILE_SIZE)
				for x in range(TILE_SIZE):
					var current_color = image.get_pixel(x, y)
					image.set_pixel(x, y, current_color.darkened(intensity * 0.2))

static func _apply_biome_specific_details(image: Image, palette: Array, biome: BiomeType) -> void:
	# Será implementado em cada arquivo específico de bioma
	pass
