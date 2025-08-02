# ===== PERSONAGENS PRINCIPAIS - CLASSES JOGÁVEIS =====
# Sistema de classes clássicas dos RPGs dos anos 90/2000

extends RetroCharacterBase
class_name MainCharacter

# ===== IMPORTAÇÕES DOS SISTEMAS =====
const MainCharacterSystem = preload("res://graphics/sprites/characters/MainCharacterSystem.gd")

# ===== SINAIS ESPECÍFICOS DO JOGADOR =====
signal skill_learned(skill_name: String)
signal equipment_changed(slot: String, item: Dictionary)
signal quest_completed(quest_id: String)
signal area_discovered(area_name: String)

# ===== CLASSES JOGÁVEIS =====
enum PlayerClass {
	WARRIOR,    # Tanque corpo a corpo
	MAGE,       # Dano mágico à distância
	ROGUE,      # DPS ágil e furtivo
	ARCHER      # DPS à distância físico
}

# ===== HABILIDADES POR CLASSE =====
enum WarriorSkills {
	POWER_STRIKE,
	SHIELD_BASH,
	CHARGE,
	BATTLE_CRY,
	WHIRLWIND,
	IRON_SKIN,
	BERSERKER_RAGE,
	GUARDIAN_STANCE
}

enum MageSkills {
	FIREBALL,
	ICE_SHARD,
	LIGHTNING_BOLT,
	HEAL,
	TELEPORT,
	MAGIC_SHIELD,
	METEOR,
	TIME_STOP
}

enum RogueSkills {
	SNEAK_ATTACK,
	STEALTH,
	POISON_BLADE,
	SHADOW_STEP,
	BACKSTAB,
	LOCKPICKING,
	INVISIBILITY,
	ASSASSINATE
}

enum ArcherSkills {
	AIMED_SHOT,
	MULTI_SHOT,
	PIERCING_ARROW,
	EAGLE_EYE,
	RAIN_OF_ARROWS,
	EXPLOSIVE_ARROW,
	PHOENIX_SHOT,
	TIME_DILATION
}

# ===== PROPRIEDADES EXPORTADAS =====
@export_group("🗡️ Classe do Jogador")
@export var player_class: PlayerClass = PlayerClass.WARRIOR
@export var class_level: int = 1
@export var experience_to_next: int = 100

@export_group("📈 Atributos")
@export var strength: int = 10
@export var intelligence: int = 10
@export var dexterity: int = 10
@export var constitution: int = 10
@export var wisdom: int = 10
@export var charisma: int = 10

@export_group("🎒 Inventário")
@export var gold: int = 100
@export var inventory_size: int = 20

# ===== VARIÁVEIS INTERNAS =====
var learned_skills: Array[String] = []
var active_skills: Array[String] = []
var equipment_slots = {
	"weapon": null,
	"armor": null,
	"helmet": null,
	"boots": null,
	"accessory1": null,
	"accessory2": null
}
var inventory: Array[Dictionary] = []
var skill_cooldowns: Dictionary = {}

# Controles de input
var input_vector: Vector2 = Vector2.ZERO
var last_input_time: float = 0.0

# ===== INICIALIZAÇÃO =====
func _ready():
	character_category = CharacterCategory.PLAYER
	print("🎮 Inicializando MainCharacter...")
	
	setup_player_character()
	setup_input_handling()
	setup_camera_system()
	apply_class_bonuses()
	learn_starting_skills()
	
	print("🎮 Chamando super._ready()...")
	super._ready()
	
	# Configurar sprite após a inicialização da classe base
	print("🎮 Configurando sistema de sprites...")
	await get_tree().process_frame
	setup_character_sprite_system()
	
	print("🎮 MainCharacter totalmente inicializado!")

func setup_player_character():
	character_name = "Herói"
	
	# Configurações específicas do jogador
	detection_range = 200.0  # Jogador detecta mais longe
	use_pixel_perfect = true
	cast_shadow = true
	depth_sorting = true

