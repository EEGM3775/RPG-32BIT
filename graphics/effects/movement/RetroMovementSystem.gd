# ===== SISTEMA DE MOVIMENTO RETRO 16/32 BITS =====
# Movimentos característicos dos jogos clássicos dos anos 90/2000
# Grid-based, 8-direções, física simples, efeitos de momentum

extends Node
class_name RetroMovementSystem

# ===== CONSTANTES E CONFIGURAÇÕES =====
const GRID_SIZE: int = 16  # Movimento baseado em grid de 16x16 pixels
const MOVEMENT_SMOOTHING: float = 0.15  # Suavização do movimento
const DIRECTION_BUFFER_TIME: float = 0.1  # Buffer para mudança de direção

# Velocidades base (pixels por segundo)
const BASE_WALK_SPEED: float = 120.0
const BASE_RUN_SPEED: float = 200.0
const BASE_SNEAK_SPEED: float = 60.0

# Direções de movimento (8 direções estilo clássico)
enum Direction {
	NONE = -1,
	SOUTH = 0,      # Para baixo
	SOUTH_WEST = 1, # Diagonal inferior esquerda
	WEST = 2,       # Esquerda
	NORTH_WEST = 3, # Diagonal superior esquerda
	NORTH = 4,      # Para cima
	NORTH_EAST = 5, # Diagonal superior direita
	EAST = 6,       # Direita
	SOUTH_EAST = 7  # Diagonal inferior direita
}

# Tipos de movimento
enum MovementType {
	GRID_LOCKED,     # Movimento travado no grid
	SMOOTH_GRID,     # Movimento suave mas alinhado ao grid
	FREE_8_DIR,      # Movimento livre em 8 direções
	TANK_CONTROLS,   # Controles tipo tanque (rotação + movimento)
	MOMENTUM_BASED   # Movimento com momentum/inércia
}

# Estados de movimento
enum MovementState {
	IDLE,
	WALKING,
	RUNNING,
	SNEAKING,
	SLIDING,
	JUMPING,
	FALLING,
	CLIMBING,
	SWIMMING
}

