# ===== PERSONAGEM HERÓI RETRO =====
# Personagem de exemplo com visual dos anos 90/2000
# Inclui animações, sprites pixelizados e efeitos retro

extends CharacterBody2D
class_name RetroHero

# Propriedades do personagem
@export var move_speed: float = 150.0
@export var run_multiplier: float = 1.5
@export var health: int = 100
@export var max_health: int = 100
@export var level: int = 1

# Componentes visuais
var sprite: Sprite2D
var animated_sprite: AnimatedSprite2D
var collision_shape: CollisionShape2D

# Estados
enum State { IDLE, WALKING, RUNNING, ATTACKING, DEAD }
var current_state: State = State.IDLE
var facing_direction: Vector2 = Vector2.RIGHT

func _ready():
	name = "RetroHero"
	setup_character_visuals()
	setup_collision()
	setup_animations()
	connect_effects()

func setup_character_visuals():
	# Criar sprite animado
	animated_sprite = AnimatedSprite2D.new()
	animated_sprite.name = "AnimatedSprite"
	add_child(animated_sprite)
	
	# Criar SpriteFrames programaticamente (simulando sprites retro)
	var sprite_frames = SpriteFrames.new()
	
	# Criar texture básica para o herói (placeholder retro)
	var texture = create_retro_hero_texture()
	
	# Animação IDLE
	sprite_frames.add_animation("idle")
	sprite_frames.set_animation_loop("idle", true)
	sprite_frames.set_animation_speed("idle", 2.0)
	sprite_frames.add_frame("idle", texture)
	
	# Animação WALK
	sprite_frames.add_animation("walk")
	sprite_frames.set_animation_loop("walk", true)
	sprite_frames.set_animation_speed("walk", 6.0)
	for i in range(4):
		var walk_texture = create_retro_hero_walk_frame(i)
		sprite_frames.add_frame("walk", walk_texture)
	
	# Animação ATTACK
	sprite_frames.add_animation("attack")
	sprite_frames.set_animation_loop("attack", false)
	sprite_frames.set_animation_speed("attack", 8.0)
	for i in range(3):
		var attack_texture = create_retro_hero_attack_frame(i)
		sprite_frames.add_frame("attack", attack_texture)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle"
	animated_sprite.scale = Vector2(1.5, 1.5)  # Escala ajustada para sprites 32x32

func create_retro_hero_texture() -> ImageTexture:
	# Criar uma imagem 32x32 pixels para melhor detalhamento (estilo dos exemplos)
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	
	# Paleta de cores inspirada nos exemplos de aventureiro
	var skin_color = Color(0.95, 0.8, 0.65)      # Tom de pele mais claro
	var hair_color = Color(0.8, 0.6, 0.2)        # Cabelo loiro/castanho claro  
	var tunic_green = Color(0.2, 0.6, 0.3)       # Verde da túnica (estilo Link)
	var tunic_dark = Color(0.15, 0.45, 0.2)      # Verde escuro para sombras
	var belt_brown = Color(0.4, 0.25, 0.1)       # Marrom do cinto
	var boot_brown = Color(0.3, 0.2, 0.1)        # Marrom das botas
	var metal_color = Color(0.7, 0.7, 0.8)       # Cor metálica para detalhes
	
	# Desenhar o herói no estilo dos exemplos (mais detalhado)
	_draw_hero_outline(image)
	_draw_hero_head(image, skin_color, hair_color)
	_draw_hero_tunic(image, tunic_green, tunic_dark)
	_draw_hero_belt_and_details(image, belt_brown, metal_color)
	_draw_hero_legs_and_boots(image, tunic_green, boot_brown)
	_draw_hero_arms(image, skin_color, tunic_green)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func _draw_hero_outline(image: Image):
	# Desenhar contorno escuro (estilo pixel art clássico)
	var outline_color = Color(0.1, 0.1, 0.1)
	
	# Contorno da cabeça
	var head_outline = [
		[12,6], [13,6], [14,6], [15,6], [16,6], [17,6], [18,6], [19,6],
		[11,7], [20,7], [10,8], [21,8], [10,9], [21,9], [10,10], [21,10],
		[11,11], [20,11], [12,12], [19,12]
	]
	
	for point in head_outline:
		if point[0] >= 0 and point[0] < 32 and point[1] >= 0 and point[1] < 32:
			image.set_pixel(point[0], point[1], outline_color)