func setup_character_sprite_system():
	# Aguardar a criação do AnimatedSprite2D pela classe base
	await get_tree().process_frame
	
	# Remover sprite da classe base se existir
	var old_sprite = get_node_or_null("AnimatedSprite2D")
	if old_sprite:
		old_sprite.queue_free()
	
	# Usar o sistema de sprites completo do MainCharacterSystem
	var environment_type = determine_current_environment()
	var sprite_node = MainCharacterSystem.create_main_character(environment_type)
	sprite_node.name = "AnimatedSprite2D"
	sprite_node.scale = Vector2(2.0, 2.0)
	sprite_node.position = Vector2(0, -16)
	add_child(sprite_node)
	
	# Configurar controlador de animação
	var animation_controller = CharacterAnimationController.new()
	animation_controller.name = "AnimationController"
	animation_controller.animated_sprite = sprite_node
	animation_controller.character_body = self
	add_child(animation_controller)
	
	# Conectar sinais do controlador de animação
	animation_controller.animation_changed.connect(_on_animation_changed)
	animation_controller.direction_changed.connect(_on_direction_changed)
	
	print("🎨 Sistema de sprites completo aplicado para classe: %s" % PlayerClass.keys()[player_class])

func determine_current_environment() -> MainCharacterSystem.EnvironmentType:
	# Por agora, retornar CITY como padrão
	# Isso pode ser expandido para detectar o ambiente atual
	return MainCharacterSystem.EnvironmentType.CITY

func change_environment(new_environment: MainCharacterSystem.EnvironmentType):
	# Método para mudar o ambiente e adaptar o sprite
	var old_sprite = get_node_or_null("AnimatedSprite2D")
	if old_sprite:
		old_sprite.queue_free()
	
	# Criar novo sprite para o novo ambiente usando o MainCharacterSystem
	var sprite_node = MainCharacterSystem.create_main_character(new_environment)
	sprite_node.name = "AnimatedSprite2D"
	sprite_node.scale = Vector2(2.0, 2.0)
	sprite_node.position = Vector2(0, -16)
	add_child(sprite_node)
	
	# Atualizar referência do controlador de animação
	var animation_controller = get_node_or_null("AnimationController")
	if animation_controller:
		animation_controller.animated_sprite = sprite_node
	
	print("🌍 Ambiente mudou para: %s" % MainCharacterSystem.EnvironmentType.keys()[new_environment])

func find_interactables_in_range(range: float) -> Array[Node2D]:
	var interactables: Array[Node2D] = []
	var space_state = get_world_2d().direct_space_state
	
	# Buscar por nós com grupo "interactable"
	var bodies = get_tree().get_nodes_in_group("interactable")
	
	for body in bodies:
		if body is Node2D:
			var distance = global_position.distance_to(body.global_position)
			if distance <= range:
				interactables.append(body)
	
	# Ordenar por distância
	interactables.sort_custom(func(a, b): return global_position.distance_to(a.global_position) < global_position.distance_to(b.global_position))
	
	return interactables

func get_current_sprite_info() -> Dictionary:
	var animation_controller = get_node_or_null("AnimationController")
	var sprite_node = get_node_or_null("AnimatedSprite2D")
	
	return {
		"has_sprite_system": sprite_node != null,
		"has_animation_controller": animation_controller != null,
		"current_animation": animation_controller.get_current_animation_name() if animation_controller else "none",
		"current_direction": animation_controller.get_current_direction() if animation_controller else -1,
		"environment": determine_current_environment()
	}

func _on_animation_changed(animation_name: String):
	print("🎬 Animação mudou para: %s" % animation_name)

func _on_direction_changed(direction: AnimatedCharacterSystem.Direction):
	var direction_name = AnimatedCharacterSystem.Direction.keys()[direction]
	print("🧭 Direção mudou para: %s" % direction_name)

func setup_input_handling():
	# Configurar para receber inputs
	set_process_unhandled_input(true)

func setup_camera_system():
	# Criar câmera que segue o jogador
	var camera = Camera2D.new()
	camera.name = "PlayerCamera"
	camera.enabled = true
	camera.zoom = Vector2(3.0, 3.0)  # Zoom retro
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	add_child(camera)

