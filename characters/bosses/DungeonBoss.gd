# ===== CHEFES DE DUNGEON - BOSSES ÉPICOS =====
# Sistema de chefes com mecânicas avançadas e fases múltiplas

extends RetroCharacterBase
class_name DungeonBoss

# ===== TIPOS DE CHEFES =====
enum BossType {
	SKELETON_KING,      # Rei Esqueleto
	LICH_MASTER,        # Lich Mestre
	DRAGON_ANCIENT,     # Dragão Ancestral
	DEMON_LORD,         # Lorde Demônio
	SPIDER_QUEEN,       # Rainha Aranha
	GOLEM_TITAN,        # Golem Titã
	NECROMANCER_DARK,   # Necromante Sombrio
	VAMPIRE_LORD,       # Lorde Vampiro
	ELEMENTAL_CHAOS,    # Elemental do Caos
	MINOTAUR_KING,      # Rei Minotauro
	HYDRA_ANCIENT,      # Hidra Ancestral
	KRAKEN_DEPTHS       # Kraken das Profundezas
}

# ===== SINAIS ESPECÍFICOS =====
signal boss_fight_started(boss: DungeonBoss)
signal boss_phase_changed(boss: DungeonBoss, new_phase: int)
signal boss_special_attack(boss: DungeonBoss, attack_name: String)
signal boss_defeated(boss: DungeonBoss, rewards: Dictionary)
signal boss_enraged(boss: DungeonBoss)
signal minions_summoned(boss: DungeonBoss, minion_count: int)

# ===== PROPRIEDADES EXPORTADAS =====
@export_group("👑 Configuração do Chefe")
@export var boss_type: BossType = BossType.SKELETON_KING
@export var boss_title: String = "Rei dos Mortos-Vivos"
@export var boss_description: String = "Um antigo monarca que retornou dos mortos."
@export var boss_level: int = 10

@export_group("⚔️ Sistema de Fases")
@export var total_phases: int = 3
@export var phase_health_thresholds: Array[float] = [0.75, 0.5, 0.25]
@export var becomes_stronger_each_phase: bool = true
@export var heals_between_phases: bool = false

@export_group("🔥 Ataques Especiais")
@export var special_attacks: Array[Dictionary] = []
@export var ultimate_attack: Dictionary = {}
@export var attack_patterns: Array[String] = []
@export var enrage_at_low_health: bool = true
@export var enrage_threshold: float = 0.15

@export_group("👥 Sistema de Lacaios")
@export var can_summon_minions: bool = true
@export var minion_types: Array[String] = []
@export var max_minions_alive: int = 4
@export var minion_summon_cooldown: float = 15.0

@export_group("🏆 Recompensas")
@export var unique_loot: Array[Dictionary] = []
@export var guaranteed_drops: Array[Dictionary] = []
@export var boss_gold_reward: int = 500
@export var boss_exp_reward: int = 1000
@export var unlocks_area: String = ""

@export_group("🎭 Comportamento Especial")
@export var invulnerable_phases: Array[int] = []
@export var teleports: bool = false
@export var teleport_cooldown: float = 10.0
@export var has_shield: bool = false
@export var shield_health: int = 200

# ===== VARIÁVEIS INTERNAS =====
var current_phase: int = 1
var phase_transition_in_progress: bool = false
var fight_started: bool = false
var is_enraged: bool = false
var players_in_arena: Array[Node2D] = []

# Timers e contadores
var special_attack_timer: Timer
var minion_summon_timer: Timer
var teleport_timer: Timer
var phase_transition_timer: Timer
var enrage_timer: Timer

# Combate avançado
var current_attack_pattern: int = 0
var attack_combo_count: int = 0
var last_special_attack: String = ""
var current_minions: Array[Node2D] = []

# Posicionamento
var arena_center: Vector2
var arena_radius: float = 200.0
var teleport_positions: Array[Vector2] = []

# Estados especiais
var current_shield_health: int = 0
var is_casting_ultimate: bool = false
var ultimate_charge_time: float = 3.0
var invulnerability_time: float = 0.0

# Variáveis de combate e estado
var is_hostile: bool = false
var can_take_damage: bool = true
var damage_resistances: Dictionary = {}
var damage_weaknesses: Dictionary = {}
var elevation_layer: int = 0
var is_attacking: bool = false

# ===== INICIALIZAÇÃO =====
func _ready():
	character_category = CharacterCategory.BOSS
	spawn_environment = "dungeon"
	setup_boss_character()
	setup_boss_systems()
	apply_boss_type_settings()
	setup_arena()
	super._ready()

func setup_boss_character():
	# Chefes são significativamente mais poderosos
	max_health *= boss_level
	base_damage *= (boss_level * 0.8)
	base_defense *= (boss_level * 0.6)
	max_mana *= 2
	
	# Características especiais
	is_hostile = true
	can_take_damage = true
	detection_range = arena_radius
	sprite_scale = Vector2(2.5, 2.5)  # Chefes são maiores
	
	# Resistências
	damage_resistances["physical"] = 0.2
	damage_resistances["magic"] = 0.1

