# ===== SISTEMA DE ANIMAÇÕES RETRO 16/32 BITS =====
# Animações estilo clássico dos anos 90/2000
# Frame-by-frame, easing simples, paleta limitada

extends Node
class_name RetroAnimationSystem

# ===== CONSTANTES E CONFIGURAÇÕES =====
const ANIMATION_FPS = 8.0  # FPS típico das animações 16-bit
const MAX_ACTIVE_ANIMATIONS = 32

# Tipos de easing simples (limitados como nos anos 90)
enum EasingType {
	LINEAR,
	EASE_IN,
	EASE_OUT,
	EASE_IN_OUT,
	BOUNCE_END,
	SNAP_TO_GRID  # Para movimento pixelizado
}

# Tipos de animação
enum AnimationType {
	POSITION,        # Movimento
	SCALE,          # Escala
	ROTATION,       # Rotação
	COLOR,          # Mudança de cor
	SPRITE_FRAME,   # Troca de frames
	VISIBILITY,     # Fade in/out
	SHAKE,          # Tremor
	BOUNCE,         # Quique
	FLASH,          # Piscar
	WOBBLE          # Oscilação
}

# Estrutura de uma animação retro
class RetroAnimation:
	var target_node: Node
	var animation_type: AnimationType
	var easing_type: EasingType
	var duration: float
	var elapsed_time: float = 0.0
	var start_value
	var target_value
	var current_value
	var is_playing: bool = false
	var is_looping: bool = false
	var loop_count: int = 0
	var max_loops: int = -1  # -1 = infinito
	var on_complete: Callable
	var delay: float = 0.0
	var has_started: bool = false
	
	# Propriedades específicas
	var property_name: String = ""
	var shake_intensity: float = 5.0
	var bounce_height: float = 20.0
	var flash_color: Color = Color.WHITE
	var original_position: Vector2
	var original_scale: Vector2
	var original_color: Color
	
	func _init(node: Node, type: AnimationType, dur: float = 1.0):
		target_node = node
		animation_type = type
		duration = dur
		easing_type = EasingType.LINEAR
		
		# Armazenar valores originais
		if node is Node2D:
			original_position = node.position
			original_scale = node.scale
		if node is CanvasItem:
			original_color = node.modulate
	
	func start():
		if not target_node:
			return false
		
		is_playing = true
		elapsed_time = 0.0
		has_started = false
		_setup_animation_values()
		return true
	
	func stop():
		is_playing = false
	
	func reset():
		elapsed_time = 0.0
		has_started = false
		loop_count = 0
		_restore_original_values()
	
	func update(delta: float) -> bool:
		if not is_playing or not target_node:
			return false
		
		# Delay inicial
		if delay > 0.0 and not has_started:
			delay -= delta
			if delay > 0.0:
				return true
			has_started = true
		
		elapsed_time += delta
		var progress = clamp(elapsed_time / duration, 0.0, 1.0)
		
		# Aplicar easing
		var eased_progress = _apply_easing(progress, easing_type)
		
		# Atualizar animação
		_update_animation(eased_progress)
		
		# Verificar se terminou
		if progress >= 1.0:
			if is_looping and (max_loops == -1 or loop_count < max_loops):
				loop_count += 1
				elapsed_time = 0.0
				return true
			else:
				is_playing = false
				if on_complete.is_valid():
					on_complete.call()
				return false
		
		return true
	
	func _setup_animation_values():
		match animation_type:
			AnimationType.POSITION:
				start_value = target_node.position
			AnimationType.SCALE:
				start_value = target_node.scale
			AnimationType.ROTATION:
				start_value = target_node.rotation
			AnimationType.COLOR:
				start_value = target_node.modulate
			AnimationType.VISIBILITY:
				start_value = target_node.modulate.a
			AnimationType.SHAKE, AnimationType.BOUNCE, AnimationType.WOBBLE:
				start_value = target_node.position
	
	func _update_animation(progress: float):
		match animation_type:
			AnimationType.POSITION:
				_update_position(progress)
			AnimationType.SCALE:
				_update_scale(progress)
			AnimationType.ROTATION:
				_update_rotation(progress)
			AnimationType.COLOR:
				_update_color(progress)
			AnimationType.VISIBILITY:
				_update_visibility(progress)
			AnimationType.SHAKE:
				_update_shake(progress)
			AnimationType.BOUNCE:
				_update_bounce(progress)
			AnimationType.FLASH:
				_update_flash(progress)
			AnimationType.WOBBLE:
				_update_wobble(progress)
	
	func _update_position(progress: float):
		if easing_type == EasingType.SNAP_TO_GRID:
			# Movimento pixelizado
			var pos = start_value.lerp(target_value, progress)
			target_node.position = Vector2(round(pos.x / 2.0) * 2.0, round(pos.y / 2.0) * 2.0)
		else:
			target_node.position = start_value.lerp(target_value, progress)
	
	func _update_scale(progress: float):
		target_node.scale = start_value.lerp(target_value, progress)
	
	func _update_rotation(progress: float):
		target_node.rotation = lerp(start_value, target_value, progress)
	
	func _update_color(progress: float):
		target_node.modulate = start_value.lerp(target_value, progress)
	
	func _update_visibility(progress: float):
		var alpha = lerp(start_value, target_value, progress)
		target_node.modulate.a = alpha
	
	func _update_shake(progress: float):
		var intensity = shake_intensity * (1.0 - progress)  # Diminui com o tempo
		var offset = Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
		target_node.position = original_position + offset
	
	func _update_bounce(progress: float):
		var bounce_offset = sin(progress * PI) * bounce_height
		target_node.position = original_position + Vector2(0, -bounce_offset)
	
	func _update_flash(progress: float):
		var flash_progress = sin(progress * PI * 6.0)  # 6 flashes
		var flash_alpha = (flash_progress + 1.0) * 0.5
		target_node.modulate = original_color.lerp(flash_color, flash_alpha * 0.7)
	
	func _update_wobble(progress: float):
		var wobble_x = sin(progress * PI * 4.0) * 5.0  # 4 oscilações
		var wobble_y = cos(progress * PI * 6.0) * 3.0  # 6 oscilações
		target_node.position = original_position + Vector2(wobble_x, wobble_y)
	
	func _restore_original_values():
		if not target_node:
			return
		
		match animation_type:
			AnimationType.POSITION, AnimationType.SHAKE, AnimationType.BOUNCE, AnimationType.WOBBLE:
				target_node.position = original_position
			AnimationType.SCALE:
				target_node.scale = original_scale
			AnimationType.COLOR, AnimationType.VISIBILITY, AnimationType.FLASH:
				target_node.modulate = original_color
			AnimationType.ROTATION:
				target_node.rotation = 0.0
	
	func _apply_easing(t: float, easing: EasingType) -> float:
		match easing:
			EasingType.LINEAR:
				return t
			EasingType.EASE_IN:
				return t * t
			EasingType.EASE_OUT:
				return 1.0 - (1.0 - t) * (1.0 - t)
			EasingType.EASE_IN_OUT:
				if t < 0.5:
					return 2.0 * t * t
				else:
					return -1.0 + (4.0 - 2.0 * t) * t
			EasingType.BOUNCE_END:
				return _bounce_easing(t)
			EasingType.SNAP_TO_GRID:
				return t  # Processado em _update_position
			_:
				return t
	
	func _bounce_easing(t: float) -> float:
		if t < (1.0 / 2.75):
			return 7.5625 * t * t
		elif t < (2.0 / 2.75):
			t -= (1.5 / 2.75)
			return 7.5625 * t * t + 0.75
		elif t < (2.5 / 2.75):
			t -= (2.25 / 2.75)
			return 7.5625 * t * t + 0.9375
		else:
			t -= (2.625 / 2.75)
			return 7.5625 * t * t + 0.984375

