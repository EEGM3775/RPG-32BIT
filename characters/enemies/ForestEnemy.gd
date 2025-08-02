# ===== INIMIGOS DA FLORESTA - SISTEMA DE COMBATE =====
# Criaturas hostis que habitam as florestas místicas

extends RetroCharacterBase
class_name ForestEnemy

# ===== TIPOS DE INIMIGOS DA FLORESTA =====
enum ForestEnemyType {
	FOREST_WOLF,        # Lobo da Floresta
	FOREST_BEAR,        # Urso da Floresta
	FOREST_SPIDER,      # Aranha Gigante
	FOREST_GOBLIN,      # Goblin
	FOREST_ORC,         # Orc da Floresta
	FOREST_TROLL,       # Troll
	FOREST_BANDIT,      # Bandido
	FOREST_ELF_DARK,    # Elfo Sombrio
	FOREST_TREANT,      # Ente (Árvore Animada)
	FOREST_WISP,        # Fogo-Fátuo
	FOREST_SPRITE_EVIL, # Sprite Maligno
	FOREST_DRYAD_CORRUPT # Dríade Corrompida
}

# ===== SINAIS ESPECÍFICOS =====
signal enemy_spotted_player(enemy: ForestEnemy, player: Node2D)
signal enemy_lost_player(enemy: ForestEnemy)
signal enemy_attacking(enemy: ForestEnemy, target: Node2D)
signal enemy_died(enemy: ForestEnemy, killer: Node2D)
signal loot_dropped(enemy: ForestEnemy, loot: Array[Dictionary])

# ===== PROPRIEDADES EXPORTADAS =====
@export_group("🌲 Tipo de Inimigo")
@export var enemy_type: ForestEnemyType = ForestEnemyType.FOREST_WOLF
@export var enemy_rank: String = "Normal"  # Normal, Elite, Boss
@export var spawn_group_size: int = 1

@export_group("🎯 Comportamento de Combate")
@export var aggro_range: float = 100.0
@export var chase_range: float = 200.0
@export var return_to_spawn_range: float = 300.0

@export_group("🧠 Inteligência Artificial")
@export var ai_type: String = "aggressive"  # aggressive, defensive, territorial, pack
@export var flees_when_low_health: bool = false
@export var flee_health_threshold: float = 0.2
@export var calls_for_help: bool = false
@export var help_call_range: float = 150.0

@export_group("💎 Sistema de Loot")
@export var loot_table: Array[Dictionary] = []
@export var gold_drop_min: int = 5
@export var gold_drop_max: int = 15
@export var rare_drop_chance: float = 0.1
@export var exp_reward: int = 25

@export_group("🎵 Efeitos Sonoros")
@export var aggro_sound: String = ""
@export var attack_sound: String = ""
@export var death_sound: String = ""
@export var idle_sound: String = ""

# ===== VARIÁVEIS INTERNAS =====
var last_known_player_position: Vector2 = Vector2.ZERO
var is_chasing: bool = false
var is_attacking: bool = false
var is_fleeing: bool = false
var is_returning_to_spawn: bool = false

var aggro_timer: Timer
var patrol_timer: Timer
var search_timer: Timer

# Comportamento específico
var pack_members: Array[ForestEnemy] = []
var territory_center: Vector2
var territory_radius: float = 100.0
var patrol_points: Array[Vector2] = []
var current_patrol_index: int = 0

# Estados de combate
var last_attack_time: float = 0.0
var is_stunned: bool = false
var stun_duration: float = 0.0

# Variáveis específicas do inimigo
var is_hostile: bool = false
var can_take_damage: bool = true
var special_abilities: Dictionary = {}
var equipment_slots: Dictionary = {}
var is_invulnerable: bool = false
var last_damage_source: Node2D = null

# ===== INICIALIZAÇÃO =====
func _ready():
	character_category = CharacterCategory.ENEMY_COMMON
	spawn_environment = "forest"
	setup_forest_enemy()
	setup_ai_system()
	apply_enemy_type_settings()
	setup_loot_system()
	territory_center = spawn_position
	super._ready()

func setup_forest_enemy():
	# Configurações básicas para inimigos
	is_hostile = true
	can_take_damage = true
	
	# Inimigos da floresta são ágeis
	base_speed *= 1.2
	detection_range = aggro_range