func setup_boss_systems():
	# Timer para ataques especiais
	special_attack_timer = Timer.new()
	special_attack_timer.name = "SpecialAttackTimer"
	special_attack_timer.wait_time = randf_range(5.0, 10.0)
	special_attack_timer.timeout.connect(_on_special_attack_timer_timeout)
	add_child(special_attack_timer)
	
	# Timer para invocar lacaios
	minion_summon_timer = Timer.new()
	minion_summon_timer.name = "MinionSummonTimer"
	minion_summon_timer.wait_time = minion_summon_cooldown
	minion_summon_timer.timeout.connect(_on_minion_summon_timer_timeout)
	add_child(minion_summon_timer)
	
	# Timer para teletransporte
	teleport_timer = Timer.new()
	teleport_timer.name = "TeleportTimer"
	teleport_timer.wait_time = teleport_cooldown
	teleport_timer.timeout.connect(_on_teleport_timer_timeout)
	add_child(teleport_timer)
	
	# Timer para transição de fase
	phase_transition_timer = Timer.new()
	phase_transition_timer.name = "PhaseTransitionTimer"
	phase_transition_timer.wait_time = 2.0
	phase_transition_timer.one_shot = true
	phase_transition_timer.timeout.connect(_on_phase_transition_complete)
	add_child(phase_transition_timer)
	
	# Timer para enrage
	enrage_timer = Timer.new()
	enrage_timer.name = "EnrageTimer"
	enrage_timer.wait_time = 300.0  # 5 minutos
	enrage_timer.one_shot = true
	enrage_timer.timeout.connect(_on_enrage_timer_timeout)
	add_child(enrage_timer)

func apply_boss_type_settings():
	match boss_type:
		BossType.SKELETON_KING:
			apply_skeleton_king_settings()
		BossType.LICH_MASTER:
			apply_lich_master_settings()
		BossType.DRAGON_ANCIENT:
			apply_ancient_dragon_settings()
		BossType.DEMON_LORD:
			apply_demon_lord_settings()
		BossType.SPIDER_QUEEN:
			apply_spider_queen_settings()
		BossType.GOLEM_TITAN:
			apply_golem_titan_settings()
		BossType.NECROMANCER_DARK:
			apply_dark_necromancer_settings()
		BossType.VAMPIRE_LORD:
			apply_vampire_lord_settings()
		BossType.ELEMENTAL_CHAOS:
			apply_chaos_elemental_settings()
		BossType.MINOTAUR_KING:
			apply_minotaur_king_settings()
		BossType.HYDRA_ANCIENT:
			apply_ancient_hydra_settings()
		BossType.KRAKEN_DEPTHS:
			apply_depths_kraken_settings()

func apply_skeleton_king_settings():
	character_name = "Rei Esqueleto"
	max_health = 1500
	base_damage = 45
	base_defense = 20
	base_speed = 80.0
	
	total_phases = 3
	phase_health_thresholds = [0.7, 0.4, 0.15]
	
	special_attacks = [
		{
			"name": "bone_spear_barrage",
			"damage": 60,
			"range": 150,
			"cooldown": 8.0,
			"description": "Dispara múltiplas lanças de osso"
		},
		{
			"name": "necromantic_aura",
			"damage": 25,
			"area": 80,
			"duration": 5.0,
			"description": "Aura que drena vida dos inimigos"
		},
		{
			"name": "bone_prison",
			"duration": 4.0,
			"range": 120,
			"description": "Prende o alvo em uma prisão de ossos"
		}
	]
	
	ultimate_attack = {
		"name": "army_of_the_dead",
		"description": "Invoca um exército de esqueletos",
		"minion_count": 8,
		"charge_time": 4.0
	}
	
	minion_types = ["skeleton_warrior", "skeleton_archer", "skeleton_mage"]
	max_minions_alive = 6
	
	unique_loot = [
		{"name": "Coroa do Rei Esqueleto", "type": "helmet", "rarity": "legendary"},
		{"name": "Cetro dos Mortos", "type": "weapon", "rarity": "epic"},
		{"name": "Armadura Óssea Ancestral", "type": "armor", "rarity": "epic"}
	]

func apply_lich_master_settings():
	character_name = "Lich Mestre"
	max_health = 1200
	base_damage = 55
	base_defense = 15
	base_speed = 70.0
	max_mana = 800
	
	total_phases = 4
	phase_health_thresholds = [0.75, 0.5, 0.25, 0.1]
	teleports = true
	
	special_attacks = [
		{
			"name": "death_ray",
			"damage": 80,
			"range": 200,
			"mana_cost": 50,
			"description": "Raio da morte que atravessa inimigos"
		},
		{
			"name": "soul_drain",
			"damage": 40,
			"heal": 40,
			"range": 100,
			"description": "Drena alma do alvo e se cura"
		},
		{
			"name": "time_stop",
			"duration": 3.0,
			"mana_cost": 100,
			"description": "Paralisa todos os inimigos"
		}
	]
	
	ultimate_attack = {
		"name": "apocalypse",
		"damage": 120,
		"area": 150,
		"charge_time": 5.0,
		"description": "Devastação mágica em área"
	}
	
	minion_types = ["lich_apprentice", "shadow_wraith", "bone_golem"]