func _draw_hero_head(image: Image, skin_color: Color, hair_color: Color):
	# Rosto
	for x in range(12, 20):
		for y in range(7, 12):
			image.set_pixel(x, y, skin_color)
	
	# Cabelo (estilo aventureiro clássico)
	var hair_pixels = [
		# Franja
		[13,6], [14,6], [15,6], [16,6], [17,6], [18,6],
		[12,7], [13,7], [14,7], [15,7], [16,7], [17,7], [18,7], [19,7],
		[11,8], [12,8], [19,8], [20,8],
		[11,9], [20,9]
	]
	
	for point in hair_pixels:
		if point[0] >= 0 and point[0] < 32 and point[1] >= 0 and point[1] < 32:
			image.set_pixel(point[0], point[1], hair_color)
	
	# Olhos
	image.set_pixel(14, 9, Color.BLACK)
	image.set_pixel(17, 9, Color.BLACK)

func _draw_hero_tunic(image: Image, tunic_green: Color, tunic_dark: Color):
	# Túnica principal
	for x in range(11, 21):
		for y in range(12, 24):
			image.set_pixel(x, y, tunic_green)
	
	# Sombras na túnica
	for x in range(18, 21):
		for y in range(13, 23):
			image.set_pixel(x, y, tunic_dark)
	
	# Detalhes da gola
	for x in range(13, 19):
		image.set_pixel(x, 12, tunic_dark)

func _draw_hero_belt_and_details(image: Image, belt_brown: Color, metal_color: Color):
	# Cinto
	for x in range(11, 21):
		for y in range(19, 21):
			image.set_pixel(x, y, belt_brown)
	
	# Fivela do cinto
	for x in range(15, 17):
		for y in range(19, 21):
			image.set_pixel(x, y, metal_color)

func _draw_hero_legs_and_boots(image: Image, tunic_color: Color, boot_brown: Color):
	# Pernas (calças/túnica estendida)
	for x in range(12, 20):
		for y in range(21, 27):
			image.set_pixel(x, y, tunic_color)
	
	# Botas
	for x in range(11, 21):
		for y in range(27, 31):
			image.set_pixel(x, y, boot_brown)
	
	# Detalhes das botas
	for x in range(11, 21):
		image.set_pixel(x, 29, boot_brown.darkened(0.3))

func _draw_hero_arms(image: Image, skin_color: Color, tunic_color: Color):
	# Braço esquerdo
	for x in range(8, 11):
		for y in range(14, 22):
			image.set_pixel(x, y, skin_color)
	
	# Braço direito  
	for x in range(21, 24):
		for y in range(14, 22):
			image.set_pixel(x, y, skin_color)
	
	# Mangas da túnica
	for x in range(9, 11):
		for y in range(13, 16):
			image.set_pixel(x, y, tunic_color)
	
	for x in range(21, 23):
		for y in range(13, 16):
			image.set_pixel(x, y, tunic_color)