func setup_ai_system():
	# Timer de agressão
	aggro_timer = Timer.new()
	aggro_timer.name = "AggroTimer"
	aggro_timer.wait_time = 0.5
	aggro_timer.timeout.connect(_on_aggro_timer_timeout)
	add_child(aggro_timer)
	aggro_timer.start()
	
	# Timer de ataque
	attack_timer = Timer.new()
	attack_timer.name = "AttackTimer"
	attack_timer.wait_time = attack_cooldown
	attack_timer.one_shot = true
	add_child(attack_timer)
	
	# Timer de patrulha
	patrol_timer = Timer.new()
	patrol_timer.name = "PatrolTimer"
	patrol_timer.wait_time = randf_range(3.0, 8.0)
	patrol_timer.timeout.connect(_on_patrol_timer_timeout)
	add_child(patrol_timer)
	patrol_timer.start()
	
	# Timer de busca
	search_timer = Timer.new()
	search_timer.name = "SearchTimer"
	search_timer.wait_time = 5.0
	search_timer.one_shot = true
	search_timer.timeout.connect(_on_search_timer_timeout)
	add_child(search_timer)

func apply_enemy_type_settings():
	match enemy_type:
		ForestEnemyType.FOREST_WOLF:
			apply_wolf_settings()
		ForestEnemyType.FOREST_BEAR:
			apply_bear_settings()
		ForestEnemyType.FOREST_SPIDER:
			apply_spider_settings()
		ForestEnemyType.FOREST_GOBLIN:
			apply_goblin_settings()
		ForestEnemyType.FOREST_ORC:
			apply_orc_settings()
		ForestEnemyType.FOREST_TROLL:
			apply_troll_settings()
		ForestEnemyType.FOREST_BANDIT:
			apply_bandit_settings()
		ForestEnemyType.FOREST_ELF_DARK:
			apply_dark_elf_settings()
		ForestEnemyType.FOREST_TREANT:
			apply_treant_settings()
		ForestEnemyType.FOREST_WISP:
			apply_wisp_settings()
		ForestEnemyType.FOREST_SPRITE_EVIL:
			apply_evil_sprite_settings()
		ForestEnemyType.FOREST_DRYAD_CORRUPT:
			apply_corrupt_dryad_settings()

func apply_wolf_settings():
	character_name = "Lobo da Floresta"
	max_health = 60
	base_damage = 12
	base_defense = 4
	base_speed = 120.0
	
	ai_type = "pack"
	calls_for_help = true
	attack_range = 28.0
	attack_cooldown = 1.5
	
	loot_table = [
		{"name": "Pele de Lobo", "chance": 0.7, "type": "material"},
		{"name": "Dente de Lobo", "chance": 0.4, "type": "material"},
		{"name": "Carne Crua", "chance": 0.6, "type": "consumable"}
	]
	exp_reward = 20

func apply_bear_settings():
	character_name = "Urso da Floresta"
	max_health = 150
	base_damage = 25
	base_defense = 8
	base_speed = 80.0
	
	ai_type = "territorial"
	territory_radius = 150.0
	attack_range = 40.0
	attack_cooldown = 2.5
	
	loot_table = [
		{"name": "Pele de Urso", "chance": 0.8, "type": "material"},
		{"name": "Garra de Urso", "chance": 0.5, "type": "material"},
		{"name": "Carne de Urso", "chance": 0.7, "type": "consumable"}
	]
	exp_reward = 50

func apply_spider_settings():
	character_name = "Aranha Gigante"
	max_health = 80
	base_damage = 15
	base_defense = 6
	base_speed = 100.0
	can_climb = true
	
	ai_type = "ambush"
	attack_range = 35.0
	attack_cooldown = 2.0
	
	# Habilidade especial: veneno
	special_abilities["poison_bite"] = {
		"damage": 8,
		"duration": 10.0,
		"tick_damage": 2
	}
	
	loot_table = [
		{"name": "Seda de Aranha", "chance": 0.9, "type": "material"},
		{"name": "Veneno de Aranha", "chance": 0.3, "type": "material"},
		{"name": "Quelícera", "chance": 0.2, "type": "material"}
	]
	exp_reward = 30

func apply_goblin_settings():
	character_name = "Goblin"
	max_health = 40
	base_damage = 8
	base_defense = 3
	base_speed = 110.0
	
	ai_type = "pack"
	calls_for_help = true
	flees_when_low_health = true
	flee_health_threshold = 0.3
	
	# Equipamentos básicos
	equipment_slots["weapon"] = {"name": "Adaga Goblin", "damage": 5, "type": "dagger"}
	
	loot_table = [
		{"name": "Orelha de Goblin", "chance": 0.6, "type": "material"},
		{"name": "Adaga Enferrujada", "chance": 0.3, "type": "weapon"},
		{"name": "Poção Pequena", "chance": 0.2, "type": "consumable"}
	]
	exp_reward = 15