func apply_class_bonuses():
	match player_class:
		PlayerClass.WARRIOR:
			strength += 5
			constitution += 3
			max_health += 30
			base_damage += 5
			base_defense += 3
			attack_range = 40.0
		
		PlayerClass.MAGE:
			intelligence += 5
			wisdom += 3
			max_mana += 50
			base_damage -= 2
			base_defense -= 1
			attack_range = 120.0
		
		PlayerClass.ROGUE:
			dexterity += 5
			charisma += 2
			base_speed += 30
			dodge_chance += 0.15
			critical_chance += 0.10
			attack_range = 35.0
		
		PlayerClass.ARCHER:
			dexterity += 4
			strength += 2
			base_speed += 15
			critical_chance += 0.08
			attack_range = 150.0

func learn_starting_skills():
	match player_class:
		PlayerClass.WARRIOR:
			learn_skill("Power Strike")
			learn_skill("Shield Bash")
		
		PlayerClass.MAGE:
			learn_skill("Fireball")
			learn_skill("Heal")
		
		PlayerClass.ROGUE:
			learn_skill("Sneak Attack")
			learn_skill("Stealth")
		
		PlayerClass.ARCHER:
			learn_skill("Aimed Shot")
			learn_skill("Multi Shot")

# ===== SISTEMA DE INPUT =====
func _unhandled_input(event):
	if current_health <= 0:
		return
	
	# Ações de combate
	if event.is_action_pressed("attack"):
		perform_basic_attack()
	elif event.is_action_pressed("special_attack"):
		perform_special_attack()
	elif event.is_action_pressed("cast_spell"):
		cast_active_spell()
	elif event.is_action_pressed("use_item"):
		use_quick_item()
	elif event.is_action_pressed("interact"):
		interact_with_world()
	
	# Habilidades rápidas (1-4)
	for i in range(1, 5):
		if event.is_action_pressed("skill_" + str(i)):
			use_skill_slot(i - 1)

# ===== SISTEMA DE FÍSICA =====
func _physics_process(delta):
	if current_health <= 0:
		return
	
	# Processar movimento continuamente
	handle_movement_input()
	
	# Aplicar movimento físico
	move_and_slide()
	
	# Atualizar direção que o personagem está olhando
	if velocity.length() > 0:
		facing_direction = velocity.normalized()

func handle_movement_input():
	input_vector = Vector2.ZERO
	
	# WASD / Setas
	if Input.is_action_pressed("move_up"):
		input_vector.y -= 1
	if Input.is_action_pressed("move_down"):
		input_vector.y += 1
	if Input.is_action_pressed("move_left"):
		input_vector.x -= 1
	if Input.is_action_pressed("move_right"):
		input_vector.x += 1
	
	# Aplicar movimento
	if input_vector.length() > 0:
		input_vector = input_vector.normalized()
		
		# Verificar corrida (Shift)
		var is_running = Input.is_action_pressed("run")
		var speed_multiplier = 1.5 if is_running else 1.0
		
		velocity = input_vector * base_speed * speed_multiplier
		
		# O controlador de animação vai detectar automaticamente o movimento
		# e ajustar as animações apropriadas
		last_input_time = Time.get_unix_time_from_system()
	else:
		# Parar o personagem imediatamente quando não há input
		velocity = Vector2.ZERO

# ===== SISTEMA DE COMBATE AVANÇADO =====
func perform_basic_attack():
	if not attack():
		return
	
	# Tocar animação de ataque através do controlador
	var animation_controller = get_node_or_null("AnimationController")
	if animation_controller:
		animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.ATTACK)
	
	# Buscar inimigos na área de ataque
	var enemies = find_enemies_in_range(attack_range)
	
	for enemy in enemies:
		if is_facing_target(enemy):
			var damage = calculate_class_damage()
			enemy.take_damage(damage, self)
			break  # Só atacar um por vez

