# ===== GERENCIADOR DE PERSONAGENS - SISTEMA PRINCIPAL =====
# Coordena todos os tipos de personagens no jogo retro 2.5D

extends Node
class_name CharacterManager

# ===== SINAIS DO SISTEMA =====
signal character_spawned(character: RetroCharacterBase, type: String)
signal character_died(character: RetroCharacterBase, killer: Node2D)
signal boss_fight_started(boss: DungeonBoss)
signal boss_defeated(boss: DungeonBoss, rewards: Dictionary)
signal npc_interaction(npc: Node2D, player: Node2D)

# ===== CONFIGURACOES EXPORTADAS =====
@export_group("Configuracoes Gerais")
@export var max_characters_per_area: int = 50
@export var character_spawn_distance: float = 300.0
@export var character_despawn_distance: float = 500.0
@export var enable_character_respawn: bool = true
@export var respawn_time: float = 60.0

@export_group("Balance do Sistema")
@export var difficulty_multiplier: float = 1.0
@export var experience_multiplier: float = 1.0
@export var gold_drop_multiplier: float = 1.0
@export var rare_drop_chance_bonus: float = 0.0

@export_group("Spawning por Ambiente")
@export var city_character_density: float = 1.0
@export var forest_character_density: float = 1.2
@export var swamp_character_density: float = 0.8
@export var cave_character_density: float = 0.9
@export var desert_character_density: float = 0.7
@export var dungeon_character_density: float = 1.5
@export var mountain_character_density: float = 0.6
@export var snow_character_density: float = 0.5
@export var lava_character_density: float = 0.4

# Variaveis base para densidade
var base_npc_density: float = 0.02
var base_enemy_density: float = 0.015

# ===== REGISTROS INTERNOS =====
var active_characters: Dictionary = {}
var characters_by_environment: Dictionary = {}
var characters_by_category: Dictionary = {}
var spawn_points: Dictionary = {}
var character_pools: Dictionary = {}

# Estatisticas
var total_characters_spawned: int = 0
var total_characters_killed: int = 0
var active_boss_fights: Array[DungeonBoss] = []

# Sistema de respawn
var respawn_queue: Array[Dictionary] = []
var respawn_timer: Timer

# Referencias
var player_character: MainCharacter = null
var current_environment: String = "city"

# ===== INICIALIZACAO =====
func _ready():
	setup_character_manager()
	setup_character_pools()
	setup_spawn_system()
	connect_signals()

func setup_character_manager():
	name = "CharacterManager"
	
	# Inicializar dicionarios
	for env in ["city", "forest", "swamp", "cave", "desert", "dungeon", "mountain", "snow", "lava"]:
		characters_by_environment[env] = []
		spawn_points[env] = []
	
	for category in ["PLAYER", "NPC_FRIENDLY", "NPC_NEUTRAL", "ENEMY", "BOSS"]:
		characters_by_category[category] = []
	
	# Timer de respawn
	respawn_timer = Timer.new()
	respawn_timer.name = "RespawnTimer"
	respawn_timer.wait_time = 1.0
	respawn_timer.timeout.connect(_on_respawn_timer_timeout)
	add_child(respawn_timer)
	respawn_timer.start()

func setup_character_pools():
	# Definir pools de personagens por ambiente
	character_pools["city"] = [
		{"type": "CityNPC", "subtypes": ["GUARD", "MERCHANT", "NOBLE", "BEGGAR"], "density": 1.0},
		{"type": "CityEnemy", "subtypes": ["THIEF", "CORRUPT_GUARD"], "density": 0.2}
	]
	
	character_pools["forest"] = [
		{"type": "ForestEnemy", "subtypes": ["FOREST_WOLF", "FOREST_BEAR", "FOREST_GOBLIN"], "density": 1.0},
		{"type": "ForestNPC", "subtypes": ["RANGER", "DRUID"], "density": 0.3}
	]
	
	character_pools["swamp"] = [
		{"type": "SwampCreature", "subtypes": ["SWAMP_CROCODILE", "GIANT_FROG", "TOXIC_SLIME"], "density": 0.8},
		{"type": "SwampNPC", "subtypes": ["HERMIT_WISE", "FISHERMAN_OLD"], "density": 0.2}
	]

