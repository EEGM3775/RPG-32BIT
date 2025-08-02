extends Component
class_name CombatComponent

# ===== COMPONENTE DE COMBATE =====
# Gerencia ataque, defesa e sistemas de combate

signal attack_performed(target: Entity, damage: int)
signal damage_blocked(blocked_amount: int)
signal critical_hit(target: Entity, damage: int)
signal combat_state_changed(state: Constants.CombatState)

@export var base_attack_damage: int = 10
@export var attack_speed: float = 1.0  # Ataques por segundo
@export var attack_range: float = 50.0
@export var defense_value: int = 0
@export var critical_chance: float = 0.05  # 5%
@export var critical_multiplier: float = 2.0
@export var can_attack: bool = true
@export var can_be_attacked: bool = true

var combat_state: Constants.CombatState = Constants.CombatState.PASSIVE
var last_attack_time: float = 0.0
var current_target: Entity = null
var damage_modifiers: Dictionary = {}
var defense_modifiers: Dictionary = {}

# Detectores de área para combate
var attack_area: Area2D
var detection_area: Area2D
var nearby_enemies: Array[Entity] = []

func _init():
	component_type = "CombatComponent"

func on_entity_ready():
	super.on_entity_ready()
	setup_combat_areas()
	connect_combat_signals()

func setup_combat_areas():
	# Área de ataque
	attack_area = Area2D.new()
	attack_area.name = "AttackArea"
	entity.add_child(attack_area)
	
	var attack_collision = CollisionShape2D.new()
	var attack_shape = CircleShape2D.new()
	attack_shape.radius = attack_range
	attack_collision.shape = attack_shape
	attack_area.add_child(attack_collision)
	
	# Área de detecção (maior que ataque)
	detection_area = Area2D.new()
	detection_area.name = "DetectionArea"
	entity.add_child(detection_area)
	
	var detection_collision = CollisionShape2D.new()
	var detection_shape = CircleShape2D.new()
	detection_shape.radius = attack_range * 2.0
	detection_collision.shape = detection_shape
	detection_area.add_child(detection_collision)

func connect_combat_signals():
	if detection_area:
		detection_area.body_entered.connect(_on_enemy_detected)
		detection_area.body_exited.connect(_on_enemy_lost)

func _on_enemy_detected(body):
	if body is Entity and body != entity and is_enemy(body):
		nearby_enemies.append(body)
		
		if combat_state == Constants.CombatState.PASSIVE:
			set_combat_state(Constants.CombatState.ALERT)

func _on_enemy_lost(body):
	if body in nearby_enemies:
		nearby_enemies.erase(body)
		
		if nearby_enemies.is_empty() and combat_state != Constants.CombatState.PASSIVE:
			set_combat_state(Constants.CombatState.PASSIVE)

func is_enemy(target_entity: Entity) -> bool:
	# Verificar grupos de entidade para determinar inimizade
	if entity.is_in_group(Constants.GROUP_PLAYERS) and target_entity.is_in_group(Constants.GROUP_ENEMIES):
		return true
	if entity.is_in_group(Constants.GROUP_ENEMIES) and target_entity.is_in_group(Constants.GROUP_PLAYERS):
		return true
	return false

func attack(target: Entity = null) -> bool:
	if not can_attack or not enabled:
		return false
	
	# Verificar cooldown
	var current_time = Time.get_unix_time_from_system()
	var attack_cooldown = 1.0 / attack_speed
	
	if current_time - last_attack_time < attack_cooldown:
		return false
	
	# Determinar alvo
	var attack_target = target if target else find_nearest_enemy()
	if not attack_target:
		return false
	
	# Verificar alcance
	if not is_in_attack_range(attack_target):
		return false
	
	# Realizar ataque
	perform_attack(attack_target)
	last_attack_time = current_time
	
	return true

func perform_attack(target: Entity):
	var damage = calculate_damage()
	var is_critical = randf() <= critical_chance
	
	if is_critical:
		damage = int(damage * critical_multiplier)
		critical_hit.emit(target, damage)
		EventBus.critical_hit.emit(entity, target, damage)
	
	# Aplicar dano ao alvo
	target.take_damage(damage, entity, "physical")
	
	attack_performed.emit(target, damage)
	EventBus.attack_performed.emit(entity, target, damage)
	
	# Mudar estado para combate
	set_combat_state(Constants.CombatState.COMBAT)

func calculate_damage() -> int:
	var final_damage = base_attack_damage
	
	# Aplicar modificadores de dano
	for modifier_name in damage_modifiers.keys():
		var modifier = damage_modifiers[modifier_name]
		match modifier.type:
			"additive":
				final_damage += modifier.value
			"multiplicative":
				final_damage = int(final_damage * modifier.value)
	
	return max(1, final_damage)

func modify_incoming_damage(damage: int, _damage_type: String) -> int:
	if not can_be_attacked or not enabled:
		return 0
	
	var final_damage = damage
	var blocked_damage = 0
	
	# Aplicar defesa base
	var total_defense = calculate_defense()
	blocked_damage = min(damage, total_defense)
	final_damage = max(1, damage - blocked_damage)
	
	if blocked_damage > 0:
		damage_blocked.emit(blocked_damage)
	
	# Entrar em combate se receber dano
	if final_damage > 0:
		set_combat_state(Constants.CombatState.COMBAT)
	
	return final_damage