# Classe para controle de movimento
class RetroMovementController:
	var target_node: CharacterBody2D
	var movement_type: MovementType
	var movement_state: MovementState = MovementState.IDLE
	var current_direction: Direction = Direction.NONE
	var target_direction: Direction = Direction.NONE
	
	# Velocidades
	var walk_speed: float = BASE_WALK_SPEED
	var run_speed: float = BASE_RUN_SPEED
	var sneak_speed: float = BASE_SNEAK_SPEED
	var current_speed: float = 0.0
	
	# Grid movement
	var grid_position: Vector2 = Vector2.ZERO
	var target_grid_position: Vector2 = Vector2.ZERO
	var is_moving_to_grid: bool = false
	var grid_move_progress: float = 0.0
	var grid_move_duration: float = 0.3
	
	# Physics
	var velocity: Vector2 = Vector2.ZERO
	var acceleration: float = 800.0
	var friction: float = 600.0
	var momentum: Vector2 = Vector2.ZERO
	var momentum_decay: float = 0.95
	
	# Settings
	var enable_diagonal_movement: bool = true
	var enable_momentum: bool = true
	var snap_to_grid: bool = false
	var movement_smoothing: float = MOVEMENT_SMOOTHING
	
	# Input buffer
	var input_buffer: Array[Direction] = []
	var direction_change_timer: float = 0.0
	
	# Collision
	var can_move: bool = true
	var collision_layers: Array[String] = ["walls", "obstacles"]
	
	func _init(node: CharacterBody2D, type: MovementType = MovementType.SMOOTH_GRID):
		target_node = node
		movement_type = type
		
		if node:
			grid_position = world_to_grid(node.global_position)
			target_grid_position = grid_position
	
	# Converter posição do mundo para grid
	func world_to_grid(world_pos: Vector2) -> Vector2:
		return Vector2(
			round(world_pos.x / GRID_SIZE),
			round(world_pos.y / GRID_SIZE)
		)
	
	# Converter posição do grid para mundo
	func grid_to_world(grid_pos: Vector2) -> Vector2:
		return grid_pos * GRID_SIZE
	
	# Atualizar movimento
	func update(delta: float):
		if not target_node:
			return
		
		direction_change_timer -= delta
		
		match movement_type:
			MovementType.GRID_LOCKED:
				_update_grid_locked_movement(delta)
			MovementType.SMOOTH_GRID:
				_update_smooth_grid_movement(delta)
			MovementType.FREE_8_DIR:
				_update_free_8dir_movement(delta)
			MovementType.TANK_CONTROLS:
				_update_tank_movement(delta)
			MovementType.MOMENTUM_BASED:
				_update_momentum_movement(delta)
		
		_apply_movement(delta)
	
	# Movimento travado no grid
	func _update_grid_locked_movement(delta: float):
		if is_moving_to_grid:
			grid_move_progress += delta / grid_move_duration
			
			if grid_move_progress >= 1.0:
				grid_move_progress = 1.0
				is_moving_to_grid = false
				grid_position = target_grid_position
				target_node.global_position = grid_to_world(grid_position)
				movement_state = MovementState.IDLE
			else:
				var start_pos = grid_to_world(grid_position)
				var end_pos = grid_to_world(target_grid_position)
				target_node.global_position = start_pos.lerp(end_pos, grid_move_progress)
		
		elif target_direction != Direction.NONE and can_move:
			var new_grid_pos = grid_position + _direction_to_vector(target_direction)
			
			if _can_move_to_grid(new_grid_pos):
				target_grid_position = new_grid_pos
				is_moving_to_grid = true
				grid_move_progress = 0.0
				movement_state = MovementState.WALKING
				current_direction = target_direction
	
	# Movimento suave mas alinhado ao grid
	func _update_smooth_grid_movement(delta: float):
		if target_direction != Direction.NONE:
			var dir_vector = _direction_to_vector(target_direction)
			var move_speed = _get_current_speed()
			
			velocity = dir_vector * move_speed
			current_direction = target_direction
			movement_state = MovementState.WALKING
		else:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			if velocity.length() < 10.0:
				velocity = Vector2.ZERO
				movement_state = MovementState.IDLE
		
		# Aplicar suavização
		if snap_to_grid:
			var current_pos = target_node.global_position
			var snapped_pos = Vector2(
				round(current_pos.x / GRID_SIZE) * GRID_SIZE,
				round(current_pos.y / GRID_SIZE) * GRID_SIZE
			)
			target_node.global_position = current_pos.lerp(snapped_pos, movement_smoothing)
	
	# Movimento livre em 8 direções
	func _update_free_8dir_movement(delta: float):
		if target_direction != Direction.NONE:
			var dir_vector = _direction_to_vector(target_direction)
			var move_speed = _get_current_speed()
			
			# Aplicar aceleração
			var target_velocity = dir_vector * move_speed
			velocity = velocity.move_toward(target_velocity, acceleration * delta)
			
			current_direction = target_direction
			movement_state = MovementState.WALKING
		else:
			# Aplicar atrito
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			if velocity.length() < 10.0:
				velocity = Vector2.ZERO
				movement_state = MovementState.IDLE
	
	# Movimento tipo tanque
	func _update_tank_movement(delta: float):
		# No movimento tanque, NORTH/SOUTH = frente/trás, WEST/EAST = rotação
		var move_input = 0.0
		var rotate_input = 0.0
		
		match target_direction:
			Direction.NORTH:
				move_input = 1.0
			Direction.SOUTH:
				move_input = -1.0
			Direction.WEST:
				rotate_input = -1.0
			Direction.EAST:
				rotate_input = 1.0
		
		# Rotação
		if rotate_input != 0.0:
			target_node.rotation += rotate_input * 2.0 * delta
		
		# Movimento para frente/trás
		if move_input != 0.0:
			var forward_vector = Vector2(cos(target_node.rotation - PI/2), sin(target_node.rotation - PI/2))
			velocity = forward_vector * move_input * _get_current_speed()
			movement_state = MovementState.WALKING
		else:
			velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
			if velocity.length() < 10.0:
				velocity = Vector2.ZERO
				movement_state = MovementState.IDLE
	
	# Movimento com momentum
	func _update_momentum_movement(delta: float):
		if target_direction != Direction.NONE:
			var dir_vector = _direction_to_vector(target_direction)
			var move_speed = _get_current_speed()
			
			# Adicionar ao momentum
			momentum += dir_vector * move_speed * delta
			momentum = momentum.limit_length(move_speed)
			
			current_direction = target_direction
			movement_state = MovementState.WALKING
		
		# Aplicar momentum à velocidade
		velocity = momentum
		
		# Decaimento do momentum
		momentum *= momentum_decay
		if momentum.length() < 5.0:
			momentum = Vector2.ZERO
			movement_state = MovementState.IDLE
	
	# Aplicar movimento ao node
	func _apply_movement(delta: float):
		if not target_node or movement_type == MovementType.GRID_LOCKED:
			return
		
		if velocity.length() > 0:
			target_node.velocity = velocity
			target_node.move_and_slide()
	
	# Obter vetor de direção
	func _direction_to_vector(direction: Direction) -> Vector2:
		match direction:
			Direction.SOUTH:
				return Vector2(0, 1)
			Direction.SOUTH_WEST:
				return Vector2(-1, 1).normalized() if enable_diagonal_movement else Vector2(-1, 0)
			Direction.WEST:
				return Vector2(-1, 0)
			Direction.NORTH_WEST:
				return Vector2(-1, -1).normalized() if enable_diagonal_movement else Vector2(-1, 0)
			Direction.NORTH:
				return Vector2(0, -1)
			Direction.NORTH_EAST:
				return Vector2(1, -1).normalized() if enable_diagonal_movement else Vector2(1, 0)
			Direction.EAST:
				return Vector2(1, 0)
			Direction.SOUTH_EAST:
				return Vector2(1, 1).normalized() if enable_diagonal_movement else Vector2(1, 0)
			_:
				return Vector2.ZERO
	
	# Obter velocidade atual baseada no estado
	func _get_current_speed() -> float:
		match movement_state:
			MovementState.RUNNING:
				return run_speed
			MovementState.SNEAKING:
				return sneak_speed
			_:
				return walk_speed
	
	# Verificar se pode mover para posição do grid
	func _can_move_to_grid(grid_pos: Vector2) -> bool:
		# TODO: Implementar verificação de colisão
		return true
	
	# Processar input de movimento
	func process_movement_input(input_vector: Vector2, is_running: bool = false, is_sneaking: bool = false):
		# Determinar direção baseada no input
		var new_direction = _vector_to_direction(input_vector)
		
		# Definir estado de movimento
		if is_running:
			movement_state = MovementState.RUNNING
		elif is_sneaking:
			movement_state = MovementState.SNEAKING
		elif new_direction != Direction.NONE:
			movement_state = MovementState.WALKING
		else:
			movement_state = MovementState.IDLE
		
		# Buffer de input para mudanças rápidas de direção
		if new_direction != target_direction and direction_change_timer <= 0.0:
			target_direction = new_direction
			direction_change_timer = DIRECTION_BUFFER_TIME
		elif direction_change_timer <= 0.0:
			target_direction = new_direction
	
	# Converter vetor para direção
	func _vector_to_direction(input_vector: Vector2) -> Direction:
		if input_vector.length() < 0.1:
			return Direction.NONE
		
		# Normalizar e determinar direção mais próxima
		var normalized = input_vector.normalized()
		var angle = normalized.angle() + PI  # Ajustar para 0-2PI
		
		# Dividir em 8 setores
		var sector = int((angle + PI/8) / (PI/4)) % 8
		
		match sector:
			0: return Direction.EAST
			1: return Direction.SOUTH_EAST
			2: return Direction.SOUTH
			3: return Direction.SOUTH_WEST
			4: return Direction.WEST
			5: return Direction.NORTH_WEST
			6: return Direction.NORTH
			7: return Direction.NORTH_EAST
			_: return Direction.NONE

