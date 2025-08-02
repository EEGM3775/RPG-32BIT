extends Component
class_name MovementComponent

# ===== COMPONENTE DE MOVIMENTO =====
# Gerencia movimento, velocidade e física

signal direction_changed(new_direction: Vector2)
signal speed_changed(new_speed: float)
signal movement_state_changed(state: Constants.MovementState)

@export var base_speed: float = 200.0
@export var acceleration: float = 1000.0
@export var friction: float = 800.0
@export var can_move: bool = true
@export var affected_by_physics: bool = true

var current_speed: float = 0.0
var movement_direction: Vector2 = Vector2.ZERO
var target_velocity: Vector2 = Vector2.ZERO
var current_velocity: Vector2 = Vector2.ZERO
var movement_state: Constants.MovementState = Constants.MovementState.IDLE

var movement_modifiers: Dictionary = {}
var speed_multiplier: float = 1.0

func _init():
	component_type = "MovementComponent"

func on_entity_ready():
	super.on_entity_ready()
	
	# Conectar ao loop de física se a entidade for CharacterBody2D
	if entity is CharacterBody2D:
		# Conectar processo de física
		set_physics_process(true)

func _physics_process(delta):
	if not enabled or not can_move or not entity:
		return
	
	handle_movement(delta)

func handle_movement(delta: float):
	# Calcular velocidade alvo
	if movement_direction.length() > 0:
		target_velocity = movement_direction.normalized() * get_effective_speed()
		set_movement_state(Constants.MovementState.MOVING)
	else:
		target_velocity = Vector2.ZERO
		set_movement_state(Constants.MovementState.IDLE)
	
	# Aplicar aceleração/desaceleração
	if target_velocity.length() > 0:
		current_velocity = current_velocity.move_toward(target_velocity, acceleration * delta)
	else:
		current_velocity = current_velocity.move_toward(Vector2.ZERO, friction * delta)
	
	# Aplicar movimento à entidade
	if entity is CharacterBody2D:
		entity.velocity = current_velocity
		if affected_by_physics:
			entity.move_and_slide()
		else:
			entity.global_position += current_velocity * delta
	else:
		entity.global_position += current_velocity * delta
	
	# Atualizar velocidade atual
	var new_speed = current_velocity.length()
	if abs(new_speed - current_speed) > 1.0:
		current_speed = new_speed
		speed_changed.emit(current_speed)

func move_in_direction(direction: Vector2):
	if not enabled or not can_move:
		return
	
	var new_direction = direction.normalized() if direction.length() > 0.1 else Vector2.ZERO
	
	if new_direction != movement_direction:
		movement_direction = new_direction
		direction_changed.emit(movement_direction)
		
		# Emitir evento global
		EventBus.entity_direction_changed.emit(entity, movement_direction)

func move_to_position(target_position: Vector2, stop_distance: float = 5.0):
	if not entity:
		return
	
	var direction_to_target = target_position - entity.global_position
	
	if direction_to_target.length() <= stop_distance:
		stop_movement()
		return
	
	move_in_direction(direction_to_target.normalized())

func stop_movement():
	move_in_direction(Vector2.ZERO)

func set_base_speed(new_speed: float):
	base_speed = max(0, new_speed)

func get_effective_speed() -> float:
	var final_speed = base_speed * speed_multiplier
	
	# Aplicar modificadores temporários
	for modifier_name in movement_modifiers.keys():
		var modifier = movement_modifiers[modifier_name]
		final_speed *= modifier.multiplier
	
	return final_speed

func add_speed_modifier(modifier_name: String, multiplier: float, duration: float = -1):
	var modifier = {
		"multiplier": multiplier,
		"duration": duration,
		"start_time": Time.get_unix_time_from_system()
	}
	
	movement_modifiers[modifier_name] = modifier
	
	# Se tem duração, remover após o tempo
	if duration > 0:
		await get_tree().create_timer(duration).timeout
		remove_speed_modifier(modifier_name)

func remove_speed_modifier(modifier_name: String):
	if movement_modifiers.has(modifier_name):
		movement_modifiers.erase(modifier_name)

func clear_speed_modifiers():
	movement_modifiers.clear()

func set_can_move(value: bool):
	can_move = value
	if not can_move:
		stop_movement()

func set_movement_state(new_state: Constants.MovementState):
	if movement_state != new_state:
		movement_state = new_state
		movement_state_changed.emit(movement_state)

func is_moving() -> bool:
	return movement_state == Constants.MovementState.MOVING

func get_movement_direction() -> Vector2:
	return movement_direction

func get_current_velocity() -> Vector2:
	return current_velocity

func get_current_speed() -> float:
	return current_speed

# Métodos para interação com outros componentes
func apply_knockback(force: Vector2, duration: float = 0.5):
	if not enabled:
		return
	
	# Desabilitar movimento temporariamente
	var old_can_move = can_move
	set_can_move(false)
	
	# Aplicar força de knockback
	current_velocity = force
	
	# Restaurar movimento após duração
	await get_tree().create_timer(duration).timeout
	set_can_move(old_can_move)

func teleport_to(position: Vector2):
	if entity:
		entity.global_position = position
		current_velocity = Vector2.ZERO
		stop_movement()

# Override de métodos base
func on_entity_died():
	super.on_entity_died()
	stop_movement()
	set_can_move(false)

func get_save_data() -> Dictionary:
	var data = super.get_save_data()
	
	data.merge({
		"base_speed": base_speed,
		"current_speed": current_speed,
		"can_move": can_move,
		"movement_direction": {
			"x": movement_direction.x,
			"y": movement_direction.y
		},
		"current_velocity": {
			"x": current_velocity.x,
			"y": current_velocity.y
		},
		"movement_state": movement_state
	})
	
	return data

func load_save_data(data: Dictionary):
	super.load_save_data(data)
	
	if data.has("base_speed"):
		base_speed = data["base_speed"]
	
	if data.has("current_speed"):
		current_speed = data["current_speed"]
	
	if data.has("can_move"):
		can_move = data["can_move"]
	
	if data.has("movement_direction"):
		var dir_data = data["movement_direction"]
		movement_direction = Vector2(dir_data.x, dir_data.y)
	
	if data.has("current_velocity"):
		var vel_data = data["current_velocity"]
		current_velocity = Vector2(vel_data.x, vel_data.y)
	
	if data.has("movement_state"):
		movement_state = data["movement_state"]
