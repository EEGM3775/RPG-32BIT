# ===== CONTROLADOR DE ANIMAÇÃO DE PERSONAGENS 2.5D =====
# Sistema para controlar animações de personagens baseado em movimento e ações

extends Node
class_name CharacterAnimationController

# Referências
@export var animated_sprite: AnimatedSprite2D
@export var character_body: CharacterBody2D

# Estado atual
var current_state: AnimatedCharacterSystem.AnimationState = AnimatedCharacterSystem.AnimationState.IDLE
var current_direction: AnimatedCharacterSystem.Direction = AnimatedCharacterSystem.Direction.SOUTH
var last_movement_direction: Vector2 = Vector2.ZERO

# Configurações
@export var movement_threshold: float = 10.0  # Velocidade mínima para considerar movimento
@export var direction_change_threshold: float = 0.3  # Threshold para mudança de direção

# Sinais
signal animation_changed(new_animation: String)
signal direction_changed(new_direction: AnimatedCharacterSystem.Direction)

func _ready():
	if not animated_sprite:
		animated_sprite = get_parent().get_node("AnimatedSprite2D")
	if not character_body:
		character_body = get_parent() as CharacterBody2D

func _physics_process(_delta):
	update_animation_state()

# Atualizar estado de animação baseado no movimento
func update_animation_state():
	if not character_body or not animated_sprite:
		return
	
	var velocity = character_body.velocity
	var speed = velocity.length()
	
	# Determinar estado baseado na velocidade
	var new_state = current_state
	
	if speed < movement_threshold:
		new_state = AnimatedCharacterSystem.AnimationState.IDLE
	elif speed < 150:
		new_state = AnimatedCharacterSystem.AnimationState.WALK
	else:
		new_state = AnimatedCharacterSystem.AnimationState.RUN
	
	# Determinar direção baseada no movimento
	if speed > movement_threshold:
		var new_direction = _velocity_to_direction(velocity)
		if new_direction != current_direction:
			current_direction = new_direction
			direction_changed.emit(current_direction)
		last_movement_direction = velocity.normalized()
	
	# Atualizar animação se necessário
	if new_state != current_state:
		current_state = new_state
		_update_animation()

# Converter velocidade para direção 2.5D (8 direções)
func _velocity_to_direction(velocity: Vector2) -> AnimatedCharacterSystem.Direction:
	if velocity.length() < movement_threshold:
		return current_direction
	
	var angle = velocity.angle()
	var degrees = rad_to_deg(angle)
	
	# Normalizar para 0-360
	if degrees < 0:
		degrees += 360
	
	# Converter para 8 direções
	# 0° = Direita, 90° = Baixo, 180° = Esquerda, 270° = Cima
	if degrees >= 337.5 or degrees < 22.5:
		return AnimatedCharacterSystem.Direction.EAST
	elif degrees >= 22.5 and degrees < 67.5:
		return AnimatedCharacterSystem.Direction.SOUTH_EAST
	elif degrees >= 67.5 and degrees < 112.5:
		return AnimatedCharacterSystem.Direction.SOUTH
	elif degrees >= 112.5 and degrees < 157.5:
		return AnimatedCharacterSystem.Direction.SOUTH_WEST
	elif degrees >= 157.5 and degrees < 202.5:
		return AnimatedCharacterSystem.Direction.WEST
	elif degrees >= 202.5 and degrees < 247.5:
		return AnimatedCharacterSystem.Direction.NORTH_WEST
	elif degrees >= 247.5 and degrees < 292.5:
		return AnimatedCharacterSystem.Direction.NORTH
	else:  # 292.5 to 337.5
		return AnimatedCharacterSystem.Direction.NORTH_EAST

# Atualizar animação do sprite
func _update_animation():
	var state_name = AnimatedCharacterSystem.AnimationState.keys()[current_state].to_lower()
	var dir_name = AnimatedCharacterSystem.Direction.keys()[current_direction].to_lower()
	var animation_name = state_name + "_" + dir_name
	
	if animated_sprite.sprite_frames.has_animation(animation_name):
		if animated_sprite.animation != animation_name:
			animated_sprite.animation = animation_name
			animated_sprite.play()
			animation_changed.emit(animation_name)

# Forçar uma animação específica (para ações como ataque)
func play_action_animation(action: AnimatedCharacterSystem.AnimationState, direction: AnimatedCharacterSystem.Direction = current_direction):
	var state_name = AnimatedCharacterSystem.AnimationState.keys()[action].to_lower()
	var dir_name = AnimatedCharacterSystem.Direction.keys()[direction].to_lower()
	var animation_name = state_name + "_" + dir_name
	
	if animated_sprite.sprite_frames.has_animation(animation_name):
		current_state = action
		current_direction = direction
		animated_sprite.animation = animation_name
		animated_sprite.play()
		animation_changed.emit(animation_name)
		
		# Se for uma animação que não faz loop, voltar ao idle quando terminar
		if action in [AnimatedCharacterSystem.AnimationState.ATTACK, AnimatedCharacterSystem.AnimationState.CAST_SPELL]:
			await animated_sprite.animation_finished
			current_state = AnimatedCharacterSystem.AnimationState.IDLE
			_update_animation()

# Animações especiais para elevação/declive
func play_climb_animation(going_up: bool):
	var action = AnimatedCharacterSystem.AnimationState.CLIMB_UP if going_up else AnimatedCharacterSystem.AnimationState.CLIMB_DOWN
	play_action_animation(action)

func play_slope_animation(going_up: bool):
	var action = AnimatedCharacterSystem.AnimationState.SLOPE_UP if going_up else AnimatedCharacterSystem.AnimationState.SLOPE_DOWN
	play_action_animation(action)

# Getters
func get_current_state() -> AnimatedCharacterSystem.AnimationState:
	return current_state

func get_current_direction() -> AnimatedCharacterSystem.Direction:
	return current_direction

func get_current_animation_name() -> String:
	return animated_sprite.animation if animated_sprite else ""
