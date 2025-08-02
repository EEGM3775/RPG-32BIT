extends Node
class_name ProceduralWorldGenerator
# Gerador procedural de mundo para RPG 32BIT

# Preload das classes necessárias
const GemItem = preload("res://items/collectibles/ExperienceGem.gd")

# Preload dos sistemas de sprites de personagens
const CityCharacterSystem = preload("res://graphics/sprites/characters/CityCharacterSystem.gd")
const ForestCharacterSystem = preload("res://graphics/sprites/characters/ForestCharacterSystem.gd")
const SwampCharacterSystem = preload("res://graphics/sprites/characters/SwampCharacterSystem.gd")
const CaveCharacterSystem = preload("res://graphics/sprites/characters/CaveCharacterSystem.gd")
const DesertCharacterSystem = preload("res://graphics/sprites/characters/DesertCharacterSystem.gd")

# Preload dos sistemas de personagens
const RetroCharacterBase = preload("res://characters/base/RetroCharacterBase.gd")
const MainCharacter = preload("res://characters/main/MainCharacter.gd")
const CityNPC = preload("res://characters/npcs/CityNPC.gd")
const ForestEnemy = preload("res://characters/enemies/ForestEnemy.gd")
const SwampCreature = preload("res://characters/creatures/SwampCreature.gd")
const DungeonBoss = preload("res://characters/bosses/DungeonBoss.gd")
const CharacterManager = preload("res://core/CharacterManager.gd")

@export var world_size: Vector2 = Vector2(1600, 1200)
@export var seed_value: int = 0
@export var tree_density: float = 0.02  # 2% de chance por célula
@export var rock_density: float = 0.01  # 1% de chance por célula
@export var item_density: float = 0.005 # 0.5% de chance por célula
@export var npc_count: int = 3
@export var grid_size: int = 50  # Tamanho da célula do grid

# Configurações de personagens
@export var character_density: float = 0.008  # 0.8% de chance por célula
@export var enemy_density: float = 0.012  # 1.2% de chance por célula
@export var boss_spawn_chance: float = 0.001  # 0.1% de chance por área

# Configurações de densidade base
var base_npc_density: float = 5.0  # Base para NPCs por área
var base_enemy_density: float = 8.0  # Base para inimigos por área

var noise: FastNoiseLite
var generated_objects: Array[Node] = []
var character_manager: CharacterManager = null
var current_environment: String = "city"

signal world_generated()

func _ready():
	setup_noise()
	setup_character_manager()

func setup_character_manager():
	if not character_manager:
		character_manager = CharacterManager.new()
		add_child(character_manager)
		print("✅ CharacterManager criado e configurado")

func setup_noise():
	noise = FastNoiseLite.new()
	if seed_value == 0:
		seed_value = randi()
	noise.seed = seed_value
	noise.frequency = 0.01
	noise.noise_type = FastNoiseLite.TYPE_PERLIN

func generate_world(world_node: Node2D) -> void:
	print("🌍 Iniciando geração procedural do mundo...")
	print("📊 Seed: %d | Tamanho: %s" % [seed_value, world_size])
	
	# Limpar mundo anterior se existir
	clear_world()
	
	# Detectar ambiente baseado na posição ou configuração
	detect_current_environment()
	
	# Gerar diferentes tipos de objetos
	generate_terrain_objects(world_node)
	await generate_collectible_items(world_node)
	
	# Gerar personagens usando o novo sistema
	generate_characters(world_node)
	
	print("✅ Mundo procedural gerado com sucesso!")
	print("📈 Objetos criados: %d" % generated_objects.size())
	world_generated.emit()

func detect_current_environment():
	# Detectar ambiente baseado na seed ou posição
	var env_hash = seed_value % 5
	match env_hash:
		0: current_environment = "city"
		1: current_environment = "forest"
		2: current_environment = "swamp"
		3: current_environment = "cave"
		_: current_environment = "desert"
	
	print("🌍 Ambiente detectado: %s" % current_environment)