func apply_ancient_dragon_settings():
	character_name = "Dragão Ancestral"
	max_health = 2500
	base_damage = 70
	base_defense = 30
	base_speed = 120.0
	can_fly = true
	sprite_scale = Vector2(3.0, 3.0)
	
	total_phases = 3
	phase_health_thresholds = [0.6, 0.3]
	has_shield = true
	shield_health = 500
	
	special_attacks = [
		{
			"name": "dragon_breath",
			"damage": 90,
			"area": 120,
			"type": "fire",
			"description": "Baforada de fogo devastadora"
		},
		{
			"name": "tail_sweep",
			"damage": 60,
			"area": 100,
			"knockback": 150,
			"description": "Varredura com a cauda"
		},
		{
			"name": "aerial_dive",
			"damage": 100,
			"range": 200,
			"stun": 2.0,
			"description": "Mergulho aéreo devastador"
		}
	]
	
	ultimate_attack = {
		"name": "inferno_nova",
		"damage": 150,
		"area": 200,
		"charge_time": 6.0,
		"description": "Explosão de fogo que cobre toda a arena"
	}
	
	unique_loot = [
		{"name": "Escama de Dragão Ancestral", "type": "material", "rarity": "legendary"},
		{"name": "Coração de Dragão", "type": "material", "rarity": "mythic"},
		{"name": "Lâmina Draconíaca", "type": "weapon", "rarity": "legendary"}
	]

func apply_demon_lord_settings():
	character_name = "Lorde Demônio"
	max_health = 2000
	base_damage = 65
	base_defense = 25
	base_speed = 110.0
	
	total_phases = 3
	teleports = true
	enrage_at_low_health = true
	
	special_attacks = [
		{
			"name": "hellfire_blast",
			"damage": 75,
			"area": 90,
			"type": "fire",
			"description": "Explosão de fogo infernal"
		},
		{
			"name": "shadow_clones",
			"clone_count": 3,
			"duration": 15.0,
			"description": "Cria clones sombrios"
		},
		{
			"name": "corruption_field",
			"damage_per_second": 15,
			"area": 100,
			"duration": 8.0,
			"description": "Campo de corrupção demoníaca"
		}
	]

func apply_spider_queen_settings():
	character_name = "Rainha Aranha"
	max_health = 1800
	base_damage = 50
	base_defense = 18
	base_speed = 100.0
	can_climb = true
	
	special_attacks = [
		{
			"name": "poison_spit",
			"damage": 45,
			"poison_duration": 12.0,
			"range": 120,
			"description": "Cospe veneno letal"
		},
		{
			"name": "web_trap",
			"duration": 6.0,
			"area": 60,
			"description": "Cria armadilhas de teia"
		},
		{
			"name": "spider_swarm",
			"minion_count": 10,
			"minion_type": "baby_spider",
			"description": "Invoca enxame de aranhas"
		}
	]
	
	minion_types = ["giant_spider", "venomous_spider", "web_spinner"]
	max_minions_alive = 8

func apply_golem_titan_settings():
	character_name = "Golem Titã"
	max_health = 3000
	base_damage = 80
	base_defense = 40
	base_speed = 50.0
	sprite_scale = Vector2(3.5, 3.5)
	
	has_shield = true
	shield_health = 800
	
	special_attacks = [
		{
			"name": "earthquake",
			"damage": 70,
			"area": 150,
			"stun": 3.0,
			"description": "Terremoto devastador"
		},
		{
			"name": "boulder_throw",
			"damage": 90,
			"range": 180,
			"knockback": 200,
			"description": "Arremessa pedregulhos"
		},
		{
			"name": "stone_spikes",
			"damage": 60,
			"area": 80,
			"delay": 2.0,
			"description": "Espinhos de pedra emergem do chão"
		}
	]

func apply_dark_necromancer_settings():
	character_name = "Necromante Sombrio"
	max_health = 1400
	base_damage = 50
	base_defense = 12
	base_speed = 85.0
	max_mana = 1000
	
	teleports = true
	can_summon_minions = true
	
	special_attacks = [
		{
			"name": "mass_resurrection",
			"revive_count": 5,
			"description": "Ressuscita lacaios mortos"
		},
		{
			"name": "life_steal_aura",
			"damage_per_second": 20,
			"heal_per_second": 15,
			"area": 120,
			"duration": 10.0,
			"description": "Aura que rouba vida"
		},
		{
			"name": "bone_wall",
			"duration": 15.0,
			"health": 200,
			"description": "Cria paredes de osso"
		}
	]
	
	minion_types = ["undead_warrior", "ghost", "banshee", "zombie"]
	max_minions_alive = 10

func apply_vampire_lord_settings():
	character_name = "Lorde Vampiro"
	max_health = 1600
	base_damage = 60
	base_defense = 20
	base_speed = 140.0
	
	teleports = true
	
	special_attacks = [
		{
			"name": "blood_drain",
			"damage": 50,
			"heal": 50,
			"range": 80,
			"description": "Drena sangue e se cura"
		},
		{
			"name": "bat_swarm",
			"damage": 30,
			"area": 100,
			"blind_duration": 4.0,
			"description": "Enxame de morcegos"
		},
		{
			"name": "charm",
			"duration": 5.0,
			"range": 100,
			"description": "Encanta inimigo para lutar por ele"
		}
	]
	
	minion_types = ["vampire_spawn", "dire_bat", "blood_thrall"]

