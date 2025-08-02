# -----------------------------------------------------------------------------
# ChunkManager - VERSÃO COM PRÉ-GERAÇÃO E EXPANSÃO SOB DEMANDA
# -----------------------------------------------------------------------------
# MELHORIAS IMPLEMENTADAS:
# 1. PRÉ-GERAÇÃO DE CIDADE: Ao iniciar, gera uma grande área inicial (cidade)
#    e a mantém em cache, usando sinais para uma tela de carregamento.
# 2. EXPANSÃO SOB DEMANDA: O mundo cresce organicamente. Novos chunks são gerados
#    apenas quando o jogador se aproxima dos limites do mapa já conhecido.
# 3. REGRA DOS 30%: A expansão é acionada de forma inteligente quando o jogador
#    cruza um limiar de 70% da distância do centro para a borda.
# 4. LÓGICA CENTRALIZADA: A criação de novos chunks foi removida do loop de
#    renderização e centralizada no sistema de expansão.
# -----------------------------------------------------------------------------
extends Node2D
class_name ChunkManager

# --- Sinais ---
signal chunk_generated(chunk_pos: Vector2)
signal chunk_unloaded(chunk_pos: Vector2)
signal pregeneration_started()
signal pregeneration_progress_updated(current: int, total: int)
signal pregeneration_completed()

# --- Configurações ---
const CHUNK_SIZE = 1024 * 2
const RENDER_DISTANCE = 2
const UNLOAD_DISTANCE = 3
const MAX_CHUNKS_PER_FRAME = 8  # AUMENTADO: Cache permite processar mais chunks por frame
const CHUNKS_PER_FRAME_PRELOAD = 10  # AUMENTADO: Pré-geração mais rápida com cache

## NOVO: Constantes para o sistema de pré-geração e expansão.
const CITY_GENERATION_RADIUS = 2 # Raio da cidade inicial a ser pré-gerada (25 chunks: 5x5).
const EXPANSION_TRIGGER_PERCENTAGE = 0.3 # Gatilho de 30% para expansão do mapa.
const EXPANSION_LAYER_SIZE = 1 # Apenas 1 camada por expansão (3 chunks: frontal + adjacentes).

# OTIMIZAÇÃO: Enum para controlar o nível de detalhe da geração
enum GenerationDetail {
	PLACEHOLDER,  # Ultra-rápido: apenas retângulos coloridos (ótimo para pre-geração)
	SIMPLE,       # Rápido: usa texturas simples pré-carregadas
	FULL          # Completo: usa os geradores de sprites customizados
}
const CURRENT_GENERATION_DETAIL = GenerationDetail.FULL

# --- Variáveis de Estado ---
var loaded_chunks: Dictionary = {}
var player_current_chunk: Vector2i = Vector2i.ZERO
var player_reference: Node2D = null
var is_debug_mode: bool = true

# --- Sistema Anti-Recarregamento ---
var last_chunk_update_time: float = 0.0
var chunk_update_cooldown: float = 0.1  # 100ms de cooldown entre atualizações
var last_player_chunk: Vector2i = Vector2i(999999, 999999)  # Valor inicial impossível

## NOVO: Variáveis para controlar os limites do mundo e o estado da expansão.
var world_bounds: Rect2i = Rect2i() # Rastreia os limites (min_x, max_x, min_y, max_y) dos chunks gerados.
var is_expanding: Dictionary = {"left": false, "right": false, "top": false, "bottom": false} # Evita re-acionamento da expansão.

# --- Geração Procedural ---
var world_seed: int = 12345
var noise: FastNoiseLite
var generation_queue: Array[Vector2i] = []
var generation_in_progress: Dictionary = {}

# --- Geração Rápida ---
var fast_generation_cache: Dictionary = {}
var priority_generation_queue: Array[Vector2i] = []

# --- Persistência e Cache ---
var generated_chunks_history: Dictionary = {}
var chunk_cache: Dictionary = {}

# --- NOVO: Sistema de Cache de Componentes para Geração Ultra-Rápida ---
var component_cache_initialized: bool = false
var background_tiles_cache: Dictionary = {}  # Cache de tiles de background por tipo
var object_variants_cache: Dictionary = {}   # Cache de variações de objetos por tipo
var terrain_configs_cache: Dictionary = {}   # Cache de configurações de terreno
var chunk_templates_cache: Dictionary = {}   # Cache de templates de chunks completos

# --- Pré-Geração ---
var pregeneration_active: bool = false
var pregeneration_queue: Array[Vector2i] = []
var pregeneration_progress: int = 0
var pregeneration_total: int = 0


# =============================================================================
# 1. SETUP E INICIALIZAÇÃO
# =============================================================================
func _ready():
	add_to_group("chunk_manager")
	
	_setup_noise_generator()
	_initialize_component_cache()  # NOVO: Inicializa cache de componentes primeiro

	if is_debug_mode:
		print("ChunkManager inicializado.")
		print(" -> Modo de Geração: %s" % GenerationDetail.keys()[CURRENT_GENERATION_DETAIL])
		print("⚡ Geração de cidade e expansão sob demanda ativadas.")
		print("🎯 Sistema de cache de componentes ativo.")
		print("🚫 APENAS sprites reais do cache - sem placeholders!")

func _setup_noise_generator():
	noise = FastNoiseLite.new()
	noise.seed = world_seed
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.02  # REDUZIDO: Mais variação em menor distância
	noise.fractal_octaves = 3  # AUMENTADO: Mais detalhes
	noise.fractal_lacunarity = 2.0
	noise.fractal_gain = 0.5
	
	if is_debug_mode:
		print("🌍 Gerador de ruído configurado:")
		print("  - Frequência: %.3f (menor = mais variação)" % noise.frequency)
		print("  - Octaves: %d (mais = mais detalhes)" % noise.fractal_octaves)
		print("  - Seed: %d" % noise.seed)

# =============================================================================
# NOVO: SISTEMA DE CACHE DE COMPONENTES ULTRA-RÁPIDO
# =============================================================================
func _initialize_component_cache():
	"""Inicializa todo o cache de componentes para geração ultra-rápida."""
	if component_cache_initialized: return
	
	if is_debug_mode: print("🎯 Inicializando cache de componentes...")
	
	_cache_background_tiles()
	_cache_object_variants()
	_cache_terrain_configs()
	_cache_chunk_templates()
	
	component_cache_initialized = true
	if is_debug_mode: 
		print("✅ Cache de componentes inicializado com sucesso!")
		# Testar todos os biomas para verificar se o sistema está funcionando
		generate_test_biomes()