func apply_orc_settings():
	character_name = "Orc da Floresta"
	max_health = 120
	base_damage = 20
	base_defense = 7
	base_speed = 90.0
	
	ai_type = "aggressive"
	attack_range = 45.0
	attack_cooldown = 2.2
	
	# Equipamentos
	equipment_slots["weapon"] = {"name": "Machado Orc", "damage": 15, "type": "axe"}
	equipment_slots["armor"] = {"name": "Couraca Orc", "defense": 4, "type": "armor"}
	
	loot_table = [
		{"name": "Machado Orc", "chance": 0.4, "type": "weapon"},
		{"name": "Couraca Danificada", "chance": 0.3, "type": "armor"},
		{"name": "Carne Orc", "chance": 0.5, "type": "consumable"}
	]
	exp_reward = 40

func apply_troll_settings():
	character_name = "Troll da Floresta"
	max_health = 200
	base_damage = 30
	base_defense = 10
	base_speed = 60.0
	
	ai_type = "territorial"
	territory_radius = 200.0
	attack_range = 50.0
	attack_cooldown = 3.0
	
	# Habilidade especial: regeneração
	special_abilities["regeneration"] = {
		"heal_per_second": 2,
		"can_regenerate": true
	}
	
	loot_table = [
		{"name": "Sangue de Troll", "chance": 0.8, "type": "material"},
		{"name": "Pedra Mágica", "chance": 0.2, "type": "material"},
		{"name": "Clava de Troll", "chance": 0.3, "type": "weapon"}
	]
	exp_reward = 80
	gold_drop_min = 20
	gold_drop_max = 40

func apply_bandit_settings():
	character_name = "Bandido"
	max_health = 70
	base_damage = 18
	base_defense = 5
	base_speed = 100.0
	
	ai_type = "pack"
	calls_for_help = true
	flees_when_low_health = true
	flee_health_threshold = 0.25
	
	# Equipamentos variados
	equipment_slots["weapon"] = {"name": "Espada do Bandido", "damage": 12, "type": "sword"}
	equipment_slots["armor"] = {"name": "Armadura de Couro", "defense": 3, "type": "armor"}
	
	loot_table = [
		{"name": "Espada Comum", "chance": 0.5, "type": "weapon"},
		{"name": "Bolsa de Moedas", "chance": 0.8, "type": "gold", "amount": 25},
		{"name": "Poção de Vida", "chance": 0.4, "type": "consumable"}
	]
	exp_reward = 35
	gold_drop_min = 15
	gold_drop_max = 30

func apply_dark_elf_settings():
	character_name = "Elfo Sombrio"
	max_health = 90
	base_damage = 22
	base_defense = 6
	base_speed = 130.0
	max_mana = 80
	
	ai_type = "tactical"
	attack_range = 80.0  # Ataque à distância
	attack_cooldown = 1.8
	
	# Magias sombrias
	special_abilities["shadow_bolt"] = {
		"damage": 20,
		"mana_cost": 15,
		"range": 100
	}
	
	equipment_slots["weapon"] = {"name": "Arco Sombrio", "damage": 18, "type": "bow"}
	
	loot_table = [
		{"name": "Arco Élfico", "chance": 0.3, "type": "weapon"},
		{"name": "Essência Sombria", "chance": 0.6, "type": "material"},
		{"name": "Flecha Mágica", "chance": 0.7, "type": "ammo", "quantity": 10}
	]
	exp_reward = 55

func apply_treant_settings():
	character_name = "Ente da Floresta"
	max_health = 300
	base_damage = 35
	base_defense = 15
	base_speed = 40.0
	sprite_scale = Vector2(2.0, 2.0)  # Maior que outros inimigos
	
	ai_type = "guardian"
	territory_radius = 250.0
	attack_range = 60.0
	attack_cooldown = 4.0
	
	# Habilidades especiais
	special_abilities["root_slam"] = {
		"damage": 40,
		"area_damage": true,
		"stun_duration": 2.0
	}
	special_abilities["nature_heal"] = {
		"heal_amount": 50,
		"cooldown": 15.0
	}
	
	loot_table = [
		{"name": "Madeira Ancestral", "chance": 0.9, "type": "material"},
		{"name": "Essência da Natureza", "chance": 0.4, "type": "material"},
		{"name": "Semente Mágica", "chance": 0.2, "type": "seed"}
	]
	exp_reward = 120
	gold_drop_min = 30
	gold_drop_max = 60
	enemy_rank = "Elite"