func apply_chaos_elemental_settings():
	character_name = "Elemental do Caos"
	max_health = 1700
	base_damage = 55
	base_defense = 8
	base_speed = 160.0
	can_fly = true
	
	teleports = true
	invulnerable_phases = [2]  # Invulnerável na fase 2
	
	special_attacks = [
		{
			"name": "chaos_bolt",
			"damage": 65,
			"random_effect": true,
			"range": 150,
			"description": "Raio com efeito aleatório"
		},
		{
			"name": "reality_rift",
			"duration": 8.0,
			"area": 80,
			"description": "Cria fenda na realidade"
		},
		{
			"name": "elemental_storm",
			"damage": 40,
			"area": 200,
			"duration": 12.0,
			"description": "Tempestade elemental"
		}
	]

func apply_minotaur_king_settings():
	character_name = "Rei Minotauro"
	max_health = 1900
	base_damage = 75
	base_defense = 25
	base_speed = 95.0
	
	special_attacks = [
		{
			"name": "charging_ram",
			"damage": 85,
			"range": 150,
			"knockback": 180,
			"description": "Investida devastadora"
		},
		{
			"name": "berserker_rage",
			"damage_bonus": 30,
			"speed_bonus": 40,
			"duration": 15.0,
			"description": "Fúria berserker"
		},
		{
			"name": "maze_walls",
			"duration": 20.0,
			"wall_count": 8,
			"description": "Cria paredes formando labirinto"
		}
	]

func apply_ancient_hydra_settings():
	character_name = "Hidra Ancestral"
	max_health = 2200
	base_damage = 55
	base_defense = 22
	base_speed = 75.0
	
	special_attacks = [
		{
			"name": "multi_head_attack",
			"damage": 40,
			"attack_count": 3,
			"description": "Ataque com múltiplas cabeças"
		},
		{
			"name": "regenerate_head",
			"heal": 300,
			"head_count": 1,
			"description": "Regenera cabeça perdida"
		},
		{
			"name": "toxic_breath",
			"damage": 60,
			"poison_duration": 15.0,
			"area": 120,
			"description": "Baforada tóxica"
		}
	]

func apply_depths_kraken_settings():
	character_name = "Kraken das Profundezas"
	max_health = 2800
	base_damage = 65
	base_defense = 30
	base_speed = 60.0
	can_swim = true
	sprite_scale = Vector2(4.0, 4.0)
	
	special_attacks = [
		{
			"name": "tentacle_slam",
			"damage": 70,
			"area": 100,
			"stun": 2.5,
			"description": "Golpe com tentáculos"
		},
		{
			"name": "whirlpool",
			"damage_per_second": 25,
			"area": 120,
			"duration": 8.0,
			"pull_strength": 50,
			"description": "Cria redemoinho"
		},
		{
			"name": "ink_cloud",
			"blind_duration": 10.0,
			"area": 150,
			"description": "Nuvem de tinta cegante"
		}
	]

func setup_arena():
	arena_center = spawn_position
	
	# Criar posições de teletransporte
	for i in range(8):
		var angle = i * PI * 2 / 8
		var pos = arena_center + Vector2(cos(angle), sin(angle)) * arena_radius * 0.7
		teleport_positions.append(pos)
	
	# Inicializar escudo se aplicável
	if has_shield:
		current_shield_health = shield_health

# ===== SISTEMA DE COMBATE PRINCIPAL =====
func start_boss_fight():
	if fight_started:
		return
	
	fight_started = true
	boss_fight_started.emit(self)
	
	# Iniciar timers
	special_attack_timer.start()
	if can_summon_minions:
		minion_summon_timer.start()
	if teleports:
		teleport_timer.start()
	if enrage_at_low_health:
		enrage_timer.start()
	
	print("🏛️ BOSS FIGHT: %s DESPERTA!" % character_name)

func update_ai_behavior():
	if not fight_started:
		check_for_players_in_arena()
		return
	
	handle_status_effects()
	update_phase_check()
	
	if phase_transition_in_progress or is_casting_ultimate:
		velocity = Vector2.ZERO
		return
	
	execute_boss_ai()

func handle_status_effects():
	# Processar efeitos de status ativos
	for effect in status_effects:
		match effect:
			"burn":
				take_damage(5, null)
			"poison":
				take_damage(3, null)
			"regeneration":
				heal(2)
	
	# Reduzir duração dos efeitos (implementação simples)
	# Sistema completo seria implementado na classe base

func check_for_players_in_arena():
	var players = get_tree().get_nodes_in_group("players")
	players_in_arena.clear()
	
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= arena_radius:
			players_in_arena.append(player)
	
	if not players_in_arena.is_empty() and not fight_started:
		start_boss_fight()

func update_phase_check():
	if phase_transition_in_progress:
		return
	
	var health_percentage = float(current_health) / float(max_health)
	var target_phase = current_phase
	
	for i in range(phase_health_thresholds.size()):
		if health_percentage <= phase_health_thresholds[i]:
			target_phase = i + 2  # +2 porque começamos na fase 1
			break
	
	if target_phase > current_phase and target_phase <= total_phases:
		start_phase_transition(target_phase)