func generate_terrain_objects(world_node: Node2D):
	print("🌳 Gerando objetos do terreno...")
	var trees_created = 0
	var rocks_created = 0
	
	# Percorrer grid do mundo
	for x in range(0, int(world_size.x), grid_size):
		for y in range(0, int(world_size.y), grid_size):
			var pos = Vector2(x, y)
			
			# Usar noise para determinar tipo de terreno
			var noise_value = noise.get_noise_2d(x, y)
			var height_value = (noise_value + 1.0) / 2.0  # Normalizar para 0-1
			
			# Gerar objetos baseado no noise e densidade
			if should_place_object(pos, tree_density, height_value, 0.3, 0.8):
				var tree = create_procedural_tree(pos, height_value)
				world_node.add_child(tree)
				generated_objects.append(tree)
				trees_created += 1
			
			elif should_place_object(pos, rock_density, height_value, 0.1, 0.4):
				var rock = create_procedural_rock(pos, height_value)
				world_node.add_child(rock)
				generated_objects.append(rock)
				rocks_created += 1
	
	print("🌳 Árvores criadas: %d" % trees_created)
	print("🪨 Pedras criadas: %d" % rocks_created)

func generate_collectible_items(world_node: Node2D):
	print("💎 Gerando itens coletáveis...")
	var items_created = 0
	
	# Usar padrão diferente para itens (mais esparso)
	for x in range(grid_size, int(world_size.x) - grid_size, grid_size * 2):
		for y in range(grid_size, int(world_size.y) - grid_size, grid_size * 2):
			var pos = Vector2(x, y)
			
			# Verificar se posição está livre de obstáculos
			if is_position_clear(pos, 80) and randf() < item_density:
				var gem = await create_procedural_gem(pos)
				world_node.add_child(gem)
				generated_objects.append(gem)
				items_created += 1
	
	print("💎 Gemas de XP criadas: %d" % items_created)

func generate_npcs(world_node: Node2D):
	print("👥 Gerando NPCs...")
	
	for i in range(npc_count):
		var pos = find_clear_position_for_npc()
		var npc = create_procedural_npc(pos, i)
		world_node.add_child(npc)
		generated_objects.append(npc)
	
	print("👥 NPCs criados: %d" % npc_count)

func generate_characters(world_node: Node2D):
	print("👥 Gerando personagens procedurais...")
	var characters_created = 0
	
	# Gerar NPCs baseados no ambiente
	characters_created += generate_environment_npcs(world_node)
	
	# Gerar inimigos
	characters_created += generate_environment_enemies(world_node)
	
	# Gerar chefe se aplicável
	if should_spawn_boss():
		characters_created += generate_environment_boss(world_node)
	
	print("👥 Total de personagens criados: %d" % characters_created)

func generate_environment_npcs(world_node: Node2D) -> int:
	var npcs_created = 0
	var target_npcs = get_npc_count_for_environment()
	
	for i in range(target_npcs):
		var npc_pos = find_clear_position_for_character()
		if npc_pos == Vector2.ZERO:
			continue
		
		var npc_type = get_random_npc_type_for_environment()
		var npc = create_character_instance("npc", npc_type, npc_pos)
		
		if npc:
			world_node.add_child(npc)
			generated_objects.append(npc)
			npcs_created += 1
	
	return npcs_created

func generate_environment_enemies(world_node: Node2D) -> int:
	var enemies_created = 0
	var target_enemies = get_enemy_count_for_environment()
	
	for i in range(target_enemies):
		var enemy_pos = find_clear_position_for_character()
		if enemy_pos == Vector2.ZERO:
			continue
		
		var enemy_type = get_random_enemy_type_for_environment()
		var enemy = create_character_instance("enemy", enemy_type, enemy_pos)
		
		if enemy:
			world_node.add_child(enemy)
			generated_objects.append(enemy)
			enemies_created += 1
	
	return enemies_created

func generate_environment_boss(world_node: Node2D) -> int:
	var boss_pos = find_clear_position_for_boss()
	if boss_pos == Vector2.ZERO:
		return 0
	
	var boss_type = get_random_boss_type_for_environment()
	var boss = create_character_instance("boss", boss_type, boss_pos)
	
	if boss:
		world_node.add_child(boss)
		generated_objects.append(boss)
		print("👑 Chefe spawned: %s em %s" % [boss.character_name, boss_pos])
		return 1
	
	return 0

