# Dados das Regiões - Migrado de TypeScript para GDScript
# Substitui components/regions/data/ do React

extends Resource
class_name RegionData

# Equivalente ao generateMap.ts
static func generate_map(width: int, height: int, generator: Callable) -> Array:
	var map = []
	for y in range(height):
		map.append([])
		for x in range(width):
			map[y].append(generator.call(x, y))
	return map

# Configurações das regiões (migrado dos arquivos TS)
static func get_region_configs() -> Dictionary:
	var REGION_WIDTH_TILES = 100
	var REGION_HEIGHT_TILES = 75
	
	return {
		"cidade": {
			"name": "Aethelgard",
			"x": 0,
			"y": 0,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#2a2a4a"),
			"map_generator": func(x: int, y: int) -> String:
				if x == 0 or y == 0:
					return 'building'  # Outer world boundary
				if (x > 48 and x < 52) or (y > 36 and y < 40):
					return 'road'
				# Prevent random buildings on transition edges
				if x < REGION_WIDTH_TILES - 2 and y < REGION_HEIGHT_TILES - 2 and randf() < 0.005 and x % 5 > 1 and y % 5 > 1:
					return 'building'
				if x > 35 and x < 65 and y > 45 and y < 65:
					return 'grass_flower' if randf() > 0.7 else 'grass'
				return 'floor',
			"static_objects": [
				{"id": "house1", "type": "house", "x": 200, "y": 150, "sprite": "house"},
				{"id": "house2", "type": "house", "x": 650, "y": 180, "sprite": "house"},
				{"id": "house3", "type": "house", "x": 300, "y": 500, "sprite": "house"}
			]
		},
		
		"floresta": {
			"name": "Floresta Encantada",
			"x": REGION_WIDTH_TILES * 16,
			"y": 0,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#2a4a2a"),
			"map_generator": func(x: int, y: int) -> String:
				if x == 0 or y == REGION_HEIGHT_TILES - 1:
					return 'tree'  # Outer boundaries
				var noise = sin(x * 0.1) * cos(y * 0.1)
				if noise > 0.6:
					return 'tree'
				elif noise > 0.3:
					return 'grass'
				else:
					return 'dirt',
			"static_objects": []  # Árvores serão geradas proceduralmente
		},
		
		"montanhas": {
			"name": "Frostfang Peak",
			"x": 0,
			"y": REGION_HEIGHT_TILES * 16,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#3a3a5a"),
			"map_generator": func(x: int, y: int) -> String:
				if x == 0 or y == REGION_HEIGHT_TILES - 1:
					return 'rock'  # Outer boundaries
				var noise = sin(x * 0.2) * cos(y * 0.2)
				if noise > 0.6:
					return 'snow'
				elif noise > 0.2:
					return 'rock'
				else:
					return 'ice',
			"static_objects": []
		},
		
		"deserto": {
			"name": "Searing Sands",
			"x": REGION_WIDTH_TILES * 16,
			"y": REGION_HEIGHT_TILES * 16,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#5a4a3a"),
			"map_generator": func(x: int, y: int) -> String:
				if x == REGION_WIDTH_TILES - 1 or y == REGION_HEIGHT_TILES - 1:
					return 'rock'  # Outer boundaries
				var noise = sin(x * 0.3) * cos(y * 0.3)
				if noise > 0.7:
					return 'cactus'
				elif noise > 0.3:
					return 'dune'
				else:
					return 'sand',
			"static_objects": []
		},
		
		"pantano": {
			"name": "Venomire Marsh",
			"x": REGION_WIDTH_TILES * 16 * 2,
			"y": 0,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#2a4a3a"),
			"map_generator": func(x: int, y: int) -> String:
				if y == 0 or x == REGION_WIDTH_TILES - 1:
					return 'tree'  # Outer boundaries
				var noise = sin(x * 0.2) * cos(y * 0.2)
				if noise > 0.6:
					return 'plant'
				elif noise > 0.1:
					return 'water'
				else:
					return 'mud',
			"static_objects": []  # Árvores geradas proceduralmente
		}
	}

# Gera objetos estáticos proceduralmente (como as árvores do pântano)
static func generate_pantano_trees() -> Array:
	var trees = []
	var REGION_WIDTH = 100 * 16
	var REGION_HEIGHT = 75 * 16
	
	for i in range(40):
		trees.append({
			"id": "tree_pantano_%d" % i,
			"type": "tree",
			"x": REGION_WIDTH * 2 + (randf() * REGION_WIDTH * 0.9) + (REGION_WIDTH * 0.05),
			"y": (randf() * REGION_HEIGHT * 0.9) + (REGION_HEIGHT * 0.05),
			"sprite": "tree"
		})
	
	return trees

# Função para obter dados de uma região específica
static func get_region_data(region_id: String) -> Dictionary:
	var configs = get_region_configs()
	return configs.get(region_id, {})