func perform_special_attack():
	var animation_controller = get_node_or_null("AnimationController")
	
	match player_class:
		PlayerClass.WARRIOR:
			if animation_controller:
				animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.ATTACK)
			use_skill("Power Strike")
		PlayerClass.MAGE:
			if animation_controller:
				animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.CAST_SPELL)
			use_skill("Fireball")
		PlayerClass.ROGUE:
			if animation_controller:
				animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.ATTACK)
			use_skill("Sneak Attack")
		PlayerClass.ARCHER:
			if animation_controller:
				animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.ATTACK)
			use_skill("Aimed Shot")

func cast_active_spell():
	var animation_controller = get_node_or_null("AnimationController")
	if animation_controller:
		animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.CAST_SPELL)
	
	# Implementar lógica de conjuração
	match player_class:
		PlayerClass.MAGE:
			use_skill("Fireball")
		_:
			show_floating_text("Não pode conjurar!", Color.RED)

func interact_with_world():
	var animation_controller = get_node_or_null("AnimationController")
	if animation_controller:
		animation_controller.play_action_animation(AnimatedCharacterSystem.AnimationState.INTERACT)
	
	# Buscar objetos interagíveis próximos
	var interactables = find_interactables_in_range(60.0)
	if interactables.size() > 0:
		var closest = interactables[0]
		if closest.has_method("interact"):
			closest.interact(self)

func calculate_class_damage() -> int:
	var damage = base_damage
	
	match player_class:
		PlayerClass.WARRIOR:
			damage += strength / 2
		PlayerClass.MAGE:
			damage += intelligence / 3
		PlayerClass.ROGUE:
			damage += dexterity / 2
		PlayerClass.ARCHER:
			damage += dexterity / 2 + strength / 4
	
	# Bônus por equipamentos
	var weapon = equipment_slots.get("weapon")
	if weapon:
		damage += weapon.get("damage", 0)
	
	return damage

func is_facing_target(target: Node2D) -> bool:
	var to_target = (target.global_position - global_position).normalized()
	var dot_product = facing_direction.dot(to_target)
	return dot_product > 0.7  # Dentro de ~45 graus

# ===== SISTEMA DE HABILIDADES =====
func use_skill(skill_name: String):
	if skill_name not in learned_skills:
		show_floating_text("Habilidade não aprendida!", Color.ORANGE)
		return
	
	if skill_name in skill_cooldowns and skill_cooldowns[skill_name] > Time.get_ticks_msec():
		show_floating_text("Em recarga!", Color.YELLOW)
		return
	
	execute_skill(skill_name)

func execute_skill(skill_name: String):
	var success = false
	
	match skill_name:
		# Habilidades do Guerreiro
		"Power Strike":
			success = execute_power_strike()
		"Shield Bash":
			success = execute_shield_bash()
		"Charge":
			success = execute_charge()
		"Battle Cry":
			success = execute_battle_cry()
		
		# Habilidades do Mago
		"Fireball":
			success = execute_fireball()
		"Ice Shard":
			success = execute_ice_shard()
		"Lightning Bolt":
			success = execute_lightning_bolt()
		"Heal":
			success = execute_heal_spell()
		"Teleport":
			success = execute_teleport()
		
		# Habilidades do Ladino
		"Sneak Attack":
			success = execute_sneak_attack()
		"Stealth":
			success = execute_stealth()
		"Shadow Step":
			success = execute_shadow_step()
		"Backstab":
			success = execute_backstab()
		
		# Habilidades do Arqueiro
		"Aimed Shot":
			success = execute_aimed_shot()
		"Multi Shot":
			success = execute_multi_shot()
		"Piercing Arrow":
			success = execute_piercing_arrow()
		"Rain of Arrows":
			success = execute_rain_of_arrows()
	
	if success:
		apply_skill_cooldown(skill_name)

# ===== IMPLEMENTAÇÃO DAS HABILIDADES =====

# Habilidades do Guerreiro
func execute_power_strike() -> bool:
	if not consume_stamina(25):
		return false
	
	current_animation_state = "attack"
	var enemies = find_enemies_in_range(attack_range + 10)
	
	for enemy in enemies:
		if is_facing_target(enemy):
			var damage = calculate_class_damage() * 2
			enemy.take_damage(damage, self)
			show_floating_text("PODER!", Color.RED)
			break
	
	return true