func should_place_object(pos: Vector2, density: float, noise_value: float, min_height: float, max_height: float) -> bool:
	# Verificar densidade básica
	if randf() > density:
		return false
	
	# Verificar se altura do noise está no range apropriado
	if noise_value < min_height or noise_value > max_height:
		return false
	
	# Verificar se posição não está muito próxima das bordas
	var margin = 100
	if pos.x < margin or pos.x > world_size.x - margin:
		return false
	if pos.y < margin or pos.y > world_size.y - margin:
		return false
	
	# Verificar se posição está livre
	return is_position_clear(pos, 60)

func is_position_clear(pos: Vector2, radius: float) -> bool:
	# Verificar se não há outros objetos muito próximos
	for obj in generated_objects:
		if obj and is_instance_valid(obj):
			var distance = pos.distance_to(obj.global_position)
			if distance < radius:
				return false
	return true

func find_clear_position_for_npc() -> Vector2:
	var attempts = 50
	var margin = 150
	
	for i in range(attempts):
		var pos = Vector2(
			randf_range(margin, world_size.x - margin),
			randf_range(margin, world_size.y - margin)
		)
		
		if is_position_clear(pos, 120):
			return pos
	
	# Fallback: posição garantida
	return Vector2(world_size.x * 0.5, world_size.y * 0.5)

func create_procedural_tree(pos: Vector2, height_value: float) -> WorldObject:
	# Escolher tipo de árvore baseado na altura e noise
	var tree_types = ["oak", "pine", "birch", "willow"]
	var tree_type: String
	
	# Distribuição baseada na altura do terreno
	if height_value < 0.3:
		# Terreno baixo - salgueiros e bétulas
		tree_type = "willow" if randf() < 0.6 else "birch"
	elif height_value > 0.7:
		# Terreno alto - pinheiros e carvalhos
		tree_type = "pine" if randf() < 0.7 else "oak"
	else:
		# Terreno médio - mistura de todos
		tree_type = tree_types[randi() % tree_types.size()]
	
	# Criar árvore usando WorldObjectFactory
	var tree = WorldObjectFactory.create_tree(pos, tree_type)
	
	# Variar árvore baseado na altura do terreno
	var sprite = tree.get_child(0)
	if sprite and sprite is Sprite2D:
		# Árvores em terreno mais alto são ligeiramente maiores
		var scale_factor = 1.1 + (height_value * 0.4)  # 1.1 a 1.5
		sprite.scale = sprite.scale * scale_factor
		
		# Manter cores autênticas 16-bit (sem modulação que quebra a estética)
		# As paletas já estão otimizadas no ObjectSpriteSystem
	
	return tree

func create_procedural_rock(pos: Vector2, height_value: float) -> WorldObject:
	# Usar WorldObjectFactory com sprites 16-bit avançados
	var rock = WorldObjectFactory.create_object(WorldObjectFactory.ObjectType.ROCK, pos)
	
	# Variar pedra baseado na altura
	var sprite = rock.get_child(0)
	if sprite and sprite is Sprite2D:
		# Pedras em terreno baixo são maiores
		var scale_factor = 0.4 + ((1.0 - height_value) * 0.4)  # 0.4 a 0.8
		sprite.scale = Vector2(scale_factor, scale_factor * 0.9)
		
		# Variar tonalidade de cinza
		var gray_intensity = 0.6 + (height_value * 0.3)
		sprite.modulate = Color(gray_intensity, gray_intensity, gray_intensity + 0.1)
	
	return rock