func _cache_background_tiles():
	"""Cache de backgrounds pré-gerados para reutilização rápida."""
	if is_debug_mode: print("  🎨 Gerando cache de backgrounds 2.5D...")
	
	# Gerar um background de cada bioma para reutilização
	var chunk_size_vector = Vector2(CHUNK_SIZE, CHUNK_SIZE)
	var biome_configs = [
		{"type": Background2D5System.BiomeType.CITY, "name": "city"},
		{"type": Background2D5System.BiomeType.FOREST, "name": "forest"},
		{"type": Background2D5System.BiomeType.SWAMP, "name": "swamp"},
		{"type": Background2D5System.BiomeType.CAVE, "name": "cave"},
		{"type": Background2D5System.BiomeType.DESERT, "name": "desert"},
		{"type": Background2D5System.BiomeType.DUNGEON, "name": "dungeon"},
		{"type": Background2D5System.BiomeType.MOUNTAIN, "name": "mountain"},
		{"type": Background2D5System.BiomeType.SNOW, "name": "snow"},
		{"type": Background2D5System.BiomeType.LAVA, "name": "lava"}
	]
	
	for biome_config in biome_configs:
		# Gerar background template para cada bioma
		var bg_template = Background2D5System.create_biome_background(
			biome_config.type, 
			chunk_size_vector
		)
		background_tiles_cache[biome_config.name] = bg_template
	
	if is_debug_mode: 
		print("  📐 %d backgrounds 2.5D pré-gerados e cacheados" % background_tiles_cache.size())

func _cache_object_variants():
	"""Cache otimizado - apenas texturas base, não sprites completos."""
	if is_debug_mode: print("  🎨 Cache de objetos otimizado - apenas texturas base")
	
	# Cache apenas texturas base - sprites serão criados dinamicamente
	object_variants_cache["trees"] = []
	object_variants_cache["rocks"] = []
	object_variants_cache["buildings"] = []
	object_variants_cache["structures"] = []
	object_variants_cache["items"] = []
	object_variants_cache["characters"] = []
	
	# Pré-calcular apenas 1 textura de cada tipo para reduzir tempo de cache
	var tree_base = TreeSpriteGenerator.create_tree_sprite("oak")
	var rock_base = RockSpriteGenerator.create_rock_sprite("boulder")
	var building_base = BuildingSpriteSystem.create_building_sprite("cottage")
	var structure_base = BuildingSpriteSystem.create_structure_sprite("fence")
	var item_base = ItemSpriteGenerator.create_item_sprite("gem_ruby")
	var character_base = create_basic_character_texture()
	
	# Armazenar apenas templates base
	object_variants_cache["trees"].append({"base_texture": tree_base, "type": "tree"})
	object_variants_cache["rocks"].append({"base_texture": rock_base, "type": "rock"})
	object_variants_cache["buildings"].append({"base_texture": building_base, "type": "building"})
	object_variants_cache["structures"].append({"base_texture": structure_base, "type": "structure"})
	object_variants_cache["items"].append({"base_texture": item_base, "type": "item"})
	object_variants_cache["characters"].append({"base_texture": character_base, "type": "character"})
	
	if is_debug_mode: print("  ⚡ Cache otimizado: 6 texturas base (geração dinâmica)")

func create_basic_character_texture() -> ImageTexture:
	# Criar uma textura básica 16x16 para personagem
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Desenhar um personagem básico
	# Cabeça
	for y in range(2, 6):
		for x in range(6, 10):
			image.set_pixel(x, y, Color(0.9, 0.8, 0.7))  # Pele
	
	# Corpo
	for y in range(6, 12):
		for x in range(5, 11):
			image.set_pixel(x, y, Color(0.3, 0.3, 0.8))  # Roupa azul
	
	# Pernas
	for y in range(12, 16):
		for x in range(6, 10):
			image.set_pixel(x, y, Color(0.2, 0.2, 0.2))  # Calças escuras
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func _cache_terrain_configs():
	"""Pré-define configurações otimizadas para cada tipo de terreno usando biomas 2.5D."""
	terrain_configs_cache = {
		"city": {
			"biome_type": Background2D5System.BiomeType.CITY,
			"spawn_count_range": Vector2i(3, 8),
			"object_categories": ["buildings", "structures"],
			"object_weights": [0.7, 0.3],
			"special_chance": 0.15,
			"preferred_elevation": Background2D5System.ElevationType.GROUND_LEVEL
		},
		"forest": {
			"biome_type": Background2D5System.BiomeType.FOREST,
			"spawn_count_range": Vector2i(15, 25),
			"object_categories": ["trees", "rocks"],
			"object_weights": [0.8, 0.2],
			"special_chance": 0.2,
			"preferred_elevation": Background2D5System.ElevationType.GROUND_LEVEL
		},
		"swamp": {
			"biome_type": Background2D5System.BiomeType.SWAMP,
			"spawn_count_range": Vector2i(8, 15),
			"object_categories": ["trees", "rocks"],
			"object_weights": [0.6, 0.4],
			"special_chance": 0.25,
			"preferred_elevation": Background2D5System.ElevationType.UNDERGROUND
		},
		"cave": {
			"biome_type": Background2D5System.BiomeType.CAVE,
			"spawn_count_range": Vector2i(5, 12),
			"object_categories": ["rocks", "structures"],
			"object_weights": [0.7, 0.3],
			"special_chance": 0.3,
			"preferred_elevation": Background2D5System.ElevationType.DEEP_UNDERGROUND
		},
		"desert": {
			"biome_type": Background2D5System.BiomeType.DESERT,
			"spawn_count_range": Vector2i(3, 10),
			"object_categories": ["rocks", "structures"],
			"object_weights": [0.8, 0.2],
			"special_chance": 0.1,
			"preferred_elevation": Background2D5System.ElevationType.GROUND_LEVEL
		},
		"dungeon": {
			"biome_type": Background2D5System.BiomeType.DUNGEON,
			"spawn_count_range": Vector2i(2, 6),
			"object_categories": ["structures", "buildings"],
			"object_weights": [0.6, 0.4],
			"special_chance": 0.4,
			"preferred_elevation": Background2D5System.ElevationType.UNDERGROUND
		},
		"mountain": {
			"biome_type": Background2D5System.BiomeType.MOUNTAIN,
			"spawn_count_range": Vector2i(8, 15),
			"object_categories": ["rocks", "trees"],
			"object_weights": [0.7, 0.3],
			"special_chance": 0.15,
			"preferred_elevation": Background2D5System.ElevationType.ELEVATED_HIGH
		},
		"snow": {
			"biome_type": Background2D5System.BiomeType.SNOW,
			"spawn_count_range": Vector2i(5, 12),
			"object_categories": ["trees", "rocks"],
			"object_weights": [0.5, 0.5],
			"special_chance": 0.2,
			"preferred_elevation": Background2D5System.ElevationType.ELEVATED_LOW
		},
		"lava": {
			"biome_type": Background2D5System.BiomeType.LAVA,
			"spawn_count_range": Vector2i(3, 8),
			"object_categories": ["rocks", "structures"],
			"object_weights": [0.9, 0.1],
			"special_chance": 0.35,
			"preferred_elevation": Background2D5System.ElevationType.UNDERGROUND
		}
	}
	if is_debug_mode: print("  ⚙️ Configurações de terreno 2.5D cacheadas: %d biomas" % terrain_configs_cache.size())