func execute_shield_bash() -> bool:
	if not consume_stamina(20):
		return false
	
	var enemies = find_enemies_in_range(30)
	for enemy in enemies:
		if is_facing_target(enemy):
			enemy.add_status_effect("stunned", 2.0)
			enemy.take_damage(base_damage / 2, self)
			show_floating_text("ATORDOADO!", Color.ORANGE)
			break
	
	return true

func execute_charge() -> bool:
	if not consume_stamina(30):
		return false
	
	# Mover rapidamente na direção que está olhando
	velocity = facing_direction * base_speed * 3
	add_status_effect("charging", 1.0)
	show_floating_text("CARGA!", Color.YELLOW)
	
	return true

func execute_battle_cry() -> bool:
	if not consume_stamina(15):
		return false
	
	# Buff temporário
	add_status_effect("battle_fury", 10.0)
	show_floating_text("GRITO DE GUERRA!", Color.RED)
	
	# Assustar inimigos próximos
	var enemies = find_enemies_in_range(100)
	for enemy in enemies:
		if enemy.character_level < character_level:
			enemy.add_status_effect("feared", 3.0)
	
	return true

# Habilidades do Mago
func execute_fireball() -> bool:
	if not consume_mana(15):
		return false
	
	current_animation_state = "cast_spell"
	create_projectile("fireball", facing_direction, 25 + intelligence)
	show_floating_text("BOLA DE FOGO!", Color.RED)
	
	return true

func execute_ice_shard() -> bool:
	if not consume_mana(12):
		return false
	
	current_animation_state = "cast_spell"
	create_projectile("ice_shard", facing_direction, 20 + intelligence)
	
	return true

func execute_lightning_bolt() -> bool:
	if not consume_mana(20):
		return false
	
	var target = find_nearest_enemy()
	if target and global_position.distance_to(target.global_position) <= 200:
		target.take_damage(30 + intelligence * 2, self)
		create_lightning_effect(global_position, target.global_position)
		show_floating_text("RAIO!", Color.CYAN)
		return true
	
	return false

func execute_heal_spell() -> bool:
	if not consume_mana(10):
		return false
	
	current_animation_state = "cast_spell"
	heal(20 + wisdom * 2)
	show_floating_text("CURA!", Color.GREEN)
	
	return true

func execute_teleport() -> bool:
	if not consume_mana(25):
		return false
	
	# Teleportar na direção do mouse ou facing direction
	var teleport_distance = 100
	var new_position = global_position + facing_direction * teleport_distance
	
	# Verificar se a posição é válida
	if is_position_valid(new_position):
		global_position = new_position
		show_floating_text("TELEPORTE!", Color.MAGENTA)
		return true
	
	return false

# Habilidades do Ladino
func execute_sneak_attack() -> bool:
	if not consume_stamina(20):
		return false
	
	var target = find_nearest_enemy()
	if target and global_position.distance_to(target.global_position) <= 40:
		var damage = calculate_class_damage()
		if "stealth" in status_effects:
			damage *= 3  # Triplo dano se invisível
		
		target.take_damage(damage, self)
		show_floating_text("ATAQUE FURTIVO!", Color.PURPLE)
		return true
	
	return false

func execute_stealth() -> bool:
	if not consume_stamina(30):
		return false
	
	add_status_effect("stealth", 8.0)
	show_floating_text("INVISÍVEL!", Color.GRAY)
	
	return true

func execute_shadow_step() -> bool:
	if not consume_stamina(25):
		return false
	
	var target = find_nearest_enemy()
	if target:
		global_position = target.global_position + Vector2(randf_range(-30, 30), randf_range(-30, 30))
		show_floating_text("PASSO SOMBRIO!", Color.BLACK)
		return true
	
	return false

