# Sistema de Regiões Avançado - Godot Engine
# Substitui components/regions/ do React por estrutura nativa Godot
# Migrado com dados completos dos arquivos TypeScript
# NOVA FUNCIO	# NOVO: Verifica se região já foi gerada e usa algoritmo determinístico
	var region_config = regions_data[region_id]
	
	if is_region_generated(region_id):
		print("🔄 Carregando região persistente: %s" % region_config.name)
		print("   (Regenerando com algoritmo determinístico)")
	else:
		print("🆕 Gerando nova região: %s" % region_config.name)
		# Marca como gerada
		generate_region_if_new(region_id)
	
	# SEMPRE regenera usando algoritmo determinístico com seeds fixas
	create_region_from_data(region_config, region_id)ência de regiões - áreas geradas não podem ser regeneradas

extends Node
class_name RegionManager

# Dados das regiões migrados dos arquivos TS
var regions_data = {}
var current_region: String = "cidade"
var region_scene: Node2D = null

# NOVO: Sistema de persistência
var generated_regions: Dictionary = {}  # region_id -> generation_data
var region_generation_times: Dictionary = {}  # region_id -> timestamp
var region_visual_cache: Dictionary = {}  # region_id -> cached_visual_data

signal region_changed(new_region: String)
signal region_transition_started(from_region: String, to_region: String)
signal region_generation_blocked(region_id: String, reason: String)

func _ready():
	print("RegionManager Avançado inicializado - Dados migrados do TypeScript!")
	print("🔒 Sistema de persistência ativado - regiões não podem ser regeneradas")
	load_region_configs()
	load_region(current_region)

func load_region_configs():
	# Carrega configurações migradas do TypeScript
	var REGION_WIDTH_TILES = 100
	var REGION_HEIGHT_TILES = 75
	
	regions_data = {
		"cidade": {
			"name": "Aethelgard",
			"x": 0,
			"y": 0,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#2a2a4a"),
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
			"static_objects": []
		},
		"montanhas": {
			"name": "Frostfang Peak",
			"x": 0,
			"y": REGION_HEIGHT_TILES * 16,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#3a3a5a"),
			"static_objects": []
		},
		"deserto": {
			"name": "Searing Sands",
			"x": REGION_WIDTH_TILES * 16,
			"y": REGION_HEIGHT_TILES * 16,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#5a4a3a"),
			"static_objects": []
		},
		"pantano": {
			"name": "Venomire Marsh",
			"x": REGION_WIDTH_TILES * 16 * 2,
			"y": 0,
			"width": REGION_WIDTH_TILES * 16,
			"height": REGION_HEIGHT_TILES * 16,
			"bg_color": Color("#2a4a3a"),
			"static_objects": []
		}
	}
	print("Regiões carregadas: ", regions_data.keys())

func generate_map(width: int, height: int, generator: Callable) -> Array:
	var map = []
	for y in range(height):
		map.append([])
		for x in range(width):
			map[y].append(generator.call(x, y))
	return map