func apply_wisp_settings():
	character_name = "Fogo-Fátuo"
	max_health = 45
	base_damage = 25
	base_defense = 2
	base_speed = 150.0
	can_fly = true
	
	ai_type = "elusive"
	attack_range = 70.0
	attack_cooldown = 1.0
	
	# Habilidades mágicas
	special_abilities["magic_missile"] = {
		"damage": 20,
		"mana_cost": 10,
		"auto_target": true
	}
	special_abilities["phase_out"] = {
		"duration": 2.0,
		"invulnerable": true,
		"cooldown": 8.0
	}
	
	loot_table = [
		{"name": "Essência Etérea", "chance": 0.8, "type": "material"},
		{"name": "Cristal de Luz", "chance": 0.3, "type": "material"}
	]
	exp_reward = 45

func apply_evil_sprite_settings():
	character_name = "Sprite Maligno"
	max_health = 35
	base_damage = 15
	base_defense = 1
	base_speed = 160.0
	can_fly = true
	sprite_scale = Vector2(1.2, 1.2)
	
	ai_type = "swarm"
	calls_for_help = true
	attack_range = 25.0
	attack_cooldown = 0.8
	
	# Habilidade de enxame
	special_abilities["sprite_swarm"] = {
		"damage_per_sprite": 5,
		"max_sprites": 3
	}
	
	loot_table = [
		{"name": "Poeira de Sprite", "chance": 0.6, "type": "material"},
		{"name": "Asa de Sprite", "chance": 0.4, "type": "material"}
	]
	exp_reward = 18

func apply_corrupt_dryad_settings():
	character_name = "Dríade Corrompida"
	max_health = 110
	base_damage = 28
	base_defense = 8
	base_speed = 95.0
	max_mana = 120
	
	ai_type = "spellcaster"
	attack_range = 90.0
	attack_cooldown = 2.5
	
	# Magias da natureza corrompida
	special_abilities["thorn_barrage"] = {
		"damage": 25,
		"projectile_count": 5,
		"mana_cost": 20
	}
	special_abilities["poison_cloud"] = {
		"damage_per_second": 8,
		"duration": 6.0,
		"area_size": 80.0,
		"mana_cost": 30
	}
	
	loot_table = [
		{"name": "Lágrima de Dríade", "chance": 0.7, "type": "material"},
		{"name": "Espinho Venenoso", "chance": 0.5, "type": "material"},
		{"name": "Essência Corrompida", "chance": 0.3, "type": "material"}
	]
	exp_reward = 70
	enemy_rank = "Elite"

func setup_loot_system():
	# Configurar loot básico para todos os inimigos
	if loot_table.is_empty():
		loot_table = [
			{"name": "Moedas", "chance": 1.0, "type": "gold", "amount": gold_drop_min}
		]

# ===== SISTEMA DE IA AVANÇADO =====
func update_ai_behavior():
	handle_status_effects()
	
	if is_stunned:
		velocity = Vector2.ZERO
		return
	
	if current_health <= 0:
		return
	
	# Verificar se deve fugir
	if should_flee():
		handle_flee_behavior()
		return
	
	# Atualizar estado baseado no alvo
	update_target_state()
	
	# Executar comportamento baseado no estado atual
	match ai_type:
		"aggressive":
			handle_aggressive_ai()
		"defensive":
			handle_defensive_ai()
		"territorial":
			handle_territorial_ai()
		"pack":
			handle_pack_ai()
		"ambush":
			handle_ambush_ai()
		"tactical":
			handle_tactical_ai()
		"guardian":
			handle_guardian_ai()
		"elusive":
			handle_elusive_ai()
		"swarm":
			handle_swarm_ai()
		"spellcaster":
			handle_spellcaster_ai()
		_:
			handle_basic_ai()

func update_target_state():
	var player = find_nearest_player()
	
	if not player:
		if current_target:
			lose_target()
		return
	
	var distance_to_player = global_position.distance_to(player.global_position)
	
	# Verificar se deve adquirir novo alvo
	if not current_target and distance_to_player <= aggro_range:
		acquire_target(player)
	
	# Verificar se deve perder o alvo
	elif current_target and distance_to_player > chase_range:
		if not search_timer.time_left > 0:
			search_timer.start()
	
	# Verificar se deve retornar ao spawn
	elif current_target and global_position.distance_to(spawn_position) > return_to_spawn_range:
		lose_target()
		is_returning_to_spawn = true

func find_nearest_player() -> Node2D:
	var players = get_tree().get_nodes_in_group("players")
	if players.is_empty():
		return null
	
	var nearest_player = null
	var nearest_distance = INF
	
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_player = player
	
	return nearest_player