func calculate_defense() -> int:
	var final_defense = defense_value
	
	# Aplicar modificadores de defesa
	for modifier_name in defense_modifiers.keys():
		var modifier = defense_modifiers[modifier_name]
		match modifier.type:
			"additive":
				final_defense += modifier.value
			"multiplicative":
				final_defense = int(final_defense * modifier.value)
	
	return max(0, final_defense)

func find_nearest_enemy() -> Entity:
	if nearby_enemies.is_empty():
		return null
	
	var nearest_enemy: Entity = null
	var nearest_distance: float = INF
	
	for enemy in nearby_enemies:
		if not is_instance_valid(enemy) or enemy.is_dead():
			continue
		
		var distance = entity.global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_enemy = enemy
	
	return nearest_enemy

func is_in_attack_range(target: Entity) -> bool:
	if not target or not entity:
		return false
	
	var distance = entity.global_position.distance_to(target.global_position)
	return distance <= attack_range

func set_target(target: Entity):
	current_target = target
	if target:
		set_combat_state(Constants.CombatState.COMBAT)

func clear_target():
	current_target = null
	if nearby_enemies.is_empty():
		set_combat_state(Constants.CombatState.PASSIVE)

func set_combat_state(new_state: Constants.CombatState):
	if combat_state != new_state:
		combat_state = new_state
		combat_state_changed.emit(combat_state)
		EventBus.entity_combat_state_changed.emit(entity, combat_state)

# Modificadores temporários
func add_damage_modifier(modifier_name: String, value: int, modifier_type: String = "additive", duration: float = -1):
	var modifier = {
		"value": value,
		"type": modifier_type,
		"duration": duration,
		"start_time": Time.get_unix_time_from_system()
	}
	
	damage_modifiers[modifier_name] = modifier
	
	if duration > 0:
		await get_tree().create_timer(duration).timeout
		remove_damage_modifier(modifier_name)

func remove_damage_modifier(modifier_name: String):
	if damage_modifiers.has(modifier_name):
		damage_modifiers.erase(modifier_name)

func add_defense_modifier(modifier_name: String, value: int, modifier_type: String = "additive", duration: float = -1):
	var modifier = {
		"value": value,
		"type": modifier_type,
		"duration": duration,
		"start_time": Time.get_unix_time_from_system()
	}
	
	defense_modifiers[modifier_name] = modifier
	
	if duration > 0:
		await get_tree().create_timer(duration).timeout
		remove_defense_modifier(modifier_name)

func remove_defense_modifier(modifier_name: String):
	if defense_modifiers.has(modifier_name):
		defense_modifiers.erase(modifier_name)

# Getters para informações de combate
func is_in_combat() -> bool:
	return combat_state == Constants.CombatState.COMBAT

func get_attack_cooldown_remaining() -> float:
	var current_time = Time.get_unix_time_from_system()
	var attack_cooldown = 1.0 / attack_speed
	var time_since_attack = current_time - last_attack_time
	
	return max(0.0, attack_cooldown - time_since_attack)

func can_attack_now() -> bool:
	return get_attack_cooldown_remaining() <= 0.0

# Override de métodos base
func on_entity_died():
	super.on_entity_died()
	set_combat_state(Constants.CombatState.PASSIVE)
	clear_target()
	set_can_attack(false)
	set_can_be_attacked(false)

func set_enabled(value: bool):
	super.set_enabled(value)
	if not enabled:
		set_combat_state(Constants.CombatState.PASSIVE)

func get_save_data() -> Dictionary:
	var data = super.get_save_data()
	
	data.merge({
		"base_attack_damage": base_attack_damage,
		"attack_speed": attack_speed,
		"attack_range": attack_range,
		"defense_value": defense_value,
		"critical_chance": critical_chance,
		"critical_multiplier": critical_multiplier,
		"can_attack": can_attack,
		"can_be_attacked": can_be_attacked,
		"combat_state": combat_state
	})
	
	return data

func load_save_data(data: Dictionary):
	super.load_save_data(data)
	
	if data.has("base_attack_damage"):
		base_attack_damage = data["base_attack_damage"]
	
	if data.has("attack_speed"):
		attack_speed = data["attack_speed"]
	
	if data.has("attack_range"):
		attack_range = data["attack_range"]
	
	if data.has("defense_value"):
		defense_value = data["defense_value"]
	
	if data.has("critical_chance"):
		critical_chance = data["critical_chance"]
	
	if data.has("critical_multiplier"):
		critical_multiplier = data["critical_multiplier"]
	
	if data.has("can_attack"):
		can_attack = data["can_attack"]
	
	if data.has("can_be_attacked"):
		can_be_attacked = data["can_be_attacked"]
	
	if data.has("combat_state"):
		combat_state = data["combat_state"]

func set_can_attack(value: bool):
	can_attack = value

func set_can_be_attacked(value: bool):
	can_be_attacked = value