func _cache_chunk_templates():
	"""Pré-gera templates de chunks completos para casos especiais."""
	# Template para chunk vazio (apenas background)
	chunk_templates_cache["empty"] = {
		"objects": [],
		"background_type": "grass"
	}
	
	# Template para chunk de cidade (muitas construções)
	chunk_templates_cache["city"] = {
		"objects": _generate_city_template_objects(),
		"background_type": "stone"
	}
	
	# Template para chunk de floresta densa
	chunk_templates_cache["dense_forest"] = {
		"objects": _generate_dense_forest_template_objects(),
		"background_type": "grass"
	}
	
	if is_debug_mode: print("  📋 Templates de chunks cacheados: %d tipos" % chunk_templates_cache.size())

func _generate_city_template_objects() -> Array:
	"""Template otimizado para chunk de cidade."""
	return []  # Templates não são mais necessários - geração dinâmica

func _generate_dense_forest_template_objects() -> Array:
	"""Template otimizado para chunk de floresta."""
	return []  # Templates não são mais necessários - geração dinâmica

# =============================================================================
# FUNÇÕES DE GERENCIAMENTO DE CACHE
# =============================================================================
func clear_component_cache():
	"""Limpa todo o cache de componentes (útil para economia de memória)."""
	background_tiles_cache.clear()
	object_variants_cache.clear()
	terrain_configs_cache.clear()
	chunk_templates_cache.clear()
	component_cache_initialized = false
	if is_debug_mode: print("🗑️ Cache de componentes limpo.")

func get_cache_statistics() -> Dictionary:
	"""Retorna estatísticas otimizadas do cache."""
	var stats = {
		"initialized": component_cache_initialized,
		"background_variants": background_tiles_cache.size(),
		"object_base_textures": 0,
		"terrain_configs": terrain_configs_cache.size(),
		"chunk_templates": chunk_templates_cache.size(),
		"biome_breakdown": {},
		"elevation_breakdown": {}
	}
	
	# Contar texturas base
	for category in object_variants_cache.values():
		stats.object_base_textures += category.size()
	
	# Estatísticas de biomas gerados
	for chunk_data in generated_chunks_history.values():
		var biome = chunk_data.get("terrain_type", "unknown")
		var elevation = chunk_data.get("elevation_name", "GROUND")
		
		if not stats.biome_breakdown.has(biome):
			stats.biome_breakdown[biome] = 0
		stats.biome_breakdown[biome] += 1
		
		if not stats.elevation_breakdown.has(elevation):
			stats.elevation_breakdown[elevation] = 0
		stats.elevation_breakdown[elevation] += 1
	
	return stats

func print_biome_statistics():
	"""Imprime estatísticas otimizadas dos biomas 2.5D."""
	if not is_debug_mode: return
	
	var stats = get_cache_statistics()
	print("\n🌍 === ESTATÍSTICAS OTIMIZADAS DOS BIOMAS 2.5D ===")
	print("📊 Total de chunks gerados: %d" % generated_chunks_history.size())
	print("🎨 Backgrounds cacheados: %d biomas" % stats.background_variants)
	print("🎯 Texturas base: %d (geração dinâmica)" % stats.object_base_textures)
	
	print("\n🏞️ Distribuição de Biomas:")
	for biome in stats.biome_breakdown.keys():
		var count = stats.biome_breakdown[biome]
		var percentage = (float(count) / generated_chunks_history.size()) * 100.0
		print("  - %s: %d chunks (%.1f%%)" % [biome.capitalize(), count, percentage])
	
	print("\n⛰️ Distribuição de Elevações:")
	for elevation in stats.elevation_breakdown.keys():
		var count = stats.elevation_breakdown[elevation]
		var percentage = (float(count) / generated_chunks_history.size()) * 100.0
		print("  - %s: %d chunks (%.1f%%)" % [elevation, count, percentage])
	
	print("⚡ === CACHE OTIMIZADO - GERAÇÃO RÁPIDA ===\n")

func generate_test_biomes():
	"""Gera chunks de teste para todos os biomas - apenas para debug."""
	if not is_debug_mode: return
	
	print("\n🧪 === GERANDO CHUNKS DE TESTE PARA TODOS OS BIOMAS ===")
	
	var test_biomes = [
		{"name": "city", "type": Background2D5System.BiomeType.CITY, "elevation": Background2D5System.ElevationType.GROUND_LEVEL},
		{"name": "forest", "type": Background2D5System.BiomeType.FOREST, "elevation": Background2D5System.ElevationType.GROUND_LEVEL},
		{"name": "swamp", "type": Background2D5System.BiomeType.SWAMP, "elevation": Background2D5System.ElevationType.UNDERGROUND},
		{"name": "cave", "type": Background2D5System.BiomeType.CAVE, "elevation": Background2D5System.ElevationType.DEEP_UNDERGROUND},
		{"name": "desert", "type": Background2D5System.BiomeType.DESERT, "elevation": Background2D5System.ElevationType.GROUND_LEVEL},
		{"name": "dungeon", "type": Background2D5System.BiomeType.DUNGEON, "elevation": Background2D5System.ElevationType.UNDERGROUND},
		{"name": "mountain", "type": Background2D5System.BiomeType.MOUNTAIN, "elevation": Background2D5System.ElevationType.ELEVATED_HIGH},
		{"name": "snow", "type": Background2D5System.BiomeType.SNOW, "elevation": Background2D5System.ElevationType.ELEVATED_LOW},
		{"name": "lava", "type": Background2D5System.BiomeType.LAVA, "elevation": Background2D5System.ElevationType.UNDERGROUND}
	]
	
	for i in range(test_biomes.size()):
		var biome = test_biomes[i]
		var test_pos = Vector2i(100 + i, 100)  # Posições distantes para não conflitar
		
		# Criar conteúdo forçado
		var test_content = {
			"chunk_pos": test_pos,
			"detail_level": GenerationDetail.FULL,
			"objects": [],
			"terrain_type": biome.name,
			"biome_type": biome.type,
			"elevation": biome.elevation,
			"transition": Background2D5System.TransitionType.NONE
		}
		
		# Gerar objetos do cache
		_generate_objects_from_cache(test_content, true)
		
		# Registrar no histórico
		register_chunk_generation(test_pos, test_content)
		
		print("  ✅ Bioma %s testado (chunk %s)" % [biome.name.capitalize(), test_pos])
	
	print("🧪 === TODOS OS BIOMAS TESTADOS ===\n")

## MODIFICADO: Define a referência do jogador. Esta função só deve ser chamada
## pela cena principal APÓS o sinal `pregeneration_completed` ser emitido.
func set_player_reference(player: Node2D):
	player_reference = player
	if player_reference:
		player_current_chunk = world_to_chunk_pos(player_reference.global_position)
		# A primeira atualização carrega os chunks iniciais ao redor do jogador (que já estarão no cache)
		update_chunks_around_player()
		print("🎮 Jogador posicionado. Iniciando monitoramento de chunks.")