func create_retro_hero_walk_frame(frame_index: int) -> ImageTexture:
	var base_texture = create_retro_hero_texture()
	var image = base_texture.get_image()
	
	# Criar frames de caminhada mais dinâmicos baseados nos exemplos
	var tunic_green = Color(0.2, 0.6, 0.3)
	var boot_brown = Color(0.3, 0.2, 0.1)
	var skin_color = Color(0.95, 0.8, 0.65)
	
	# Limpar pernas e pés para redesenhar
	for x in range(8, 24):
		for y in range(21, 32):
			image.set_pixel(x, y, Color.TRANSPARENT)
	
	match frame_index:
		0:  # Frame neutro
			_draw_hero_legs_and_boots(image, tunic_green, boot_brown)
		
		1:  # Perna esquerda à frente
			_draw_walking_frame_left_forward(image, tunic_green, boot_brown)
		
		2:  # Frame neutro (espelhado)
			_draw_hero_legs_and_boots(image, tunic_green, boot_brown)
		
		3:  # Perna direita à frente
			_draw_walking_frame_right_forward(image, tunic_green, boot_brown)
	
	# Adicionar movimento sutil aos braços
	_animate_arms_walking(image, frame_index, skin_color, tunic_green)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func _draw_walking_frame_left_forward(image: Image, tunic_color: Color, boot_brown: Color):
	# Perna esquerda à frente
	for x in range(10, 14):
		for y in range(20, 27):
			image.set_pixel(x, y, tunic_color)
	
	# Perna direita atrás
	for x in range(16, 20):
		for y in range(22, 28):
			image.set_pixel(x, y, tunic_color)
	
	# Botas
	for x in range(9, 15):
		for y in range(27, 31):
			image.set_pixel(x, y, boot_brown)
	
	for x in range(15, 21):
		for y in range(28, 32):
			image.set_pixel(x, y, boot_brown)

func _draw_walking_frame_right_forward(image: Image, tunic_color: Color, boot_brown: Color):
	# Perna direita à frente
	for x in range(18, 22):
		for y in range(20, 27):
			image.set_pixel(x, y, tunic_color)
	
	# Perna esquerda atrás  
	for x in range(12, 16):
		for y in range(22, 28):
			image.set_pixel(x, y, tunic_color)
	
	# Botas
	for x in range(17, 23):
		for y in range(27, 31):
			image.set_pixel(x, y, boot_brown)
	
	for x in range(11, 17):
		for y in range(28, 32):
			image.set_pixel(x, y, boot_brown)

func _animate_arms_walking(image: Image, frame_index: int, skin_color: Color, _tunic_color: Color):
	# Limpar braços para redesenhar
	for x in range(6, 26):
		for y in range(13, 22):
			if x < 11 or x > 20:  # Apenas áreas dos braços
				image.set_pixel(x, y, Color.TRANSPARENT)
	
	var arm_offset = 0
	if frame_index == 1 or frame_index == 3:
		arm_offset = -1 if frame_index == 1 else 1
	
	# Redesenhar braços com movimento
	# Braço esquerdo
	for x in range(8, 11):
		for y in range(14 + arm_offset, 22 + arm_offset):
			if y >= 0 and y < 32:
				image.set_pixel(x, y, skin_color)
	
	# Braço direito
	for x in range(21, 24):
		for y in range(14 - arm_offset, 22 - arm_offset):
			if y >= 0 and y < 32:
				image.set_pixel(x, y, skin_color)

func create_retro_hero_attack_frame(frame_index: int) -> ImageTexture:
	var base_texture = create_retro_hero_texture()
	var image = base_texture.get_image()
	
	# Cores para animação de ataque
	var skin_color = Color(0.95, 0.8, 0.65)
	var sword_blade = Color(0.9, 0.9, 0.95)
	var sword_handle = Color(0.4, 0.25, 0.1)
	var _tunic_green = Color(0.2, 0.6, 0.3)
	
	# Limpar braço direito para redesenhar
	for x in range(21, 32):
		for y in range(10, 25):
			image.set_pixel(x, y, Color.TRANSPARENT)
	
	match frame_index:
		0:  # Preparar ataque - braço levantado
			_draw_attack_frame_prepare(image, skin_color, sword_blade, sword_handle)
		
		1:  # Atacar - espada estendida  
			_draw_attack_frame_strike(image, skin_color, sword_blade, sword_handle)
			_add_attack_effect(image)
		
		2:  # Finalizar - braço abaixando
			_draw_attack_frame_finish(image, skin_color, sword_blade, sword_handle)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func _draw_attack_frame_prepare(image: Image, skin_color: Color, sword_blade: Color, sword_handle: Color):
	# Braço direito levantado
	for x in range(21, 24):
		for y in range(10, 16):
			image.set_pixel(x, y, skin_color)
	
	# Espada na posição preparatória
	for x in range(24, 26):
		for y in range(8, 14):
			image.set_pixel(x, y, sword_blade)
	
	# Cabo da espada
	for x in range(23, 25):
		for y in range(12, 15):
			image.set_pixel(x, y, sword_handle)