func execute_backstab() -> bool:
	if not consume_stamina(35):
		return false
	
	var target = find_nearest_enemy()
	if target and is_behind_target(target):
		var damage = calculate_class_damage() * 4  # Quadruplo dano pelas costas
		target.take_damage(damage, self)
		show_floating_text("PUNHALADA!", Color.DARK_RED)
		return true
	
	return false

# Habilidades do Arqueiro
func execute_aimed_shot() -> bool:
	if not consume_stamina(15):
		return false
	
	current_animation_state = "attack"
	var damage = calculate_class_damage() * 1.5
	create_projectile("arrow", facing_direction, damage)
	show_floating_text("TIRO CERTEIRO!", Color.BROWN)
	
	return true

func execute_multi_shot() -> bool:
	if not consume_stamina(25):
		return false
	
	current_animation_state = "attack"
	
	# Disparar 3 flechas em leque
	var base_direction = facing_direction
	var angles = [-15, 0, 15]
	
	for angle in angles:
		var direction = base_direction.rotated(deg_to_rad(angle))
		create_projectile("arrow", direction, calculate_class_damage())
	
	show_floating_text("TIRO MÚLTIPLO!", Color.BROWN)
	return true

func execute_piercing_arrow() -> bool:
	if not consume_stamina(30):
		return false
	
	current_animation_state = "attack"
	create_projectile("piercing_arrow", facing_direction, calculate_class_damage(), true)
	show_floating_text("FLECHA PERFURANTE!", Color.GRAY)
	
	return true

func execute_rain_of_arrows() -> bool:
	if not consume_stamina(40):
		return false
	
	current_animation_state = "cast_spell"
	
	# Criar área de chuva de flechas
	var target_area = global_position + facing_direction * 100
	create_area_effect("arrow_rain", target_area, 80, 5.0)
	show_floating_text("CHUVA DE FLECHAS!", Color.BROWN)
	
	return true

# ===== SISTEMA DE PROGRESSÃO =====
func gain_experience(amount: int):
	experience += amount
	experience_gained.emit(amount)
	show_floating_text("+" + str(amount) + " XP", Color.CYAN)
	
	# Verificar level up
	while experience >= experience_to_next:
		level_up_character()

func level_up_character():
	experience -= experience_to_next
	character_level += 1
	class_level += 1
	experience_to_next = int(experience_to_next * 1.3)
	
	# Ganhar pontos
	attribute_points += 3
	skill_points += 2
	
	# Aumentar stats
	max_health += 15 + constitution
	max_mana += 8 + wisdom
	max_stamina += 10 + constitution
	
	# Curar no level up
	current_health = max_health
	current_mana = max_mana
	current_stamina = max_stamina
	
	# Verificar novas habilidades
	check_new_skills()
	
	level_up.emit(character_level)
	show_floating_text("LEVEL UP!", Color.GOLD)

func check_new_skills():
	var new_skills = get_skills_for_level(class_level)
	for skill in new_skills:
		learn_skill(skill)

func learn_skill(skill_name: String):
	if skill_name not in learned_skills:
		learned_skills.append(skill_name)
		skill_learned.emit(skill_name)
		show_floating_text("Nova Habilidade: " + skill_name, Color.MAGENTA)

func get_skills_for_level(level: int) -> Array[String]:
	var skills: Array[String] = []
	
	match player_class:
		PlayerClass.WARRIOR:
			match level:
				3: skills = ["Charge", "Battle Cry"]
				5: skills = ["Whirlwind"]
				7: skills = ["Iron Skin"]
				10: skills = ["Berserker Rage", "Guardian Stance"]
		
		PlayerClass.MAGE:
			match level:
				3: skills = ["Ice Shard", "Lightning Bolt"]
				5: skills = ["Teleport", "Magic Shield"]
				7: skills = ["Greater Heal"]
				10: skills = ["Meteor", "Time Stop"]
		
		PlayerClass.ROGUE:
			match level:
				3: skills = ["Poison Blade", "Shadow Step"]
				5: skills = ["Backstab", "Lockpicking"]
				7: skills = ["Invisibility"]
				10: skills = ["Assassinate"]
		
		PlayerClass.ARCHER:
			match level:
				3: skills = ["Piercing Arrow", "Eagle Eye"]
				5: skills = ["Rain of Arrows"]
				7: skills = ["Explosive Arrow"]
				10: skills = ["Phoenix Shot", "Time Dilation"]
	
	return skills