func get_map_generator(region_id: String) -> Callable:
	# Retorna gerador de mapa específico para cada região (migrado do TS)
	var REGION_WIDTH_TILES = 100
	var REGION_HEIGHT_TILES = 75
	
	# NOVO: Seeds fixas para cada região garantem consistência
	var region_seeds = {
		"cidade": 12345,
		"floresta": 23456,
		"montanhas": 34567,
		"deserto": 45678,
		"pantano": 56789
	}
	
	var region_seed = region_seeds.get(region_id, 12345)
	var rng = RandomNumberGenerator.new()
	rng.seed = region_seed
	
	match region_id:
		"cidade":
			return func(x: int, y: int) -> String:
				# Usar RNG com seed fixa para consistência
				rng.seed = region_seed + (x * 1000 + y)
				if x == 0 or y == 0:
					return 'building'
				if (x > 48 and x < 52) or (y > 36 and y < 40):
					return 'road'
				if x < REGION_WIDTH_TILES - 2 and y < REGION_HEIGHT_TILES - 2 and rng.randf() < 0.005 and x % 5 > 1 and y % 5 > 1:
					return 'building'
				if x > 35 and x < 65 and y > 45 and y < 65:
					return 'grass_flower' if rng.randf() > 0.7 else 'grass'
				return 'floor'
		"floresta":
			return func(x: int, y: int) -> String:
				rng.seed = region_seed + (x * 1000 + y)
				if x == 0 or y == REGION_HEIGHT_TILES - 1:
					return 'tree'
				var noise = sin(x * 0.1) * cos(y * 0.1) + (rng.randf() - 0.5) * 0.2
				if noise > 0.6:
					return 'tree'
				elif noise > 0.3:
					return 'grass'
				return 'dirt'
		"montanhas":
			return func(x: int, y: int) -> String:
				rng.seed = region_seed + (x * 1000 + y)
				if x == 0 or y == REGION_HEIGHT_TILES - 1:
					return 'rock'
				var noise = sin(x * 0.2) * cos(y * 0.2) + (rng.randf() - 0.5) * 0.3
				if noise > 0.6:
					return 'snow'
				elif noise > 0.2:
					return 'rock'
				return 'ice'
		"deserto":
			return func(x: int, y: int) -> String:
				rng.seed = region_seed + (x * 1000 + y)
				if x == REGION_WIDTH_TILES - 1 or y == REGION_HEIGHT_TILES - 1:
					return 'rock'
				var noise = sin(x * 0.3) * cos(y * 0.3) + (rng.randf() - 0.5) * 0.2
				if noise > 0.7:
					return 'cactus'
				elif noise > 0.3:
					return 'dune'
				return 'sand'
		"pantano":
			return func(x: int, y: int) -> String:
				rng.seed = region_seed + (x * 1000 + y)
				if y == 0 or x == REGION_WIDTH_TILES - 1:
					return 'tree'
				var noise = sin(x * 0.2) * cos(y * 0.2) + (rng.randf() - 0.5) * 0.3
				if noise > 0.6:
					return 'plant'
				elif noise > 0.1:
					return 'water'
				return 'mud'
		_:
			return func(_x: int, _y: int) -> String:
				return 'floor'

func load_region(region_id: String):
	if region_id not in regions_data:
		print("Erro: Região '%s' não encontrada!" % region_id)
		return
	
	# Remove região anterior
	if region_scene:
		region_scene.queue_free()
	
	# NOVO: Verifica se região já foi gerada e tem cache visual
	if is_region_generated(region_id) and region_id in region_visual_cache:
		print("� Restaurando região persistente: %s" % regions_data[region_id].name)
		restore_region_from_cache(region_id)
	else:
		# NOVO: Verifica se pode gerar a região
		if not generate_region_if_new(region_id):
			print("⚠️ Região existe mas sem cache visual - regenerando...")
			# Força regeneração se não há cache
			force_generate_region(region_id)
		else:
			print("🆕 Gerando nova região: %s" % regions_data[region_id].name)
			# Carrega nova região usando dados migrados
			var region_config = regions_data[region_id]
			create_region_from_data(region_config, region_id)
			# NOVO: Salva o cache visual após gerar
			save_region_to_cache(region_id)
	
	current_region = region_id
	region_changed.emit(region_id)
	
	# Toca música de fundo
	play_region_music(region_id)

func create_region_from_data(region_config: Dictionary, region_id: String):
	# Cria região usando dados migrados do TypeScript
	print("Criando região procedural: %s" % region_config.name)
	
	# Cria container da região
	region_scene = Node2D.new()
	region_scene.name = "Region_" + region_config.name
	add_child(region_scene)
	
	# Gera mapa usando o gerador migrado
	var map_generator = get_map_generator(region_id)
	var REGION_WIDTH_TILES = 100
	var REGION_HEIGHT_TILES = 75
	
	# Gera tilemap usando o algoritmo original
	var generated_map = generate_map(REGION_WIDTH_TILES, REGION_HEIGHT_TILES, map_generator)
	
	# Cria representação visual do mapa
	create_visual_tilemap(generated_map)
	
	# Cria objetos estáticos
	create_static_objects(region_config.static_objects)
	
	# Aplicar cor de fundo
	apply_background_color(region_config.bg_color)