# ===== SISTEMA PRINCIPAL =====
var movement_controllers: Array[RetroMovementController] = []

func _ready():
	print("🏃 Sistema de Movimento Retro inicializado!")

func _process(delta):
	for controller in movement_controllers:
		controller.update(delta)

# ===== FUNÇÕES PRINCIPAIS =====

# Criar controlador de movimento para um personagem
func create_movement_controller(character: CharacterBody2D, type: MovementType = MovementType.SMOOTH_GRID) -> RetroMovementController:
	var controller = RetroMovementController.new(character, type)
	movement_controllers.append(controller)
	return controller

# Remover controlador de movimento
func remove_movement_controller(controller: RetroMovementController):
	movement_controllers.erase(controller)

# ===== EFEITOS DE MOVIMENTO ESPECIAIS =====

# Dash/Deslize rápido
func perform_dash(controller: RetroMovementController, direction: Direction, distance: float = 100.0, duration: float = 0.2):
	if not controller or not controller.target_node:
		return
	
	var dash_vector = controller._direction_to_vector(direction)
	var start_pos = controller.target_node.global_position
	var end_pos = start_pos + dash_vector * distance
	
	# Criar animação de dash
	var tween = create_tween()
	tween.tween_property(controller.target_node, "global_position", end_pos, duration)
	tween.tween_property(controller.target_node, "modulate", Color.WHITE, 0.1)
	
	# Efeito visual
	controller.target_node.modulate = Color(1.5, 1.5, 1.5, 0.8)  # Flash branco
	
	# Temporariamente desabilitar movimento normal
	controller.can_move = false
	await tween.finished
	controller.can_move = true