func start_phase_transition(new_phase: int):
	phase_transition_in_progress = true
	current_phase = new_phase
	
	boss_phase_changed.emit(self, current_phase)
	
	print("⚡ %s entra na FASE %d!" % [character_name, current_phase])
	
	# Efeitos de transição
	velocity = Vector2.ZERO
	current_animation_state = "special"
	
	# Aplicar mudanças da fase
	apply_phase_changes()
	
	# Curar entre fases se configurado
	if heals_between_phases:
		var heal_amount = max_health * 0.2
		heal(heal_amount)
	
	phase_transition_timer.start()

func apply_phase_changes():
	if becomes_stronger_each_phase:
		# Aumentar atributos a cada fase
		var phase_multiplier = 1.0 + (current_phase - 1) * 0.2
		base_damage = int(base_damage * phase_multiplier)
		base_speed = int(base_speed * phase_multiplier)
	
	# Aplicar mudanças específicas do tipo de chefe
	match boss_type:
		BossType.SKELETON_KING:
			if current_phase >= 2:
				can_summon_minions = true
			if current_phase >= 3:
				special_attack_timer.wait_time *= 0.7  # Ataques mais frequentes
		
		BossType.LICH_MASTER:
			if current_phase >= 2:
				teleport_timer.wait_time *= 0.5  # Teletransporte mais frequente
			if current_phase >= 3:
				max_mana += 200  # Mais mana
		
		BossType.DRAGON_ANCIENT:
			if current_phase >= 2:
				can_fly = true
				base_speed += 40
			if current_phase >= 3:
				# Regenerar escudo
				current_shield_health = shield_health

func execute_boss_ai():
	var target = find_nearest_player()
	
	if not target:
		return
	
	var distance_to_target = global_position.distance_to(target.global_position)
	
	# Verificar enrage
	if should_enrage() and not is_enraged:
		trigger_enrage()
	
	# Executar padrão de ataque baseado no tipo de chefe
	match boss_type:
		BossType.SKELETON_KING, BossType.MINOTAUR_KING:
			execute_melee_boss_ai(target, distance_to_target)
		BossType.LICH_MASTER, BossType.NECROMANCER_DARK:
			execute_caster_boss_ai(target, distance_to_target)
		BossType.DRAGON_ANCIENT:
			execute_flying_boss_ai(target, distance_to_target)
		BossType.SPIDER_QUEEN:
			execute_ambush_boss_ai(target, distance_to_target)
		_:
			execute_hybrid_boss_ai(target, distance_to_target)

func execute_melee_boss_ai(target: Node2D, distance: float):
	if distance <= 50:
		# Ataque corpo a corpo
		if can_perform_basic_attack():
			perform_boss_attack(target)
	else:
		# Aproximar-se do alvo
		chase_target(target)

func execute_caster_boss_ai(target: Node2D, distance: float):
	var ideal_distance = 120.0
	
	if distance < ideal_distance * 0.7:
		# Muito próximo - teletransportar ou recuar
		if teleports and teleport_timer.time_left <= 0:
			perform_teleport()
		else:
			retreat_from_target(target)
	elif distance > ideal_distance * 1.3:
		# Muito longe - aproximar
		chase_target(target, 0.6)
	else:
		# Distância ideal - atacar
		velocity = Vector2.ZERO
		if can_perform_basic_attack():
			perform_boss_attack(target)

func execute_flying_boss_ai(target: Node2D, distance: float):
	# Alternar entre voo e solo
	if current_phase >= 2 and randf() < 0.3:
		# Voar alto
		elevation_layer = ElevationLayer.SKY_LEVEL
		if distance <= 80:
			perform_aerial_attack(target)
		else:
			chase_target(target, 1.2)
	else:
		# Lutar no solo
		elevation_layer = ElevationLayer.GROUND_LEVEL
		execute_hybrid_boss_ai(target, distance)

func execute_ambush_boss_ai(target: Node2D, distance: float):
	if distance <= 60:
		perform_boss_attack(target)
	elif distance > 100 and can_climb:
		# Subir nas paredes
		elevation_layer = ElevationLayer.ELEVATED_2
		chase_target(target, 0.8)
	else:
		chase_target(target)

func execute_hybrid_boss_ai(target: Node2D, distance: float):
	if distance <= 60:
		perform_boss_attack(target)
	elif distance > 120:
		chase_target(target)
	else:
		# Distância média - usar ataque especial
		if special_attack_timer.time_left <= 0:
			perform_special_attack()

# ===== SISTEMA DE ATAQUES =====
func can_perform_basic_attack() -> bool:
	return attack_timer.time_left <= 0 and not is_attacking

func perform_boss_attack(target: Node2D):
	if not can_perform_basic_attack():
		return
	
	is_attacking = true
	attack_timer.start()
	current_animation_state = "attack"
	
	# Virar para o alvo
	facing_direction = (target.global_position - global_position).normalized()
	
	# Aplicar dano após delay
	get_tree().create_timer(0.4).timeout.connect(func(): apply_boss_damage(target))