func create_procedural_gem(pos: Vector2) -> ExperienceGem:
	var gem = GemItem.new()
	gem.position = pos
	gem.add_to_group("collectibles")  # Adicionar ao grupo correto
	
	# Variar valor da gema aleatoriamente
	var gem_values = [15, 25, 35, 50]
	gem.experience_amount = gem_values[randi() % gem_values.size()]
	
	# Aguardar um frame para sprite ser criado
	await get_tree().process_frame
	
	# Variar cor baseado no valor
	var sprite = gem.get_child(0) if gem.get_child_count() > 0 else null
	if sprite and sprite is Sprite2D:
		match gem.experience_amount:
			15: sprite.modulate = Color("#FFD700")  # Ouro
			25: sprite.modulate = Color("#00FFFF")  # Ciano
			35: sprite.modulate = Color("#FF8C00")  # Laranja
			50: sprite.modulate = Color("#FF1493")  # Rosa brilhante
	
	return gem

func create_procedural_npc(pos: Vector2, index: int) -> CharacterBody2D:
	var npc = CharacterBody2D.new()
	npc.name = "NPC_Procedural_" + str(index)
	npc.position = pos
	
	# Criar sprite usando o sistema de personagens da cidade
	var animated_sprite: AnimatedSprite2D
	
	# Variar tipo de NPC baseado no índice
	match index % 4:
		0: animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.GUARD)
		1: animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.MERCHANT)
		2: animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.BLACKSMITH)
		3: animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.PRIEST)
	
	animated_sprite.scale = Vector2(1.5, 1.5)  # Escala consistente com player
	npc.add_child(animated_sprite)
	
	# Colisão
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(32, 48)
	collision.shape = shape
	npc.add_child(collision)
	
	# Adicionar ao grupo
	npc.add_to_group("npcs")
	
	print("👤 NPC 16-bit criado: %s na posição %s" % [npc.name, pos])
	
	return npc

func clear_world():
	for obj in generated_objects:
		if obj and is_instance_valid(obj):
			obj.queue_free()
	generated_objects.clear()

func regenerate_world(world_node: Node2D):
	print("🔄 Regenerando mundo com nova seed...")
	seed_value = randi()
	setup_noise()
	generate_world(world_node)

func set_world_parameters(new_size: Vector2, tree_dens: float, rock_dens: float, item_dens: float):
	world_size = new_size
	tree_density = tree_dens
	rock_density = rock_dens
	item_density = item_dens
	print("⚙️ Parâmetros do mundo atualizados")

func get_generation_stats() -> Dictionary:
	var trees = 0
	var rocks = 0
	var items = 0
	var npcs = 0
	
	for obj in generated_objects:
		if obj and is_instance_valid(obj):
			if obj.name.begins_with("Tree"):
				trees += 1
			elif obj.name.begins_with("Rock"):
				rocks += 1
			elif obj.name.begins_with("ExperienceGem"):
				items += 1
		elif obj.name.begins_with("NPC"):
			npcs += 1

	return {
		"seed": seed_value,
		"total_objects": generated_objects.size(),
		"trees": trees,
		"rocks": rocks,
		"items": items,
		"npcs": npcs,
		"world_size": world_size
	}

# ===== SISTEMA DE CRIAÇÃO DE PERSONAGENS =====

func create_character_instance(character_category: String, character_type: String, position: Vector2) -> Node:
	var character_instance = null
	
	match character_category:
		"npc":
			character_instance = create_city_npc_instance(character_type, position)
		"enemy":
			character_instance = create_enemy_instance(character_type, position)
		"boss":
			character_instance = create_boss_instance(character_type, position)
		"creature":
			character_instance = create_creature_instance(character_type, position)
	
	return character_instance

func create_city_npc_instance(npc_type: String, position: Vector2) -> CityNPC:
	var npc_scene = preload("res://characters/npcs/CityNPC.tscn")
	var npc = npc_scene.instantiate() as CityNPC
	npc.position = position
	npc.setup_npc_type(npc_type)
	setup_character_sprite_from_scene(npc, npc_type, "npc")
	return npc

func create_enemy_instance(enemy_type: String, position: Vector2) -> ForestEnemy:
	var enemy_scene = preload("res://characters/enemies/ForestEnemy.tscn")
	var enemy = enemy_scene.instantiate() as ForestEnemy
	enemy.position = position
	enemy.setup_enemy_type(enemy_type)
	setup_character_sprite_from_scene(enemy, enemy_type, "enemy")
	return enemy