func acquire_target(target: Node2D):
	current_target = target
	is_chasing = true
	last_known_player_position = target.global_position
	
	enemy_spotted_player.emit(self, target)
	
	# Chamar por ajuda se aplicável
	if calls_for_help:
		call_for_help()
	
	# Som de agressão
	if not aggro_sound.is_empty():
		play_sound(aggro_sound)

func lose_target():
	if current_target:
		enemy_lost_player.emit(self)
	
	current_target = null
	is_chasing = false
	is_attacking = false
	search_timer.stop()

func should_flee() -> bool:
	if not flees_when_low_health:
		return false
	
	var health_percentage = float(current_health) / float(max_health)
	return health_percentage <= flee_health_threshold

func handle_flee_behavior():
	if not current_target:
		return
	
	is_fleeing = true
	
	# Fugir na direção oposta ao jogador
	var flee_direction = (global_position - current_target.global_position).normalized()
	velocity = flee_direction * base_speed * 1.5
	current_animation_state = "run"
	
	# Parar de fugir se estiver longe o suficiente
	if global_position.distance_to(current_target.global_position) > chase_range:
		is_fleeing = false
		lose_target()

# ===== COMPORTAMENTOS DE IA ESPECÍFICOS =====
func handle_aggressive_ai():
	if not current_target:
		handle_patrol_behavior()
		return
	
	var distance_to_target = global_position.distance_to(current_target.global_position)
	
	if distance_to_target <= attack_range and can_attack():
		perform_attack()
	elif distance_to_target > attack_range:
		chase_target()

func handle_pack_ai():
	handle_aggressive_ai()
	
	# Coordenar com outros membros do grupo
	coordinate_with_pack()

func handle_territorial_ai():
	if not current_target:
		guard_territory()
		return
	
	# Só ataca se o jogador estiver no território
	var distance_to_territory = current_target.global_position.distance_to(territory_center)
	
	if distance_to_territory <= territory_radius:
		handle_aggressive_ai()
	else:
		# Retornar ao território
		move_to_position(territory_center)

func handle_ambush_ai():
	if not current_target:
		# Esconder-se e esperar
		velocity = Vector2.ZERO
		current_animation_state = "idle"
		return
	
	# Atacar por surpresa quando o jogador se aproxima
	var distance_to_target = global_position.distance_to(current_target.global_position)
	
	if distance_to_target <= attack_range:
		perform_ambush_attack()
	else:
		# Aproximar-se furtivamente
		chase_target(0.5)  # Velocidade reduzida

func handle_tactical_ai():
	if not current_target:
		handle_patrol_behavior()
		return
	
	var distance_to_target = global_position.distance_to(current_target.global_position)
	
	# Manter distância ideal para ataques à distância
	var ideal_distance = attack_range * 0.8
	
	if distance_to_target < ideal_distance:
		# Afastar-se
		var flee_direction = (global_position - current_target.global_position).normalized()
		velocity = flee_direction * base_speed * 0.7
	elif distance_to_target > attack_range:
		# Aproximar-se
		chase_target(0.7)
	else:
		# Distância ideal - atacar
		velocity = Vector2.ZERO
		if can_attack():
			perform_ranged_attack()

func handle_guardian_ai():
	handle_territorial_ai()
	
	# Usar habilidades especiais de área
	if current_target and can_use_special_ability("root_slam"):
		use_special_ability("root_slam")

func handle_elusive_ai():
	if not current_target:
		handle_patrol_behavior()
		return
	
	# Atacar e se mover constantemente
	var distance_to_target = global_position.distance_to(current_target.global_position)
	
	if distance_to_target <= attack_range and can_attack():
		perform_attack()
		# Mover-se após atacar
		var random_direction = Vector2(randf_range(-1, 1), randf_range(-1, 1)).normalized()
		velocity = random_direction * base_speed

func handle_swarm_ai():
	handle_pack_ai()
	
	# Atacar em grupo coordenado
	if pack_members.size() >= 2 and current_target:
		coordinate_swarm_attack()

func handle_spellcaster_ai():
	if not current_target:
		handle_patrol_behavior()
		return
	
	var distance_to_target = global_position.distance_to(current_target.global_position)
	
	# Priorizar magias
	if current_mana >= 20 and can_attack():
		if distance_to_target <= attack_range:
			cast_spell()
		else:
			chase_target(0.6)
	else:
		# Sem mana - manter distância e regenerar
		if distance_to_target < attack_range * 1.5:
			var flee_direction = (global_position - current_target.global_position).normalized()
			velocity = flee_direction * base_speed * 0.5

