# ===== SISTEMA BASE DE PERSONAGENS RETRO 2.5D =====
# Sistema autêntico dos anos 90/2000 para RPG visto de cima
# Designer: Sistema completo de personagens imersivos

extends CharacterBody2D
class_name RetroCharacterBase

# ===== SINAIS PARA EXPERIÊNCIA IMERSIVA =====
signal health_changed(current_health: int, max_health: int)
signal stamina_changed(current_stamina: int, max_stamina: int)
signal mana_changed(current_mana: int, max_mana: int)
signal level_up(new_level: int)
signal status_effect_added(effect: String)
signal status_effect_removed(effect: String)
signal entered_new_area(area_name: String)
signal elevation_changed(new_elevation: int)
signal animation_state_changed(new_state: String)
signal character_died()
signal experience_gained(amount: int)

# ===== ENUMS PARA SISTEMA RETRO =====
enum CharacterCategory {
	PLAYER,
	NPC_FRIENDLY,
	NPC_NEUTRAL,
	NPC_HOSTILE,
	ENEMY_COMMON,
	ENEMY_ELITE,
	BOSS,
	ENVIRONMENTAL_MOB,
	CRITTER
}

enum MovementType {
	GROUND_WALKER,
	SWIMMER,
	FLYER,
	CLIMBER,
	TELEPORTER,
	PHASE_WALKER
}

enum ElevationLayer {
	UNDERGROUND = -2,
	GROUND_LEVEL = 0,
	ELEVATED_1 = 1,
	ELEVATED_2 = 2,
	ELEVATED_3 = 3,
	SKY_LEVEL = 5
}

# ===== PROPRIEDADES EXPORTADAS =====
@export_group("🎮 Identidade Retro")
@export var character_name: String = "Personagem"
@export var character_category: CharacterCategory = CharacterCategory.NPC_NEUTRAL
@export var character_level: int = 1
@export var spawn_environment: String = "city"

@export_group("🎨 Visual 2.5D")
@export var sprite_scale: Vector2 = Vector2(2.0, 2.0)
@export var use_pixel_perfect: bool = true
@export var cast_shadow: bool = true
@export var depth_sorting: bool = true

@export_group("📊 Stats Principais")
@export var max_health: int = 100
@export var max_mana: int = 50
@export var max_stamina: int = 80
@export var base_speed: float = 100.0
@export var base_damage: int = 10
@export var base_defense: int = 5

@export_group("🏃 Movimento 2.5D")
@export var movement_type: MovementType = MovementType.GROUND_WALKER
@export var can_climb: bool = true
@export var can_swim: bool = false
@export var can_fly: bool = false
@export var climb_speed_modifier: float = 0.6
@export var swim_speed_modifier: float = 0.4
@export var current_elevation: int = 0

@export_group("⚔️ Sistema de Combate")
@export var attack_range: float = 32.0
@export var attack_cooldown: float = 1.0
@export var cast_time: float = 0.5
@export var dodge_chance: float = 0.1
@export var critical_chance: float = 0.05

@export_group("🧠 IA e Comportamento")
@export var detection_range: float = 128.0
@export var patrol_radius: float = 64.0
@export var follow_distance: float = 48.0
@export var aggro_duration: float = 10.0
@export var return_to_spawn: bool = true

# ===== VARIÁVEIS INTERNAS =====
var current_health: int
var current_mana: int
var current_stamina: int
var experience: int = 0

# Sistema de animação 2.5D
var animated_sprite: AnimatedSprite2D
var shadow_sprite: Sprite2D
var current_animation_state: String = "idle"
var facing_direction: Vector2 = Vector2.DOWN

# Sistema de status e efeitos
var status_effects: Array[String] = []
var active_buffs: Dictionary = {}
var active_debuffs: Dictionary = {}
var immunities: Array[String] = []

# Sistema de movimento avançado
var target_position: Vector2
var is_moving: bool = false
var movement_queue: Array[Vector2] = []
var climb_target_elevation: int = 0
var is_on_slope: bool = false
var slope_angle: float = 0.0

# Timers essenciais
var attack_timer: Timer
var stamina_regen_timer: Timer
var mana_regen_timer: Timer
var status_tick_timer: Timer
var ai_update_timer: Timer

# Referências importantes
var spawn_position: Vector2
var home_area: Area2D
var current_target: Node2D
var last_seen_player_position: Vector2

# Dados de progressão
var attribute_points: int = 0
var skill_points: int = 0