# =============================================================================
# 2. LOOP PRINCIPAL E ATUALIZAÇÕES
# =============================================================================
func _process(_delta):
	# Se a pré-geração da cidade está ativa, processa a fila e nada mais.
	if pregeneration_active:
		process_pregeneration_queue()
		return
		
	# Só continua se o jogador existir (ou seja, após a pré-geração).
	if not player_reference:
		return

	# As filas são usadas para carregar chunks (já cacheados) e para a expansão do mundo.
	process_priority_generation_queue()
	process_generation_queue()
	
	# Verifica se o jogador mudou de chunk para disparar atualizações (com cooldown).
	var new_chunk = world_to_chunk_pos(player_reference.global_position)
	var current_time = Time.get_ticks_msec() / 1000.0
	
	if new_chunk != player_current_chunk and new_chunk != last_player_chunk:
		# Só atualiza se passou tempo suficiente desde a última atualização
		if current_time - last_chunk_update_time > chunk_update_cooldown:
			if is_debug_mode: print("⚡ Jogador mudou para o chunk: %s (era %s)" % [new_chunk, player_current_chunk])
			last_player_chunk = player_current_chunk
			player_current_chunk = new_chunk
			last_chunk_update_time = current_time
			update_chunks_around_player()

	## NOVO: Verifica continuamente se uma expansão do mundo é necessária.
	_check_and_trigger_expansion()


# =============================================================================
# 3. GERENCIAMENTO DE CHUNKS (CARREGAR/DESCARREGAR)
# =============================================================================
## MODIFICADO: Esta função agora foca apenas em carregar chunks JÁ EXISTENTES no
## `generated_chunks_history` e em descarregar os que estão distantes. A criação
## de chunks novos é responsabilidade exclusiva da lógica de expansão.
func update_chunks_around_player():
	var chunks_to_keep = {}
	var chunks_needed = []
	
	# Define os chunks que devem estar ativos ao redor do jogador.
	for x in range(-RENDER_DISTANCE, RENDER_DISTANCE + 1):
		for y in range(-RENDER_DISTANCE, RENDER_DISTANCE + 1):
			var chunk_pos = player_current_chunk + Vector2i(x, y)
			chunks_to_keep[chunk_pos] = true
			
			# Só processa chunks que ainda não estão carregados
			if not loaded_chunks.has(chunk_pos):
				chunks_needed.append(chunk_pos)
	
	# Processar apenas chunks que realmente precisam ser carregados
	for chunk_pos in chunks_needed:
		## LÓGICA MODIFICADA: Só enfileira para carregar se o chunk JÁ FOI GERADO (está na história).
		if generated_chunks_history.has(chunk_pos) and not generation_in_progress.has(chunk_pos):
			# A lógica de prioridade ainda é útil para carregar chunks mais próximos primeiro.
			if chunk_pos.distance_to(player_current_chunk) <= 1:
				queue_chunk_for_priority_generation(chunk_pos)
			else:
				queue_chunk_for_generation(chunk_pos)

	# A lógica de descarregamento permanece a mesma.
	var chunks_to_unload = []
	for chunk_pos in loaded_chunks.keys():
		if chunk_pos.distance_to(player_current_chunk) > UNLOAD_DISTANCE:
			chunks_to_unload.append(chunk_pos)
			
	for chunk_pos in chunks_to_unload:
		unload_chunk(chunk_pos)

func queue_chunk_for_priority_generation(chunk_pos: Vector2i):
	# Verificações mais rigorosas para evitar reprocessamento
	if generation_in_progress.has(chunk_pos) or priority_generation_queue.has(chunk_pos) or loaded_chunks.has(chunk_pos):
		return
	if is_debug_mode: print("⚡ Enfileirando chunk prioritário %s" % chunk_pos)
	generation_in_progress[chunk_pos] = true
	priority_generation_queue.append(chunk_pos)

func queue_chunk_for_generation(chunk_pos: Vector2i):
	# Verificações mais rigorosas para evitar reprocessamento
	if generation_in_progress.has(chunk_pos) or generation_queue.has(chunk_pos) or loaded_chunks.has(chunk_pos):
		return
	if is_debug_mode: print("Enfileirando chunk %s para geração." % chunk_pos)
	generation_in_progress[chunk_pos] = true
	generation_queue.append(chunk_pos)

func process_generation_queue():
	var chunks_processed = 0
	while not generation_queue.is_empty() and chunks_processed < MAX_CHUNKS_PER_FRAME:
		var chunk_pos = generation_queue.pop_front()
		if loaded_chunks.has(chunk_pos):
			generation_in_progress.erase(chunk_pos)
			continue
		generate_chunk(chunk_pos)
		chunks_processed += 1

func process_priority_generation_queue():
	var chunks_processed = 0
	var max_priority_chunks = MAX_CHUNKS_PER_FRAME * 2
	while not priority_generation_queue.is_empty() and chunks_processed < max_priority_chunks:
		var chunk_pos = priority_generation_queue.pop_front()
		if loaded_chunks.has(chunk_pos):
			generation_in_progress.erase(chunk_pos)
			continue
		generate_chunk_instantly(chunk_pos)
		chunks_processed += 1

# =============================================================================
# 4. LÓGICA DE GERAÇÃO DE CHUNK
# =============================================================================
# NOTA: Estas funções são agora chamadas pela pré-geração e pela expansão.
# Sua lógica interna não precisa de grandes mudanças.

func generate_chunk(chunk_pos: Vector2i):
	# Se o chunk já está carregado, não faça nada
	if loaded_chunks.has(chunk_pos):
		generation_in_progress.erase(chunk_pos)
		return
		
	if generated_chunks_history.has(chunk_pos):
		if is_debug_mode: print("Restaurando chunk %s do cache." % chunk_pos)
		restore_chunk_from_cache(chunk_pos)
	else:
		if is_debug_mode: print("Gerando novo chunk %s." % chunk_pos)
		generate_new_chunk(chunk_pos)

	generation_in_progress.erase(chunk_pos)
	chunk_generated.emit(chunk_pos)

func generate_chunk_instantly(chunk_pos: Vector2i):
	if loaded_chunks.has(chunk_pos): return
	
	generation_in_progress[chunk_pos] = true
	
	if fast_generation_cache.has(chunk_pos):
		if is_debug_mode: print("⚡ Restauração rápida: %s" % chunk_pos)
		restore_chunk_from_fast_cache(chunk_pos)
	elif generated_chunks_history.has(chunk_pos):
		restore_chunk_from_cache(chunk_pos)
	else:
		generate_new_chunk_fast(chunk_pos)
	
	generation_in_progress.erase(chunk_pos)
	chunk_generated.emit(chunk_pos)

# ... (O restante das funções de geração, população de nós e cache permanecem as mesmas)
# ... (generate_new_chunk, generate_new_chunk_fast, generate_chunk_content, _populate_chunk_node, etc...)
# ... (O código completo dessas funções está omitido por brevidade, mas deve ser mantido como no original)