# Knockback (empurrão)
func apply_knockback(controller: RetroMovementController, direction: Direction, force: float = 150.0, duration: float = 0.3):
	if not controller or not controller.target_node:
		return
	
	var knockback_vector = controller._direction_to_vector(direction)
	var start_pos = controller.target_node.global_position
	var end_pos = start_pos + knockback_vector * force
	
	# Aplicar knockback
	var tween = create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_QUAD)
	tween.tween_property(controller.target_node, "global_position", end_pos, duration)
	
	# Temporariamente desabilitar controle
	controller.can_move = false
	await tween.finished
	controller.can_move = true

# Teleporte instantâneo
func teleport(controller: RetroMovementController, target_position: Vector2, with_effect: bool = true):
	if not controller or not controller.target_node:
		return
	
	if with_effect:
		# Efeito de desaparecimento
		var fade_out = create_tween()
		fade_out.tween_property(controller.target_node, "modulate:a", 0.0, 0.1)
		await fade_out.finished
		
		# Teleportar
		controller.target_node.global_position = target_position
		
		# Efeito de aparecimento
		var fade_in = create_tween()
		fade_in.tween_property(controller.target_node, "modulate:a", 1.0, 0.1)
	else:
		controller.target_node.global_position = target_position
	
	# Atualizar grid position
	controller.grid_position = controller.world_to_grid(target_position)
	controller.target_grid_position = controller.grid_position

# ===== PADRÕES DE MOVIMENTO ESPECIAIS =====

# Movimento em círculo
func move_in_circle(controller: RetroMovementController, center: Vector2, radius: float, speed: float = 1.0, duration: float = 2.0):
	if not controller or not controller.target_node:
		return
	
	var start_angle = (controller.target_node.global_position - center).angle()
	
	var tween = create_tween()
	tween.set_loops()
	tween.tween_method(
		func(angle): 
			var new_pos = center + Vector2(cos(angle), sin(angle)) * radius
			controller.target_node.global_position = new_pos,
		start_angle,
		start_angle + TAU,
		duration / speed
	)
	
	return tween

# Movimento em zigue-zague
func move_zigzag(controller: RetroMovementController, target_pos: Vector2, zigzag_width: float = 30.0, zigzag_frequency: float = 3.0, duration: float = 2.0):
	if not controller or not controller.target_node:
		return
	
	var start_pos = controller.target_node.global_position
	var direction = (target_pos - start_pos).normalized()
	var perpendicular = Vector2(-direction.y, direction.x)
	
	var tween = create_tween()
	tween.tween_method(
		func(progress):
			var base_pos = start_pos.lerp(target_pos, progress)
			var zigzag_offset = sin(progress * zigzag_frequency * TAU) * zigzag_width
			var final_pos = base_pos + perpendicular * zigzag_offset
			controller.target_node.global_position = final_pos,
		0.0,
		1.0,
		duration
	)
	
	return tween