# ===== INICIALIZAÇÃO =====
func _ready():
	setup_character_base()
	setup_visual_components()
	setup_combat_system()
	setup_movement_system()
	setup_status_system()
	setup_ai_system()
	
	# Inicializar stats
	current_health = max_health
	current_mana = max_mana
	current_stamina = max_stamina
	spawn_position = global_position
	
	# Aplicar configurações específicas do tipo
	apply_character_type_settings()
	
	print("🎮 Personagem retro '%s' (Nv.%d) inicializado!" % [character_name, character_level])

func setup_character_base():
	# Configurar física 2.5D
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	wall_min_slide_angle = 0.0
	floor_stop_on_slope = false
	floor_max_angle = deg_to_rad(45)
	
	# Adicionar aos grupos apropriados
	match character_category:
		CharacterCategory.PLAYER:
			add_to_group("players")
		CharacterCategory.NPC_FRIENDLY, CharacterCategory.NPC_NEUTRAL:
			add_to_group("npcs")
		CharacterCategory.NPC_HOSTILE, CharacterCategory.ENEMY_COMMON, CharacterCategory.ENEMY_ELITE:
			add_to_group("enemies")
		CharacterCategory.BOSS:
			add_to_group("bosses")
		CharacterCategory.ENVIRONMENTAL_MOB, CharacterCategory.CRITTER:
			add_to_group("environmental")

func setup_visual_components():
	# Sprite animado principal
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.name = "AnimatedSprite2D"
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST if use_pixel_perfect else CanvasItem.TEXTURE_FILTER_LINEAR
	animated_sprite.scale = sprite_scale
	add_child(animated_sprite)
	
	# Sistema de sombra para efeito 2.5D
	if cast_shadow:
		shadow_sprite = Sprite2D.new()
		shadow_sprite.name = "Shadow"
		shadow_sprite.modulate = Color(0, 0, 0, 0.3)
		shadow_sprite.z_index = -1
		# Criar textura simples de sombra
		var shadow_image = Image.create(16, 8, false, Image.FORMAT_RGBA8)
		shadow_image.fill(Color(0, 0, 0, 0.3))
		var shadow_texture = ImageTexture.new()
		shadow_texture.set_image(shadow_image)
		shadow_sprite.texture = shadow_texture
		add_child(shadow_sprite)
	
	# Carregar sprites do ambiente
	load_character_sprites()

func setup_combat_system():
	# Timer de ataque
	attack_timer = Timer.new()
	attack_timer.name = "AttackTimer"
	attack_timer.wait_time = attack_cooldown
	attack_timer.one_shot = true
	add_child(attack_timer)

func setup_movement_system():
	# Configurar colisão se não existir
	if not has_node("CollisionShape2D"):
		var collision = CollisionShape2D.new()
		collision.name = "CollisionShape2D"
		var shape = RectangleShape2D.new()
		shape.size = Vector2(16, 24)
		collision.shape = shape
		add_child(collision)

func setup_status_system():
	# Timer para regeneração de stamina
	stamina_regen_timer = Timer.new()
	stamina_regen_timer.name = "StaminaRegenTimer"
	stamina_regen_timer.wait_time = 0.5
	stamina_regen_timer.timeout.connect(_on_stamina_regen)
	add_child(stamina_regen_timer)
	stamina_regen_timer.start()
	
	# Timer para regeneração de mana
	mana_regen_timer = Timer.new()
	mana_regen_timer.name = "ManaRegenTimer"
	mana_regen_timer.wait_time = 1.0
	mana_regen_timer.timeout.connect(_on_mana_regen)
	add_child(mana_regen_timer)
	mana_regen_timer.start()
	
	# Timer para efeitos de status
	status_tick_timer = Timer.new()
	status_tick_timer.name = "StatusTickTimer"
	status_tick_timer.wait_time = 1.0
	status_tick_timer.timeout.connect(_on_status_tick)
	add_child(status_tick_timer)
	status_tick_timer.start()

func setup_ai_system():
	# Timer para atualização de IA
	ai_update_timer = Timer.new()
	ai_update_timer.name = "AIUpdateTimer"
	ai_update_timer.wait_time = 0.1  # 10 FPS para IA
	ai_update_timer.timeout.connect(_on_ai_update)
	add_child(ai_update_timer)
	
	# Só ativar IA para NPCs e inimigos
	if character_category != CharacterCategory.PLAYER:
		ai_update_timer.start()

