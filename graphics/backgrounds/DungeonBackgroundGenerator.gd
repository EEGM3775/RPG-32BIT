# Background 2.5D - Ambiente de Dungeon (Masmorras)
# Cria texturas para masmorras escuras e ambientes de chefes

extends Background2D5System
class_name DungeonBackgroundGenerator

# --- Paletas Específicas da Dungeon ---
const PALETTE_DUNGEON_STONE = [
	Color("#0A0A0A"),  # Pedra muito escura
	Color("#151515"),  # Pedra escura
	Color("#202020"),  # Pedra média
	Color("#2B2B2B"),  # Pedra clara
	Color("#363636")   # Pedra highlight
]

const PALETTE_ANCIENT_BRICK = [
	Color("#1A0F0A"),  # Tijolo antigo escuro
	Color("#2A1F1A"),  # Tijolo antigo médio
	Color("#3A2F2A"),  # Tijolo antigo claro
	Color("#4A3F3A"),  # Tijolo antigo highlight
	Color("#5A4F4A")   # Tijolo antigo brilhante
]

const PALETTE_MYSTICAL_RUNES = [
	Color("#0A0A2A"),  # Runa base escura
	Color("#1A1A4A"),  # Runa azul escura
	Color("#2A2A6A"),  # Runa azul média
	Color("#3A3A8A"),  # Runa azul clara
	Color("#4A4AAA")   # Runa azul brilhante
]

const PALETTE_DARK_METAL = [
	Color("#1A1A1A"),  # Metal escuro
	Color("#2A2A2A"),  # Metal oxidado
	Color("#3A3A3A"),  # Metal médio
	Color("#4A4A4A"),  # Metal claro
	Color("#5A5A5A")   # Metal highlight
]

const PALETTE_CORRUPTED = [
	Color("#2A0A0A"),  # Corrupção escura
	Color("#4A1A1A"),  # Corrupção vermelha
	Color("#6A2A2A"),  # Corrupção média
	Color("#8A3A3A"),  # Corrupção clara
	Color("#AA4A4A")   # Corrupção brilhante
]

# --- Variações de Dungeon ---
enum DungeonStyle {
	DARK_CORRIDORS,   # Corredores escuros
	THRONE_ROOM,      # Sala do trono (chefe)
	PRISON_CELLS,     # Celas de prisão
	RITUAL_CHAMBER,   # Câmara ritual
	TREASURE_VAULT,   # Cofre do tesouro
	CRYPT,            # Cripta/cemitério
	TORTURE_CHAMBER,  # Câmara de tortura
	BOSS_ARENA        # Arena do chefe final
}