func create_boss_instance(boss_type: String, position: Vector2) -> DungeonBoss:
	var boss_scene = preload("res://characters/bosses/DungeonBoss.tscn")
	var boss = boss_scene.instantiate() as DungeonBoss
	boss.position = position
	boss.setup_boss_type(boss_type)
	setup_character_sprite_from_scene(boss, boss_type, "boss")
	return boss

func create_creature_instance(creature_type: String, position: Vector2) -> SwampCreature:
	var creature_scene = preload("res://characters/creatures/SwampCreature.tscn")
	var creature = creature_scene.instantiate() as SwampCreature
	creature.position = position
	creature.setup_creature_type(creature_type)
	setup_character_sprite_from_scene(creature, creature_type, "creature")
	return creature

func setup_character_sprite_from_scene(character: RetroCharacterBase, character_type: String, category: String):
	# Encontrar o Sprite2D na cena instanciada
	var sprite = character.get_node("Sprite2D") as Sprite2D
	if not sprite:
		print("⚠️ Sprite2D não encontrado no personagem: ", character.name)
		return
	
	# Configurar sprite com gráficos apropriados baseado no tipo
	var sprite_texture = null
	
	match category:
		"npc":
			sprite_texture = get_npc_sprite_texture_by_type(character_type)
		"enemy":
			sprite_texture = get_enemy_sprite_texture_by_type(character_type)
		"boss":
			sprite_texture = get_boss_sprite_texture_by_type(character_type)
		"creature":
			sprite_texture = get_creature_sprite_texture_by_type(character_type)
	
	if sprite_texture:
		sprite.texture = sprite_texture
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		
	# Configurar escala baseada na categoria
	setup_character_scale_by_category(category, sprite)

func get_npc_sprite_texture_by_type(npc_type: String) -> Texture2D:
	var animated_sprite: AnimatedSprite2D
	
	match npc_type:
		"GUARD": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.GUARD)
		"MERCHANT": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.MERCHANT)
		"NOBLE": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.NOBLE)
		"CITIZEN": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.BEGGAR)
		"PRIEST": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.PRIEST)
		"BLACKSMITH": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.BLACKSMITH)
		"INNKEEPER": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.TAVERN_KEEPER)
		"HEALER": 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.PRIEST)
		_: 
			animated_sprite = CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.BEGGAR)
	
	# Extrair primeira textura da animação
	if animated_sprite and animated_sprite.sprite_frames:
		var sprite_frames = animated_sprite.sprite_frames
		if sprite_frames.has_animation("idle_south") and sprite_frames.get_frame_count("idle_south") > 0:
			return sprite_frames.get_frame_texture("idle_south", 0)
	
	return null

func get_enemy_sprite_texture_by_type(enemy_type: String) -> Texture2D:
	var animated_sprite: AnimatedSprite2D
	
	match enemy_type:
		"WOLF": 
			animated_sprite = ForestCharacterSystem.create_forest_character(ForestCharacterSystem.ForestCharacterType.WOLF)
		"GOBLIN": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CAVE_GOBLIN)
		"ORC": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CAVE_ORC)
		"BANDIT": 
			animated_sprite = ForestCharacterSystem.create_forest_character(ForestCharacterSystem.ForestCharacterType.FOREST_BANDIT)
		"SPIDER": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CAVE_SPIDER)
		"BEAR": 
			animated_sprite = ForestCharacterSystem.create_forest_character(ForestCharacterSystem.ForestCharacterType.BEAR)
		"WILDMAN": 
			animated_sprite = ForestCharacterSystem.create_forest_character(ForestCharacterSystem.ForestCharacterType.HERMIT)
		"BAT": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.GIANT_BAT)
		"SKELETON": 
			# Usando Goblin King como substituto para esqueleto
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.GOBLIN_KING)
		"ZOMBIE": 
			# Usando Cave Troll como substituto para zumbi
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CAVE_TROLL)
		"MINOTAUR": 
			# Usando Crystal Dragon como substituto para minotauro
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CRYSTAL_DRAGON)
		_: 
			animated_sprite = ForestCharacterSystem.create_forest_character(ForestCharacterSystem.ForestCharacterType.WOLF)
	
	# Extrair primeira textura da animação
	if animated_sprite and animated_sprite.sprite_frames:
		var sprite_frames = animated_sprite.sprite_frames
		if sprite_frames.has_animation("idle_south") and sprite_frames.get_frame_count("idle_south") > 0:
			return sprite_frames.get_frame_texture("idle_south", 0)
	
	return null