func setup_spawn_system():
	generate_spawn_points()

func generate_spawn_points():
	for environment in spawn_points.keys():
		var point_count = get_spawn_point_count_for_environment(environment)
		var center = Vector2.ZERO
		var radius = 400.0
		
		for i in range(point_count):
			var angle = i * PI * 2 / point_count
			var point = center + Vector2(cos(angle), sin(angle)) * (radius + randf_range(-50, 50))
			spawn_points[environment].append(point)

func get_spawn_point_count_for_environment(environment: String) -> int:
	var base_count = 20
	
	match environment:
		"city": return int(base_count * city_character_density)
		"forest": return int(base_count * forest_character_density)
		"swamp": return int(base_count * swamp_character_density)
		"cave": return int(base_count * cave_character_density)
		"desert": return int(base_count * desert_character_density)
		"dungeon": return int(base_count * dungeon_character_density)
		"mountain": return int(base_count * mountain_character_density)
		"snow": return int(base_count * snow_character_density)
		"lava": return int(base_count * lava_character_density)
		_: return base_count

func connect_signals():
	# Conectar aos sistemas do jogo
	pass

# ===== SISTEMA PRINCIPAL DE SPAWNING =====
func spawn_character(character_type: String, subtype: String, position: Vector2, environment: String = "") -> RetroCharacterBase:
	if environment.is_empty():
		environment = current_environment
	
	var character = create_character_instance(character_type, subtype)
	if not character:
		print("Falha ao criar personagem: %s.%s" % [character_type, subtype])
		return null
	
	# Configurar personagem
	character.global_position = position
	
	# Adicionar a cena
	get_tree().current_scene.add_child(character)
	
	# Registrar personagem
	register_character(character, environment)
	
	character_spawned.emit(character, character_type)
	total_characters_spawned += 1
	
	print("Spawned %s.%s em %s" % [character_type, subtype, environment])
	
	return character

func create_character_instance(character_type: String, subtype: String) -> RetroCharacterBase:
	var character: RetroCharacterBase = null
	
	match character_type:
		"MainCharacter":
			character = preload("res://characters/main/MainCharacter.gd").new()
		"CityNPC":
			character = preload("res://characters/npcs/CityNPC.gd").new()
		"ForestEnemy":
			character = preload("res://characters/enemies/ForestEnemy.gd").new()
		"SwampCreature":
			character = preload("res://characters/creatures/SwampCreature.gd").new()
		"DungeonBoss":
			character = preload("res://characters/bosses/DungeonBoss.gd").new()
		_:
			print("Tipo de personagem desconhecido: %s" % character_type)
			return null
	
	return character

func register_character(character: RetroCharacterBase, environment: String):
	var character_id = character.get_instance_id()
	active_characters[character_id] = character
	characters_by_environment[environment].append(character)

func _on_respawn_timer_timeout():
	# Processar fila de respawn
	pass

# ===== API PUBLICA =====
func get_characters_in_area(area: String) -> Array:
	return characters_by_environment.get(area, [])

func get_characters_by_category(category: String) -> Array:
	return characters_by_category.get(category, [])

func set_difficulty(multiplier: float):
	difficulty_multiplier = multiplier

func get_manager_info() -> Dictionary:
	return {
		"class_name": "CharacterManager",
		"version": "1.0",
		"total_characters": active_characters.size(),
		"active_environments": characters_by_environment.keys(),
		"supported_types": character_pools.keys(),
		"respawn_enabled": enable_character_respawn,
		"difficulty_multiplier": difficulty_multiplier
	}
