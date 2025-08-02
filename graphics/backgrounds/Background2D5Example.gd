# Exemplo de Uso do Sistema de Background 2.5D
# Demonstra como usar todos os geradores de background criados

extends Node2D
class_name Background2D5Example

# --- Referências aos Geradores ---
# Todos os geradores estão disponíveis como classes estáticas

# --- Função de Exemplo para Criar Backgrounds ---
func _ready():
	# Exemplo básico de como usar o sistema
	print("🎮 Sistema de Background 2.5D Carregado!")
	print("📚 Geradores Disponíveis:")
	print("   🏙️ CityBackgroundGenerator")
	print("   🌲 ForestBackgroundGenerator") 
	print("   🌿 SwampBackgroundGenerator")
	print("   🗻 CaveBackgroundGenerator")
	print("   🏜️ DesertBackgroundGenerator")
	print("   🏰 DungeonBackgroundGenerator")
	print("   ⛰️ ExtremeBackgroundGenerator (Montanha/Neve/Lava)")

# --- Exemplos de Criação de Backgrounds ---

# Exemplo 1: Cidade Downtown
func create_city_downtown_example() -> Node2D:
	var world_size = Vector2(1024, 768)
	var elevation_map = _create_sample_elevation_map(16, 12)
	
	return CityBackgroundGenerator.create_city_background(
		CityBackgroundGenerator.CityStyle.DOWNTOWN,
		world_size,
		elevation_map
	)

# Exemplo 2: Floresta Densa
func create_dense_forest_example() -> Node2D:
	var world_size = Vector2(1280, 720)
	var elevation_map = _create_sample_elevation_map(20, 11)
	
	return ForestBackgroundGenerator.create_forest_background(
		ForestBackgroundGenerator.ForestStyle.DENSE_FOREST,
		world_size,
		elevation_map
	)

# Exemplo 3: Pantano Profundo
func create_deep_swamp_example() -> Node2D:
	var world_size = Vector2(800, 600)
	var elevation_map = _create_swamp_elevation_map(12, 9)
	
	return SwampBackgroundGenerator.create_swamp_background(
		SwampBackgroundGenerator.SwampStyle.DEEP_SWAMP,
		world_size,
		elevation_map
	)

# Exemplo 4: Caverna de Cristais
func create_crystal_cave_example() -> Node2D:
	var world_size = Vector2(1024, 1024)
	var elevation_map = _create_cave_elevation_map(16, 16)
	
	return CaveBackgroundGenerator.create_cave_background(
		CaveBackgroundGenerator.CaveStyle.CRYSTAL_CAVE,
		world_size,
		elevation_map
	)

# Exemplo 5: Deserto com Dunas
func create_sand_dunes_example() -> Node2D:
	var world_size = Vector2(1600, 900)
	var elevation_map = _create_dunes_elevation_map(25, 14)
	
	return DesertBackgroundGenerator.create_desert_background(
		DesertBackgroundGenerator.DesertStyle.SAND_DUNES,
		world_size,
		elevation_map
	)

# Exemplo 6: Arena do Chefe
func create_boss_arena_example() -> Node2D:
	var world_size = Vector2(640, 640)
	var elevation_map = _create_arena_elevation_map(10, 10)
	
	return DungeonBackgroundGenerator.create_dungeon_background(
		DungeonBackgroundGenerator.DungeonStyle.BOSS_ARENA,
		world_size,
		elevation_map
	)

# Exemplo 7: Picos Rochosos
func create_rocky_peaks_example() -> Node2D:
	var world_size = Vector2(1200, 800)
	var elevation_map = _create_mountain_elevation_map(18, 12)
	
	return ExtremeBackgroundGenerator.create_mountain_background(
		ExtremeBackgroundGenerator.MountainStyle.ROCKY_PEAKS,
		world_size,
		elevation_map
	)

# Exemplo 8: Neve Fresca
func create_fresh_snow_example() -> Node2D:
	var world_size = Vector2(1024, 768)
	var elevation_map = _create_snow_elevation_map(16, 12)
	
	return ExtremeBackgroundGenerator.create_snow_background(
		ExtremeBackgroundGenerator.SnowStyle.FRESH_SNOW,
		world_size,
		elevation_map
	)

# Exemplo 9: Lava Ativa
func create_active_lava_example() -> Node2D:
	var world_size = Vector2(800, 800)
	var elevation_map = _create_lava_elevation_map(12, 12)
	
	return ExtremeBackgroundGenerator.create_lava_background(
		ExtremeBackgroundGenerator.LavaStyle.ACTIVE_FLOW,
		world_size,
		elevation_map
	)

# --- Exemplo de Background Misto ---
func create_mixed_biome_example() -> Node2D:
	var mixed_background = Node2D.new()
	mixed_background.name = "MixedBiomeExample"
	
	# Floresta na parte superior
	var forest_size = Vector2(1024, 300)
	var forest = ForestBackgroundGenerator.create_forest_background(
		ForestBackgroundGenerator.ForestStyle.FOREST_EDGE,
		forest_size,
		[]
	)
	forest.position.y = -200
	mixed_background.add_child(forest)
	
	# Cidade no meio
	var city_size = Vector2(1024, 200)
	var city = CityBackgroundGenerator.create_city_background(
		CityBackgroundGenerator.CityStyle.COMMERCIAL,
		city_size,
		[]
	)
	city.position.y = 0
	mixed_background.add_child(city)
	
	# Deserto na parte inferior
	var desert_size = Vector2(1024, 300)
	var desert = DesertBackgroundGenerator.create_desert_background(
		DesertBackgroundGenerator.DesertStyle.ROCKY_DESERT,
		desert_size,
		[]
	)
	desert.position.y = 200
	mixed_background.add_child(desert)
	
	return mixed_background

