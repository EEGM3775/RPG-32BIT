# ===== CRIATURAS DO PÂNTANO - AMBIENTE ÚMIDO =====
# Sistema de personagens adaptados ao ambiente pantanoso

extends RetroCharacterBase
class_name SwampCreature

# ===== TIPOS DE CRIATURAS DO PÂNTANO =====
enum SwampCreatureType {
	# Inimigos Aquáticos
	SWAMP_CROCODILE,    # Crocodilo do Pântano
	GIANT_FROG,         # Sapo Gigante
	MARSH_SERPENT,      # Serpente do Pântano
	WATER_ELEMENTAL,    # Elemental da Água
	TOXIC_SLIME,        # Slime Tóxico
	
	# Mortos-Vivos
	ZOMBIE_SWAMP,       # Zumbi do Pântano
	SKELETON_DROWNED,   # Esqueleto Afogado
	GHOST_MARSH,        # Fantasma do Pântano
	WRAITH_FOG,         # Espectro da Névoa
	
	# Criaturas Mágicas
	WITCH_SWAMP,        # Bruxa do Pântano
	SWAMP_SHAMAN,       # Xamã do Pântano
	NAGA_PRIESTESS,     # Sacerdotisa Naga
	LIZARDMAN_WARRIOR,  # Guerreiro Lagarto
	
	# NPCs Neutros
	HERMIT_WISE,        # Eremita Sábio
	FISHERMAN_OLD,      # Pescador Velho
	GUIDE_SWAMP,        # Guia do Pântano
	TRADER_MARSH        # Comerciante do Pântano
}

# ===== SINAIS ESPECÍFICOS =====
signal creature_submerged(creature: SwampCreature)
signal creature_emerged(creature: SwampCreature)
signal poison_cloud_created(creature: SwampCreature, position: Vector2)
signal swamp_magic_cast(creature: SwampCreature, spell: String)

# ===== PROPRIEDADES EXPORTADAS =====
@export_group("🐸 Adaptações do Pântano")
@export var creature_type: SwampCreatureType = SwampCreatureType.GIANT_FROG
@export var can_submerge: bool = false
@export var poison_immunity: bool = false
@export var disease_immunity: bool = false
@export var regenerates_in_water: bool = false

@export_group("💧 Habilidades Aquáticas")
@export var swimming_speed_bonus: float = 1.5
@export var can_breathe_underwater: bool = false
@export var amphibious: bool = false
@export var mud_walk_bonus: float = 1.2

@export_group("☠️ Habilidades Tóxicas")
@export var has_poison_attack: bool = false
@export var poison_damage: int = 5
@export var poison_duration: float = 8.0
@export var creates_poison_clouds: bool = false
@export var poison_cloud_radius: float = 60.0

@export_group("🌫️ Magia do Pântano")
@export var knows_swamp_magic: bool = false
@export var fog_manipulation: bool = false
@export var plant_control: bool = false
@export var water_magic: bool = false

# ===== VARIÁVEIS INTERNAS =====
var is_submerged: bool = false
var submersion_timer: Timer
var regeneration_timer: Timer
var poison_cloud_timer: Timer

# Estados específicos
var current_terrain: String = "mud"  # "mud", "water", "solid"
var visibility_reduced: bool = false
var in_fog_area: bool = false

# Habilidades especiais
var last_poison_attack_time: float = 0.0
var swamp_spells: Array[Dictionary] = []
var territorial_waters: Array[Vector2] = []

# Variáveis específicas da criatura
var damage_resistances: Dictionary = {}
var damage_weaknesses: Dictionary = {}
var special_abilities: Dictionary = {}
var equipment_slots: Dictionary = {}
var is_invulnerable: bool = false
var wisdom: int = 0
var is_hostile: bool = false
var can_take_damage: bool = true
var elevation_layer: int = 0
var is_attacking: bool = false

# ===== INICIALIZAÇÃO =====
func _ready():
	setup_swamp_creature()
	setup_swamp_systems()
	apply_creature_type_settings()
	setup_environmental_adaptations()
	super._ready()

func setup_swamp_creature():
	spawn_environment = "swamp"
	
	# Todas as criaturas do pântano nadam
	can_swim = true
	
	# Resistências naturais
	damage_resistances["poison"] = 0.5
	damage_resistances["disease"] = 0.3
	
	# Vulnerabilidades
	damage_weaknesses["fire"] = 1.3
	damage_weaknesses["ice"] = 1.2