# ===== SISTEMA PRINCIPAL =====
var active_animations: Array[RetroAnimation] = []

func _ready():
	print("🎬 Sistema de Animações Retro inicializado!")

func _process(delta):
	_update_animations(delta)

# ===== FUNÇÕES PRINCIPAIS =====

# Atualizar todas as animações ativas
func _update_animations(delta: float):
	for i in range(active_animations.size() - 1, -1, -1):
		var animation = active_animations[i]
		if not animation.update(delta):
			active_animations.remove_at(i)

# ===== ANIMAÇÕES DE MOVIMENTO =====

# Mover objeto para posição
func move_to(node: Node2D, target_pos: Vector2, duration: float = 1.0, easing: EasingType = EasingType.EASE_OUT) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.POSITION, duration)
	animation.start_value = node.position
	animation.target_value = target_pos
	animation.easing_type = easing
	
	_add_animation(animation)
	return animation

# Movimento pixelizado (snap to grid)
func move_pixelated(node: Node2D, target_pos: Vector2, duration: float = 1.0) -> RetroAnimation:
	return move_to(node, target_pos, duration, EasingType.SNAP_TO_GRID)

# Mover em arco (parabólico)
func move_arc(node: Node2D, target_pos: Vector2, arc_height: float = 50.0, duration: float = 1.0) -> RetroAnimation:
	var start_pos = node.position
	var mid_pos = (start_pos + target_pos) * 0.5 + Vector2(0, -arc_height)
	
	# Criar animação customizada para movimento em arco
	var animation = RetroAnimation.new(node, AnimationType.POSITION, duration)
	animation.start_value = start_pos
	animation.target_value = target_pos
	animation.easing_type = EasingType.EASE_IN_OUT
	
	# Override do update para movimento em arco
	var original_update = animation._update_position
	animation._update_position = func(progress: float):
		var pos1 = start_pos.lerp(mid_pos, progress)
		var pos2 = mid_pos.lerp(target_pos, progress)
		node.position = pos1.lerp(pos2, progress)
	
	_add_animation(animation)
	return animation