func create_visual_tilemap(map_data: Array):
	# Cria representação visual do tilemap migrado
	var tilemap_container = Node2D.new()
	tilemap_container.name = "Tilemap"
	region_scene.add_child(tilemap_container)
	
	var TILE_SIZE = 16
	
	for y in range(map_data.size()):
		for x in range(map_data[y].size()):
			var tile_type = map_data[y][x]
			var tile_sprite = create_tile_sprite(tile_type)
			
			tile_sprite.position = Vector2(x * TILE_SIZE, y * TILE_SIZE)
			tilemap_container.add_child(tile_sprite)

func create_tile_sprite(tile_type: String) -> Sprite2D:
	# Cria sprite para cada tipo de tile
	var sprite = Sprite2D.new()
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Define cor baseada no tipo (migrado das definições originais)
	var tile_colors = {
		"floor": Color("#8B7355"),
		"grass": Color("#228B22"),
		"grass_flower": Color("#32CD32"),
		"road": Color("#696969"),
		"building": Color("#A0A0A0"),
		"tree": Color("#006400"),
		"dirt": Color("#8B4513"),
		"sand": Color("#F4A460"),
		"dune": Color("#DEB887"),
		"cactus": Color("#228B22"),
		"rock": Color("#708090"),
		"snow": Color("#FFFAFA"),
		"ice": Color("#B0E0E6"),
		"water": Color("#4682B4"),
		"mud": Color("#8B4513"),
		"plant": Color("#9ACD32")
	}
	
	var color = tile_colors.get(tile_type, Color.MAGENTA)
	
	# Cria textura simples colorida
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(color)
	var texture = ImageTexture.new()
	texture.set_image(image)
	sprite.texture = texture
	
	return sprite

func create_static_objects(objects_data: Array):
	# Cria objetos estáticos migrados do TypeScript
	# NOTA: SpriteManager removido - usando sistema de sprites direto
	print("📦 Criando %d objetos estáticos..." % objects_data.size())
	
	for obj_data in objects_data:
		var static_obj = Node2D.new()
		static_obj.name = obj_data.id
		static_obj.position = Vector2(obj_data.x, obj_data.y)
		
		# Criar sprite básico diretamente (sem SpriteManager)
		var sprite = Sprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		
		# Criar textura simples baseada no tipo
		var sprite_color = Color.BROWN if obj_data.sprite == "house" else Color.GRAY
		var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
		image.fill(sprite_color)
		var texture = ImageTexture.new()
		texture.set_image(image)
		sprite.texture = texture
		
		static_obj.add_child(sprite)
		
		# Adiciona ao grupo para interação
		static_obj.add_to_group("interactive_objects")
		
		# Adiciona método de interação
		static_obj.set_script(load("res://scripts_gd/InteractiveObject.gd"))
		
		region_scene.add_child(static_obj)

func apply_background_color(bg_color: Color):
	# Aplica cor de fundo da região
	var bg = ColorRect.new()
	bg.name = "Background"
	bg.color = bg_color
	bg.size = Vector2(1600, 1200)  # Tamanho da região
	bg.z_index = -100  # Atrás de tudo
	region_scene.add_child(bg)
	region_scene.move_child(bg, 0)  # Move para primeiro (atrás)

func change_region(new_region: String, player_spawn_pos: Vector2 = Vector2.ZERO):
	if new_region == current_region:
		return
	
	region_transition_started.emit(current_region, new_region)
	load_region(new_region)
	
	# Posiciona player na nova região
	var spawn_pos = player_spawn_pos if player_spawn_pos != Vector2.ZERO else get_region_spawn_point(new_region)
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = spawn_pos