func setup_swamp_systems():
	# Timer para submersão
	submersion_timer = Timer.new()
	submersion_timer.name = "SubmersionTimer"
	submersion_timer.wait_time = randf_range(5.0, 15.0)
	submersion_timer.timeout.connect(_on_submersion_timer_timeout)
	add_child(submersion_timer)
	
	# Timer para regeneração
	regeneration_timer = Timer.new()
	regeneration_timer.name = "RegenerationTimer"
	regeneration_timer.wait_time = 2.0
	regeneration_timer.timeout.connect(_on_regeneration_timer_timeout)
	add_child(regeneration_timer)
	
	# Timer para nuvens venenosas
	poison_cloud_timer = Timer.new()
	poison_cloud_timer.name = "PoisonCloudTimer"
	poison_cloud_timer.wait_time = 10.0
	poison_cloud_timer.timeout.connect(_on_poison_cloud_timer_timeout)
	add_child(poison_cloud_timer)
	
	if regenerates_in_water:
		regeneration_timer.start()
	
	if creates_poison_clouds:
		poison_cloud_timer.start()

func apply_creature_type_settings():
	match creature_type:
		SwampCreatureType.SWAMP_CROCODILE:
			apply_crocodile_settings()
		SwampCreatureType.GIANT_FROG:
			apply_giant_frog_settings()
		SwampCreatureType.MARSH_SERPENT:
			apply_marsh_serpent_settings()
		SwampCreatureType.WATER_ELEMENTAL:
			apply_water_elemental_settings()
		SwampCreatureType.TOXIC_SLIME:
			apply_toxic_slime_settings()
		SwampCreatureType.ZOMBIE_SWAMP:
			apply_swamp_zombie_settings()
		SwampCreatureType.SKELETON_DROWNED:
			apply_drowned_skeleton_settings()
		SwampCreatureType.GHOST_MARSH:
			apply_marsh_ghost_settings()
		SwampCreatureType.WRAITH_FOG:
			apply_fog_wraith_settings()
		SwampCreatureType.WITCH_SWAMP:
			apply_swamp_witch_settings()
		SwampCreatureType.SWAMP_SHAMAN:
			apply_swamp_shaman_settings()
		SwampCreatureType.NAGA_PRIESTESS:
			apply_naga_priestess_settings()
		SwampCreatureType.LIZARDMAN_WARRIOR:
			apply_lizardman_warrior_settings()
		SwampCreatureType.HERMIT_WISE:
			apply_wise_hermit_settings()
		SwampCreatureType.FISHERMAN_OLD:
			apply_old_fisherman_settings()
		SwampCreatureType.GUIDE_SWAMP:
			apply_swamp_guide_settings()
		SwampCreatureType.TRADER_MARSH:
			apply_marsh_trader_settings()

# ===== CONFIGURAÇÕES POR TIPO DE CRIATURA =====
func apply_crocodile_settings():
	character_name = "Crocodilo do Pântano"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 180
	base_damage = 35
	base_defense = 12
	base_speed = 90.0
	
	can_submerge = true
	amphibious = true
	regenerates_in_water = true
	
	# Ataque de mordida poderoso
	special_abilities["death_roll"] = {
		"damage": 50,
		"stun_duration": 2.0,
		"range": 40
	}
	
	# Emboscada aquática
	special_abilities["ambush_strike"] = {
		"damage": 60,
		"only_when_submerged": true,
		"surprise_bonus": 1.5
	}

func apply_giant_frog_settings():
	character_name = "Sapo Gigante"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 120
	base_damage = 25
	base_defense = 8
	base_speed = 70.0
	
	amphibious = true
	has_poison_attack = true
	poison_damage = 8
	poison_duration = 6.0
	
	# Língua pegajosa
	special_abilities["sticky_tongue"] = {
		"damage": 20,
		"range": 80,
		"pull_target": true,
		"description": "Puxa o alvo para perto"
	}
	
	# Salto poderoso
	special_abilities["power_leap"] = {
		"damage": 35,
		"range": 120,
		"area_damage": 60,
		"description": "Salto que causa dano em área"
	}
	
	# Som atordoante
	special_abilities["deafening_croak"] = {
		"stun_duration": 3.0,
		"area": 100,
		"description": "Coaxar que atordoa inimigos"
	}