func get_boss_sprite_texture_by_type(boss_type: String) -> Texture2D:
	var animated_sprite: AnimatedSprite2D
	
	match boss_type:
		"DRAGON", "SWAMP_DRAGON": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CRYSTAL_DRAGON)
		"LICH", "NECROMANCER", "POISON_MASTER": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.GOBLIN_KING)
		"DEMON", "DARK_KNIGHT": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.EARTH_ELEMENTAL)
		"CAVE_TROLL", "STONE_GOLEM", "FOREST_GUARDIAN", "ANCIENT_TREANT": 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.SWAMP_TROLL)
		"WYVERN": 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.CRYSTAL_DRAGON)
		"DIRE_WOLF": 
			animated_sprite = ForestCharacterSystem.create_forest_character(ForestCharacterSystem.ForestCharacterType.WOLF)
		"HYDRA": 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.SWAMP_HYDRA)
		_: 
			animated_sprite = CaveCharacterSystem.create_cave_character(CaveCharacterSystem.CaveCharacterType.DRAGON)
	
	# Extrair primeira textura da animação
	if animated_sprite and animated_sprite.sprite_frames:
		var sprite_frames = animated_sprite.sprite_frames
		if sprite_frames.has_animation("idle_south") and sprite_frames.get_frame_count("idle_south") > 0:
			return sprite_frames.get_frame_texture("idle_south", 0)
	
	return null

func get_creature_sprite_texture_by_type(creature_type: String) -> Texture2D:
	var animated_sprite: AnimatedSprite2D
	
	match creature_type:
		"SLIME": 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.SWAMP_SLIME)
		"TROLL": 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.SWAMP_TROLL)
		"LIZARDMAN": 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.SWAMP_LIZARDMAN)
		"POISON_FROG": 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.POISON_FROG)
		_: 
			animated_sprite = SwampCharacterSystem.create_swamp_character(SwampCharacterSystem.SwampCharacterType.SWAMP_SLIME)
	
	# Extrair primeira textura da animação
	if animated_sprite and animated_sprite.sprite_frames:
		var sprite_frames = animated_sprite.sprite_frames
		if sprite_frames.has_animation("idle_south") and sprite_frames.get_frame_count("idle_south") > 0:
			return sprite_frames.get_frame_texture("idle_south", 0)
	
	return null

func setup_character_scale_by_category(category: String, sprite: Sprite2D):
	match category:
		"boss":
			sprite.scale = Vector2(2.5, 2.5)  # Chefes são maiores
		"enemy":
			sprite.scale = Vector2(1.8, 1.8)  # Inimigos médios
		"creature":
			sprite.scale = Vector2(1.6, 1.6)  # Criaturas variadas
		"npc":
			sprite.scale = Vector2(1.5, 1.5)  # NPCs padrão
		_:
			sprite.scale = Vector2(1.5, 1.5)  # Padrão

# ===== FUNÇÕES AUXILIARES DE POSICIONAMENTO =====

func find_clear_position_for_character() -> Vector2:
	var attempts = 0
	var max_attempts = 50
	
	while attempts < max_attempts:
		var x = randf_range(50, world_size.x - 50)
		var y = randf_range(50, world_size.y - 50)
		var test_pos = Vector2(x, y)
		
		if is_position_clear_for_character(test_pos):
			return test_pos
		
		attempts += 1
	
	return Vector2.ZERO  # Posição inválida se não encontrar

func find_clear_position_for_boss() -> Vector2:
	# Chefes precisam de mais espaço
	var attempts = 0
	var max_attempts = 30
	
	while attempts < max_attempts:
		var x = randf_range(100, world_size.x - 100)
		var y = randf_range(100, world_size.y - 100)
		var test_pos = Vector2(x, y)
		
		if is_position_clear_for_boss(test_pos):
			return test_pos
		
		attempts += 1
	
	return Vector2.ZERO