func get_region_spawn_point(_region_id: String) -> Vector2:
	# Retorna ponto de spawn da região
	return Vector2(400, 300)  # Ponto padrão no centro

func play_region_music(region_id: String):
	# Sistema de música de fundo por região
	var music_files = {
		"cidade": "res://audio/cidade.ogg",
		"floresta": "res://audio/floresta.ogg",
		"montanhas": "res://audio/montanhas.ogg",
		"deserto": "res://audio/deserto.ogg",
		"pantano": "res://audio/pantano.ogg"
	}
	
	var music_path = music_files.get(region_id, "")
	var audio_player = get_tree().get_first_node_in_group("music_player")
	
	if audio_player and ResourceLoader.exists(music_path):
		var music = load(music_path)
		audio_player.stream = music
		audio_player.play()
		print("Tocando música: %s" % music_path)
	else:
		print("Música não encontrada para região: %s" % region_id)

func get_current_region_data():
	return regions_data.get(current_region, {})

func get_region_connections(region_id: String) -> Array:
	# Define conexões entre regiões (migrado da lógica React)
	var connections = {
		"cidade": ["floresta", "montanhas"],
		"floresta": ["cidade", "deserto"],
		"montanhas": ["cidade", "pantano"],
		"deserto": ["floresta", "pantano"],
		"pantano": ["montanhas", "deserto"]
	}
	return connections.get(region_id, [])

# ===========================================
# NOVO: SISTEMA DE PERSISTÊNCIA DE REGIÕES
# ===========================================

## Verifica se uma região já foi gerada
func is_region_generated(region_id: String) -> bool:
	return region_id in generated_regions

## Gera uma região apenas se ela ainda não foi gerada
func generate_region_if_new(region_id: String, force_generation: bool = false) -> bool:
	# Verifica se a região já foi gerada
	if is_region_generated(region_id) and not force_generation:
		print("⚠️ Região '%s' já foi gerada e não pode ser regenerada!" % region_id)
		print("🕐 Gerada em: %s" % region_generation_times.get(region_id, "data desconhecida"))
		region_generation_blocked.emit(region_id, "Região já gerada")
		return false
	
	# Registra a geração da região
	generated_regions[region_id] = {
		"name": regions_data[region_id].name if region_id in regions_data else "Desconhecida",
		"generated_at": Time.get_datetime_string_from_system(),
		"objects_count": 0,
		"tiles_generated": 0
	}
	
	region_generation_times[region_id] = Time.get_datetime_string_from_system()
	
	print("✅ Região '%s' marcada como gerada em %s" % [region_id, region_generation_times[region_id]])
	return true

## Obtém informações de uma região gerada
func get_region_generation_info(region_id: String) -> Dictionary:
	if not is_region_generated(region_id):
		return {"error": "Região não foi gerada"}
	
	return generated_regions[region_id]

## Lista todas as regiões já geradas
func list_generated_regions():
	print("🗺️ Regiões geradas (%d total):" % generated_regions.size())
	for region_id in generated_regions.keys():
		var info = generated_regions[region_id]
		print("  • %s (%s) - Gerada em: %s" % [info.name, region_id, region_generation_times.get(region_id, "?")])

## Tenta regenerar uma região (com aviso)
func attempt_region_regeneration(region_id: String, force: bool = false) -> bool:
	if not force and is_region_generated(region_id):
		print("🚫 REGENERAÇÃO BLOQUEADA!")
		print("   Região: %s" % region_id)
		print("   Motivo: Áreas geradas são persistentes")
		print("   Solução: Use force=true apenas para debug")
		region_generation_blocked.emit(region_id, "Regeneração bloqueada - região persistente")
		return false
	
	if force:
		print("⚠️ REGENERAÇÃO FORÇADA (DEBUG): %s" % region_id)
		generated_regions.erase(region_id)
		region_generation_times.erase(region_id)
		return true
	
	return false