func apply_boss_damage(target: Node2D):
	if not target or not is_attacking:
		return
	
	var distance_to_target = global_position.distance_to(target.global_position)
	var attack_range = 60.0
	
	if distance_to_target <= attack_range:
		var final_damage = base_damage
		if is_enraged:
			final_damage = int(final_damage * 1.5)
		
		target.take_damage(final_damage, self)
	
	is_attacking = false

func perform_special_attack():
	if special_attacks.is_empty():
		return
	
	var available_attacks = []
	
	# Filtrar ataques disponíveis baseado na fase atual
	for attack in special_attacks:
		if can_use_special_attack(attack):
			available_attacks.append(attack)
	
	if available_attacks.is_empty():
		return
	
	var chosen_attack = available_attacks[randi() % available_attacks.size()]
	execute_special_attack(chosen_attack)

func can_use_special_attack(attack: Dictionary) -> bool:
	# Verificar mana
	if "mana_cost" in attack and current_mana < attack.mana_cost:
		return false
	
	# Verificar cooldown
	if "cooldown" in attack:
		var last_used_key = attack.name + "_last_used"
		if last_used_key in self:
			var time_since = (Time.get_ticks_msec() / 1000.0) - get(last_used_key)
			if time_since < attack.cooldown:
				return false
	
	# Verificar se o ataque anterior foi diferente (para variedade)
	if attack.name == last_special_attack:
		return randf() < 0.3  # 30% chance de repetir
	
	return true

func execute_special_attack(attack: Dictionary):
	special_attack_timer.wait_time = randf_range(8.0, 15.0)
	special_attack_timer.start()
	
	last_special_attack = attack.name
	var last_used_key = attack.name + "_last_used"
	set(last_used_key, Time.get_ticks_msec() / 1000.0)
	
	boss_special_attack.emit(self, attack.name)
	print("💥 %s usa %s!" % [character_name, attack.name])
	
	# Consumir mana se necessário
	if "mana_cost" in attack:
		current_mana -= attack.mana_cost
	
	current_animation_state = "special"
	
	# Executar efeito específico do ataque
	match attack.name:
		"bone_spear_barrage":
			execute_bone_spear_barrage(attack)
		"necromantic_aura":
			execute_necromantic_aura(attack)
		"death_ray":
			execute_death_ray(attack)
		"dragon_breath":
			execute_dragon_breath(attack)
		"hellfire_blast":
			execute_hellfire_blast(attack)
		"poison_spit":
			execute_poison_spit(attack)
		"earthquake":
			execute_earthquake(attack)
		"blood_drain":
			execute_blood_drain(attack)
		_:
			execute_generic_attack(attack)

func execute_bone_spear_barrage(attack: Dictionary):
	var target = find_nearest_player()
	if not target:
		return
	
	# Disparar múltiplas lanças
	for i in range(5):
		get_tree().create_timer(i * 0.2).timeout.connect(func():
			var direction = (target.global_position - global_position).normalized()
			var spread = Vector2(randf_range(-0.3, 0.3), randf_range(-0.3, 0.3))
			create_projectile(direction + spread, attack.damage)
		)

func create_projectile(direction: Vector2, damage: int):
	# Criar projétil simples
	print("🏹 Projétil disparado com dano %d" % damage)
	
	# Sistema de projéteis seria implementado separadamente
	# Por agora, aplicar dano direto ao alvo mais próximo
	var target = find_nearest_player()
	if target:
		get_tree().create_timer(0.5).timeout.connect(func():
			target.take_damage(damage, self)
		)

func heal(amount: int):
	# Função de cura
	current_health = min(current_health + amount, max_health)
	print("💚 %s se cura em %d pontos de vida!" % [character_name, amount])

func execute_necromantic_aura(attack: Dictionary):
	# Criar aura de dano em área
	var aura_duration = attack.duration
	print("☠️ Aura necromântica ativa por %.1f segundos!" % aura_duration)
	
	# Sistema de aura será implementado separadamente

func execute_death_ray(attack: Dictionary):
	var target = find_nearest_player()
	if not target:
		return
	
	# Raio que atravessa inimigos
	print("💀 Raio da morte disparado!")
	target.take_damage(attack.damage, self)

func execute_dragon_breath(attack: Dictionary):
	# Baforada em cone
	var players = get_tree().get_nodes_in_group("players")
	
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		var direction = (player.global_position - global_position).normalized()
		var angle = facing_direction.angle_to(direction)
		
		# Verificar se está no cone (45 graus)
		if distance <= attack.area and abs(angle) <= PI/4:
			player.take_damage(attack.damage, self)
			# Aplicar efeito de fogo
			if "add_status_effect" in player:
				player.add_status_effect({
					"type": "burn",
					"duration": 5.0,
					"tick_damage": 10
				})

func execute_hellfire_blast(attack: Dictionary):
	# Explosão em área
	var players = get_tree().get_nodes_in_group("players")
	
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= attack.area:
			player.take_damage(attack.damage, self)

func execute_poison_spit(attack: Dictionary):
	var target = find_nearest_player()
	if not target:
		return
	
	target.take_damage(attack.damage, self)
	
	# Aplicar veneno
	if "add_status_effect" in target:
		target.add_status_effect({
			"type": "poison",
			"duration": attack.poison_duration,
			"tick_damage": 8
		})