func apply_marsh_serpent_settings():
	character_name = "Serpente do Pântano"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 100
	base_damage = 30
	base_defense = 6
	base_speed = 110.0
	
	can_submerge = true
	has_poison_attack = true
	poison_damage = 12
	poison_duration = 10.0
	
	# Veneno letal
	special_abilities["venom_bite"] = {
		"damage": 25,
		"poison_damage": 15,
		"poison_duration": 12.0,
		"description": "Mordida venenosa letal"
	}
	
	# Constrição
	special_abilities["constrict"] = {
		"damage_per_second": 10,
		"duration": 5.0,
		"immobilize": true,
		"description": "Envolve e espreme o alvo"
	}

func apply_water_elemental_settings():
	character_name = "Elemental da Água"
	character_category = CharacterCategory.ENEMY_ELITE
	max_health = 150
	base_damage = 40
	base_defense = 10
	base_speed = 100.0
	max_mana = 200
	
	can_submerge = true
	water_magic = true
	regenerates_in_water = true
	
	# Magia da água
	swamp_spells = [
		{
			"name": "water_bolt",
			"damage": 35,
			"mana_cost": 20,
			"range": 120
		},
		{
			"name": "healing_spring",
			"heal": 40,
			"mana_cost": 30,
			"area": 80
		},
		{
			"name": "tidal_wave",
			"damage": 50,
			"area": 150,
			"mana_cost": 50,
			"knockback": 100
		}
	]

func apply_toxic_slime_settings():
	character_name = "Slime Tóxico"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 80
	base_damage = 20
	base_defense = 15
	base_speed = 50.0
	
	poison_immunity = true
	creates_poison_clouds = true
	poison_cloud_radius = 80.0
	
	# Resistência física alta (slime)
	damage_resistances["physical"] = 0.6
	damage_resistances["piercing"] = 0.8
	
	# Divisão ao morrer
	special_abilities["split_on_death"] = {
		"spawn_count": 2,
		"spawn_type": "small_toxic_slime",
		"health_ratio": 0.3
	}
	
	# Secreção ácida
	special_abilities["acid_secretion"] = {
		"damage_per_second": 8,
		"area": 50,
		"duration": 8.0,
		"reduces_armor": true
	}

func apply_swamp_zombie_settings():
	character_name = "Zumbi do Pântano"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 110
	base_damage = 28
	base_defense = 9
	base_speed = 60.0
	
	disease_immunity = true
	poison_immunity = true
	
	# Morto-vivo aquático
	can_breathe_underwater = true
	
	# Infecção por mordida
	special_abilities["infectious_bite"] = {
		"damage": 25,
		"disease_chance": 0.3,
		"disease_duration": 15.0,
		"description": "Mordida que pode infectar"
	}
	
	# Resistências de morto-vivo
	damage_resistances["necrotic"] = 0.9
	damage_weaknesses["holy"] = 2.0

func apply_drowned_skeleton_settings():
	character_name = "Esqueleto Afogado"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 90
	base_damage = 24
	base_defense = 12
	base_speed = 80.0
	
	can_breathe_underwater = true
	can_submerge = true
	
	# Arma corroída
	special_abilities["corroded_strike"] = {
		"damage": 30,
		"armor_reduction": 2,
		"description": "Ataque que corrói armaduras"
	}

func apply_marsh_ghost_settings():
	character_name = "Fantasma do Pântano"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 70
	base_damage = 35
	base_defense = 5
	base_speed = 120.0
	
	can_fly = true
	
	# Intangibilidade
	special_abilities["phase_shift"] = {
		"duration": 3.0,
		"invulnerable": true,
		"cooldown": 10.0,
		"description": "Fica intangível temporariamente"
	}
	
	# Toque gélido
	special_abilities["chilling_touch"] = {
		"damage": 30,
		"slow_duration": 5.0,
		"slow_percent": 0.5,
		"description": "Toque que congela o alvo"
	}

func apply_fog_wraith_settings():
	character_name = "Espectro da Névoa"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 85
	base_damage = 32
	base_defense = 3
	base_speed = 140.0
	
	can_fly = true
	fog_manipulation = true
	
	# Criar névoa
	special_abilities["create_fog"] = {
		"area": 120,
		"duration": 15.0,
		"reduces_visibility": true,
		"description": "Cria névoa densa"
	}