# ===== SISTEMA DE MOVIMENTO 2.5D =====
func _physics_process(delta):
	handle_movement_physics(delta)
	update_animation_system()
	handle_elevation_changes()
	update_depth_sorting()
	update_shadow_position()

func handle_movement_physics(delta):
	# Aplicar gravidade em elevações
	if current_elevation > 0 and not is_on_floor():
		velocity.y += 980 * delta
	
	# Calcular velocidade final com modificadores
	var speed_modifier = get_movement_speed_modifier()
	var final_speed = base_speed * speed_modifier
	
	if velocity.length() > 0:
		velocity = velocity.normalized() * final_speed
		is_moving = true
		update_facing_direction()
		
		# Consumir stamina durante movimento rápido
		if velocity.length() > base_speed:
			consume_stamina(10 * delta)
	else:
		is_moving = false
		current_animation_state = "idle"
	
	# Aplicar movimento
	move_and_slide()

func get_movement_speed_modifier() -> float:
	var modifier = 1.0
	
	# Modificadores por tipo de movimento
	match movement_type:
		MovementType.SWIMMER:
			if is_in_water():
				modifier = swim_speed_modifier
		MovementType.CLIMBER:
			if is_climbing():
				modifier = climb_speed_modifier
		MovementType.FLYER:
			modifier = 1.2  # Voadoras são mais rápidas
	
	# Modificadores por elevação
	if current_elevation > 0:
		modifier *= 0.9  # Ligeiramente mais lento em elevações
	
	# Modificadores por status
	for effect in status_effects:
		match effect:
			"slow":
				modifier *= 0.5
			"haste":
				modifier *= 1.5
			"paralyzed":
				modifier = 0.0
			"rooted":
				modifier = 0.0
	
	# Modificadores por slope
	if is_on_slope:
		if slope_angle > 0:  # Subindo
			modifier *= 0.8
		else:  # Descendo
			modifier *= 1.1
	
	return modifier

func update_facing_direction():
	if velocity.length() > 0:
		facing_direction = velocity.normalized()

func handle_elevation_changes():
	# Verificar colisões com rampas e escadas
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		
		# Verificar rampas
		if collider.has_method("get_slope_angle"):
			slope_angle = collider.get_slope_angle()
			is_on_slope = abs(slope_angle) > 0.1
			
			# Atualizar animação baseada na rampa
			if is_on_slope and is_moving:
				current_animation_state = "slope_up" if slope_angle > 0 else "slope_down"
		
		# Verificar escadas
		if collider.has_method("get_elevation_change"):
			var elevation_change = collider.get_elevation_change()
			if elevation_change != 0:
				change_elevation(elevation_change)
				current_animation_state = "climb_up" if elevation_change > 0 else "climb_down"

func change_elevation(change: int):
	var new_elevation = current_elevation + change
	if new_elevation >= ElevationLayer.UNDERGROUND and new_elevation <= ElevationLayer.SKY_LEVEL:
		current_elevation = new_elevation
		elevation_changed.emit(current_elevation)

func update_depth_sorting():
	if depth_sorting:
		# Z-index baseado na posição Y e elevação
		z_index = int(global_position.y) + (current_elevation * 1000)

func update_shadow_position():
	if shadow_sprite:
		# Ajustar sombra baseada na elevação
		shadow_sprite.position.y = current_elevation * 2
		shadow_sprite.modulate.a = max(0.1, 0.3 - (current_elevation * 0.05))

# ===== SISTEMA DE ANIMAÇÃO =====
func update_animation_system():
	var animation_name = get_current_animation_name()
	
	if animation_name != animated_sprite.animation:
		animation_state_changed.emit(animation_name)
		if animated_sprite.sprite_frames and animated_sprite.sprite_frames.has_animation(animation_name):
			animated_sprite.play(animation_name)

func get_current_animation_name() -> String:
	var direction_suffix = get_direction_suffix()
	var state_prefix = current_animation_state
	
	# Estados especiais sobrescrevem movimento
	if current_animation_state in ["attack", "cast_spell", "death", "interact"]:
		return state_prefix + "_" + direction_suffix
	
	# Estados de movimento
	if is_moving:
		if velocity.length() > base_speed * 1.2:
			state_prefix = "run"
		else:
			state_prefix = "walk"
	else:
		state_prefix = "idle"
	
	return state_prefix + "_" + direction_suffix