# ===== ANIMAÇÕES DE ESCALA =====

# Escalar objeto
func scale_to(node: Node2D, target_scale: Vector2, duration: float = 0.5, easing: EasingType = EasingType.EASE_OUT) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.SCALE, duration)
	animation.start_value = node.scale
	animation.target_value = target_scale
	animation.easing_type = easing
	
	_add_animation(animation)
	return animation

# Efeito de "aparecer" (scale from 0)
func scale_appear(node: Node2D, target_scale: Vector2 = Vector2.ONE, duration: float = 0.3) -> RetroAnimation:
	node.scale = Vector2.ZERO
	return scale_to(node, target_scale, duration, EasingType.BOUNCE_END)

# Efeito de "desaparecer" (scale to 0)
func scale_disappear(node: Node2D, duration: float = 0.3) -> RetroAnimation:
	return scale_to(node, Vector2.ZERO, duration, EasingType.EASE_IN)

# Pulsação (escala repetitiva)
func pulse(node: Node2D, scale_factor: float = 1.2, duration: float = 0.5) -> RetroAnimation:
	var animation = scale_to(node, node.scale * scale_factor, duration)
	animation.is_looping = true
	animation.max_loops = -1  # Infinito
	return animation

# ===== ANIMAÇÕES DE ROTAÇÃO =====

# Rotacionar objeto
func rotate_to(node: Node2D, target_rotation: float, duration: float = 1.0, easing: EasingType = EasingType.LINEAR) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.ROTATION, duration)
	animation.start_value = node.rotation
	animation.target_value = target_rotation
	animation.easing_type = easing
	
	_add_animation(animation)
	return animation

# Rotação contínua
func rotate_continuous(node: Node2D, speed: float = 1.0) -> RetroAnimation:
	var animation = rotate_to(node, node.rotation + TAU, speed)
	animation.is_looping = true
	animation.max_loops = -1
	return animation

# ===== ANIMAÇÕES DE COR =====

# Mudar cor
func color_to(node: CanvasItem, target_color: Color, duration: float = 0.5) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.COLOR, duration)
	animation.start_value = node.modulate
	animation.target_value = target_color
	
	_add_animation(animation)
	return animation

# Fade in
func fade_in(node: CanvasItem, duration: float = 0.5) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.VISIBILITY, duration)
	animation.start_value = 0.0
	animation.target_value = 1.0
	node.modulate.a = 0.0
	
	_add_animation(animation)
	return animation

# Fade out
func fade_out(node: CanvasItem, duration: float = 0.5) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.VISIBILITY, duration)
	animation.start_value = node.modulate.a
	animation.target_value = 0.0
	
	_add_animation(animation)
	return animation

# ===== ANIMAÇÕES ESPECIAIS =====

# Tremor
func shake(node: Node2D, intensity: float = 10.0, duration: float = 0.5) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.SHAKE, duration)
	animation.shake_intensity = intensity
	
	_add_animation(animation)
	return animation

# Quique
func bounce(node: Node2D, height: float = 20.0, duration: float = 0.5) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.BOUNCE, duration)
	animation.bounce_height = height
	
	_add_animation(animation)
	return animation

# Piscar
func flash(node: CanvasItem, flash_color: Color = Color.WHITE, duration: float = 0.3) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.FLASH, duration)
	animation.flash_color = flash_color
	
	_add_animation(animation)
	return animation

# Oscilação
func wobble(node: Node2D, duration: float = 1.0) -> RetroAnimation:
	var animation = RetroAnimation.new(node, AnimationType.WOBBLE, duration)
	
	_add_animation(animation)
	return animation

# ===== ANIMAÇÕES COMPOSTAS =====

# Efeito de coleta de item
func item_collect_effect(node: Node2D, collection_point: Vector2, duration: float = 0.8) -> Array[RetroAnimation]:
	var animations: Array[RetroAnimation] = []
	
	# 1. Pular ligeiramente
	animations.append(bounce(node, 10.0, 0.2))
	
	# 2. Mover para ponto de coleta
	var move_anim = move_to(node, collection_point, duration * 0.6)
	move_anim.delay = 0.2
	animations.append(move_anim)
	
	# 3. Escalar para zero no final
	var scale_anim = scale_disappear(node, 0.2)
	scale_anim.delay = duration * 0.8
	animations.append(scale_anim)
	
	return animations