# =============================================================================
# 7. PRÉ-GERAÇÃO E EXPANSÃO (SEÇÃO REESCRITA)
# =============================================================================

## MODIFICADO: Função adaptada para gerar a cidade inicial.
func start_world_pregeneration():
	"""Inicia o processo de pré-geração da cidade inicial."""
	if pregeneration_active: return
	
	if is_debug_mode: print("🏙️ Iniciando pré-geração da cidade (Raio: %d)..." % CITY_GENERATION_RADIUS)
	pregeneration_active = true
	
	# Cria a lista de chunks a serem gerados em uma área quadrada
	for x in range(-CITY_GENERATION_RADIUS, CITY_GENERATION_RADIUS + 1):
		for y in range(-CITY_GENERATION_RADIUS, CITY_GENERATION_RADIUS + 1):
			pregeneration_queue.append(Vector2i(x, y))
	
	pregeneration_total = pregeneration_queue.size()
	pregeneration_progress = 0
	
	## NOVO: Define os limites iniciais do mundo com base no raio de geração.
	var r = CITY_GENERATION_RADIUS
	world_bounds = Rect2i(-r, -r, r * 2 + 1, r * 2 + 1)
	
	pregeneration_started.emit()

## MODIFICADO: Processa a fila de pré-geração. O propósito agora é gerar a cidade inicial.
func process_pregeneration_queue():
	"""Processa a fila de pré-geração, cacheando os dados dos chunks."""
	var chunks_processed = 0
	while not pregeneration_queue.is_empty() and chunks_processed < CHUNKS_PER_FRAME_PRELOAD:
		var chunk_pos = pregeneration_queue.pop_front()
		
		if not generated_chunks_history.has(chunk_pos):
			# Usa nível SIMPLE na pré-geração para ter sprites reais mas carregamento rápido
			var content = generate_chunk_content(chunk_pos, GenerationDetail.SIMPLE)
			var chunk_node = _create_chunk_node(chunk_pos)
			
			# Adiciona o chunk à cena DURANTE a pré-geração para ser visível
			_populate_chunk_node(chunk_node, content)
			add_child(chunk_node)
			loaded_chunks[chunk_pos] = chunk_node
			
			register_chunk_generation(chunk_pos, content)
			save_chunk_to_cache(chunk_pos, content)
		
		chunks_processed += 1
		pregeneration_progress += 1
	
	pregeneration_progress_updated.emit(pregeneration_progress, pregeneration_total)
	
	if pregeneration_queue.is_empty():
		pregeneration_active = false
		pregeneration_completed.emit()
		if is_debug_mode: 
			print("✅ Pré-geração da cidade concluída. %d chunks cacheados." % pregeneration_total)
			print("🗺️ Limites do mundo inicializados: ", world_bounds)
			print("🎨 %d chunks visíveis na cena com sprites reais." % loaded_chunks.size())

## NOVO: Lógica principal para expansão do mundo sob demanda.
func _check_and_trigger_expansion():
	"""Verifica a posição do jogador e aciona a expansão do mundo se ele estiver perto da borda."""
	if world_bounds.size == Vector2i.ZERO: return # Não expandir se os limites não foram definidos.

	var center = world_bounds.get_center()

	# --- Verifica a borda DIREITA ---
	var dist_player_to_right = world_bounds.end.x - player_current_chunk.x
	var dist_center_to_right = world_bounds.end.x - center.x
	if not is_expanding.right and dist_player_to_right < dist_center_to_right * EXPANSION_TRIGGER_PERCENTAGE:
		_expand_world(Vector2i.RIGHT)
	elif is_expanding.right and dist_player_to_right > dist_center_to_right * EXPANSION_TRIGGER_PERCENTAGE:
		is_expanding.right = false # Reseta o gatilho se o jogador se afastar

	# --- Verifica a borda ESQUERDA ---
	var dist_player_to_left = player_current_chunk.x - world_bounds.position.x
	var dist_center_to_left = center.x - world_bounds.position.x
	if not is_expanding.left and dist_player_to_left < dist_center_to_left * EXPANSION_TRIGGER_PERCENTAGE:
		_expand_world(Vector2i.LEFT)
	elif is_expanding.left and dist_player_to_left > dist_center_to_left * EXPANSION_TRIGGER_PERCENTAGE:
		is_expanding.left = false

	# --- Verifica a borda INFERIOR (bottom) ---
	var dist_player_to_bottom = world_bounds.end.y - player_current_chunk.y
	var dist_center_to_bottom = world_bounds.end.y - center.y
	if not is_expanding.bottom and dist_player_to_bottom < dist_center_to_bottom * EXPANSION_TRIGGER_PERCENTAGE:
		_expand_world(Vector2i.DOWN)
	elif is_expanding.bottom and dist_player_to_bottom > dist_center_to_bottom * EXPANSION_TRIGGER_PERCENTAGE:
		is_expanding.bottom = false

	# --- Verifica a borda SUPERIOR (top) ---
	var dist_player_to_top = player_current_chunk.y - world_bounds.position.y
	var dist_center_to_top = center.y - world_bounds.position.y
	if not is_expanding.top and dist_player_to_top < dist_center_to_top * EXPANSION_TRIGGER_PERCENTAGE:
		_expand_world(Vector2i.UP)
	elif is_expanding.top and dist_player_to_top > dist_center_to_top * EXPANSION_TRIGGER_PERCENTAGE:
		is_expanding.top = false