func get_direction_suffix() -> String:
	# Converter facing_direction para uma das 8 direções
	var angle = atan2(facing_direction.y, facing_direction.x)
	var degrees = rad_to_deg(angle)
	
	if degrees < 0:
		degrees += 360
	
	# Mapear para direções
	if degrees >= 337.5 or degrees < 22.5:
		return "east"
	elif degrees >= 22.5 and degrees < 67.5:
		return "south_east"
	elif degrees >= 67.5 and degrees < 112.5:
		return "south"
	elif degrees >= 112.5 and degrees < 157.5:
		return "south_west"
	elif degrees >= 157.5 and degrees < 202.5:
		return "west"
	elif degrees >= 202.5 and degrees < 247.5:
		return "north_west"
	elif degrees >= 247.5 and degrees < 292.5:
		return "north"
	else:  # 292.5 to 337.5
		return "north_east"

# ===== SISTEMA DE COMBATE =====
func attack(target: Node2D = null) -> bool:
	if attack_timer.time_left > 0:
		return false
	
	if not consume_stamina(20):
		return false
	
	attack_timer.start()
	current_animation_state = "attack"
	
	# Encontrar alvo se não especificado
	if not target:
		target = find_nearest_enemy()
	
	if target and target.has_method("take_damage"):
		var damage = calculate_damage()
		# Aplicar dano após delay da animação
		get_tree().create_timer(0.3).timeout.connect(func(): target.take_damage(damage, self))
	
	return true

func take_damage(amount: int, attacker: Node2D = null):
	# Verificar imunidades
	if "damage" in immunities:
		show_floating_text("IMUNE!", Color.CYAN)
		return
	
	# Chance de esquiva
	if randf() < dodge_chance:
		show_floating_text("ESQUIVOU!", Color.YELLOW)
		return
	
	# Calcular dano final
	var final_damage = max(1, amount - base_defense)
	
	# Chance de crítico do atacante
	if attacker and attacker.has_method("get_critical_chance"):
		if randf() < attacker.get_critical_chance():
			final_damage *= 2
			show_floating_text("CRÍTICO!", Color.RED)
	
	current_health -= final_damage
	health_changed.emit(current_health, max_health)
	show_floating_text(str(final_damage), Color.RED)
	
	# Adicionar efeito de hit
	add_status_effect("hit_stun", 0.2)
	
	# Verificar morte
	if current_health <= 0:
		die()

func die():
	current_animation_state = "death"
	velocity = Vector2.ZERO
	
	# Remover da IA
	if ai_update_timer:
		ai_update_timer.stop()
	
	character_died.emit()
	handle_death()

func calculate_damage() -> int:
	var damage = base_damage
	
	# Bônus por nível
	damage += character_level * 2
	
	# Modificadores de status
	for buff in active_buffs:
		if buff == "strength":
			damage = int(damage * 1.5)
		elif buff == "rage":
			damage = int(damage * 2.0)
	
	return damage

# ===== SISTEMA DE STATUS =====
func add_status_effect(effect: String, duration: float = 5.0):
	if effect in immunities:
		return
	
	if effect not in status_effects:
		status_effects.append(effect)
		status_effect_added.emit(effect)
		
		# Aplicar efeitos imediatos
		apply_status_effect(effect)
		
		# Timer para remoção
		if duration > 0:
			var timer = Timer.new()
			timer.wait_time = duration
			timer.one_shot = true
			timer.timeout.connect(func(): remove_status_effect(effect))
			add_child(timer)
			timer.start()

func remove_status_effect(effect: String):
	if effect in status_effects:
		status_effects.erase(effect)
		status_effect_removed.emit(effect)
		remove_status_effect_properties(effect)

func apply_status_effect(effect: String):
	match effect:
		"poison":
			active_debuffs["poison"] = true
		"regen":
			active_buffs["regen"] = true
		"haste":
			active_buffs["haste"] = true
		"slow":
			active_debuffs["slow"] = true
		"paralyzed":
			active_debuffs["paralyzed"] = true
		"hit_stun":
			velocity = Vector2.ZERO

func remove_status_effect_properties(effect: String):
	active_buffs.erase(effect)
	active_debuffs.erase(effect)

func heal(amount: int):
	current_health = min(max_health, current_health + amount)
	health_changed.emit(current_health, max_health)
	show_floating_text("+" + str(amount), Color.GREEN)

func restore_mana(amount: int):
	current_mana = min(max_mana, current_mana + amount)
	mana_changed.emit(current_mana, max_mana)