func is_position_clear_for_character(pos: Vector2) -> bool:
	var min_distance = 50.0  # Distância mínima entre personagens
	
	for obj in generated_objects:
		if obj and is_instance_valid(obj):
			var distance = pos.distance_to(obj.position)
			if distance < min_distance:
				return false
	
	return true

func is_position_clear_for_boss(pos: Vector2) -> bool:
	var min_distance = 120.0  # Chefes precisam de mais espaço
	
	for obj in generated_objects:
		if obj and is_instance_valid(obj):
			var distance = pos.distance_to(obj.position)
			if distance < min_distance:
				return false
	
	return true

# ===== CONFIGURAÇÕES POR AMBIENTE =====

func get_npc_count_for_environment() -> int:
	match current_environment:
		"forest": return int(base_npc_density * 0.3)
		"city": return int(base_npc_density * 2.0)
		"town": return int(base_npc_density * 1.5)
		"cave": return int(base_npc_density * 0.1)
		"dungeon": return int(base_npc_density * 0.1)
		_: return int(base_npc_density)

func get_enemy_count_for_environment() -> int:
	match current_environment:
		"forest": return int(base_enemy_density * 1.5)
		"city": return int(base_enemy_density * 0.2)
		"town": return int(base_enemy_density * 0.3)
		"cave": return int(base_enemy_density * 2.0)
		"dungeon": return int(base_enemy_density * 3.0)
		"swamp": return int(base_enemy_density * 2.5)
		_: return int(base_enemy_density)

func should_spawn_boss() -> bool:
	match current_environment:
		"dungeon": return randf() < 0.8  # 80% chance em dungeons
		"cave": return randf() < 0.4     # 40% chance em cavernas
		"forest": return randf() < 0.1   # 10% chance em florestas
		_: return randf() < 0.05         # 5% chance em outros locais

func get_random_npc_type_for_environment() -> String:
	var npc_types = []
	
	match current_environment:
		"city", "town":
			npc_types = ["GUARD", "MERCHANT", "NOBLE", "CITIZEN", "PRIEST", "BLACKSMITH", "INNKEEPER", "HEALER"]
		"forest":
			npc_types = ["RANGER", "HERMIT", "CITIZEN"]
		"cave", "dungeon":
			npc_types = ["PRISONER", "HERMIT"]
		_:
			npc_types = ["CITIZEN", "MERCHANT"]
	
	return npc_types[randi() % npc_types.size()]

func get_random_enemy_type_for_environment() -> String:
	var enemy_types = []
	
	match current_environment:
		"forest":
			enemy_types = ["WOLF", "GOBLIN", "BANDIT", "SPIDER", "BEAR", "WILDMAN"]
		"cave":
			enemy_types = ["BAT", "SPIDER", "GOBLIN", "SKELETON"]
		"dungeon":
			enemy_types = ["SKELETON", "ZOMBIE", "GOBLIN", "ORC", "MINOTAUR"]
		"swamp":
			enemy_types = ["SLIME", "TROLL", "LIZARDMAN", "POISON_FROG"]
		_:
			enemy_types = ["WOLF", "BANDIT", "GOBLIN"]
	
	return enemy_types[randi() % enemy_types.size()]

func get_random_boss_type_for_environment() -> String:
	var boss_types = []
	
	match current_environment:
		"dungeon":
			boss_types = ["DRAGON", "LICH", "DEMON", "NECROMANCER", "DARK_KNIGHT"]
		"cave":
			boss_types = ["CAVE_TROLL", "STONE_GOLEM", "WYVERN"]
		"forest":
			boss_types = ["FOREST_GUARDIAN", "ANCIENT_TREANT", "DIRE_WOLF"]
		"swamp":
			boss_types = ["SWAMP_DRAGON", "POISON_MASTER", "HYDRA"]
		_:
			boss_types = ["DRAGON", "LICH", "DEMON"]
	
	return boss_types[randi() % boss_types.size()]