# --- Função Principal para Criar Dungeon ---
static func create_dungeon_background(dungeon_style: DungeonStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "DungeonBackground_" + DungeonStyle.keys()[dungeon_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_dungeon_tile_sprite(dungeon_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🏰 Background Dungeon criado: ", DungeonStyle.keys()[dungeon_style])
	return background_node

# --- Criação de Tiles da Dungeon ---
static func _create_dungeon_tile_sprite(dungeon_style: DungeonStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_dungeon_tile_texture(dungeon_style, elevation, transition)
	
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

static func _create_dungeon_tile_texture(dungeon_style: DungeonStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplica padrão base baseado no estilo da dungeon
	match dungeon_style:
		DungeonStyle.DARK_CORRIDORS:
			_apply_dark_corridors_pattern(image)
		DungeonStyle.THRONE_ROOM:
			_apply_throne_room_pattern(image)
		DungeonStyle.PRISON_CELLS:
			_apply_prison_cells_pattern(image)
		DungeonStyle.RITUAL_CHAMBER:
			_apply_ritual_chamber_pattern(image)
		DungeonStyle.TREASURE_VAULT:
			_apply_treasure_vault_pattern(image)
		DungeonStyle.CRYPT:
			_apply_crypt_pattern(image)
		DungeonStyle.TORTURE_CHAMBER:
			_apply_torture_chamber_pattern(image)
		DungeonStyle.BOSS_ARENA:
			_apply_boss_arena_pattern(image)
	
	# Aplica efeitos de elevação
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.DUNGEON], elevation)
	
	# Aplica transições
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.DUNGEON], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões Específicos de Cada Área da Dungeon ---

static func _apply_dark_corridors_pattern(image: Image) -> void:
	# Corredores escuros com pedras antigas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var stone_age = _get_stone_age(x, y)
			var color_index = clamp(int(stone_age * PALETTE_DUNGEON_STONE.size()), 0, PALETTE_DUNGEON_STONE.size() - 1)
			var base_color = PALETTE_DUNGEON_STONE[color_index]
			
			# Padrão de pedras irregulares
			var irregularity = sin(x * 0.5) * cos(y * 0.4) * 0.1
			if irregularity > 0:
				base_color = base_color.lightened(irregularity)
			else:
				base_color = base_color.darkened(-irregularity)
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona rachaduras e musgos
	_add_dungeon_wear(image)

static func _apply_throne_room_pattern(image: Image) -> void:
	# Sala do trono com tijolos ornamentados
	var tile_size = 8
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var tile_x = int(x / tile_size)
			var tile_y = int(y / tile_size)
			
			# Padrão de tijolos ornamentados
			var is_ornate = (tile_x + tile_y) % 3 == 0
			var base_color: Color
			
			if is_ornate:
				base_color = PALETTE_ANCIENT_BRICK[3]  # Tijolo ornamentado
			else:
				base_color = PALETTE_ANCIENT_BRICK[1]  # Tijolo normal
			
			# Bordas dos tijolos
			if x % tile_size == 0 or y % tile_size == 0:
				base_color = PALETTE_ANCIENT_BRICK[0]
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona detalhes reais
	_add_royal_details(image)

static func _apply_prison_cells_pattern(image: Image) -> void:
	# Celas com barras de metal
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var is_bar = _is_prison_bar(x, y)
			
			if is_bar:
				# Barra de metal
				var bar_wear = (x + y) % PALETTE_DARK_METAL.size()
				image.set_pixel(x, y, PALETTE_DARK_METAL[bar_wear])
			else:
				# Pedra da cela
				var stone_condition = (x * 2 + y) % PALETTE_DUNGEON_STONE.size()
				image.set_pixel(x, y, PALETTE_DUNGEON_STONE[stone_condition])
	
	# Adiciona correntes e manchas
	_add_prison_details(image)

static func _apply_ritual_chamber_pattern(image: Image) -> void:
	# Câmara ritual com runas místicas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var has_rune = _has_mystical_rune(x, y)
			
			if has_rune:
				# Runa mística
				var rune_power = (x + y * 3) % PALETTE_MYSTICAL_RUNES.size()
				image.set_pixel(x, y, PALETTE_MYSTICAL_RUNES[rune_power])
			else:
				# Pedra ritual
				var ritual_wear = _get_ritual_wear(x, y)
				var color_index = clamp(int(ritual_wear * PALETTE_DUNGEON_STONE.size()), 0, PALETTE_DUNGEON_STONE.size() - 1)
				image.set_pixel(x, y, PALETTE_DUNGEON_STONE[color_index])
	
	# Adiciona círculos rituais
	_add_ritual_circles(image)

static func _apply_treasure_vault_pattern(image: Image) -> void:
	# Cofre do tesouro com pedras preciosas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var has_treasure = _has_treasure_accent(x, y)
			
			if has_treasure:
				# Acento de tesouro (dourado)
				var treasure_quality = (x + y) % 3
				var golden_color = Color.GOLD.darkened(treasure_quality * 0.2)
				image.set_pixel(x, y, golden_color)
			else:
				# Pedra de qualidade
				var stone_quality = _get_vault_stone_quality(x, y)
				var color_index = clamp(int(stone_quality * PALETTE_ANCIENT_BRICK.size()), 0, PALETTE_ANCIENT_BRICK.size() - 1)
				image.set_pixel(x, y, PALETTE_ANCIENT_BRICK[color_index])

static func _apply_crypt_pattern(image: Image) -> void:
	# Cripta com decorações mórbidas
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var decay_level = _get_crypt_decay(x, y)
			var base_color = PALETTE_DUNGEON_STONE[0]  # Muito escuro
			
			# Efeito de decomposição
			if decay_level > 0.7:
				base_color = PALETTE_CORRUPTED[1]  # Mancha de corrupção
			elif decay_level > 0.4:
				base_color = PALETTE_DUNGEON_STONE[1]  # Pedra manchada
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona símbolos mórbidos
	_add_crypt_symbols(image)

static func _apply_torture_chamber_pattern(image: Image) -> void:
	# Câmara de tortura com manchas escuras
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var stain_intensity = _get_stain_intensity(x, y)
			var base_color = PALETTE_DUNGEON_STONE[1]
			
			# Manchas de sangue/ferrugem
			if stain_intensity > 0.6:
				base_color = PALETTE_CORRUPTED[2]  # Mancha escura
			elif stain_intensity > 0.3:
				base_color = base_color.lerp(PALETTE_CORRUPTED[1], 0.3)
			
			image.set_pixel(x, y, base_color)

static func _apply_boss_arena_pattern(image: Image) -> void:
	# Arena do chefe com padrão épico
	var center_x = TILE_SIZE / 2
	var center_y = TILE_SIZE / 2
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_center = sqrt((x - center_x) * (x - center_x) + (y - center_y) * (y - center_y))
			var ring_position = int(distance_from_center / 8) % 3
			
			var base_color: Color
			match ring_position:
				0:
					base_color = PALETTE_ANCIENT_BRICK[4]  # Centro épico
				1:
					base_color = PALETTE_MYSTICAL_RUNES[3]  # Anel místico
				2:
					base_color = PALETTE_DUNGEON_STONE[2]   # Anel externo
				_:
					base_color = PALETTE_DUNGEON_STONE[0]
			
			image.set_pixel(x, y, base_color)
	
	# Adiciona detalhes épicos
	_add_boss_arena_details(image)

# --- Funções de Detalhes da Dungeon ---

static func _add_dungeon_wear(image: Image) -> void:
	# Adiciona rachaduras e desgaste
	for i in range(6):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Rachadura
		image.set_pixel(x, y, PALETTE_DUNGEON_STONE[0])
		if x + 1 < TILE_SIZE:
			image.set_pixel(x + 1, y, PALETTE_DUNGEON_STONE[1])

static func _add_royal_details(image: Image) -> void:
	# Adiciona detalhes reais (brasões, ornamentos)
	for i in range(3):
		var center_x = randi() % (TILE_SIZE - 6) + 3
		var center_y = randi() % (TILE_SIZE - 6) + 3
		
		# Ornamento pequeno
		image.set_pixel(center_x, center_y, PALETTE_ANCIENT_BRICK[4])
		image.set_pixel(center_x + 1, center_y, PALETTE_ANCIENT_BRICK[3])
		image.set_pixel(center_x, center_y + 1, PALETTE_ANCIENT_BRICK[3])

static func _add_prison_details(image: Image) -> void:
	# Adiciona correntes e manchas de prisão
	for i in range(4):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		
		# Corrente ou mancha
		image.set_pixel(x, y, PALETTE_DARK_METAL[0])

static func _add_ritual_circles(image: Image) -> void:
	# Adiciona círculos rituais
	var center_x = TILE_SIZE / 2
	var center_y = TILE_SIZE / 2
	var radius = 16
	
	for angle in range(0, 360, 15):
		var rad = deg_to_rad(angle)
		var x = int(center_x + cos(rad) * radius)
		var y = int(center_y + sin(rad) * radius)
		
		if x >= 0 and x < TILE_SIZE and y >= 0 and y < TILE_SIZE:
			image.set_pixel(x, y, PALETTE_MYSTICAL_RUNES[4])

static func _add_crypt_symbols(image: Image) -> void:
	# Adiciona símbolos mórbidos
	for i in range(3):
		var x = randi() % (TILE_SIZE - 4) + 2
		var y = randi() % (TILE_SIZE - 4) + 2
		
		# Símbolo de caveira ou cruz
		image.set_pixel(x, y, PALETTE_CORRUPTED[3])
		image.set_pixel(x + 1, y + 1, PALETTE_CORRUPTED[2])

static func _add_boss_arena_details(image: Image) -> void:
	# Adiciona detalhes épicos da arena
	# Runas de poder nos cantos
	var corners = [Vector2(4, 4), Vector2(TILE_SIZE-5, 4), Vector2(4, TILE_SIZE-5), Vector2(TILE_SIZE-5, TILE_SIZE-5)]
	
	for corner in corners:
		var x = int(corner.x)
		var y = int(corner.y)
		
		if x >= 0 and x < TILE_SIZE and y >= 0 and y < TILE_SIZE:
			image.set_pixel(x, y, PALETTE_MYSTICAL_RUNES[4])
			image.set_pixel(x + 1, y, PALETTE_MYSTICAL_RUNES[3])
			image.set_pixel(x, y + 1, PALETTE_MYSTICAL_RUNES[3])

# --- Funções de Cálculo da Dungeon ---

static func _get_stone_age(x: int, y: int) -> float:
	var age = sin(x * 0.2) * cos(y * 0.3) * 0.3 + 0.4
	var weathering = sin(x * 0.6) * cos(y * 0.5) * 0.2
	return clamp(age + weathering, 0.0, 1.0)

static func _is_prison_bar(x: int, y: int) -> bool:
	# Barras verticais a cada 8 pixels
	return x % 8 == 0 or x % 8 == 1

static func _has_mystical_rune(x: int, y: int) -> bool:
	var rune_pattern = sin(x * 0.4) * cos(y * 0.3) + sin(x * 0.8) * cos(y * 0.6)
	return rune_pattern > 0.7

static func _get_ritual_wear(x: int, y: int) -> float:
	var wear = cos(x * 0.25) * sin(y * 0.2) * 0.3 + 0.5
	var magic_traces = sin(x * 0.9) * cos(y * 0.7) * 0.2
	return clamp(wear + magic_traces, 0.0, 1.0)

static func _has_treasure_accent(x: int, y: int) -> bool:
	var treasure_pattern = sin(x * 0.6) * cos(y * 0.8) + sin(x * 1.2) * cos(y * 0.4)
	return treasure_pattern > 0.8

static func _get_vault_stone_quality(x: int, y: int) -> float:
	var quality = sin(x * 0.15) * cos(y * 0.18) * 0.4 + 0.6
	var craftsmanship = sin(x * 0.5) * cos(y * 0.4) * 0.2
	return clamp(quality + craftsmanship, 0.0, 1.0)

static func _get_crypt_decay(x: int, y: int) -> float:
	var decay = cos(x * 0.3) * sin(y * 0.4) * 0.4 + 0.3
	var moisture = sin(x * 0.7) * cos(y * 0.6) * 0.3
	return clamp(decay + moisture, 0.0, 1.0)

static func _get_stain_intensity(x: int, y: int) -> float:
	var intensity = sin(x * 0.4) * cos(y * 0.5) * 0.4 + 0.3
	var splatter = sin(x * 1.1) * cos(y * 0.9) * 0.3
	return clamp(intensity + splatter, 0.0, 1.0)