func apply_swamp_witch_settings():
	character_name = "Bruxa do Pântano"
	character_category = CharacterCategory.ENEMY_ELITE
	max_health = 130
	base_damage = 20
	base_defense = 8
	base_speed = 85.0
	max_mana = 300
	
	knows_swamp_magic = true
	plant_control = true
	has_poison_attack = true
	
	swamp_spells = [
		{
			"name": "poison_dart",
			"damage": 25,
			"poison_damage": 10,
			"mana_cost": 15,
			"range": 100
		},
		{
			"name": "entangling_vines",
			"immobilize": true,
			"duration": 6.0,
			"area": 80,
			"mana_cost": 25
		},
		{
			"name": "swamp_curse",
			"damage_per_second": 5,
			"duration": 20.0,
			"mana_cost": 40,
			"description": "Maldição duradoura"
		}
	]

func apply_swamp_shaman_settings():
	character_name = "Xamã do Pântano"
	character_category = CharacterCategory.NPC_NEUTRAL
	max_health = 110
	base_damage = 25
	base_defense = 10
	base_speed = 75.0
	max_mana = 250
	
	knows_swamp_magic = true
	water_magic = true
	
	# Xamã pode ser aliado ou inimigo dependendo da abordagem
	swamp_spells = [
		{
			"name": "healing_rain",
			"heal": 30,
			"area": 100,
			"mana_cost": 40,
			"beneficial": true
		},
		{
			"name": "spirit_summon",
			"summon_type": "swamp_spirit",
			"duration": 30.0,
			"mana_cost": 60
		}
	]

func apply_naga_priestess_settings():
	character_name = "Sacerdotisa Naga"
	character_category = CharacterCategory.ENEMY_ELITE
	max_health = 160
	base_damage = 38
	base_defense = 12
	base_speed = 95.0
	max_mana = 400
	
	amphibious = true
	knows_swamp_magic = true
	water_magic = true
	
	# Magia divina aquática
	swamp_spells = [
		{
			"name": "divine_tsunami",
			"damage": 60,
			"area": 150,
			"mana_cost": 80,
			"knockback": 120
		},
		{
			"name": "water_blessing",
			"heal": 50,
			"mana_cost": 30,
			"target_allies": true
		},
		{
			"name": "serpent_form",
			"transform": true,
			"duration": 20.0,
			"speed_bonus": 50,
			"mana_cost": 60
		}
	]

func apply_lizardman_warrior_settings():
	character_name = "Guerreiro Lagarto"
	character_category = CharacterCategory.ENEMY_COMMON
	max_health = 140
	base_damage = 32
	base_defense = 15
	base_speed = 85.0
	
	amphibious = true
	
	# Equipamentos
	equipment_slots["weapon"] = {"name": "Lança Tribal", "damage": 18, "type": "spear"}
	equipment_slots["shield"] = {"name": "Escudo de Escamas", "defense": 6, "type": "shield"}
	
	# Regeneração de lagarto
	special_abilities["scale_regeneration"] = {
		"heal_per_second": 3,
		"duration": 10.0,
		"cooldown": 30.0
	}

# ===== NPCs NEUTROS =====
func apply_wise_hermit_settings():
	character_name = "Eremita Sábio"
	character_category = CharacterCategory.NPC_FRIENDLY
	max_health = 90
	base_damage = 15
	base_defense = 8
	base_speed = 60.0
	
	wisdom += 15
	
	# Diálogos sábios
	var hermit_dialogues = [
		"O pântano guarda segredos ancestrais...",
		"As águas turvas refletem a verdade.",
		"Cuidado com as criaturas da névoa.",
		"A natureza aqui está em equilíbrio precário."
	]

func apply_old_fisherman_settings():
	character_name = "Pescador Velho"
	character_category = CharacterCategory.NPC_FRIENDLY
	max_health = 80
	base_damage = 12
	base_defense = 6
	base_speed = 55.0
	
	# Conhece bem as águas
	var fisherman_dialogues = [
		"Essas águas já não são as mesmas...",
		"Pesquei aqui por quarenta anos.",
		"Os peixes estão fugindo para águas mais limpas.",
		"Cuidado com os crocodilos ao norte."
	]

func apply_swamp_guide_settings():
	character_name = "Guia do Pântano"
	character_category = CharacterCategory.NPC_FRIENDLY
	max_health = 100
	base_damage = 20
	base_defense = 10
	base_speed = 90.0
	
	# Conhece todos os caminhos seguros
	var guide_dialogues = [
		"Conheço cada trilha segura neste pântano.",
		"Por uma moeda, posso mostrar o caminho.",
		"Evitem as águas escuras ao entardecer.",
		"O xamã vive na ilha ao centro do pântano."
	]