## Salva dados de persistência (para save/load do jogo)
func get_persistence_data() -> Dictionary:
	return {
		"generated_regions": generated_regions,
		"generation_times": region_generation_times,
		"current_region": current_region,
		"visual_cache": region_visual_cache
	}

## Carrega dados de persistência
func load_persistence_data(data: Dictionary):
	if "generated_regions" in data:
		generated_regions = data.generated_regions
	if "generation_times" in data:
		region_generation_times = data.generation_times
	if "current_region" in data:
		current_region = data.current_region
	if "visual_cache" in data:
		region_visual_cache = data.visual_cache
	
	print("🔄 Dados de persistência carregados:")
	list_generated_regions()

# ===========================================
# SISTEMA DE CACHE VISUAL DE REGIÕES
# ===========================================

## Salva o estado visual atual da região no cache
func save_region_to_cache(region_id: String):
	if not region_scene:
		print("❌ Não há região ativa para salvar no cache")
		return
	
	var cache_data = {
		"region_config": regions_data[region_id],
		"generated_map": null,  # Será preenchido pela função de geração
		"timestamp": Time.get_datetime_string_from_system()
	}
	
	# Gerar e salvar o mapa procedural para cache
	var map_generator = get_map_generator(region_id)
	var REGION_WIDTH_TILES = 100
	var REGION_HEIGHT_TILES = 75
	cache_data.generated_map = generate_map(REGION_WIDTH_TILES, REGION_HEIGHT_TILES, map_generator)
	
	region_visual_cache[region_id] = cache_data
	print("💾 Cache visual salvo para região: %s" % region_id)

## Restaura uma região a partir do cache visual
func restore_region_from_cache(region_id: String):
	if region_id not in region_visual_cache:
		print("❌ Cache visual não encontrado para região: %s" % region_id)
		return
	
	var cache_data = region_visual_cache[region_id]
	var region_config = cache_data.region_config
	
	print("🔄 Restaurando região do cache: %s (salvo em %s)" % [region_config.name, cache_data.timestamp])
	
	# Cria container da região
	region_scene = Node2D.new()
	region_scene.name = "Region_" + region_config.name
	add_child(region_scene)
	
	# Usa o mapa salvo no cache ao invés de gerar novo
	create_visual_tilemap(cache_data.generated_map)
	
	# Cria objetos estáticos (sempre os mesmos)
	create_static_objects(region_config.static_objects)
	
	# Aplicar cor de fundo
	apply_background_color(region_config.bg_color)
	
	print("✅ Região restaurada com sucesso do cache!")

## Força a regeneração de uma região (para casos de erro)
func force_generate_region(region_id: String):
	print("🔧 Forçando regeneração da região: %s" % region_id)
	
	# Remove do cache se existir
	if region_id in region_visual_cache:
		region_visual_cache.erase(region_id)
	
	# Remove do histórico de geração
	if region_id in generated_regions:
		generated_regions.erase(region_id)
		region_generation_times.erase(region_id)
	
	# Gera novamente
	var region_config = regions_data[region_id]
	create_region_from_data(region_config, region_id)
	
	# Marca como gerada e salva cache
	generate_region_if_new(region_id, true)  # force=true
	save_region_to_cache(region_id)

## Limpa o cache visual (para debug)
func clear_visual_cache():
	region_visual_cache.clear()
	print("🗑️ Cache visual limpo")

## Lista regiões no cache visual
func list_cached_regions():
	print("💾 Regiões no cache visual (%d total):" % region_visual_cache.size())
	for region_id in region_visual_cache.keys():
		var cache_data = region_visual_cache[region_id]
		var map_size = 0
		if cache_data.generated_map:
			map_size = cache_data.generated_map.size() * cache_data.generated_map[0].size()
		print("  • %s - Salvo em: %s (%d tiles)" % [region_id, cache_data.timestamp, map_size])