func handle_basic_ai():
	if current_target:
		handle_aggressive_ai()
	else:
		handle_patrol_behavior()

# ===== SISTEMA DE COMBATE =====
func can_attack() -> bool:
	return attack_timer.time_left <= 0 and not is_attacking

func perform_attack():
	if not can_attack() or not current_target:
		return
	
	is_attacking = true
	attack_timer.start()
	current_animation_state = "attack"
	
	# Virar para o alvo
	facing_direction = (current_target.global_position - global_position).normalized()
	
	enemy_attacking.emit(self, current_target)
	
	# Som de ataque
	if not attack_sound.is_empty():
		play_sound(attack_sound)
	
	# Aplicar dano após um pequeno delay (animação)
	get_tree().create_timer(0.3).timeout.connect(func(): apply_attack_damage())

func apply_attack_damage():
	if not current_target or not is_attacking:
		return
	
	var distance_to_target = global_position.distance_to(current_target.global_position)
	
	if distance_to_target <= attack_range:
		var final_damage = calculate_damage()
		current_target.take_damage(final_damage, self)
		
		# Aplicar efeitos especiais
		apply_attack_effects()
	
	is_attacking = false

func perform_ambush_attack():
	var final_damage = calculate_damage() * 1.5  # Dano extra por emboscada
	
	if current_target:
		current_target.take_damage(final_damage, self)
	
	perform_attack()

func perform_ranged_attack():
	if not current_target:
		return
	
	# Criar projétil ou ataque à distância
	var projectile_direction = (current_target.global_position - global_position).normalized()
	create_projectile(projectile_direction, base_damage)
	
	perform_attack()

func cast_spell():
	if current_mana < 15:
		return
	
	# Escolher magia baseada na situação
	var available_spells = []
	
	for ability_name in special_abilities:
		var ability = special_abilities[ability_name]
		if "mana_cost" in ability and current_mana >= ability.mana_cost:
			available_spells.append(ability_name)
	
	if available_spells.is_empty():
		return
	
	var chosen_spell = available_spells[randi() % available_spells.size()]
	use_special_ability(chosen_spell)

func create_projectile(direction: Vector2, damage: int):
	# Sistema de projéteis será implementado separadamente
	print("🏹 %s dispara projétil!" % character_name)

func apply_attack_effects():
	# Aplicar efeitos baseados no tipo de inimigo
	match enemy_type:
		ForestEnemyType.FOREST_SPIDER:
			if randf() < 0.3:  # 30% chance de envenenar
				apply_poison_to_target()
		ForestEnemyType.FOREST_TROLL:
			if randf() < 0.2:  # 20% chance de atordoar
				apply_stun_to_target()

func apply_poison_to_target():
	if current_target and "add_status_effect" in current_target:
		var poison_effect = {
			"type": "poison",
			"duration": 8.0,
			"tick_damage": 3,
			"tick_rate": 1.0
		}
		current_target.add_status_effect(poison_effect)

func apply_stun_to_target():
	if current_target and "add_status_effect" in current_target:
		var stun_effect = {
			"type": "stun",
			"duration": 1.5
		}
		current_target.add_status_effect(stun_effect)

# ===== SISTEMA DE MOVIMENTO =====
func chase_target(speed_modifier: float = 1.0):
	if not current_target:
		return
	
	var direction = (current_target.global_position - global_position).normalized()
	velocity = direction * base_speed * speed_modifier
	current_animation_state = "run"
	
	# Atualizar posição conhecida do jogador
	last_known_player_position = current_target.global_position

func move_to_position(target_position: Vector2):
	var direction = (target_position - global_position).normalized()
	var distance = global_position.distance_to(target_position)
	
	if distance > 16:
		velocity = direction * base_speed * 0.6
		current_animation_state = "walk"
	else:
		velocity = Vector2.ZERO
		current_animation_state = "idle"
		is_returning_to_spawn = false

func handle_patrol_behavior():
	if patrol_points.is_empty():
		# Patrulha simples em volta do spawn
		create_basic_patrol_points()
	
	if patrol_points.size() > 0:
		var target_point = patrol_points[current_patrol_index]
		var distance = global_position.distance_to(target_point)
		
		if distance > 16:
			move_to_position(target_point)
		else:
			# Chegou ao ponto
			current_patrol_index = (current_patrol_index + 1) % patrol_points.size()