func apply_marsh_trader_settings():
	character_name = "Comerciante do Pântano"
	character_category = CharacterCategory.NPC_FRIENDLY
	max_health = 85
	base_damage = 18
	base_defense = 8
	base_speed = 70.0
	
	# Vende itens especiais do pântano
	var trader_items = [
		{"name": "Poção Antídoto", "price": 40, "cures": "poison"},
		{"name": "Botas Pantanosas", "price": 80, "mud_resistance": true},
		{"name": "Amuleto Aquático", "price": 150, "swimming_bonus": true},
		{"name": "Ervas Medicinais", "price": 25, "heal": 35}
	]

func setup_environmental_adaptations():
	# Configurar adaptações baseadas no tipo
	if amphibious:
		setup_amphibious_abilities()
	
	if can_submerge:
		setup_submersion_abilities()
	
	if poison_immunity:
		damage_resistances["poison"] = 1.0
	
	if disease_immunity:
		damage_resistances["disease"] = 1.0

func setup_amphibious_abilities():
	# Bônus de velocidade na água
	var original_speed = base_speed
	
	# Será ajustado baseado no terreno atual
	if current_terrain == "water":
		base_speed = original_speed * swimming_speed_bonus
	elif current_terrain == "mud":
		base_speed = original_speed * mud_walk_bonus

func setup_submersion_abilities():
	if can_submerge:
		submersion_timer.start()

# ===== FUNÇÕES AUXILIARES =====
func handle_status_effects():
	# Processar efeitos de status específicos do pântano
	if is_invulnerable:
		# Reduzir duração de invulnerabilidade se aplicável
		pass

# ===== SISTEMA DE COMBATE ESPECÍFICO =====
func update_ai_behavior():
	handle_status_effects()
	update_terrain_effects()
	handle_swamp_specific_behavior()
	super.update_ai_behavior()

func update_terrain_effects():
	# Detectar tipo de terreno (implementação simplificada)
	var previous_terrain = current_terrain
	current_terrain = detect_current_terrain()
	
	if previous_terrain != current_terrain:
		adapt_to_terrain_change()

func detect_current_terrain() -> String:
	# Sistema de detecção de terreno será expandido
	# Por ora, alternância simples baseada na posição
	var terrain_hash = int(global_position.x + global_position.y) % 3
	
	match terrain_hash:
		0: return "water"
		1: return "mud"
		_: return "solid"

func adapt_to_terrain_change():
	match current_terrain:
		"water":
			if amphibious or can_swim:
				base_speed = base_speed * swimming_speed_bonus
			if regenerates_in_water and not regeneration_timer.is_stopped():
				regeneration_timer.start()
		"mud":
			base_speed = base_speed * mud_walk_bonus
		"solid":
			# Velocidade normal
			pass

func handle_swamp_specific_behavior():
	# Comportamentos únicos do pântano
	if can_submerge and not is_submerged:
		consider_submersion()
	
	if creates_poison_clouds:
		manage_poison_clouds()
	
	if knows_swamp_magic:
		consider_casting_swamp_magic()

func consider_submersion():
	var player = get_tree().get_first_node_in_group("players")
	if not player:
		return
	
	var distance_to_player = global_position.distance_to(player.global_position)
	
	# Submergir se o jogador estiver muito próximo (emboscada)
	if distance_to_player <= 80 and current_terrain == "water":
		if randf() < 0.3:  # 30% chance
			perform_submersion()

func perform_submersion():
	if is_submerged:
		return
	
	is_submerged = true
	creature_submerged.emit(self)
	
	# Ficar invisível/difícil de detectar
	modulate.a = 0.3
	detection_range *= 0.5
	
	print("💧 %s submerge nas águas!" % character_name)
	
	# Emergir após um tempo
	get_tree().create_timer(randf_range(3.0, 8.0)).timeout.connect(perform_emergence)

func perform_emergence():
	if not is_submerged:
		return
	
	is_submerged = false
	creature_emerged.emit(self)
	
	modulate.a = 1.0
	detection_range *= 2.0  # Restaurar
	
	print("🌊 %s emerge das águas!" % character_name)
	
	# Ataque de emboscada se houver alvo próximo
	var player = get_tree().get_first_node_in_group("players")
	if player and global_position.distance_to(player.global_position) <= 60:
		perform_ambush_attack(player)