## NOVO: Função que enfileira uma nova camada de chunks para geração.
func _expand_world(direction: Vector2i):
	"""Enfileira chunks na direção especificada: 1 frontal + 2 adjacentes (total: 3 chunks)."""
	if is_debug_mode: print("🗺️ EXPANDINDO MUNDO na direção: %s (3 chunks: frontal + adjacentes)" % direction)
	
	if direction == Vector2i.RIGHT:
		is_expanding.right = true
		var new_x = world_bounds.end.x  # Próxima coluna à direita
		# Gera chunk frontal + adjacentes (cima e baixo)
		for y in range(world_bounds.position.y, world_bounds.end.y):
			queue_chunk_for_generation(Vector2i(new_x, y))
		# Expandir também um chunk acima e abaixo se necessário
		queue_chunk_for_generation(Vector2i(new_x, world_bounds.position.y - 1))  # Acima
		queue_chunk_for_generation(Vector2i(new_x, world_bounds.end.y))  # Abaixo
		world_bounds.size.x += EXPANSION_LAYER_SIZE
		# Expandir limites verticais também
		world_bounds.position.y -= 1
		world_bounds.size.y += 2

	elif direction == Vector2i.LEFT:
		is_expanding.left = true
		var new_x = world_bounds.position.x - 1  # Próxima coluna à esquerda
		# Gera chunk frontal + adjacentes (cima e baixo)
		for y in range(world_bounds.position.y, world_bounds.end.y):
			queue_chunk_for_generation(Vector2i(new_x, y))
		# Expandir também um chunk acima e abaixo se necessário
		queue_chunk_for_generation(Vector2i(new_x, world_bounds.position.y - 1))  # Acima
		queue_chunk_for_generation(Vector2i(new_x, world_bounds.end.y))  # Abaixo
		world_bounds.position.x -= EXPANSION_LAYER_SIZE
		world_bounds.size.x += EXPANSION_LAYER_SIZE
		# Expandir limites verticais também
		world_bounds.position.y -= 1
		world_bounds.size.y += 2

	elif direction == Vector2i.DOWN: # Bottom
		is_expanding.bottom = true
		var new_y = world_bounds.end.y  # Próxima linha abaixo
		# Gera chunk frontal + adjacentes (esquerda e direita)
		for x in range(world_bounds.position.x, world_bounds.end.x):
			queue_chunk_for_generation(Vector2i(x, new_y))
		# Expandir também um chunk à esquerda e direita se necessário
		queue_chunk_for_generation(Vector2i(world_bounds.position.x - 1, new_y))  # Esquerda
		queue_chunk_for_generation(Vector2i(world_bounds.end.x, new_y))  # Direita
		world_bounds.size.y += EXPANSION_LAYER_SIZE
		# Expandir limites horizontais também
		world_bounds.position.x -= 1
		world_bounds.size.x += 2

	elif direction == Vector2i.UP: # Top
		is_expanding.top = true
		var new_y = world_bounds.position.y - 1  # Próxima linha acima
		# Gera chunk frontal + adjacentes (esquerda e direita)
		for x in range(world_bounds.position.x, world_bounds.end.x):
			queue_chunk_for_generation(Vector2i(x, new_y))
		# Expandir também um chunk à esquerda e direita se necessário
		queue_chunk_for_generation(Vector2i(world_bounds.position.x - 1, new_y))  # Esquerda
		queue_chunk_for_generation(Vector2i(world_bounds.end.x, new_y))  # Direita
		world_bounds.position.y -= EXPANSION_LAYER_SIZE
		world_bounds.size.y += EXPANSION_LAYER_SIZE
		# Expandir limites horizontais também
		world_bounds.position.x -= 1
		world_bounds.size.x += 2
		
	if is_debug_mode: print("  -> Novos limites do mundo: ", world_bounds)

## MODIFICADO: Função atualizada para refletir o novo sistema de geração única.
func get_pregeneration_progress() -> Dictionary:
	"""Retorna informações detalhadas sobre o progresso da pré-geração da cidade."""
	var percentage = 0.0
	if pregeneration_total > 0:
		percentage = (float(pregeneration_progress) / float(pregeneration_total)) * 100.0
	
	return {
		"progress": pregeneration_progress,
		"total": pregeneration_total,
		"percentage": percentage,
		"is_active": pregeneration_active,
	}

# =============================================================================
# 8. FUNÇÕES AUXILIARES E IMPLEMENTAÇÕES ESSENCIAIS
# =============================================================================

func _create_chunk_node(chunk_pos: Vector2i) -> Node2D:
	var chunk_node = Node2D.new()
	chunk_node.name = "Chunk_%d_%d" % [chunk_pos.x, chunk_pos.y]
	chunk_node.position = chunk_to_world_pos(chunk_pos)
	return chunk_node

func world_to_chunk_pos(world_pos: Vector2) -> Vector2i:
	return Vector2i(floor(world_pos.x / CHUNK_SIZE), floor(world_pos.y / CHUNK_SIZE))

func chunk_to_world_pos(chunk_pos: Vector2i) -> Vector2:
	return Vector2(chunk_pos) * CHUNK_SIZE

# =============================================================================
# 9. IMPLEMENTAÇÕES DAS FUNÇÕES FALTANTES
# =============================================================================

func unload_chunk(chunk_pos: Vector2i):
	"""Remove um chunk da memória e da cena."""
	if not loaded_chunks.has(chunk_pos):
		return
		
	var chunk_node = loaded_chunks[chunk_pos]
	if chunk_node and is_instance_valid(chunk_node):
		chunk_node.queue_free()
	
	loaded_chunks.erase(chunk_pos)
	chunk_unloaded.emit(chunk_pos)
	
	if is_debug_mode:
		print("🗑️ Chunk %s descarregado." % chunk_pos)

func generate_new_chunk(chunk_pos: Vector2i):
	"""Gera um novo chunk completo com nível de detalhe atual."""
	# Verificar se o chunk já está carregado
	if loaded_chunks.has(chunk_pos):
		if is_debug_mode:
			print("⚠️ Chunk %s já está carregado, não será gerado novamente." % chunk_pos)
		return
		
	var content = generate_chunk_content(chunk_pos, CURRENT_GENERATION_DETAIL)
	var chunk_node = _create_chunk_node(chunk_pos)
	
	_populate_chunk_node(chunk_node, content)
	
	add_child(chunk_node)
	loaded_chunks[chunk_pos] = chunk_node
	
	register_chunk_generation(chunk_pos, content)
	save_chunk_to_cache(chunk_pos, content)

func generate_new_chunk_fast(chunk_pos: Vector2i):
	"""Gera um novo chunk com geração rápida e cache."""
	# Verificar se o chunk já está carregado
	if loaded_chunks.has(chunk_pos):
		if is_debug_mode:
			print("⚠️ Chunk %s já está carregado, não será gerado rapidamente." % chunk_pos)
		return
		
	var content = generate_chunk_content(chunk_pos, GenerationDetail.PLACEHOLDER)
	var chunk_node = _create_chunk_node(chunk_pos)
	
	_populate_chunk_node(chunk_node, content)
	
	add_child(chunk_node)
	loaded_chunks[chunk_pos] = chunk_node
	fast_generation_cache[chunk_pos] = content
	
	register_chunk_generation(chunk_pos, content)

func restore_chunk_from_cache(chunk_pos: Vector2i):
	"""Restaura um chunk a partir do cache completo."""
	# Verificar se o chunk já está carregado
	if loaded_chunks.has(chunk_pos):
		if is_debug_mode:
			print("⚠️ Chunk %s já está carregado, não será restaurado novamente." % chunk_pos)
		return
		
	if not chunk_cache.has(chunk_pos):
		if is_debug_mode:
			print("⚠️ Tentativa de restaurar chunk %s que não está no cache." % chunk_pos)
		return
		
	var content = chunk_cache[chunk_pos]
	var chunk_node = _create_chunk_node(chunk_pos)
	
	_populate_chunk_node(chunk_node, content)
	
	add_child(chunk_node)
	loaded_chunks[chunk_pos] = chunk_node