# Efeito de dano
func damage_effect(node: Node2D, damage_color: Color = Color.RED, intensity: float = 8.0) -> Array[RetroAnimation]:
	var animations: Array[RetroAnimation] = []
	
	# Flash vermelho
	animations.append(flash(node, damage_color, 0.2))
	
	# Tremor
	animations.append(shake(node, intensity, 0.3))
	
	return animations

# Efeito de level up
func level_up_effect(node: Node2D) -> Array[RetroAnimation]:
	var animations: Array[RetroAnimation] = []
	
	# Flash dourado
	animations.append(flash(node, Color.GOLD, 0.5))
	
	# Escalar up e down
	var scale_up = scale_to(node, node.scale * 1.3, 0.3)
	var scale_down = scale_to(node, node.scale, 0.2)
	scale_down.delay = 0.3
	
	animations.append(scale_up)
	animations.append(scale_down)
	
	return animations

# Efeito de spawn/aparição
func spawn_effect(node: Node2D) -> Array[RetroAnimation]:
	var animations: Array[RetroAnimation] = []
	
	# Começar invisível e pequeno
	node.modulate.a = 0.0
	node.scale = Vector2.ZERO
	
	# Fade in
	animations.append(fade_in(node, 0.3))
	
	# Scale appear com bounce
	animations.append(scale_appear(node, Vector2.ONE, 0.4))
	
	return animations

# Efeito de morte
func death_effect(node: Node2D, duration: float = 1.0) -> Array[RetroAnimation]:
	var animations: Array[RetroAnimation] = []
	
	# Flash branco
	animations.append(flash(node, Color.WHITE, 0.2))
	
	# Rotação e fade out
	var rotate_anim = rotate_to(node, node.rotation + PI, duration * 0.8)
	rotate_anim.delay = 0.2
	animations.append(rotate_anim)
	
	var fade_anim = fade_out(node, duration * 0.6)
	fade_anim.delay = 0.4
	animations.append(fade_anim)
	
	return animations

# ===== SEQUÊNCIAS DE ANIMAÇÃO =====

# Criar sequência de animações
func create_sequence(animations: Array[RetroAnimation], delay_between: float = 0.0) -> Array[RetroAnimation]:
	var total_delay = 0.0
	
	for animation in animations:
		animation.delay = total_delay
		total_delay += animation.duration + delay_between
	
	return animations

# ===== FUNÇÕES UTILITÁRIAS =====

# Adicionar animação ao sistema
func _add_animation(animation: RetroAnimation):
	if active_animations.size() >= MAX_ACTIVE_ANIMATIONS:
		print("⚠️ Limite de animações atingido!")
		return
	
	active_animations.append(animation)
	animation.start()

# Parar todas as animações de um node
func stop_node_animations(node: Node):
	for animation in active_animations:
		if animation.target_node == node:
			animation.stop()

# Parar todas as animações
func stop_all_animations():
	for animation in active_animations:
		animation.stop()
	active_animations.clear()

# Obter estatísticas do sistema
func get_animation_stats() -> Dictionary:
	return {
		"active_animations": active_animations.size(),
		"max_animations": MAX_ACTIVE_ANIMATIONS,
		"usage_percentage": (float(active_animations.size()) / MAX_ACTIVE_ANIMATIONS) * 100.0
	}

# ===== FUNÇÕES ESTÁTICAS PARA USO GLOBAL =====

# Instância singleton para uso global
static var instance: RetroAnimationSystem

static func get_instance() -> RetroAnimationSystem:
	if not instance:
		instance = RetroAnimationSystem.new()
		instance.name = "RetroAnimationSystem"
	return instance

# Funções estáticas convenientes
static func animate_move_to(node: Node2D, target_pos: Vector2, duration: float = 1.0) -> RetroAnimation:
	return get_instance().move_to(node, target_pos, duration)

static func animate_scale_to(node: Node2D, target_scale: Vector2, duration: float = 0.5) -> RetroAnimation:
	return get_instance().scale_to(node, target_scale, duration)

static func animate_fade_in(node: CanvasItem, duration: float = 0.5) -> RetroAnimation:
	return get_instance().fade_in(node, duration)

static func animate_fade_out(node: CanvasItem, duration: float = 0.5) -> RetroAnimation:
	return get_instance().fade_out(node, duration)

static func animate_shake(node: Node2D, intensity: float = 10.0, duration: float = 0.5) -> RetroAnimation:
	return get_instance().shake(node, intensity, duration)