func execute_earthquake(attack: Dictionary):
	# Atordoar todos os jogadores na arena
	var players = get_tree().get_nodes_in_group("players")
	
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= attack.area:
			player.take_damage(attack.damage, self)
			if "add_status_effect" in player:
				player.add_status_effect({
					"type": "stun",
					"duration": attack.stun
				})

func execute_blood_drain(attack: Dictionary):
	var target = find_nearest_player()
	if not target:
		return
	
	var distance = global_position.distance_to(target.global_position)
	if distance <= attack.range:
		target.take_damage(attack.damage, self)
		heal(attack.heal)

func execute_generic_attack(attack: Dictionary):
	var target = find_nearest_player()
	if not target:
		return
	
	var distance = global_position.distance_to(target.global_position)
	var range_check = attack.get("range", 100)
	
	if distance <= range_check:
		target.take_damage(attack.damage, self)

func perform_aerial_attack(target: Node2D):
	# Mergulho aéreo
	velocity = (target.global_position - global_position).normalized() * base_speed * 2
	current_animation_state = "special"
	
	get_tree().create_timer(1.0).timeout.connect(func():
		var distance = global_position.distance_to(target.global_position)
		if distance <= 80:
			target.take_damage(base_damage * 1.5, self)
		elevation_layer = ElevationLayer.GROUND_LEVEL
	)

func cast_ultimate_attack():
	if is_casting_ultimate or ultimate_attack.is_empty():
		return
	
	is_casting_ultimate = true
	velocity = Vector2.ZERO
	current_animation_state = "ultimate"
	
	var charge_time = ultimate_attack.get("charge_time", 3.0)
	print("⚠️ %s está carregando ataque definitivo!" % character_name)
	
	get_tree().create_timer(charge_time).timeout.connect(func():
		execute_ultimate_attack()
		is_casting_ultimate = false
	)

func execute_ultimate_attack():
	print("💥 %s usa %s!" % [character_name, ultimate_attack.name])
	
	match ultimate_attack.name:
		"army_of_the_dead":
			summon_skeleton_army()
		"apocalypse":
			cast_apocalypse()
		"inferno_nova":
			cast_inferno_nova()
		_:
			execute_generic_ultimate()

func summon_skeleton_army():
	var count = ultimate_attack.get("minion_count", 6)
	for i in range(count):
		var angle = i * PI * 2 / count
		var spawn_pos = global_position + Vector2(cos(angle), sin(angle)) * 80
		summon_minion("skeleton_warrior", spawn_pos)

func cast_apocalypse():
	var players = get_tree().get_nodes_in_group("players")
	for player in players:
		player.take_damage(ultimate_attack.damage, self)

func cast_inferno_nova():
	# Explosão que cobre toda a arena
	var players = get_tree().get_nodes_in_group("players")
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= arena_radius:
			player.take_damage(ultimate_attack.damage, self)

func execute_generic_ultimate():
	var target = find_nearest_player()
	if target:
		target.take_damage(ultimate_attack.get("damage", base_damage * 3), self)

# ===== SISTEMA DE LACAIOS =====
func summon_minion(minion_type: String, position: Vector2 = Vector2.ZERO):
	if current_minions.size() >= max_minions_alive:
		return
	
	if position == Vector2.ZERO:
		# Posição aleatória próxima ao chefe
		var angle = randf() * PI * 2
		position = global_position + Vector2(cos(angle), sin(angle)) * 60
	
	# Sistema de invocação será implementado separadamente
	print("👹 %s invoca %s!" % [character_name, minion_type])
	current_minions.append(null)  # Placeholder

func remove_dead_minions():
	var alive_minions = []
	for minion in current_minions:
		if is_instance_valid(minion) and minion.is_alive():
			alive_minions.append(minion)
	current_minions = alive_minions

# ===== SISTEMA DE MOVIMENTO =====
func chase_target(target: Node2D, speed_modifier: float = 1.0):
	var direction = (target.global_position - global_position).normalized()
	velocity = direction * base_speed * speed_modifier
	current_animation_state = "run"

func retreat_from_target(target: Node2D):
	var direction = (global_position - target.global_position).normalized()
	velocity = direction * base_speed * 0.7
	current_animation_state = "walk"

func perform_teleport():
	if teleport_positions.is_empty():
		return
	
	teleport_timer.start()
	
	# Escolher posição aleatória
	var new_position = teleport_positions[randi() % teleport_positions.size()]
	
	# Efeito de teletransporte
	modulate.a = 0.3
	get_tree().create_timer(0.5).timeout.connect(func():
		global_position = new_position
		modulate.a = 1.0
	)
	
	print("✨ %s se teletransporta!" % character_name)