func restore_chunk_from_fast_cache(chunk_pos: Vector2i):
	"""Restaura um chunk a partir do cache rápido."""
	# Verificar se o chunk já está carregado
	if loaded_chunks.has(chunk_pos):
		if is_debug_mode:
			print("⚠️ Chunk %s já está carregado, não será restaurado do cache rápido." % chunk_pos)
		return
		
	if not fast_generation_cache.has(chunk_pos):
		if is_debug_mode:
			print("⚠️ Tentativa de restaurar chunk %s que não está no cache rápido." % chunk_pos)
		return
		
	var content = fast_generation_cache[chunk_pos]
	var chunk_node = _create_chunk_node(chunk_pos)
	
	_populate_chunk_node(chunk_node, content)
	
	add_child(chunk_node)
	loaded_chunks[chunk_pos] = chunk_node

func generate_chunk_content(chunk_pos: Vector2i, detail_level: GenerationDetail) -> Dictionary:
	"""Gera o conteúdo de um chunk baseado no nível de detalhe especificado usando APENAS cache de componentes."""
	var content = {
		"chunk_pos": chunk_pos,
		"detail_level": detail_level,
		"objects": [],
		"terrain_type": "forest",
		"biome_type": Background2D5System.BiomeType.FOREST,
		"elevation": Background2D5System.ElevationType.GROUND_LEVEL,
		"transition": Background2D5System.TransitionType.NONE
	}
	
	# Determina o tipo de terreno baseado no ruído
	var world_pos = chunk_to_world_pos(chunk_pos)
	var noise_value = noise.get_noise_2d(world_pos.x, world_pos.y)
	var elevation_noise = noise.get_noise_2d(world_pos.x * 0.1, world_pos.y * 0.1)
	var secondary_noise = noise.get_noise_2d(world_pos.x * 0.03, world_pos.y * 0.03)
	
	# DEBUG: Imprimir valores de ruído para alguns chunks
	if is_debug_mode and (chunk_pos.x % 5 == 0 and chunk_pos.y % 5 == 0):
		print("🎲 Chunk %s: noise=%.3f, elevation=%.3f, secondary=%.3f" % [chunk_pos, noise_value, elevation_noise, secondary_noise])
	
	# Mapeamento mais equilibrado de biomas baseado no ruído
	# Usar noise_value primário + secondary_noise para mais variedade
	var combined_noise = (noise_value + secondary_noise * 0.3)
	
	if combined_noise > 0.5:
		content.terrain_type = "mountain"
		content.biome_type = Background2D5System.BiomeType.MOUNTAIN
		content.elevation = Background2D5System.ElevationType.ELEVATED_HIGH
	elif combined_noise > 0.25:
		content.terrain_type = "forest"
		content.biome_type = Background2D5System.BiomeType.FOREST
		content.elevation = Background2D5System.ElevationType.GROUND_LEVEL
	elif combined_noise > 0.0:
		content.terrain_type = "city"
		content.biome_type = Background2D5System.BiomeType.CITY
		content.elevation = Background2D5System.ElevationType.GROUND_LEVEL
	elif combined_noise > -0.15:
		content.terrain_type = "desert"
		content.biome_type = Background2D5System.BiomeType.DESERT
		content.elevation = Background2D5System.ElevationType.GROUND_LEVEL
	elif combined_noise > -0.3:
		content.terrain_type = "swamp"
		content.biome_type = Background2D5System.BiomeType.SWAMP
		content.elevation = Background2D5System.ElevationType.UNDERGROUND
	elif combined_noise > -0.45:
		content.terrain_type = "cave"
		content.biome_type = Background2D5System.BiomeType.CAVE
		content.elevation = Background2D5System.ElevationType.DEEP_UNDERGROUND
	elif combined_noise > -0.6:
		content.terrain_type = "dungeon"
		content.biome_type = Background2D5System.BiomeType.DUNGEON
		content.elevation = Background2D5System.ElevationType.UNDERGROUND
	else:
		# Biomas extremos baseados em noise terciário
		var extreme_noise = noise.get_noise_2d(world_pos.x * 0.07, world_pos.y * 0.07)
		if extreme_noise > 0.0:
			content.terrain_type = "lava"
			content.biome_type = Background2D5System.BiomeType.LAVA
			content.elevation = Background2D5System.ElevationType.UNDERGROUND
		else:
			content.terrain_type = "snow"
			content.biome_type = Background2D5System.BiomeType.SNOW
			content.elevation = Background2D5System.ElevationType.ELEVATED_LOW
			content.biome_type = Background2D5System.BiomeType.SNOW
			content.elevation = Background2D5System.ElevationType.ELEVATED_LOW
	
	# Determinar transições baseadas na elevação
	if elevation_noise > 0.7:
		content.transition = Background2D5System.TransitionType.STAIRS_UP
	elif elevation_noise > 0.5:
		content.transition = Background2D5System.TransitionType.RAMP_UP
	elif elevation_noise < -0.7:
		content.transition = Background2D5System.TransitionType.STAIRS_DOWN
	elif elevation_noise < -0.5:
		content.transition = Background2D5System.TransitionType.RAMP_DOWN
	
	# APENAS cache de componentes - sem fallbacks
	if component_cache_initialized:
		match detail_level:
			GenerationDetail.PLACEHOLDER:
				_generate_objects_from_cache(content, false)  # Usa cache mesmo no placeholder
			GenerationDetail.SIMPLE:
				_generate_objects_from_cache(content, false)  # Versão simples
			GenerationDetail.FULL:
				_generate_objects_from_cache(content, true)   # Versão completa
	else:
		# Se cache não estiver pronto, espera até estar
		push_warning("Cache de componentes não inicializado! Gerando chunk vazio.")
	
	return content