func _draw_attack_frame_strike(image: Image, skin_color: Color, sword_blade: Color, sword_handle: Color):
	# Braço direito estendido horizontalmente
	for x in range(21, 27):
		for y in range(14, 17):
			image.set_pixel(x, y, skin_color)
	
	# Espada estendida (maior)
	for x in range(25, 31):
		for y in range(13, 16):
			image.set_pixel(x, y, sword_blade)
	
	# Cabo da espada
	for x in range(23, 26):
		for y in range(14, 16):
			image.set_pixel(x, y, sword_handle)

func _draw_attack_frame_finish(image: Image, skin_color: Color, sword_blade: Color, sword_handle: Color):
	# Braço direito abaixando
	for x in range(22, 25):
		for y in range(16, 22):
			image.set_pixel(x, y, skin_color)
	
	# Espada na posição final
	for x in range(24, 27):
		for y in range(18, 24):
			image.set_pixel(x, y, sword_blade)
	
	# Cabo da espada
	for x in range(23, 25):
		for y in range(20, 23):
			image.set_pixel(x, y, sword_handle)

func _add_attack_effect(image: Image):
	# Adicionar efeito de brilho/impacto
	var effect_color = Color(1.0, 1.0, 0.8, 0.7)  # Amarelo claro brilhante
	
	# Linhas de movimento/impacto
	var effect_points = [
		[28, 12], [29, 13], [30, 14], [31, 15],
		[27, 13], [28, 14], [29, 15],
		[26, 14], [27, 15], [28, 16]
	]
	
	for point in effect_points:
		if point[0] < 32 and point[1] < 32:
			image.set_pixel(point[0], point[1], effect_color)

func setup_collision():
	collision_shape = CollisionShape2D.new()
	collision_shape.name = "CollisionShape2D"
	
	var shape = RectangleShape2D.new()
	shape.size = Vector2(24, 40)  # Ajustado para o novo tamanho 32x32
	collision_shape.shape = shape
	
	add_child(collision_shape)

func setup_animations():
	# Conectar sinais de animação
	animated_sprite.animation_finished.connect(_on_animation_finished)

func connect_effects():
	# Sistema de efeitos removido - mantido para compatibilidade
	print("Sistema de efeitos removido - usando sistema simplificado")
	print("⚠️ Sistema de efeitos não encontrado - modo básico ativo")

func _physics_process(delta):
	handle_input()
	update_movement(delta)
	update_animations()

func handle_input():
	var input_direction = Vector2.ZERO
	
	if Input.is_action_pressed("ui_right"):
		input_direction.x += 1
	if Input.is_action_pressed("ui_left"):
		input_direction.x -= 1
	if Input.is_action_pressed("ui_down"):
		input_direction.y += 1
	if Input.is_action_pressed("ui_up"):
		input_direction.y -= 1
	
	# Ataque
	if Input.is_action_just_pressed("ui_accept") and current_state != State.ATTACKING:
		perform_attack()
		return
	
	# Determinar estado baseado no input
	if input_direction != Vector2.ZERO:
		facing_direction = input_direction.normalized()
		
		if Input.is_action_pressed("ui_select"):  # Correr
			current_state = State.RUNNING
		else:
			current_state = State.WALKING
	else:
		if current_state != State.ATTACKING:
			current_state = State.IDLE

func update_movement(delta):
	match current_state:
		State.WALKING:
			velocity = facing_direction * move_speed
		State.RUNNING:
			velocity = facing_direction * move_speed * run_multiplier
			# Efeito de poeira ao correr
			if randf() < 0.3:
				create_dust_effect()
		State.IDLE, State.ATTACKING:
			velocity = velocity.move_toward(Vector2.ZERO, move_speed * 3 * delta)
	
	move_and_slide()
	
	# Virar sprite baseado na direção
	if facing_direction.x != 0:
		animated_sprite.flip_h = facing_direction.x < 0