func consume_mana(amount: int) -> bool:
	if current_mana >= amount:
		current_mana -= amount
		mana_changed.emit(current_mana, max_mana)
		return true
	return false

func consume_stamina(amount: float) -> bool:
	if current_stamina >= amount:
		current_stamina -= amount
		stamina_changed.emit(int(current_stamina), max_stamina)
		return true
	return false

# ===== SISTEMA DE IA =====
func _on_ai_update():
	if character_category == CharacterCategory.PLAYER:
		return
	
	update_ai_behavior()

func update_ai_behavior():
	# Override em classes específicas
	pass

# ===== CALLBACKS DE TIMERS =====
func _on_stamina_regen():
	if current_stamina < max_stamina and current_animation_state == "idle":
		current_stamina = min(max_stamina, current_stamina + 5)
		stamina_changed.emit(int(current_stamina), max_stamina)

func _on_mana_regen():
	if current_mana < max_mana:
		var regen_amount = 2
		if "mana_regen" in active_buffs:
			regen_amount *= 2
		current_mana = min(max_mana, current_mana + regen_amount)
		mana_changed.emit(current_mana, max_mana)

func _on_status_tick():
	for effect in status_effects:
		match effect:
			"poison":
				take_damage(5)
			"regen":
				heal(3)
			"burning":
				take_damage(8)
			"bleeding":
				take_damage(3)

# ===== UTILIDADES =====
func load_character_sprites():
	# Sistema básico de sprites - override em classes específicas
	if animated_sprite:
		# Criar sprite frames básico se não existir
		if not animated_sprite.sprite_frames:
			animated_sprite.sprite_frames = SpriteFrames.new()
			
		# Adicionar animações básicas
		setup_basic_animations()

func setup_basic_animations():
	# Configurar animações básicas para o personagem
	var sprite_frames = animated_sprite.sprite_frames
	
	# Criar animação idle padrão
	if not sprite_frames.has_animation("idle_south"):
		sprite_frames.add_animation("idle_south")
		
		# Criar textura básica simples
		var basic_texture = create_basic_character_texture()
		sprite_frames.add_frame("idle_south", basic_texture)

func create_basic_character_texture() -> ImageTexture:
	# Criar uma textura básica 16x16 para personagem
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Desenhar um personagem básico
	# Cabeça
	for y in range(2, 6):
		for x in range(6, 10):
			image.set_pixel(x, y, Color(0.9, 0.8, 0.7))  # Pele
	
	# Corpo
	for y in range(6, 12):
		for x in range(5, 11):
			image.set_pixel(x, y, Color(0.3, 0.3, 0.8))  # Roupa azul
	
	# Pernas
	for y in range(12, 16):
		for x in range(6, 10):
			image.set_pixel(x, y, Color(0.2, 0.2, 0.2))  # Calças escuras
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func get_character_type_enum():
	# Override em classes específicas
	return 0  # Default

func apply_character_type_settings():
	# Override em classes específicas
	pass

func show_floating_text(text: String, color: Color):
	var label = Label.new()
	label.text = text
	label.modulate = color
	label.position = global_position + Vector2(randf_range(-16, 16), -32)
	get_parent().add_child(label)
	
	var tween = create_tween()
	tween.parallel().tween_property(label, "position", label.position + Vector2(0, -32), 1.0)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 1.0)
	tween.tween_callback(label.queue_free)

func find_nearest_enemy() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies" if character_category == CharacterCategory.PLAYER else "players")
	var nearest = null
	var nearest_distance = detection_range
	
	for enemy in enemies:
		var distance = global_position.distance_to(enemy.global_position)
		if distance < nearest_distance:
			nearest = enemy
			nearest_distance = distance
	
	return nearest

func is_in_water() -> bool:
	# Implementar detecção de água
	return false

func is_climbing() -> bool:
	# Implementar detecção de escalada
	return current_animation_state in ["climb_up", "climb_down"]

func get_critical_chance() -> float:
	return critical_chance

# ===== MÉTODOS VIRTUAIS =====
func handle_death():
	# Override em classes específicas
	pass

func get_character_info() -> Dictionary:
	return {
		"name": character_name,
		"category": CharacterCategory.keys()[character_category],
		"level": character_level,
		"health": current_health,
		"max_health": max_health,
		"mana": current_mana,
		"max_mana": max_mana,
		"stamina": int(current_stamina),
		"max_stamina": max_stamina,
		"elevation": current_elevation,
		"status_effects": status_effects,
		"position": global_position
	}
