# Background 2.5D - Ambientes de Montanha, Neve e Lava
# Cria texturas para os três biomas extremos restantes

extends Background2D5System
class_name ExtremeBackgroundGenerator

# --- Paletas Específicas dos Ambientes Extremos ---

# Paletas de Montanha
const PALETTE_MOUNTAIN_ROCK = [
	Color("#2F2F2F"),  # Rocha montanha escura
	Color("#404040"),  # Rocha granito
	Color("#515151"),  # Rocha clara
	Color("#626262"),  # Rocha iluminada
	Color("#737373")   # Rocha highlight
]

const PALETTE_MOUNTAIN_SOIL = [
	Color("#3A2F2A"),  # Solo montanhoso escuro
	Color("#4A3F3A"),  # Solo pedregoso
	Color("#5A4F4A"),  # Solo claro
	Color("#6A5F5A"),  # Solo seco
	Color("#7A6F6A")   # Solo highlight
]

# Paletas de Neve
const PALETTE_SNOW = [
	Color("#B0BEC5"),  # Neve suja
	Color("#CFD8DC"),  # Neve normal
	Color("#ECEFF1"),  # Neve limpa
	Color("#F5F5F5"),  # Neve fresca
	Color("#FFFFFF")   # Neve pura
]

const PALETTE_ICE = [
	Color("#81C784"),  # Gelo esverdeado escuro
	Color("#A5D6A7"),  # Gelo claro
	Color("#C8E6C9"),  # Gelo cristalino
	Color("#E8F5E8"),  # Gelo puro claro
	Color("#F1F8E9")   # Gelo highlight
]

# Paletas de Lava
const PALETTE_LAVA_ROCK = [
	Color("#1A0A00"),  # Rocha vulcânica
	Color("#2A1500"),  # Basalto escuro
	Color("#3A2000"),  # Rocha ígnea
	Color("#4A2B00"),  # Rocha queimada
	Color("#5A3600")   # Rocha highlight
]

const PALETTE_LAVA_FLOW = [
	Color("#330F00"),  # Lava resfriada
	Color("#661A00"),  # Lava escura
	Color("#CC3300"),  # Lava ativa
	Color("#FF6600"),  # Lava brilhante
	Color("#FFAA00")   # Lava incandescente
]

# --- Enums para os Três Biomas ---
enum MountainStyle {
	ROCKY_PEAKS,      # Picos rochosos
	MOUNTAIN_PATH,    # Trilha na montanha
	CLIFF_FACE,       # Face do penhasco
	ALPINE_MEADOW,    # Prado alpino
	SCREE_SLOPE,      # Encosta de cascalho
	CAVE_ENTRANCE     # Entrada de caverna
}

enum SnowStyle {
	FRESH_SNOW,       # Neve fresca
	PACKED_SNOW,      # Neve compactada
	ICY_SURFACE,      # Superfície gelada
	BLIZZARD_AREA,    # Área de nevasca
	FROZEN_LAKE,      # Lago congelado
	AVALANCHE_DEBRIS  # Detritos de avalanche
}

enum LavaStyle {
	COOLING_LAVA,     # Lava resfriando
	ACTIVE_FLOW,      # Fluxo ativo
	LAVA_TUBES,       # Tubos de lava
	VOLCANIC_ASH,     # Cinza vulcânica
	PUMICE_FIELD,     # Campo de pedra-pomes
	MAGMA_CHAMBER     # Câmara de magma
}

# --- Funções Principais para Criar os Três Biomas ---