func perform_ambush_attack(target: Node2D):
	if "ambush_strike" in special_abilities:
		var ability = special_abilities["ambush_strike"]
		var damage = ability.damage
		
		if is_submerged:
			damage = int(damage * ability.surprise_bonus)
		
		target.take_damage(damage, self)
		print("⚡ %s realiza ataque de emboscada!" % character_name)

func manage_poison_clouds():
	# Criar nuvens venenosas periodicamente
	if creates_poison_clouds and poison_cloud_timer.time_left <= 0:
		create_poison_cloud()

func create_poison_cloud():
	poison_cloud_created.emit(self, global_position)
	
	# Efeito visual e de área
	print("☠️ %s cria nuvem venenosa!" % character_name)
	
	# Afetar jogadores próximos
	var players = get_tree().get_nodes_in_group("players")
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= poison_cloud_radius:
			apply_poison_to_target(player)
	
	poison_cloud_timer.start()

func consider_casting_swamp_magic():
	if swamp_spells.is_empty() or current_mana < 20:
		return
	
	var player = get_tree().get_first_node_in_group("players")
	if not player:
		return
	
	# Escolher magia apropriada
	var available_spells = []
	for spell in swamp_spells:
		if current_mana >= spell.get("mana_cost", 20):
			available_spells.append(spell)
	
	if available_spells.is_empty():
		return
	
	if randf() < 0.2:  # 20% chance por frame de usar magia
		var chosen_spell = available_spells[randi() % available_spells.size()]
		cast_swamp_spell(chosen_spell)

func cast_swamp_spell(spell: Dictionary):
	if current_mana < spell.get("mana_cost", 20):
		return
	
	current_mana -= spell.mana_cost
	swamp_magic_cast.emit(self, spell.name)
	
	print("🌀 %s lança %s!" % [character_name, spell.name])
	
	match spell.name:
		"water_bolt":
			cast_water_bolt(spell)
		"healing_spring":
			cast_healing_spring(spell)
		"tidal_wave":
			cast_tidal_wave(spell)
		"poison_dart":
			cast_poison_dart(spell)
		"entangling_vines":
			cast_entangling_vines(spell)
		"divine_tsunami":
			cast_divine_tsunami(spell)
		"create_fog":
			cast_create_fog(spell)
		_:
			cast_generic_swamp_spell(spell)