func create_basic_patrol_points():
	var base_pos = spawn_position
	var patrol_radius = 60.0
	
	patrol_points = [
		base_pos + Vector2(patrol_radius, 0),
		base_pos + Vector2(0, patrol_radius),
		base_pos + Vector2(-patrol_radius, 0),
		base_pos + Vector2(0, -patrol_radius)
	]

func guard_territory():
	var distance_to_center = global_position.distance_to(territory_center)
	
	if distance_to_center > territory_radius * 0.8:
		move_to_position(territory_center)
	else:
		handle_patrol_behavior()

# ===== SISTEMA DE GRUPO =====
func call_for_help():
	var nearby_enemies = get_tree().get_nodes_in_group("forest_enemies")
	
	for enemy in nearby_enemies:
		if enemy == self or not enemy.is_alive():
			continue
		
		var distance = global_position.distance_to(enemy.global_position)
		
		if distance <= help_call_range:
			enemy.respond_to_help_call(self, current_target)

func respond_to_help_call(caller: ForestEnemy, target: Node2D):
	if current_target:
		return  # Já está ocupado
	
	acquire_target(target)
	pack_members.append(caller)

func coordinate_with_pack():
	# Coordenar posicionamento com outros membros do grupo
	for member in pack_members:
		if not is_instance_valid(member) or not member.is_alive():
			continue
		
		var distance_to_member = global_position.distance_to(member.global_position)
		
		# Manter distância mínima entre membros
		if distance_to_member < 32:
			var separation_direction = (global_position - member.global_position).normalized()
			velocity += separation_direction * 20

func coordinate_swarm_attack():
	if not current_target:
		return
	
	# Atacar de diferentes ângulos
	var angle_offset = 0
	var my_index = pack_members.find(self)
	
	if my_index >= 0:
		angle_offset = (my_index * PI * 2) / pack_members.size()
	
	var attack_position = current_target.global_position + Vector2(cos(angle_offset), sin(angle_offset)) * attack_range * 0.8
	move_to_position(attack_position)

# ===== SISTEMA DE HABILIDADES ESPECIAIS =====
func can_use_special_ability(ability_name: String) -> bool:
	if not ability_name in special_abilities:
		return false
	
	var ability = special_abilities[ability_name]
	
	# Verificar mana
	if "mana_cost" in ability and current_mana < ability.mana_cost:
		return false
	
	# Verificar cooldown
	var cooldown_key = ability_name + "_last_used"
	if cooldown_key in self and "cooldown" in ability:
		var time_since_last = (Time.get_ticks_msec() / 1000.0) - get(cooldown_key)
		if time_since_last < ability.cooldown:
			return false
	
	return true

func use_special_ability(ability_name: String):
	if not can_use_special_ability(ability_name):
		return
	
	var ability = special_abilities[ability_name]
	
	# Consumir mana
	if "mana_cost" in ability:
		current_mana -= ability.mana_cost
	
	# Marcar tempo de uso
	var cooldown_key = ability_name + "_last_used"
	set(cooldown_key, Time.get_ticks_msec() / 1000.0)
	
	# Executar habilidade
	match ability_name:
		"poison_bite":
			apply_poison_to_target()
		"root_slam":
			perform_root_slam()
		"nature_heal":
			heal(ability.heal_amount)
		"magic_missile":
			cast_magic_missile()
		"phase_out":
			activate_phase_out()
		"thorn_barrage":
			cast_thorn_barrage()
		"poison_cloud":
			create_poison_cloud()

func perform_root_slam():
	# Ataque de área que atordoa
	var nearby_targets = get_tree().get_nodes_in_group("players")
	
	for target in nearby_targets:
		var distance = global_position.distance_to(target.global_position)
		if distance <= 80:
			target.take_damage(35, self)
			apply_stun_to_target()

func cast_magic_missile():
	if current_target:
		var damage = special_abilities["magic_missile"].damage
		current_target.take_damage(damage, self)

func activate_phase_out():
	# Ficar invulnerável por um tempo
	is_invulnerable = true
	modulate.a = 0.5  # Ficar translúcido
	
	var duration = special_abilities["phase_out"].duration
	get_tree().create_timer(duration).timeout.connect(func():
		is_invulnerable = false
		modulate.a = 1.0
	)

func cast_thorn_barrage():
	# Disparar múltiplos projéteis
	var ability = special_abilities["thorn_barrage"]
	var projectile_count = ability.projectile_count
	
	for i in range(projectile_count):
		var angle = (i * PI * 2) / projectile_count
		var direction = Vector2(cos(angle), sin(angle))
		create_projectile(direction, ability.damage)