func _generate_objects_from_cache(content: Dictionary, full_detail: bool):
	"""Gera objetos dinamicamente usando texturas base do cache para máxima performance."""
	var rng = RandomNumberGenerator.new()
	rng.seed = hash(str(content.chunk_pos))
	
	# Obter configuração do terreno
	var terrain_config = terrain_configs_cache.get(content.terrain_type, terrain_configs_cache["forest"])
	
	# Determinar número de objetos
	var object_count = rng.randi_range(terrain_config.spawn_count_range.x, terrain_config.spawn_count_range.y)
	if not full_detail:
		object_count = int(object_count * 0.7)
	
	# Gerar objetos dinamicamente usando texturas base
	for i in range(object_count):
		var category = _select_weighted_category(terrain_config.object_categories, terrain_config.object_weights, rng)
		var base_templates = object_variants_cache.get(category, [])
		
		if base_templates.size() > 0:
			var base_template = base_templates[0]  # Usar primeira (e única) textura base
			
			# Criar objeto dinâmico com textura base + variações
			var obj = {
				"texture": base_template.base_texture,
				"type": base_template.type,
				"position": Vector2(
					rng.randf_range(50, CHUNK_SIZE - 50),
					rng.randf_range(50, CHUNK_SIZE - 50)
				),
				"scale": Vector2(
					rng.randf_range(0.8, 1.2),
					rng.randf_range(0.8, 1.2)
				),
				"z_index": _get_object_z_index(category)
			}
			
			# Aplicar offset de elevação
			if content.has("elevation"):
				match content.elevation:
					Background2D5System.ElevationType.ELEVATED_HIGH:
						obj.position.y -= 16
						obj.z_index += 5
					Background2D5System.ElevationType.ELEVATED_LOW:
						obj.position.y -= 8
						obj.z_index += 2
					Background2D5System.ElevationType.UNDERGROUND:
						obj.position.y += 8
						obj.z_index -= 2
					Background2D5System.ElevationType.DEEP_UNDERGROUND:
						obj.position.y += 16
						obj.z_index -= 5
			
			content.objects.append(obj)
	
	# Adicionar item especial ocasionalmente
	if rng.randf() < terrain_config.special_chance:
		var item_templates = object_variants_cache.get("items", [])
		if item_templates.size() > 0:
			var item_template = item_templates[0]
			var special_item = {
				"texture": item_template.base_texture,
				"type": item_template.type,
				"position": Vector2(
					rng.randf_range(100, CHUNK_SIZE - 100),
					rng.randf_range(100, CHUNK_SIZE - 100)
				),
				"scale": Vector2(0.8, 0.8),
				"z_index": 8
			}
			
			# Aplicar offset de elevação ao item especial
			if content.has("elevation"):
				match content.elevation:
					Background2D5System.ElevationType.ELEVATED_HIGH:
						special_item.position.y -= 16
					Background2D5System.ElevationType.ELEVATED_LOW:
						special_item.position.y -= 8
					Background2D5System.ElevationType.UNDERGROUND:
						special_item.position.y += 8
					Background2D5System.ElevationType.DEEP_UNDERGROUND:
						special_item.position.y += 16
			
			content.objects.append(special_item)

func _get_object_z_index(category: String) -> int:
	"""Retorna z_index padrão para cada categoria de objeto."""
	match category:
		"trees": return 5
		"rocks": return 1
		"buildings": return 3
		"structures": return 2
		"items": return 8
		"characters": return 10
		_: return 1

func _select_weighted_category(categories: Array, weights: Array, rng: RandomNumberGenerator) -> String:
	"""Seleciona uma categoria baseada nos pesos especificados."""
	var total_weight = 0.0
	for weight in weights:
		total_weight += weight
	
	var random_value = rng.randf() * total_weight
	var current_weight = 0.0
	
	for i in range(categories.size()):
		current_weight += weights[i]
		if random_value <= current_weight:
			return categories[i]
	
	# Fallback para a primeira categoria
	return categories[0] if categories.size() > 0 else "trees"

func _populate_chunk_node(chunk_node: Node2D, content: Dictionary):
	"""Popula um nó de chunk usando cache otimizado para máxima performance."""
	
	# USAR CACHE DE BACKGROUND: Duplicar background pré-gerado em vez de criar novo
	var terrain_type = content.get("terrain_type", "forest")
	var elevation = content.get("elevation", Background2D5System.ElevationType.GROUND_LEVEL)
	
	if background_tiles_cache.has(terrain_type):
		# RÁPIDO: Duplicar background do cache
		var cached_background = background_tiles_cache[terrain_type]
		var background_node = cached_background.duplicate()
		background_node.name = "Background_" + terrain_type
		
		# Aplicar offset de elevação ao background
		var depth_offset = 0
		match elevation:
			Background2D5System.ElevationType.ELEVATED_HIGH:
				depth_offset = -16
				background_node.z_index = 5
			Background2D5System.ElevationType.ELEVATED_LOW:
				depth_offset = -8
				background_node.z_index = 2
			Background2D5System.ElevationType.GROUND_LEVEL:
				depth_offset = 0
				background_node.z_index = 0
			Background2D5System.ElevationType.UNDERGROUND:
				depth_offset = 8
				background_node.z_index = -2
			Background2D5System.ElevationType.DEEP_UNDERGROUND:
				depth_offset = 16
				background_node.z_index = -5
		
		background_node.position.y += depth_offset
		background_node.z_index = -10 + background_node.z_index
		
		# Aplicar efeitos de elevação
		if depth_offset != 0:
			var shadow_modulate = Color.WHITE
			if depth_offset > 0:  # Subterrâneo - mais escuro
				shadow_modulate = Color(0.7, 0.7, 0.7, 1.0)
			else:  # Elevado - mais claro
				shadow_modulate = Color(1.2, 1.2, 1.2, 1.0)
			background_node.modulate = shadow_modulate
		
		chunk_node.add_child(background_node)
	else:
		print("⚠️ Background não encontrado no cache: %s" % terrain_type)
	
	# RÁPIDO: Adicionar objetos usando texturas do cache
	for obj in content.objects:
		if obj.has("texture") and obj.texture != null:
			var sprite = Sprite2D.new()
			sprite.position = obj.position
			sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			sprite.texture = obj.texture
			
			# Aplicar propriedades
			if obj.has("scale"):
				sprite.scale = obj.scale
			if obj.has("z_index"):
				sprite.z_index = obj.z_index
			
			chunk_node.add_child(sprite)
	
	if is_debug_mode:
		var elevation_name = "GROUND"
		if content.has("elevation"):
			elevation_name = Background2D5System.ElevationType.keys()[content.elevation]
		print("⚡ Chunk %s RÁPIDO: %d objetos (bioma: %s, elevação: %s)" % [content.chunk_pos, content.objects.size(), content.terrain_type, elevation_name])

func register_chunk_generation(chunk_pos: Vector2i, content: Dictionary):
	"""Registra a geração de um chunk no histórico."""
	var elevation_name = "GROUND"
	if content.has("elevation"):
		elevation_name = Background2D5System.ElevationType.keys()[content.elevation]
	
	var transition_name = "NONE"
	if content.has("transition"):
		transition_name = Background2D5System.TransitionType.keys()[content.transition]
	
	generated_chunks_history[chunk_pos] = {
		"generated_at": Time.get_unix_time_from_system(),
		"terrain_type": content.terrain_type,
		"biome_type": content.get("biome_type", Background2D5System.BiomeType.FOREST),
		"elevation": content.get("elevation", Background2D5System.ElevationType.GROUND_LEVEL),
		"transition": content.get("transition", Background2D5System.TransitionType.NONE),
		"elevation_name": elevation_name,
		"transition_name": transition_name,
		"object_count": content.objects.size()
	}
	
	# DEBUG: Log da geração do chunk
	if is_debug_mode:
		print("📊 Chunk %s registrado: bioma=%s, elevação=%s, objetos=%d" % [
			chunk_pos, 
			content.terrain_type.capitalize(), 
			elevation_name, 
			content.objects.size()
		])

func save_chunk_to_cache(chunk_pos: Vector2i, content: Dictionary):
	"""Salva o conteúdo de um chunk no cache."""
	chunk_cache[chunk_pos] = content.duplicate(true)

# =============================================================================
# 10. FUNÇÕES DE DEBUG
# =============================================================================

# Todas as funções de debug foram removidas para garantir apenas sprites reais
	