func cast_water_bolt(spell: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if target:
		target.take_damage(spell.damage, self)

func cast_healing_spring(spell: Dictionary):
	# Curar aliados próximos
	heal(spell.heal)

func cast_tidal_wave(spell: Dictionary):
	# Onda que afeta todos os jogadores
	var players = get_tree().get_nodes_in_group("players")
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= spell.area:
			player.take_damage(spell.damage, self)
			# Aplicar knockback se o sistema suportar

func cast_poison_dart(spell: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if target:
		target.take_damage(spell.damage, self)
		apply_poison_to_target(target, spell.poison_damage)

func cast_entangling_vines(spell: Dictionary):
	# Imobilizar jogadores próximos
	var players = get_tree().get_nodes_in_group("players")
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= spell.area:
			if "add_status_effect" in player:
				player.add_status_effect({
					"type": "immobilize",
					"duration": spell.duration
				})

func cast_divine_tsunami(spell: Dictionary):
	cast_tidal_wave(spell)  # Comportamento similar

func cast_create_fog(spell: Dictionary):
	# Criar área de névoa
	in_fog_area = true
	print("🌫️ Névoa densa cobre a área!")

func cast_generic_swamp_spell(spell: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if target:
		var damage = spell.get("damage", 20)
		target.take_damage(damage, self)

# ===== SISTEMA DE VENENO =====
func apply_poison_to_target(target: Node2D, damage: int = poison_damage):
	if not has_poison_attack and not creates_poison_clouds:
		return
	
	if "add_status_effect" in target:
		var poison_effect = {
			"type": "poison",
			"duration": poison_duration,
			"tick_damage": damage,
			"tick_rate": 1.0
		}
		target.add_status_effect(poison_effect)
		print("☠️ %s envenena %s!" % [character_name, target.name])

func perform_poison_attack(target: Node2D):
	if not has_poison_attack:
		return
	
	var current_time = Time.get_ticks_msec() / 1000.0
	if current_time - last_poison_attack_time < 3.0:  # Cooldown de 3 segundos
		return
	
	last_poison_attack_time = current_time
	
	# Ataque normal + veneno
	target.take_damage(base_damage, self)
	apply_poison_to_target(target)

# ===== HABILIDADES ESPECIAIS =====
func use_special_ability(ability_name: String):
	if not ability_name in special_abilities:
		return
	
	var ability = special_abilities[ability_name]
	
	match ability_name:
		"death_roll":
			perform_death_roll(ability)
		"sticky_tongue":
			perform_sticky_tongue(ability)
		"power_leap":
			perform_power_leap(ability)
		"deafening_croak":
			perform_deafening_croak(ability)
		"venom_bite":
			perform_venom_bite(ability)
		"constrict":
			perform_constrict(ability)
		"split_on_death":
			# Executado automaticamente ao morrer
			pass
		"acid_secretion":
			perform_acid_secretion(ability)
		"infectious_bite":
			perform_infectious_bite(ability)
		"corroded_strike":
			perform_corroded_strike(ability)
		"phase_shift":
			perform_phase_shift(ability)
		"chilling_touch":
			perform_chilling_touch(ability)
		"scale_regeneration":
			perform_scale_regeneration(ability)

func perform_death_roll(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if not target:
		return
	
	var distance = global_position.distance_to(target.global_position)
	if distance <= ability.range:
		target.take_damage(ability.damage, self)
		if "add_status_effect" in target:
			target.add_status_effect({
				"type": "stun",
				"duration": ability.stun_duration
			})
		print("🐊 %s executa rolo da morte!" % character_name)

func perform_sticky_tongue(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if not target:
		return
	
	var distance = global_position.distance_to(target.global_position)
	if distance <= ability.range:
		target.take_damage(ability.damage, self)
		# Puxar alvo (sistema de movimentação forçada)
		print("👅 %s usa língua pegajosa!" % character_name)

func perform_power_leap(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if not target:
		return
	
	# Saltar em direção ao alvo
	var direction = (target.global_position - global_position).normalized()
	velocity = direction * base_speed * 3
	
	get_tree().create_timer(0.5).timeout.connect(func():
		var distance = global_position.distance_to(target.global_position)
		if distance <= ability.area_damage:
			target.take_damage(ability.damage, self)
		velocity = Vector2.ZERO
		print("🦘 %s faz salto poderoso!" % character_name)
	)

func perform_deafening_croak(ability: Dictionary):
	var players = get_tree().get_nodes_in_group("players")
	for player in players:
		var distance = global_position.distance_to(player.global_position)
		if distance <= ability.area:
			if "add_status_effect" in player:
				player.add_status_effect({
					"type": "stun",
					"duration": ability.stun_duration
				})
	print("🔊 %s solta coaxar ensurdecedor!" % character_name)

func perform_venom_bite(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if target:
		target.take_damage(ability.damage, self)
		apply_poison_to_target(target, ability.poison_damage)

func perform_constrict(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if not target:
		return
	
	if "add_status_effect" in target:
		target.add_status_effect({
			"type": "constricted",
			"duration": ability.duration,
			"damage_per_second": ability.damage_per_second,
			"immobilize": ability.immobilize
		})
	print("🐍 %s constringe o alvo!" % character_name)

func perform_acid_secretion(ability: Dictionary):
	# Criar área de ácido
	print("🧪 %s secreta ácido!" % character_name)

func perform_infectious_bite(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if not target:
		return
	
	target.take_damage(ability.damage, self)
	
	if randf() <= ability.disease_chance:
		if "add_status_effect" in target:
			target.add_status_effect({
				"type": "disease",
				"duration": ability.disease_duration,
				"reduces_stats": true
			})

func perform_corroded_strike(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if target:
		target.take_damage(ability.damage, self)
		# Reduzir armadura do alvo

func perform_phase_shift(ability: Dictionary):
	is_invulnerable = true
	modulate.a = 0.3
	
	get_tree().create_timer(ability.duration).timeout.connect(func():
		is_invulnerable = false
		modulate.a = 1.0
	)
	print("👻 %s fica intangível!" % character_name)

func perform_chilling_touch(ability: Dictionary):
	var target = get_tree().get_first_node_in_group("players")
	if not target:
		return
	
	target.take_damage(ability.damage, self)
	if "add_status_effect" in target:
		target.add_status_effect({
			"type": "slow",
			"duration": ability.slow_duration,
			"slow_percent": ability.slow_percent
		})

func perform_scale_regeneration(ability: Dictionary):
	# Regeneração ativa
	var heal_timer = Timer.new()
	heal_timer.wait_time = 1.0
	heal_timer.timeout.connect(func():
		if current_health < max_health:
			heal(ability.heal_per_second)
	)
	add_child(heal_timer)
	heal_timer.start()
	
	get_tree().create_timer(ability.duration).timeout.connect(func():
		heal_timer.queue_free()
	)

# ===== TIMERS E EVENTOS =====
func _on_submersion_timer_timeout():
	if can_submerge and not is_submerged and current_terrain == "water":
		if randf() < 0.4:  # 40% chance
			perform_submersion()
	
	submersion_timer.wait_time = randf_range(8.0, 20.0)
	submersion_timer.start()

func _on_regeneration_timer_timeout():
	if regenerates_in_water and current_terrain == "water":
		if current_health < max_health:
			heal(max_health * 0.02)  # 2% da vida máxima por tick

func _on_poison_cloud_timer_timeout():
	if creates_poison_clouds:
		create_poison_cloud()

# ===== SISTEMA DE MORTE =====
func handle_death():
	# Habilidades especiais ao morrer
	if "split_on_death" in special_abilities:
		perform_split_on_death()
	
	super.handle_death()

func perform_split_on_death():
	var ability = special_abilities["split_on_death"]
	var spawn_count = ability.spawn_count
	
	for i in range(spawn_count):
		var angle = i * PI * 2 / spawn_count
		var spawn_pos = global_position + Vector2(cos(angle), sin(angle)) * 40
		
		print("🧪 %s se divide em %d partes!" % [character_name, spawn_count])
		# Sistema de spawn será implementado separadamente

# ===== OVERRIDE DA CLASSE BASE =====
func get_character_type_enum():
	match creature_type:
		SwampCreatureType.SWAMP_CROCODILE:
			return 70  # SWAMP_CROCODILE
		SwampCreatureType.GIANT_FROG:
			return 71  # GIANT_FROG
		SwampCreatureType.MARSH_SERPENT:
			return 72  # MARSH_SERPENT
		SwampCreatureType.WATER_ELEMENTAL:
			return 73  # WATER_ELEMENTAL
		SwampCreatureType.TOXIC_SLIME:
			return 74  # TOXIC_SLIME
		SwampCreatureType.ZOMBIE_SWAMP:
			return 75  # ZOMBIE_SWAMP
		SwampCreatureType.SKELETON_DROWNED:
			return 76  # SKELETON_DROWNED
		SwampCreatureType.GHOST_MARSH:
			return 77  # GHOST_MARSH
		SwampCreatureType.WRAITH_FOG:
			return 78  # WRAITH_FOG
		SwampCreatureType.WITCH_SWAMP:
			return 79  # WITCH_SWAMP
		SwampCreatureType.SWAMP_SHAMAN:
			return 80  # SWAMP_SHAMAN
		SwampCreatureType.NAGA_PRIESTESS:
			return 81  # NAGA_PRIESTESS
		SwampCreatureType.LIZARDMAN_WARRIOR:
			return 82  # LIZARDMAN_WARRIOR
		SwampCreatureType.HERMIT_WISE:
			return 83  # HERMIT_WISE
		SwampCreatureType.FISHERMAN_OLD:
			return 84  # FISHERMAN_OLD
		SwampCreatureType.GUIDE_SWAMP:
			return 85  # GUIDE_SWAMP
		SwampCreatureType.TRADER_MARSH:
			return 86  # TRADER_MARSH
		_:
			return 70

func get_character_info() -> Dictionary:
	var base_info = super.get_character_info()
	base_info.merge({
		"creature_type": SwampCreatureType.keys()[creature_type],
		"current_terrain": current_terrain,
		"is_submerged": is_submerged,
		"amphibious": amphibious,
		"poison_immunity": poison_immunity,
		"regenerates_in_water": regenerates_in_water,
		"knows_swamp_magic": knows_swamp_magic,
		"swamp_spells_count": swamp_spells.size(),
		"creates_poison_clouds": creates_poison_clouds,
		"can_submerge": can_submerge
	})
	return base_info