func create_poison_cloud():
	# Criar área de dano venenoso
	print("☠️ %s cria uma nuvem venenosa!" % character_name)

# ===== TIMERS E EVENTOS =====
func _on_aggro_timer_timeout():
	# Verificar por jogadores próximos
	if not current_target:
		var player = find_nearest_player()
		if player and global_position.distance_to(player.global_position) <= aggro_range:
			acquire_target(player)

func _on_patrol_timer_timeout():
	# Avançar para próximo ponto de patrulha se não estiver em combate
	if not current_target:
		current_patrol_index = (current_patrol_index + 1) % max(1, patrol_points.size())
	
	patrol_timer.wait_time = randf_range(3.0, 8.0)
	patrol_timer.start()

func _on_search_timer_timeout():
	# Parar de procurar o jogador
	if current_target:
		lose_target()

# ===== SISTEMA DE MORTE E LOOT =====
func handle_death():
	enemy_died.emit(self, last_damage_source)
	
	# Som de morte
	if not death_sound.is_empty():
		play_sound(death_sound)
	
	# Dropar loot
	drop_loot()
	
	# Dar experiência ao jogador
	if last_damage_source and "gain_experience" in last_damage_source:
		last_damage_source.gain_experience(exp_reward)
	
	# Remover do grupo
	remove_from_group("forest_enemies")
	
	super.handle_death()

func drop_loot():
	var dropped_items = []
	
	# Dropar ouro
	var gold_amount = randi_range(gold_drop_min, gold_drop_max)
	if gold_amount > 0:
		dropped_items.append({
			"type": "gold",
			"amount": gold_amount,
			"position": global_position
		})
	
	# Dropar itens da tabela de loot
	for loot_item in loot_table:
		if randf() <= loot_item.chance:
			dropped_items.append({
				"name": loot_item.name,
				"type": loot_item.type,
				"position": global_position + Vector2(randf_range(-16, 16), randf_range(-16, 16))
			})
	
	loot_dropped.emit(self, dropped_items)

# ===== OVERRIDE DA CLASSE BASE =====
func get_character_type_enum():
	match enemy_type:
		ForestEnemyType.FOREST_WOLF:
			return 50  # FOREST_WOLF
		ForestEnemyType.FOREST_BEAR:
			return 51  # FOREST_BEAR
		ForestEnemyType.FOREST_SPIDER:
			return 52  # FOREST_SPIDER
		ForestEnemyType.FOREST_GOBLIN:
			return 53  # FOREST_GOBLIN
		ForestEnemyType.FOREST_ORC:
			return 54  # FOREST_ORC
		ForestEnemyType.FOREST_TROLL:
			return 55  # FOREST_TROLL
		ForestEnemyType.FOREST_BANDIT:
			return 56  # FOREST_BANDIT
		ForestEnemyType.FOREST_ELF_DARK:
			return 57  # FOREST_ELF_DARK
		ForestEnemyType.FOREST_TREANT:
			return 58  # FOREST_TREANT
		ForestEnemyType.FOREST_WISP:
			return 59  # FOREST_WISP
		ForestEnemyType.FOREST_SPRITE_EVIL:
			return 60  # FOREST_SPRITE_EVIL
		ForestEnemyType.FOREST_DRYAD_CORRUPT:
			return 61  # FOREST_DRYAD_CORRUPT
		_:
			return 50

func is_alive() -> bool:
	return current_health > 0

func play_sound(sound_name: String):
	# Sistema de áudio será implementado separadamente
	print("🔊 %s: %s" % [character_name, sound_name])

func get_character_info() -> Dictionary:
	var base_info = super.get_character_info()
	base_info.merge({
		"enemy_type": ForestEnemyType.keys()[enemy_type],
		"enemy_rank": enemy_rank,
		"ai_type": ai_type,
		"is_chasing": is_chasing,
		"is_attacking": is_attacking,
		"is_fleeing": is_fleeing,
		"pack_size": pack_members.size(),
		"territory_radius": territory_radius,
		"loot_items": loot_table.size(),
		"exp_reward": exp_reward
	})
	return base_info

# ===== FUNÇÕES AUXILIARES =====
func handle_status_effects():
	# Processar efeitos de status ativos
	if is_stunned:
		stun_duration -= get_process_delta_time()
		if stun_duration <= 0:
			is_stunned = false

func handle_defensive_ai():
	# IA defensiva quando com pouca vida
	if current_health < max_health * 0.3:
		is_fleeing = true
		var flee_direction = (global_position - current_target.global_position).normalized()
		velocity = flee_direction * base_speed * 1.5