func find_nearest_player() -> Node2D:
	if players_in_arena.is_empty():
		return null
	
	var nearest = players_in_arena[0]
	var nearest_distance = global_position.distance_to(nearest.global_position)
	
	for player in players_in_arena:
		var distance = global_position.distance_to(player.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = player
	
	return nearest

# ===== SISTEMA DE ENRAGE =====
func should_enrage() -> bool:
	if not enrage_at_low_health or is_enraged:
		return false
	
	var health_percentage = float(current_health) / float(max_health)
	return health_percentage <= enrage_threshold

func trigger_enrage():
	is_enraged = true
	boss_enraged.emit(self)
	
	print("😡 %s ENTRA EM FÚRIA!" % character_name)
	
	# Aplicar bônus de enrage
	base_damage = int(base_damage * 1.5)
	base_speed = int(base_speed * 1.3)
	special_attack_timer.wait_time *= 0.5
	
	# Efeito visual
	modulate = Color.RED

# ===== SISTEMA DE ESCUDO =====
func take_damage(amount: int, source: Node2D = null):
	if has_shield and current_shield_health > 0:
		# Dano vai primeiro para o escudo
		var shield_damage = min(amount, current_shield_health)
		current_shield_health -= shield_damage
		amount -= shield_damage
		
		print("🛡️ Escudo absorve %d de dano! Restam %d" % [shield_damage, current_shield_health])
		
		if current_shield_health <= 0:
			print("💥 Escudo do %s foi destruído!" % character_name)
	
	if amount > 0:
		super.take_damage(amount, source)

# ===== TIMERS E EVENTOS =====
func _on_special_attack_timer_timeout():
	if fight_started and not phase_transition_in_progress:
		perform_special_attack()

func _on_minion_summon_timer_timeout():
	if fight_started and can_summon_minions:
		remove_dead_minions()
		
		if current_minions.size() < max_minions_alive:
			var minion_type = minion_types[randi() % minion_types.size()]
			summon_minion(minion_type)
		
		minions_summoned.emit(self, current_minions.size())

func _on_teleport_timer_timeout():
	if fight_started and teleports and not phase_transition_in_progress:
		if randf() < 0.6:  # 60% chance de teletransportar
			perform_teleport()

func _on_phase_transition_complete():
	phase_transition_in_progress = false
	current_animation_state = "idle"
	
	print("✨ %s completa transição para fase %d!" % [character_name, current_phase])
	
	# Usar ataque especial após transição
	get_tree().create_timer(1.0).timeout.connect(func(): perform_special_attack())

func _on_enrage_timer_timeout():
	# Enrage por tempo (luta muito longa)
	if not is_enraged:
		trigger_enrage()

# ===== SISTEMA DE MORTE =====
func handle_death():
	print("👑 %s FOI DERROTADO!" % character_name)
	
	# Parar todos os timers
	special_attack_timer.stop()
	minion_summon_timer.stop()
	teleport_timer.stop()
	enrage_timer.stop()
	
	# Limpar lacaios
	for minion in current_minions:
		if is_instance_valid(minion):
			minion.queue_free()
	
	# Calcular recompensas
	var rewards = calculate_boss_rewards()
	boss_defeated.emit(self, rewards)
	
	# Dropar loot único
	drop_boss_loot()
	
	super.handle_death()

func calculate_boss_rewards() -> Dictionary:
	return {
		"gold": boss_gold_reward,
		"experience": boss_exp_reward,
		"unique_items": unique_loot.size(),
		"unlocks_area": unlocks_area
	}

func drop_boss_loot():
	# Dropar itens garantidos
	for item in guaranteed_drops:
		print("💎 %s dropa: %s" % [character_name, item.name])
	
	# Dropar loot único
	for item in unique_loot:
		if randf() <= item.get("chance", 0.3):
			print("⭐ %s dropa item lendário: %s!" % [character_name, item.name])

# ===== OVERRIDE DA CLASSE BASE =====
func get_character_type_enum():
	match boss_type:
		BossType.SKELETON_KING:
			return 150  # BOSS_SKELETON_KING
		BossType.LICH_MASTER:
			return 151  # BOSS_LICH_MASTER
		BossType.DRAGON_ANCIENT:
			return 152  # BOSS_DRAGON_ANCIENT
		BossType.DEMON_LORD:
			return 153  # BOSS_DEMON_LORD
		BossType.SPIDER_QUEEN:
			return 154  # BOSS_SPIDER_QUEEN
		BossType.GOLEM_TITAN:
			return 155  # BOSS_GOLEM_TITAN
		BossType.NECROMANCER_DARK:
			return 156  # BOSS_NECROMANCER_DARK
		BossType.VAMPIRE_LORD:
			return 157  # BOSS_VAMPIRE_LORD
		BossType.ELEMENTAL_CHAOS:
			return 158  # BOSS_ELEMENTAL_CHAOS
		BossType.MINOTAUR_KING:
			return 159  # BOSS_MINOTAUR_KING
		BossType.HYDRA_ANCIENT:
			return 160  # BOSS_HYDRA_ANCIENT
		BossType.KRAKEN_DEPTHS:
			return 161  # BOSS_KRAKEN_DEPTHS
		_:
			return 150

func get_character_info() -> Dictionary:
	var base_info = super.get_character_info()
	base_info.merge({
		"boss_type": BossType.keys()[boss_type],
		"boss_level": boss_level,
		"current_phase": current_phase,
		"total_phases": total_phases,
		"is_enraged": is_enraged,
		"fight_started": fight_started,
		"minions_alive": current_minions.size(),
		"shield_health": current_shield_health if has_shield else 0,
		"unique_loot_count": unique_loot.size(),
		"special_attacks_count": special_attacks.size()
	})
	return base_info