# Movimento de patrulha
func setup_patrol(controller: RetroMovementController, waypoints: Array[Vector2], speed: float = 100.0, wait_time: float = 1.0) -> PatrolBehavior:
	return PatrolBehavior.new(controller, waypoints, speed, wait_time)

# Classe para comportamento de patrulha
class PatrolBehavior:
	var controller: RetroMovementController
	var waypoints: Array[Vector2]
	var current_waypoint: int = 0
	var move_speed: float
	var wait_duration: float
	var is_waiting: bool = false
	var wait_timer: float = 0.0
	var is_active: bool = true
	
	func _init(ctrl: RetroMovementController, points: Array[Vector2], speed: float, wait: float):
		controller = ctrl
		waypoints = points
		move_speed = speed
		wait_duration = wait
	
	func update(delta: float):
		if not is_active or waypoints.is_empty() or not controller.target_node:
			return
		
		if is_waiting:
			wait_timer -= delta
			if wait_timer <= 0.0:
				is_waiting = false
				_move_to_next_waypoint()
		else:
			var target_point = waypoints[current_waypoint]
			var current_pos = controller.target_node.global_position
			var distance = current_pos.distance_to(target_point)
			
			if distance < 10.0:  # Chegou ao waypoint
				current_waypoint = (current_waypoint + 1) % waypoints.size()
				is_waiting = true
				wait_timer = wait_duration
			else:
				# Mover em direção ao waypoint
				var direction = (target_point - current_pos).normalized()
				controller.velocity = direction * move_speed
	
	func _move_to_next_waypoint():
		if waypoints.size() > 1:
			var target_point = waypoints[current_waypoint]
			var current_pos = controller.target_node.global_position
			var direction_vector = (target_point - current_pos).normalized()
			controller.target_direction = controller._vector_to_direction(direction_vector)

# ===== FUNÇÕES UTILITÁRIAS =====

# Obter controlador de um node
func get_controller_for_node(node: CharacterBody2D) -> RetroMovementController:
	for controller in movement_controllers:
		if controller.target_node == node:
			return controller
	return null

# Configurar movimento para tipo específico de personagem
func setup_character_movement(character: CharacterBody2D, character_type: String) -> RetroMovementController:
	var controller: RetroMovementController
	
	match character_type.to_lower():
		"player":
			controller = create_movement_controller(character, MovementType.SMOOTH_GRID)
			controller.walk_speed = 140.0
			controller.run_speed = 220.0
			controller.enable_diagonal_movement = true
		
		"npc":
			controller = create_movement_controller(character, MovementType.GRID_LOCKED)
			controller.walk_speed = 80.0
			controller.grid_move_duration = 0.5
		
		"enemy":
			controller = create_movement_controller(character, MovementType.FREE_8_DIR)
			controller.walk_speed = 100.0
			controller.enable_momentum = true
		
		"tank":
			controller = create_movement_controller(character, MovementType.TANK_CONTROLS)
			controller.walk_speed = 90.0
		
		_:
			controller = create_movement_controller(character, MovementType.SMOOTH_GRID)
	
	return controller

# Obter estatísticas do sistema
func get_movement_stats() -> Dictionary:
	return {
		"active_controllers": movement_controllers.size(),
		"grid_size": GRID_SIZE,
		"movement_types": MovementType.keys(),
		"directions": Direction.keys()
	}

# ===== FUNÇÕES ESTÁTICAS PARA USO GLOBAL =====

# Instância singleton
static var instance: RetroMovementSystem

static func get_instance() -> RetroMovementSystem:
	if not instance:
		instance = RetroMovementSystem.new()
		instance.name = "RetroMovementSystem"
	return instance

# Funções estáticas convenientes
static func create_character_controller(character: CharacterBody2D, type: String = "player") -> RetroMovementController:
	return get_instance().setup_character_movement(character, type)

static func move_character_to(character: CharacterBody2D, target_pos: Vector2, speed: float = 100.0):
	var controller = get_instance().get_controller_for_node(character)
	if controller:
		var direction = (target_pos - character.global_position).normalized()
		controller.target_direction = controller._vector_to_direction(direction)
		controller.walk_speed = speed