func update_animations():
	match current_state:
		State.IDLE:
			if animated_sprite.animation != "idle":
				animated_sprite.play("idle")
		State.WALKING, State.RUNNING:
			if animated_sprite.animation != "walk":
				animated_sprite.play("walk")
				# Ajustar velocidade da animação baseada na velocidade
				if current_state == State.RUNNING:
					animated_sprite.speed_scale = 1.5
				else:
					animated_sprite.speed_scale = 1.0
		State.ATTACKING:
			if animated_sprite.animation != "attack":
				animated_sprite.play("attack")

func perform_attack():
	current_state = State.ATTACKING
	
	# Efeito visual de ataque simplificado
	print("⚔️ Herói atacou!")

func _on_animation_finished():
	if animated_sprite.animation == "attack":
		current_state = State.IDLE

func create_dust_effect():
	# Efeito de poeira simplificado
	print("💨 Efeito de poeira criado")

# Função adicional para criar variações do herói
func create_hero_variant(variant_type: String) -> ImageTexture:
	match variant_type:
		"armored":
			return create_armored_hero_texture()
		"mage":
			return create_mage_hero_texture()
		"archer":
			return create_archer_hero_texture()
		_:
			return create_retro_hero_texture()

func create_armored_hero_texture() -> ImageTexture:
	var base_texture = create_retro_hero_texture()
	var image = base_texture.get_image()
	
	# Adicionar armadura
	var armor_color = Color(0.6, 0.6, 0.7)  # Cinza metálico
	var armor_highlight = Color(0.8, 0.8, 0.9)  # Brilho metálico
	
	# Peitoral da armadura
	for x in range(12, 20):
		for y in range(13, 19):
			image.set_pixel(x, y, armor_color)
	
	# Detalhes brilhantes
	for x in range(13, 19):
		image.set_pixel(x, 14, armor_highlight)
		image.set_pixel(x, 17, armor_highlight)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func create_mage_hero_texture() -> ImageTexture:
	var base_texture = create_retro_hero_texture()
	var image = base_texture.get_image()
	
	# Modificar para robes de mago
	var robe_color = Color(0.2, 0.2, 0.6)  # Azul escuro
	var robe_accent = Color(0.4, 0.3, 0.8)  # Roxo
	
	# Substituir túnica por robe
	for x in range(11, 21):
		for y in range(12, 28):
			image.set_pixel(x, y, robe_color)
	
	# Detalhes místicos
	for x in range(13, 19):
		for y in range(15, 25):
			if (x + y) % 3 == 0:
				image.set_pixel(x, y, robe_accent)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func create_archer_hero_texture() -> ImageTexture:
	var base_texture = create_retro_hero_texture()
	var image = base_texture.get_image()
	
	# Adicionar arco nas costas
	var wood_color = Color(0.4, 0.25, 0.1)
	var string_color = Color(0.8, 0.8, 0.6)
	
	# Arco
	for y in range(8, 18):
		image.set_pixel(9, y, wood_color)
		image.set_pixel(23, y, wood_color)
	
	# Corda do arco
	image.set_pixel(10, 10, string_color)
	image.set_pixel(10, 15, string_color)
	image.set_pixel(22, 10, string_color)
	image.set_pixel(22, 15, string_color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func take_damage(amount: int):
	health = max(0, health - amount)
	
	# Efeito visual de dano simplificado
	print("💔 Herói recebeu %d de dano" % amount)
	
	if health <= 0:
		die()

func heal(amount: int):
	health = min(max_health, health + amount)
	
	# Efeito visual de cura simplificado
	print("💚 Herói curou %d de vida" % amount)

func level_up():
	level += 1
	
	# Efeito de level up simplificado
	print("⭐ Herói subiu para o nível %d!" % level)

func die():
	current_state = State.DEAD
	
	# Efeito de morte simplificado
	var tween = create_tween()
	tween.tween_property(animated_sprite, "modulate:a", 0.0, 1.0)
	
	print("💀 Herói morreu!")

# Getters para integração com outros sistemas
func get_character_position() -> Vector2:
	return global_position

func get_character_direction() -> Vector2:
	return facing_direction

func get_character_state() -> String:
	return State.keys()[current_state]