# ===== UTILIDADES =====
func find_enemies_in_range(range: float) -> Array:
	var enemies = []
	var all_enemies = get_tree().get_nodes_in_group("enemies")
	
	for enemy in all_enemies:
		if global_position.distance_to(enemy.global_position) <= range:
			enemies.append(enemy)
	
	return enemies

func is_behind_target(target: Node2D) -> bool:
	var to_player = (global_position - target.global_position).normalized()
	var target_facing = target.facing_direction if target.has_method("get_facing_direction") else Vector2.DOWN
	var dot_product = target_facing.dot(to_player)
	return dot_product > 0.7  # Atrás do alvo

func is_position_valid(pos: Vector2) -> bool:
	# Verificar colisões e limites do mapa
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsRayQueryParameters2D.create(global_position, pos)
	var result = space_state.intersect_ray(query)
	return result.is_empty()

func create_projectile(type: String, direction: Vector2, damage: int, piercing: bool = false):
	# Sistema de projéteis será implementado separadamente
	print("🏹 Criando projétil: %s (dano: %d)" % [type, damage])

func create_lightning_effect(from: Vector2, to: Vector2):
	# Sistema de efeitos será implementado separadamente
	print("⚡ Criando efeito de raio de %v para %v" % [from, to])

func create_area_effect(type: String, position: Vector2, radius: float, duration: float):
	# Sistema de efeitos de área será implementado separadamente
	print("💥 Criando efeito de área: %s em %v" % [type, position])

func apply_skill_cooldown(skill_name: String):
	var cooldown_time = get_skill_cooldown(skill_name)
	skill_cooldowns[skill_name] = Time.get_ticks_msec() + (cooldown_time * 1000)

func get_skill_cooldown(skill_name: String) -> float:
	# Cooldowns base das habilidades
	var cooldowns = {
		"Power Strike": 3.0,
		"Shield Bash": 5.0,
		"Charge": 8.0,
		"Battle Cry": 15.0,
		"Fireball": 2.0,
		"Ice Shard": 1.5,
		"Lightning Bolt": 4.0,
		"Heal": 3.0,
		"Teleport": 10.0,
		"Sneak Attack": 2.0,
		"Stealth": 20.0,
		"Shadow Step": 8.0,
		"Backstab": 6.0,
		"Aimed Shot": 1.0,
		"Multi Shot": 4.0,
		"Piercing Arrow": 3.0,
		"Rain of Arrows": 15.0
	}
	
	return cooldowns.get(skill_name, 1.0)

func use_skill_slot(slot: int):
	if slot < active_skills.size():
		use_skill(active_skills[slot])

func use_quick_item():
	# Sistema de itens rápidos
	print("🧪 Usando item rápido")

# Override da classe base
func get_character_type_enum():
	match player_class:
		PlayerClass.WARRIOR:
			return 0  # PLAYER_WARRIOR
		PlayerClass.MAGE:
			return 1  # PLAYER_MAGE
		PlayerClass.ROGUE:
			return 2  # PLAYER_ROGUE
		PlayerClass.ARCHER:
			return 3  # PLAYER_ARCHER
		_:
			return 0

func handle_death():
	print("💀 Game Over! O herói foi derrotado...")
	# Implementar sistema de morte/revive

func get_character_info() -> Dictionary:
	var base_info = super.get_character_info()
	base_info.merge({
		"class": PlayerClass.keys()[player_class],
		"class_level": class_level,
		"experience": experience,
		"experience_to_next": experience_to_next,
		"strength": strength,
		"intelligence": intelligence,
		"dexterity": dexterity,
		"constitution": constitution,
		"wisdom": wisdom,
		"charisma": charisma,
		"learned_skills": learned_skills,
		"equipment": equipment_slots,
		"gold": gold
	})
	return base_info