static func create_mountain_background(mountain_style: MountainStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "MountainBackground_" + MountainStyle.keys()[mountain_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_mountain_tile_sprite(mountain_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("⛰️ Background Montanha criado: ", MountainStyle.keys()[mountain_style])
	return background_node

static func create_snow_background(snow_style: SnowStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "SnowBackground_" + SnowStyle.keys()[snow_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_snow_tile_sprite(snow_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("❄️ Background Neve criado: ", SnowStyle.keys()[snow_style])
	return background_node

static func create_lava_background(lava_style: LavaStyle, world_size: Vector2, elevation_map: Array = []) -> Node2D:
	var background_node = Node2D.new()
	background_node.name = "LavaBackground_" + LavaStyle.keys()[lava_style]
	
	var tiles_x = int(world_size.x / TILE_SIZE) + 2
	var tiles_y = int(world_size.y / TILE_SIZE) + 2
	var start_x = int(-(tiles_x * TILE_SIZE) * 0.5)
	var start_y = int(-(tiles_y * TILE_SIZE) * 0.5)
	
	for y in range(tiles_y):
		for x in range(tiles_x):
			var pos = Vector2(start_x + x * TILE_SIZE, start_y + y * TILE_SIZE)
			var elevation = _get_elevation_at(x, y, elevation_map)
			var transition = _get_transition_at(x, y, elevation_map)
			
			var tile_sprite = _create_lava_tile_sprite(lava_style, pos, elevation, transition)
			background_node.add_child(tile_sprite)
	
	print("🌋 Background Lava criado: ", LavaStyle.keys()[lava_style])
	return background_node

# --- Criação de Sprites ---

static func _create_mountain_tile_sprite(mountain_style: MountainStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_mountain_tile_texture(mountain_style, elevation, transition)
	
	sprite.texture = texture
	sprite.position = position
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var depth_y_offset = _get_depth_offset(elevation)
	sprite.position.y += depth_y_offset
	
	if elevation != ElevationType.GROUND_LEVEL:
		_add_elevation_shadow(sprite, elevation)
	
	return sprite

static func _create_snow_tile_sprite(snow_style: SnowStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_snow_tile_texture(snow_style, elevation, transition)
	
	sprite.texture = texture
	sprite.position = position
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var depth_y_offset = _get_depth_offset(elevation)
	sprite.position.y += depth_y_offset
	
	if elevation != ElevationType.GROUND_LEVEL:
		_add_elevation_shadow(sprite, elevation)
	
	return sprite

static func _create_lava_tile_sprite(lava_style: LavaStyle, position: Vector2, elevation: ElevationType, transition: TransitionType) -> Sprite2D:
	var sprite = Sprite2D.new()
	var texture = _create_lava_tile_texture(lava_style, elevation, transition)
	
	sprite.texture = texture
	sprite.position = position
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	var depth_y_offset = _get_depth_offset(elevation)
	sprite.position.y += depth_y_offset
	
	if elevation != ElevationType.GROUND_LEVEL:
		_add_elevation_shadow(sprite, elevation)
	
	return sprite

# --- Criação de Texturas - MONTANHA ---

static func _create_mountain_tile_texture(mountain_style: MountainStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	match mountain_style:
		MountainStyle.ROCKY_PEAKS:
			_apply_rocky_peaks_pattern(image)
		MountainStyle.MOUNTAIN_PATH:
			_apply_mountain_path_pattern(image)
		MountainStyle.CLIFF_FACE:
			_apply_cliff_face_pattern(image)
		MountainStyle.ALPINE_MEADOW:
			_apply_alpine_meadow_pattern(image)
		MountainStyle.SCREE_SLOPE:
			_apply_scree_slope_pattern(image)
		MountainStyle.CAVE_ENTRANCE:
			_apply_cave_entrance_pattern(image)
	
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.MOUNTAIN], elevation)
	
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.MOUNTAIN], transition)
	
	return ImageTexture.create_from_image(image)

# --- Criação de Texturas - NEVE ---

static func _create_snow_tile_texture(snow_style: SnowStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	match snow_style:
		SnowStyle.FRESH_SNOW:
			_apply_fresh_snow_pattern(image)
		SnowStyle.PACKED_SNOW:
			_apply_packed_snow_pattern(image)
		SnowStyle.ICY_SURFACE:
			_apply_icy_surface_pattern(image)
		SnowStyle.BLIZZARD_AREA:
			_apply_blizzard_area_pattern(image)
		SnowStyle.FROZEN_LAKE:
			_apply_frozen_lake_pattern(image)
		SnowStyle.AVALANCHE_DEBRIS:
			_apply_avalanche_debris_pattern(image)
	
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.SNOW], elevation)
	
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.SNOW], transition)
	
	return ImageTexture.create_from_image(image)

# --- Criação de Texturas - LAVA ---

static func _create_lava_tile_texture(lava_style: LavaStyle, elevation: ElevationType, transition: TransitionType) -> ImageTexture:
	var image = Image.create(TILE_SIZE, TILE_SIZE, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	match lava_style:
		LavaStyle.COOLING_LAVA:
			_apply_cooling_lava_pattern(image)
		LavaStyle.ACTIVE_FLOW:
			_apply_active_flow_pattern(image)
		LavaStyle.LAVA_TUBES:
			_apply_lava_tubes_pattern(image)
		LavaStyle.VOLCANIC_ASH:
			_apply_volcanic_ash_pattern(image)
		LavaStyle.PUMICE_FIELD:
			_apply_pumice_field_pattern(image)
		LavaStyle.MAGMA_CHAMBER:
			_apply_magma_chamber_pattern(image)
	
	_apply_elevation_effects(image, BIOME_PALETTES[BiomeType.LAVA], elevation)
	
	if transition != TransitionType.NONE:
		_apply_transition_effects(image, BIOME_PALETTES[BiomeType.LAVA], transition)
	
	return ImageTexture.create_from_image(image)

# --- Padrões de Montanha ---

static func _apply_rocky_peaks_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var rock_hardness = _get_rock_hardness(x, y)
			var color_index = clamp(int(rock_hardness * PALETTE_MOUNTAIN_ROCK.size()), 0, PALETTE_MOUNTAIN_ROCK.size() - 1)
			image.set_pixel(x, y, PALETTE_MOUNTAIN_ROCK[color_index])
	
	_add_rock_cracks(image)

static func _apply_mountain_path_pattern(image: Image) -> void:
	var path_width = TILE_SIZE / 4
	var path_center = TILE_SIZE / 2
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_path = abs(x - path_center)
			
			if distance_from_path < path_width / 2:
				var soil_type = (x + y * 2) % PALETTE_MOUNTAIN_SOIL.size()
				image.set_pixel(x, y, PALETTE_MOUNTAIN_SOIL[soil_type])
			else:
				var rock_type = (x + y) % PALETTE_MOUNTAIN_ROCK.size()
				image.set_pixel(x, y, PALETTE_MOUNTAIN_ROCK[rock_type])

static func _apply_cliff_face_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var cliff_layer = int(y / 8) % PALETTE_MOUNTAIN_ROCK.size()
			var base_color = PALETTE_MOUNTAIN_ROCK[cliff_layer]
			
			var erosion = sin(x * 0.5) * 0.1
			if erosion > 0:
				base_color = base_color.lightened(erosion)
			
			image.set_pixel(x, y, base_color)

static func _apply_alpine_meadow_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var vegetation = _get_alpine_vegetation(x, y)
			if vegetation > 0.5:
				image.set_pixel(x, y, Color.GREEN.darkened(0.3))
			else:
				var soil_type = (x + y) % PALETTE_MOUNTAIN_SOIL.size()
				image.set_pixel(x, y, PALETTE_MOUNTAIN_SOIL[soil_type])

static func _apply_scree_slope_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var scree_size = _get_scree_size(x, y)
			var color_index = clamp(int(scree_size * PALETTE_MOUNTAIN_ROCK.size()), 0, PALETTE_MOUNTAIN_ROCK.size() - 1)
			image.set_pixel(x, y, PALETTE_MOUNTAIN_ROCK[color_index])

static func _apply_cave_entrance_pattern(image: Image) -> void:
	var cave_center_x = TILE_SIZE / 2
	var cave_center_y = TILE_SIZE / 2
	var cave_radius = TILE_SIZE / 3
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance = sqrt((x - cave_center_x) * (x - cave_center_x) + (y - cave_center_y) * (y - cave_center_y))
			
			if distance < cave_radius:
				var darkness = distance / cave_radius
				image.set_pixel(x, y, Color.BLACK.lightened(darkness * 0.3))
			else:
				var rock_type = (x + y) % PALETTE_MOUNTAIN_ROCK.size()
				image.set_pixel(x, y, PALETTE_MOUNTAIN_ROCK[rock_type])

# --- Padrões de Neve ---

static func _apply_fresh_snow_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var snow_depth = _get_snow_depth(x, y)
			var color_index = clamp(int(snow_depth * PALETTE_SNOW.size()), 0, PALETTE_SNOW.size() - 1)
			image.set_pixel(x, y, PALETTE_SNOW[color_index])
	
	_add_snow_sparkles(image)

static func _apply_packed_snow_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var compaction = _get_snow_compaction(x, y)
			var color_index = clamp(int((1.0 - compaction) * PALETTE_SNOW.size()), 0, PALETTE_SNOW.size() - 1)
			image.set_pixel(x, y, PALETTE_SNOW[color_index])

static func _apply_icy_surface_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var ice_thickness = _get_ice_thickness(x, y)
			var color_index = clamp(int(ice_thickness * PALETTE_ICE.size()), 0, PALETTE_ICE.size() - 1)
			image.set_pixel(x, y, PALETTE_ICE[color_index])
	
	_add_ice_reflections(image)

static func _apply_blizzard_area_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var wind_effect = _get_wind_effect(x, y)
			var base_color = PALETTE_SNOW[1]
			base_color = base_color.lerp(Color.WHITE, wind_effect * 0.5)
			image.set_pixel(x, y, base_color)

static func _apply_frozen_lake_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var ice_clarity = _get_ice_clarity(x, y)
			var color_index = clamp(int(ice_clarity * PALETTE_ICE.size()), 0, PALETTE_ICE.size() - 1)
			image.set_pixel(x, y, PALETTE_ICE[color_index])

static func _apply_avalanche_debris_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var debris_type = _get_avalanche_debris(x, y)
			if debris_type > 0.7:
				image.set_pixel(x, y, PALETTE_MOUNTAIN_ROCK[1])
			elif debris_type > 0.3:
				image.set_pixel(x, y, PALETTE_SNOW[0])
			else:
				image.set_pixel(x, y, PALETTE_SNOW[2])

# --- Padrões de Lava ---

static func _apply_cooling_lava_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var cooling_stage = _get_cooling_stage(x, y)
			var color_index = clamp(int(cooling_stage * PALETTE_LAVA_ROCK.size()), 0, PALETTE_LAVA_ROCK.size() - 1)
			image.set_pixel(x, y, PALETTE_LAVA_ROCK[color_index])

static func _apply_active_flow_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var lava_activity = _get_lava_activity(x, y)
			var color_index = clamp(int(lava_activity * PALETTE_LAVA_FLOW.size()), 0, PALETTE_LAVA_FLOW.size() - 1)
			image.set_pixel(x, y, PALETTE_LAVA_FLOW[color_index])
	
	_add_lava_bubbles(image)

static func _apply_lava_tubes_pattern(image: Image) -> void:
	var tube_width = TILE_SIZE / 3
	var tube_center = TILE_SIZE / 2
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance_from_tube = abs(x - tube_center)
			
			if distance_from_tube < tube_width / 2:
				var tube_heat = 1.0 - (distance_from_tube / (tube_width / 2))
				var color_index = clamp(int(tube_heat * PALETTE_LAVA_FLOW.size()), 0, PALETTE_LAVA_FLOW.size() - 1)
				image.set_pixel(x, y, PALETTE_LAVA_FLOW[color_index])
			else:
				image.set_pixel(x, y, PALETTE_LAVA_ROCK[0])

static func _apply_volcanic_ash_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var ash_density = _get_ash_density(x, y)
			var ash_color = Color.GRAY.darkened(ash_density * 0.5)
			image.set_pixel(x, y, ash_color)

static func _apply_pumice_field_pattern(image: Image) -> void:
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var pumice_size = _get_pumice_size(x, y)
			var base_color = PALETTE_LAVA_ROCK[2].lightened(pumice_size * 0.3)
			image.set_pixel(x, y, base_color)

static func _apply_magma_chamber_pattern(image: Image) -> void:
	var center_x = TILE_SIZE / 2
	var center_y = TILE_SIZE / 2
	
	for y in range(TILE_SIZE):
		for x in range(TILE_SIZE):
			var distance = sqrt((x - center_x) * (x - center_x) + (y - center_y) * (y - center_y))
			var heat_intensity = 1.0 - (distance / (TILE_SIZE * 0.7))
			heat_intensity = clamp(heat_intensity, 0.0, 1.0)
			
			var color_index = clamp(int(heat_intensity * PALETTE_LAVA_FLOW.size()), 0, PALETTE_LAVA_FLOW.size() - 1)
			image.set_pixel(x, y, PALETTE_LAVA_FLOW[color_index])

# --- Funções de Detalhes ---

static func _add_rock_cracks(image: Image) -> void:
	for i in range(4):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		image.set_pixel(x, y, PALETTE_MOUNTAIN_ROCK[0])

static func _add_snow_sparkles(image: Image) -> void:
	for i in range(6):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		image.set_pixel(x, y, PALETTE_SNOW[4])

static func _add_ice_reflections(image: Image) -> void:
	for i in range(5):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		image.set_pixel(x, y, PALETTE_ICE[4])

static func _add_lava_bubbles(image: Image) -> void:
	for i in range(4):
		var x = randi() % TILE_SIZE
		var y = randi() % TILE_SIZE
		image.set_pixel(x, y, PALETTE_LAVA_FLOW[4])

# --- Funções de Cálculo ---

static func _get_rock_hardness(x: int, y: int) -> float:
	return clamp(sin(x * 0.2) * cos(y * 0.3) * 0.4 + 0.5, 0.0, 1.0)

static func _get_alpine_vegetation(x: int, y: int) -> float:
	return clamp(sin(x * 0.15) * cos(y * 0.12) * 0.4 + 0.4, 0.0, 1.0)

static func _get_scree_size(x: int, y: int) -> float:
	return clamp(cos(x * 0.4) * sin(y * 0.5) * 0.4 + 0.5, 0.0, 1.0)

static func _get_snow_depth(x: int, y: int) -> float:
	return clamp(sin(x * 0.1) * cos(y * 0.15) * 0.3 + 0.7, 0.0, 1.0)

static func _get_snow_compaction(x: int, y: int) -> float:
	return clamp(cos(x * 0.3) * sin(y * 0.25) * 0.4 + 0.5, 0.0, 1.0)

static func _get_ice_thickness(x: int, y: int) -> float:
	return clamp(sin(x * 0.12) * cos(y * 0.18) * 0.4 + 0.6, 0.0, 1.0)

static func _get_wind_effect(x: int, y: int) -> float:
	return clamp(sin(x * 0.8) * cos(y * 0.2) * 0.5 + 0.5, 0.0, 1.0)

static func _get_ice_clarity(x: int, y: int) -> float:
	return clamp(cos(x * 0.08) * sin(y * 0.1) * 0.3 + 0.7, 0.0, 1.0)

static func _get_avalanche_debris(x: int, y: int) -> float:
	return clamp(sin(x * 0.6) * cos(y * 0.8) * 0.5 + 0.5, 0.0, 1.0)

static func _get_cooling_stage(x: int, y: int) -> float:
	return clamp(cos(x * 0.2) * sin(y * 0.3) * 0.4 + 0.5, 0.0, 1.0)

static func _get_lava_activity(x: int, y: int) -> float:
	return clamp(sin(x * 0.4) * cos(y * 0.5) * 0.4 + 0.6, 0.0, 1.0)

static func _get_ash_density(x: int, y: int) -> float:
	return clamp(sin(x * 0.25) * cos(y * 0.2) * 0.4 + 0.4, 0.0, 1.0)

static func _get_pumice_size(x: int, y: int) -> float:
	return clamp(cos(x * 0.5) * sin(y * 0.6) * 0.3 + 0.5, 0.0, 1.0)