# --- Funções Auxiliares para Criar Mapas de Elevação ---

func _create_sample_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Elevação aleatória simples
			var elevation = randi() % 3
			match elevation:
				0:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
				1:
					row.append(Background2D5System.ElevationType.ELEVATED_LOW)
				2:
					row.append(Background2D5System.ElevationType.ELEVATED_HIGH)
				_:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
		elevation_map.append(row)
	
	return elevation_map

func _create_swamp_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Pantanos são principalmente baixos
			var elevation = randi() % 4
			match elevation:
				0, 1, 2:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
				3:
					row.append(Background2D5System.ElevationType.UNDERGROUND)
				_:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
		elevation_map.append(row)
	
	return elevation_map

func _create_cave_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Cavernas são subterrâneas
			var elevation = randi() % 3
			match elevation:
				0:
					row.append(Background2D5System.ElevationType.UNDERGROUND)
				1:
					row.append(Background2D5System.ElevationType.DEEP_UNDERGROUND)
				2:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
				_:
					row.append(Background2D5System.ElevationType.UNDERGROUND)
		elevation_map.append(row)
	
	return elevation_map

func _create_dunes_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Dunas têm elevações variadas
			var noise = sin(x * 0.5) * cos(y * 0.3)
			if noise > 0.3:
				row.append(Background2D5System.ElevationType.ELEVATED_HIGH)
			elif noise > -0.3:
				row.append(Background2D5System.ElevationType.ELEVATED_LOW)
			else:
				row.append(Background2D5System.ElevationType.GROUND_LEVEL)
		elevation_map.append(row)
	
	return elevation_map

func _create_arena_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	var center_x = width / 2
	var center_y = height / 2
	
	for y in range(height):
		var row = []
		for x in range(width):
			var distance = sqrt((x - center_x) * (x - center_x) + (y - center_y) * (y - center_y))
			
			if distance < 2:
				row.append(Background2D5System.ElevationType.ELEVATED_HIGH)  # Centro elevado
			elif distance < 4:
				row.append(Background2D5System.ElevationType.ELEVATED_LOW)
			else:
				row.append(Background2D5System.ElevationType.GROUND_LEVEL)
		elevation_map.append(row)
	
	return elevation_map

func _create_mountain_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Montanhas são principalmente elevadas
			var elevation = randi() % 4
			match elevation:
				0:
					row.append(Background2D5System.ElevationType.ELEVATED_HIGH)
				1, 2:
					row.append(Background2D5System.ElevationType.ELEVATED_LOW)
				3:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
				_:
					row.append(Background2D5System.ElevationType.ELEVATED_LOW)
		elevation_map.append(row)
	
	return elevation_map

func _create_snow_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Neve pode estar em qualquer elevação
			var elevation = randi() % 5
			match elevation:
				0:
					row.append(Background2D5System.ElevationType.ELEVATED_HIGH)
				1, 2:
					row.append(Background2D5System.ElevationType.ELEVATED_LOW)
				3, 4:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
				_:
					row.append(Background2D5System.ElevationType.GROUND_LEVEL)
		elevation_map.append(row)
	
	return elevation_map

func _create_lava_elevation_map(width: int, height: int) -> Array:
	var elevation_map = []
	
	for y in range(height):
		var row = []
		for x in range(width):
			# Lava flui de alto para baixo
			var flow_direction = float(y) / height
			if flow_direction < 0.3:
				row.append(Background2D5System.ElevationType.ELEVATED_HIGH)  # Fonte
			elif flow_direction < 0.7:
				row.append(Background2D5System.ElevationType.ELEVATED_LOW)   # Fluxo
			else:
				row.append(Background2D5System.ElevationType.GROUND_LEVEL)   # Pool
		elevation_map.append(row)
	
	return elevation_map

# --- Função para Testar Todos os Biomas ---
func test_all_biomes():
	print("🧪 Testando todos os biomas...")
	
	# Limpa filhos existentes
	for child in get_children():
		child.queue_free()
	
	# Cria um exemplo de cada bioma
	var examples = [
		create_city_downtown_example(),
		create_dense_forest_example(),
		create_deep_swamp_example(),
		create_crystal_cave_example(),
		create_sand_dunes_example(),
		create_boss_arena_example(),
		create_rocky_peaks_example(),
		create_fresh_snow_example(),
		create_active_lava_example()
	]
	
	# Posiciona os exemplos em grid
	var grid_size = 3
	for i in range(examples.size()):
		var example = examples[i]
		var grid_x = i % grid_size
		var grid_y = i / grid_size
		
		example.position = Vector2(grid_x * 400, grid_y * 300)
		example.scale = Vector2(0.3, 0.3)  # Reduz para caber na tela
		add_child(example)
	
	print("✅ Todos os biomas criados com sucesso!")

# --- Exemplo de Input para Testar ---
func _input(event):
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_1:
				test_all_biomes()
			KEY_2:
				# Cria exemplo misto
				for child in get_children():
					child.queue_free()
				var mixed = create_mixed_biome_example()
				mixed.scale = Vector2(0.5, 0.5)
				add_child(mixed)
			KEY_3:
				# Limpa tela
				for child in get_children():
					child.queue_free()

# Instruções de uso:
# Pressione 1 - Testa todos os biomas
# Pressione 2 - Cria exemplo de bioma misto
# Pressione 3 - Limpa a tela
