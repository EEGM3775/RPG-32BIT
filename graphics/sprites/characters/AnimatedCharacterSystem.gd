# ===== SISTEMA DE PERSONAGENS ANIMADOS 2.5D ESTILO RETRO =====
# Sistema completo para criação de personagens com múltiplas animações
# Estilo 16/32 bits dos anos 90/2000 com sensação 2.5D

extends Node
class_name AnimatedCharacterSystem

# ===== REFERÊNCIAS DOS SISTEMAS =====
var MainCharacterSystem = preload("res://graphics/sprites/characters/MainCharacterSystem.gd")
var CaveCharacterSystem = preload("res://graphics/sprites/characters/CaveCharacterSystem.gd")
var CityCharacterSystem = preload("res://graphics/sprites/characters/CityCharacterSystem.gd")
var DesertCharacterSystem = preload("res://graphics/sprites/characters/DesertCharacterSystem.gd")
var ForestCharacterSystem = preload("res://graphics/sprites/characters/ForestCharacterSystem.gd")
var LavaCharacterSystem = preload("res://graphics/sprites/characters/LavaCharacterSystem.gd")
var MountainCharacterSystem = preload("res://graphics/sprites/characters/MountainCharacterSystem.gd")
var SnowCharacterSystem = preload("res://graphics/sprites/characters/SnowCharacterSystem.gd")
var SwampCharacterSystem = preload("res://graphics/sprites/characters/SwampCharacterSystem.gd")

# ===== CONSTANTES E CONFIGURAÇÕES =====
const SPRITE_WIDTH = 32
const SPRITE_HEIGHT = 48
const FRAMES_PER_ANIMATION = 4
const ANIMATION_SPEED = 8.0  # FPS das animações

# Direções para animações 2.5D (8 direções)
enum Direction {
	SOUTH,      # Para baixo
	SOUTH_WEST, # Diagonal inferior esquerda
	WEST,       # Esquerda
	NORTH_WEST, # Diagonal superior esquerda
	NORTH,      # Para cima
	NORTH_EAST, # Diagonal superior direita
	EAST,       # Direita
	SOUTH_EAST  # Diagonal inferior direita
}

# Estados de animação
enum AnimationState {
	IDLE,
	WALK,
	RUN,
	CLIMB_UP,    # Subindo escada/escalada
	CLIMB_DOWN,  # Descendo escada
	SLOPE_UP,    # Subindo rampa
	SLOPE_DOWN,  # Descendo rampa
	ATTACK,
	CAST_SPELL,
	DEATH,
	INTERACT
}

# Tipos de personagens por ambiente
enum CharacterType {
	# PRINCIPAIS
	PLAYER_WARRIOR,
	PLAYER_MAGE,
	PLAYER_ROGUE,
	PLAYER_ARCHER,
	
	# CIDADE
	CITY_GUARD,
	CITY_MERCHANT,
	CITY_NOBLE,
	CITY_BEGGAR,
	CITY_CHILD,
	CITY_ELDER,
	CITY_BLACKSMITH,
	CITY_PRIEST,
	
	# FLORESTA
	FOREST_ELF,
	FOREST_RANGER,
	FOREST_DRUID,
	FOREST_BANDIT,
	FOREST_WOLF,
	FOREST_BEAR,
	FOREST_FAIRY,
	FOREST_TREANT,
	FOREST_RABBIT,
	FOREST_BIRD,
	FOREST_OWL,
	FOREST_SQUIRREL,
	
	# PANTANO
	SWAMP_WITCH,
	SWAMP_TROLL,
	SWAMP_LIZARDMAN,
	SWAMP_WILL_O_WISP,
	SWAMP_CROCODILE,
	SWAMP_SHAMAN,
	SWAMP_SLIME,
	SWAMP_FROG,
	SWAMP_SNAKE,
	SWAMP_GAS_SPIRIT,
	SWAMP_MUDMAN,
	SWAMP_BOG_BEAST,
	
	# CAVERNA
	CAVE_DWARF,
	CAVE_GOBLIN,
	CAVE_ORC,
	CAVE_BAT,
	CAVE_SPIDER,
	CAVE_CRYSTAL_GOLEM,
	CAVE_MINER,
	CAVE_SLIME,
	CAVE_WORM,
	CAVE_MUSHROOM_MAN,
	CAVE_CRYSTAL_SPIRIT,
	
	# DESERTO
	DESERT_NOMAD,
	DESERT_SULTAN,
	DESERT_SNAKE,
	DESERT_SCORPION,
	DESERT_DJINN,
	DESERT_MUMMY,
	DESERT_CAMEL_RIDER,
	DESERT_VULTURE,
	DESERT_SAND_WORM,
	DESERT_CACTUS_MAN,
	DESERT_MIRAGE_SPIRIT,
	DESERT_SAND_GOLEM,
	DESERT_BANDIT,
	
	# DUNGEON (CHEFES)
	DUNGEON_SKELETON_KING,
	DUNGEON_DRAGON,
	DUNGEON_LICH,
	DUNGEON_DEMON_LORD,
	DUNGEON_MINOTAUR,
	DUNGEON_GARGOYLE,
	DUNGEON_NECROMANCER,
	DUNGEON_SHADOW_BEAST,
	DUNGEON_CURSED_KNIGHT,
	DUNGEON_SOUL_REAPER,
	DUNGEON_BONE_DRAGON,
	
	# MONTANHA
	MOUNTAIN_GIANT,
	MOUNTAIN_EAGLE,
	MOUNTAIN_CLIMBER,
	MOUNTAIN_YETI,
	MOUNTAIN_DWARF_WARRIOR,
	MOUNTAIN_STONE_GOLEM,
	MOUNTAIN_GRIFFIN,
	MOUNTAIN_AVALANCHE_SPIRIT,
	MOUNTAIN_ROCK_TROLL,
	MOUNTAIN_WIND_ELEMENTAL,
	MOUNTAIN_CRYSTAL_DRAGON,
	
	# ÁREA DE NEVE
	SNOW_VIKING,
	SNOW_POLAR_BEAR,
	SNOW_ICE_WIZARD,
	SNOW_WOLF,
	SNOW_MAMMOTH,
	SNOW_ICE_QUEEN,
	SNOW_PENGUIN,
	SNOW_ICE_TROLL,
	SNOW_FROST_ELEMENTAL,
	SNOW_BLIZZARD_SPIRIT,
	SNOW_ICE_GOLEM,
	SNOW_ARCTIC_FOX,
	SNOW_WALRUS,
	
	# ÁREA DE LAVA
	LAVA_FIRE_DEMON,
	LAVA_SALAMANDER,
	LAVA_PHOENIX,
	LAVA_FIRE_ELEMENTAL,
	LAVA_VOLCANIC_GOLEM,
	LAVA_FIRE_MAGE,
	LAVA_MOLTEN_SLIME,
	LAVA_FLAME_SPRITE,
	LAVA_MAGMA_WORM,
	LAVA_FIRE_BAT,
	LAVA_CINDER_BEAST,
	LAVA_OBSIDIAN_GOLEM,
	LAVA_VOLCANO_SPIRIT
}

# ===== FUNÇÕES PRINCIPAIS =====

# Criar um personagem animado completo
static func create_animated_character(char_type: CharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	# Configurar textura filtering para pixel art
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Criar todas as animações para o personagem
	_create_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

# Criar todas as animações necessárias para um personagem
static func _create_character_animations(sprite_frames: SpriteFrames, char_type: CharacterType):
	# Para cada estado de animação
	for state in AnimationState.values():
		var state_name = AnimationState.keys()[state].to_lower()
		
		# Para cada direção (8 direções para movimento 2.5D)
		for dir in Direction.values():
			var dir_name = Direction.keys()[dir].to_lower()
			var animation_name = state_name + "_" + dir_name
			
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, ANIMATION_SPEED)
			sprite_frames.set_animation_loop(animation_name, state != AnimationState.DEATH)
			
			# Criar frames da animação
			var frames = _generate_animation_frames(char_type, state, dir)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

# Gerar frames de animação para um estado e direção específicos
static func _generate_animation_frames(char_type: CharacterType, state: AnimationState, direction: Direction) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	
	# Número de frames varia por tipo de animação
	var frame_count = FRAMES_PER_ANIMATION
	if state == AnimationState.IDLE:
		frame_count = 2  # Respiração sutil
	elif state == AnimationState.DEATH:
		frame_count = 6  # Animação de morte mais longa
	elif state == AnimationState.ATTACK or state == AnimationState.CAST_SPELL:
		frame_count = 6  # Ataques mais detalhados
	
	for i in frame_count:
		var image = _create_character_frame(char_type, state, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

# Criar um frame específico da animação
static func _create_character_frame(char_type: CharacterType, state: AnimationState, direction: Direction, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Aplicar transformações baseadas na direção (2.5D effect)
	var perspective_offset = _get_perspective_offset(direction)
	var scale_factor = _get_direction_scale(direction)
	
	# Aplicar animação específica do estado
	_apply_animation_state(image, state, frame_index, total_frames, direction)
	
	# Aplicar efeitos 2.5D
	_apply_25d_effects(image, direction)
	
	# Aplicar dithering estilo retro
	_apply_retro_dithering(image)
	
	return image

# ===== FUNÇÕES DE EFEITO 2.5D =====

# Calcular offset de perspectiva baseado na direção
static func _get_perspective_offset(direction: Direction) -> Vector2:
	match direction:
		Direction.NORTH:
			return Vector2(0, -2)  # Ligeiramente menor quando indo para cima
		Direction.SOUTH:
			return Vector2(0, 2)   # Ligeiramente maior quando vindo para baixo
		Direction.NORTH_WEST, Direction.NORTH_EAST:
			return Vector2(0, -1)
		Direction.SOUTH_WEST, Direction.SOUTH_EAST:
			return Vector2(0, 1)
		_:
			return Vector2.ZERO

# Calcular fator de escala baseado na direção (simula profundidade)
static func _get_direction_scale(direction: Direction) -> float:
	match direction:
		Direction.NORTH:
			return 0.9   # Menor quando indo para cima (mais longe)
		Direction.SOUTH:
			return 1.1   # Maior quando vindo para baixo (mais perto)
		Direction.NORTH_WEST, Direction.NORTH_EAST:
			return 0.95
		Direction.SOUTH_WEST, Direction.SOUTH_EAST:
			return 1.05
		_:
			return 1.0

	# Aplicar efeitos visuais 2.5D
static func _apply_25d_effects(image: Image, direction: Direction):
	# Adicionar sombra baseada na direção
	var shadow_offset = Vector2(2, 3)
	if direction in [Direction.NORTH, Direction.NORTH_WEST, Direction.NORTH_EAST]:
		shadow_offset.y = 1  # Sombra menor quando o personagem está "mais longe"
	
	_add_character_shadow(image, shadow_offset)

# Adicionar sombra ao personagem
static func _add_character_shadow(image: Image, shadow_offset: Vector2):
	if not image:
		return
	
	var width = image.get_width()
	var height = image.get_height()
	var shadow_color = Color(0, 0, 0, 0.3)  # Sombra semi-transparente
	
	# Criar sombra na parte inferior do sprite
	for x in range(width):
		for y in range(height - 8, height):  # Últimas 8 linhas para sombra
			var shadow_x = x + int(shadow_offset.x)
			var shadow_y = y + int(shadow_offset.y)
			
			# Verificar se está dentro dos limites
			if shadow_x >= 0 and shadow_x < width and shadow_y >= 0 and shadow_y < height:
				var current_pixel = image.get_pixel(x, y)
				# Só aplicar sombra se o pixel atual não for transparente
				if current_pixel.a > 0.1:
					var shadow_intensity = (1.0 - float(y - (height - 8)) / 8.0) * 0.3
					var final_shadow = Color(0, 0, 0, shadow_intensity)
					image.set_pixel(shadow_x, shadow_y, final_shadow)

# Aplicar dithering estilo retro para efeito de pixel art dos anos 90
static func _apply_retro_dithering(image: Image):
	if not image:
		return
	
	var width = image.get_width()
	var height = image.get_height()
	
	# Padrão de dithering 2x2 (Bayer matrix)
	var dither_pattern = [
		[0.0, 0.5],
		[0.75, 0.25]
	]
	
	# Aplicar dithering sutil para simular limitações de hardware retro
	for x in range(width):
		for y in range(height):
			var pixel = image.get_pixel(x, y)
			
			# Só aplicar dithering em pixels não transparentes
			if pixel.a > 0.1:
				var dither_value = dither_pattern[x % 2][y % 2]
				
				# Aplicar dithering muito sutil (apenas 10% de intensidade)
				var dither_factor = 0.1
				var adjusted_r = pixel.r + (dither_value - 0.5) * dither_factor
				var adjusted_g = pixel.g + (dither_value - 0.5) * dither_factor
				var adjusted_b = pixel.b + (dither_value - 0.5) * dither_factor
				
				# Clamp os valores entre 0 e 1
				adjusted_r = clamp(adjusted_r, 0.0, 1.0)
				adjusted_g = clamp(adjusted_g, 0.0, 1.0)
				adjusted_b = clamp(adjusted_b, 0.0, 1.0)
				
				# Aplicar redução de cores para simular paleta limitada (estilo 16-bit)
				var color_depth = 32.0  # Simular 32 níveis por canal
				adjusted_r = round(adjusted_r * color_depth) / color_depth
				adjusted_g = round(adjusted_g * color_depth) / color_depth
				adjusted_b = round(adjusted_b * color_depth) / color_depth
				
				var dithered_pixel = Color(adjusted_r, adjusted_g, adjusted_b, pixel.a)
				image.set_pixel(x, y, dithered_pixel)
# ===== FUNÇÕES DE APLICAÇÃO DE ESTADO DE ANIMAÇÃO =====

# Aplicar transformações específicas do estado de animação
static func _apply_animation_state(image: Image, state: AnimationState, frame_index: int, total_frames: int, direction: Direction):
	match state:
		AnimationState.IDLE:
			_apply_idle_animation(image, frame_index, total_frames)
		AnimationState.WALK:
			_apply_walk_animation(image, frame_index, total_frames, direction)
		AnimationState.RUN:
			_apply_run_animation(image, frame_index, total_frames, direction)
		AnimationState.CLIMB_UP:
			_apply_climb_up_animation(image, frame_index, total_frames)
		AnimationState.CLIMB_DOWN:
			_apply_climb_down_animation(image, frame_index, total_frames)
		AnimationState.SLOPE_UP:
			_apply_slope_up_animation(image, frame_index, total_frames)
		AnimationState.SLOPE_DOWN:
			_apply_slope_down_animation(image, frame_index, total_frames)
		AnimationState.ATTACK:
			_apply_attack_animation(image, frame_index, total_frames, direction)
		AnimationState.CAST_SPELL:
			_apply_cast_spell_animation(image, frame_index, total_frames)
		AnimationState.DEATH:
			_apply_death_animation(image, frame_index, total_frames)

# ===== IMPLEMENTAÇÕES DAS ANIMAÇÕES =====

# Animação de idle (respiração sutil)
static func _apply_idle_animation(image: Image, frame_index: int, total_frames: int):
	var breath_offset = sin(frame_index * PI / total_frames) * 0.5
	# Aplicar ligeira elevação/abaixamento do peito
	# TODO: Implementar movimento sutil de respiração

# Animação de caminhada
static func _apply_walk_animation(image: Image, frame_index: int, total_frames: int, direction: Direction):
	var step_phase = float(frame_index) / total_frames * PI * 2
	var bob_offset = sin(step_phase) * 1.0  # Movimento vertical de caminhada
	var lean_offset = cos(step_phase) * 0.5  # Ligeira inclinação lateral
	# TODO: Implementar movimento de caminhada com balanço

# Animação de corrida
static func _apply_run_animation(image: Image, frame_index: int, total_frames: int, direction: Direction):
	var run_phase = float(frame_index) / total_frames * PI * 2
	var bob_offset = sin(run_phase) * 2.0  # Movimento mais acentuado
	var lean_offset = cos(run_phase) * 1.0  # Inclinação mais pronunciada
	# TODO: Implementar movimento de corrida mais intenso

# Animação de escalada para cima
static func _apply_climb_up_animation(image: Image, frame_index: int, total_frames: int):
	var climb_progress = float(frame_index) / total_frames
	var hand_reach = sin(climb_progress * PI) * 3.0
	# TODO: Implementar movimento de escalada com braços alternados

# Animação de escalada para baixo
static func _apply_climb_down_animation(image: Image, frame_index: int, total_frames: int):
	var climb_progress = float(frame_index) / total_frames
	var careful_step = cos(climb_progress * PI) * 2.0
	# TODO: Implementar movimento de descida cuidadosa

# Animação de subida em rampa
static func _apply_slope_up_animation(image: Image, frame_index: int, total_frames: int):
	var slope_lean = -10.0  # Inclinação para frente ao subir
	# TODO: Implementar inclinação do corpo ao subir rampa

# Animação de descida em rampa
static func _apply_slope_down_animation(image: Image, frame_index: int, total_frames: int):
	var slope_lean = 5.0   # Ligeira inclinação para trás ao descer
	# TODO: Implementar inclinação do corpo ao descer rampa

# Animação de ataque
static func _apply_attack_animation(image: Image, frame_index: int, total_frames: int, direction: Direction):
	if frame_index < total_frames / 2:
		# Preparação do ataque
		var wind_up = float(frame_index) / (total_frames / 2)
		# TODO: Implementar preparação do ataque
	else:
		# Execução do ataque
		var strike = float(frame_index - total_frames / 2) / (total_frames / 2)
		# TODO: Implementar golpe do ataque

# Animação de conjuração
static func _apply_cast_spell_animation(image: Image, frame_index: int, total_frames: int):
	var cast_phase = float(frame_index) / total_frames
	var energy_build = sin(cast_phase * PI) * 2.0
	# TODO: Implementar pose de conjuração com energia acumulando

# Animação de morte
static func _apply_death_animation(image: Image, frame_index: int, total_frames: int):
	var death_progress = float(frame_index) / total_frames
	var fall_rotation = death_progress * 90.0  # Rotação gradual
	var fade_alpha = 1.0 - death_progress * 0.3  # Leve fade
	# TODO: Implementar animação de queda/morte

# ===== SISTEMA DE CONTROLE DE ANIMAÇÃO INTEGRADO =====

# Controlador de animação integrado no AnimatedCharacterSystem
class AnimationController:
	var animated_sprite: AnimatedSprite2D
	var character_reference
	var current_animation: String = ""
	var previous_animation: String = ""
	var is_transitioning: bool = false
	var transition_speed: float = 0.2
	var auto_sync_enabled: bool = true
	
	# Prioridades de animação
	enum AnimationPriority {
		IDLE = 0,
		MOVEMENT = 1,
		ACTION = 2,
		SPECIAL = 3
	}
	
	var animation_priority: int = AnimationPriority.IDLE
	var animation_queue: Array[String] = []
	
	# Mapeamento de MovementType do MainCharacterSystem para animações
	# Usando enums do MainCharacterSystem para compatibilidade total
	const MOVEMENT_ANIMATIONS = {
		0: "ground_walk",     # MainCharacterSystem.MovementType.GROUND_WALK
		1: "ground_run",      # MainCharacterSystem.MovementType.GROUND_RUN
		2: "stair_up",        # MainCharacterSystem.MovementType.STAIR_UP
		3: "stair_down",      # MainCharacterSystem.MovementType.STAIR_DOWN
		4: "ladder_climb_up", # MainCharacterSystem.MovementType.LADDER_CLIMB_UP
		5: "ladder_climb_down", # MainCharacterSystem.MovementType.LADDER_CLIMB_DOWN
		6: "slope_up",        # MainCharacterSystem.MovementType.SLOPE_UP
		7: "slope_down",      # MainCharacterSystem.MovementType.SLOPE_DOWN
		8: "jump",            # MainCharacterSystem.MovementType.JUMP
		9: "crawl",           # MainCharacterSystem.MovementType.CRAWL
		10: "swim",           # MainCharacterSystem.MovementType.SWIM
		11: "slide",          # MainCharacterSystem.MovementType.SLIDE
		12: "cliff_climb",    # MainCharacterSystem.MovementType.CLIFF_CLIMB
		13: "rope_swing",     # MainCharacterSystem.MovementType.ROPE_SWING
		14: "lava_walk",      # MainCharacterSystem.MovementType.LAVA_WALK
		15: "sand_walk"       # MainCharacterSystem.MovementType.SAND_WALK
	}
	
	# Referência ao MainCharacterSystem para compatibilidade
	var MainCharacterSystem = preload("res://graphics/sprites/characters/MainCharacterSystem.gd")
	
	func initialize(sprite: AnimatedSprite2D, character):
		animated_sprite = sprite
		character_reference = character
		
		if animated_sprite:
			animated_sprite.animation_finished.connect(_on_animation_finished)
	
	func update_animation():
		if not auto_sync_enabled or not character_reference or not animated_sprite:
			return
		
		var movement_type = character_reference.get_current_movement_type()
		var direction = character_reference.get_current_direction()
		var is_moving = character_reference.is_character_moving()
		
		var target_animation = determine_animation(movement_type, direction, is_moving)
		
		if target_animation != current_animation and not is_transitioning:
			transition_to_animation(target_animation, AnimationPriority.MOVEMENT)
	
	func determine_animation(movement_type: int, direction: int, is_moving: bool) -> String:
		var direction_names = ["south", "south_west", "west", "north_west", "north", "north_east", "east", "south_east"]
		var direction_suffix = "_" + direction_names[direction]
		
		# Se não está se movendo, usar idle
		if not is_moving and movement_type == MainCharacterSystem.MovementType.GROUND_WALK:
			return "idle" + direction_suffix
		
		# Usar mapeamento de movimento do MainCharacterSystem
		if movement_type in MOVEMENT_ANIMATIONS:
			var movement_prefix = MOVEMENT_ANIMATIONS[movement_type]
			return movement_prefix + direction_suffix
		
		# Fallback para ground_walk (movimento padrão do MainCharacterSystem)
		return "ground_walk" + direction_suffix
	
	# Função específica para sincronizar com MainCharacterSystem
	func sync_with_main_character_system():
		if not character_reference or not animated_sprite:
			return
		
		# Verificar se o personagem tem métodos específicos do MainCharacterSystem
		if character_reference.has_method("get_current_movement_type"):
			var movement_type = character_reference.get_current_movement_type()
			var direction = character_reference.get_current_direction() if character_reference.has_method("get_current_direction") else 0
			var is_moving = character_reference.is_character_moving() if character_reference.has_method("is_character_moving") else false
			
			var target_animation = determine_animation(movement_type, direction, is_moving)
			
			if target_animation != current_animation and not is_transitioning:
				transition_to_animation(target_animation, AnimationPriority.MOVEMENT)
	
	# Adaptar velocidade de animação baseada no tipo de movimento
	func adapt_animation_speed_to_movement(movement_type: int):
		var speed_multiplier = 1.0
		
		match movement_type:
			MainCharacterSystem.MovementType.GROUND_WALK, MainCharacterSystem.MovementType.SAND_WALK:
				speed_multiplier = 1.0
			MainCharacterSystem.MovementType.GROUND_RUN:
				speed_multiplier = 1.5
			MainCharacterSystem.MovementType.CRAWL:
				speed_multiplier = 0.6
			MainCharacterSystem.MovementType.SWIM:
				speed_multiplier = 0.8
			MainCharacterSystem.MovementType.LAVA_WALK:
				speed_multiplier = 0.5
			MainCharacterSystem.MovementType.SLIDE:
				speed_multiplier = 2.0
			MainCharacterSystem.MovementType.LADDER_CLIMB_UP, MainCharacterSystem.MovementType.LADDER_CLIMB_DOWN:
				speed_multiplier = 0.7
			MainCharacterSystem.MovementType.CLIFF_CLIMB:
				speed_multiplier = 0.4
		
		set_animation_speed(speed_multiplier)
	
	func transition_to_animation(animation_name: String, priority: int = AnimationPriority.MOVEMENT):
		if not animated_sprite or not animated_sprite.sprite_frames:
			return
		
		# Verificar se a animação existe
		if not animated_sprite.sprite_frames.has_animation(animation_name):
			# Tentar animação de fallback
			var fallback = get_fallback_animation(animation_name)
			if fallback != "" and animated_sprite.sprite_frames.has_animation(fallback):
				animation_name = fallback
			else:
				return
		
		# Verificar prioridade
		if priority < animation_priority and is_transitioning:
			if animation_name not in animation_queue:
				animation_queue.append(animation_name)
			return
		
		# Atualizar estado
		previous_animation = current_animation
		current_animation = animation_name
		animation_priority = priority
		
		# Executar transição
		instant_change_animation(animation_name)
	
	func instant_change_animation(animation_name: String):
		if animated_sprite:
			animated_sprite.animation = animation_name
			animated_sprite.play()
		is_transitioning = false
	
	func get_fallback_animation(animation_name: String) -> String:
		# Se animação específica não existe, tentar animação genérica
		if animation_name.begins_with("ground_walk"):
			return animation_name.replace("ground_walk", "walk")
		elif animation_name.begins_with("ground_run"):
			return animation_name.replace("ground_run", "run")
		elif animation_name.begins_with("ladder_climb"):
			return animation_name.replace("ladder_climb", "climb")
		elif animation_name.begins_with("stair"):
			return animation_name.replace("stair", "walk")
		elif animation_name.begins_with("slope"):
			return animation_name.replace("slope", "walk")
		
		return ""
	
	func play_special_animation(animation_name: String, priority: int = AnimationPriority.SPECIAL):
		transition_to_animation(animation_name, priority)
	
	func interrupt_animation():
		animation_queue.clear()
		animation_priority = AnimationPriority.IDLE
		if character_reference:
			update_animation()
	
	func set_animation_speed(speed: float):
		if animated_sprite:
			animated_sprite.speed_scale = speed
	
	func adapt_to_environment(environment_type: int):
		# Ajustar velocidade baseada no ambiente
		match environment_type:
			2: set_animation_speed(0.8)  # SWAMP
			4: set_animation_speed(0.9)  # DESERT
			7: set_animation_speed(0.7)  # SNOW
			8: set_animation_speed(0.6)  # LAVA
			_: set_animation_speed(1.0)
	
	func _on_animation_finished():
		if animation_queue.size() > 0:
			var next_animation = animation_queue.pop_front()
			transition_to_animation(next_animation, AnimationPriority.MOVEMENT)
		else:
			animation_priority = AnimationPriority.IDLE
			if auto_sync_enabled:
				update_animation()

# ===== INTEGRAÇÃO COMPLETA COM MAINCHARACTERSYSTEM =====

# Criar personagem principal com controlador de animação totalmente integrado
static func create_main_character_with_animation_controller(environment_type: String = "city") -> Dictionary:
	# Usar MainCharacterSystem diretamente
	var MainCharacterSystem = preload("res://graphics/sprites/characters/MainCharacterSystem.gd")
	
	# Mapear string para enum do MainCharacterSystem
	var env_type = _string_to_main_character_environment(environment_type)
	
	# Criar sprite usando MainCharacterSystem (sistema principal)
	var animated_sprite = MainCharacterSystem.create_main_character(env_type)
	
	# Criar controlador de animação especializado para MainCharacter
	var animation_controller = MainCharacterAnimationController.new()
	animation_controller.initialize(animated_sprite, null)
	animation_controller.set_environment_type(env_type)
	
	return {
		"sprite": animated_sprite,
		"controller": animation_controller,
		"environment": env_type
	}

# Criar personagem principal usando exclusivamente MainCharacterSystem
static func create_main_character_with_environment(environment_type: String = "city") -> AnimatedSprite2D:
	var MainCharacterSystem = preload("res://graphics/sprites/characters/MainCharacterSystem.gd")
	var env_enum = _string_to_main_character_environment(environment_type)
	
	# Usar MainCharacterSystem como sistema principal
	return MainCharacterSystem.create_main_character(env_enum)

# Controlador de animação especializado para MainCharacterSystem
class MainCharacterAnimationController extends AnimationController:
	var environment_type: int = 0  # MainCharacterSystem.EnvironmentType.CITY
	
	func set_environment_type(env_type: int):
		environment_type = env_type
		adapt_to_environment(env_type)
	
	func determine_animation(movement_type: int, direction: int, is_moving: bool) -> String:
		var direction_names = ["south", "south_west", "west", "north_west", "north", "north_east", "east", "south_east"]
		var direction_suffix = "_" + direction_names[direction]
		
		# Se não está se movendo, usar idle
		if not is_moving:
			return "idle" + direction_suffix
		
		# Usar enums do MainCharacterSystem diretamente
		var movement_name = ""
		match movement_type:
			0: movement_name = "ground_walk"     # GROUND_WALK
			1: movement_name = "ground_run"      # GROUND_RUN  
			2: movement_name = "stair_up"        # STAIR_UP
			3: movement_name = "stair_down"      # STAIR_DOWN
			4: movement_name = "ladder_climb_up" # LADDER_CLIMB_UP
			5: movement_name = "ladder_climb_down" # LADDER_CLIMB_DOWN
			6: movement_name = "slope_up"        # SLOPE_UP
			7: movement_name = "slope_down"      # SLOPE_DOWN
			8: movement_name = "jump"            # JUMP
			9: movement_name = "crawl"           # CRAWL
			10: movement_name = "swim"           # SWIM
			11: movement_name = "slide"          # SLIDE
			12: movement_name = "cliff_climb"    # CLIFF_CLIMB
			13: movement_name = "rope_swing"     # ROPE_SWING
			14: movement_name = "lava_walk"      # LAVA_WALK
			15: movement_name = "sand_walk"      # SAND_WALK
			_: movement_name = "ground_walk"     # Fallback
		
		return movement_name + direction_suffix
	
	func adapt_to_environment(environment_type: int):
		# Aplicar adaptações específicas do MainCharacterSystem
		if not animated_sprite:
			return
		
		# Ajustar velocidade baseada no ambiente
		match environment_type:
			0: # CITY
				set_animation_speed(1.0)
				animated_sprite.modulate = Color.WHITE
			1: # FOREST  
				set_animation_speed(0.9)
				animated_sprite.modulate = Color(0.9, 1.0, 0.9, 1.0)
			2: # SWAMP
				set_animation_speed(0.7)
				animated_sprite.modulate = Color(0.8, 0.9, 0.8, 1.0)
			3: # CAVE
				set_animation_speed(0.8)
				animated_sprite.modulate = Color(0.7, 0.7, 0.8, 1.0)
			4: # DESERT
				set_animation_speed(0.9)
				animated_sprite.modulate = Color(1.0, 0.95, 0.8, 1.0)
			5: # DUNGEON
				set_animation_speed(0.6)
				animated_sprite.modulate = Color(0.6, 0.6, 0.7, 1.0)
			6: # MOUNTAIN
				set_animation_speed(0.8)
				animated_sprite.modulate = Color(0.9, 0.9, 1.0, 1.0)
			7: # SNOW
				set_animation_speed(0.7)
				animated_sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)
			8: # LAVA
				set_animation_speed(0.5)
				animated_sprite.modulate = Color(1.0, 0.8, 0.6, 1.0)

# Mapear string de ambiente para enum do MainCharacterSystem
static func _string_to_main_character_environment(env_string: String) -> int:
	match env_string.to_lower():
		"city":
			return 0  # MainCharacterSystem.EnvironmentType.CITY
		"forest":
			return 1  # MainCharacterSystem.EnvironmentType.FOREST
		"swamp":
			return 2  # MainCharacterSystem.EnvironmentType.SWAMP
		"cave":
			return 3  # MainCharacterSystem.EnvironmentType.CAVE
		"desert":
			return 4  # MainCharacterSystem.EnvironmentType.DESERT
		"dungeon":
			return 5  # MainCharacterSystem.EnvironmentType.DUNGEON
		"mountain":
			return 6  # MainCharacterSystem.EnvironmentType.MOUNTAIN
		"snow":
			return 7  # MainCharacterSystem.EnvironmentType.SNOW
		"lava":
			return 8  # MainCharacterSystem.EnvironmentType.LAVA
		_:
			return 0  # Default para city

# ===== FUNÇÃO PRINCIPAL PARA USO DO SISTEMA =====

# Função principal recomendada para criar personagem principal
static func create_complete_main_character(environment: String = "city", enable_auto_animation: bool = true) -> Dictionary:
	"""
	Cria um personagem principal completo usando MainCharacterSystem com animações totalmente integradas.
	
	Parâmetros:
	- environment: Ambiente inicial ("city", "forest", "swamp", "cave", "desert", "dungeon", "mountain", "snow", "lava")
	- enable_auto_animation: Se true, ativa sincronização automática de animações
	
	Retorna:
	Dictionary com:
	- sprite: AnimatedSprite2D com todas as animações do MainCharacterSystem
	- controller: Controlador de animação especializado
	- environment: Tipo de ambiente atual
	- set_movement(movement_type, direction): Função para definir movimento
	- set_environment(env_string): Função para mudar ambiente
	"""
	
	var character_data = create_main_character_with_animation_controller(environment)
	var controller = character_data.controller as MainCharacterAnimationController
	
	if enable_auto_animation:
		controller.auto_sync_enabled = true
	
	# Adicionar funções de conveniência
	character_data["set_movement"] = func(movement_type: int, direction: int):
		var is_moving = movement_type != 0  # Não é idle se não for GROUND_WALK parado
		var animation_name = controller.determine_animation(movement_type, direction, is_moving)
		controller.transition_to_animation(animation_name, controller.AnimationPriority.MOVEMENT)
		controller.adapt_animation_speed_to_movement(movement_type)
	
	character_data["set_environment"] = func(env_string: String):
		var env_type = _string_to_main_character_environment(env_string)
		controller.set_environment_type(env_type)
		character_data.environment = env_type
	
	character_data["play_action"] = func(action_name: String):
		controller.play_special_animation(action_name, controller.AnimationPriority.ACTION)
	
	return character_data

# Criar personagem com adaptação automática ao ambiente
static func create_environment_adaptive_character(char_type: CharacterType, current_environment: String = "city") -> AnimatedSprite2D:
	var character = create_animated_character(char_type)
	
	# Aplicar adaptações ambientais se MainCharacterSystem estiver disponível
	var MainCharacterSystem = load("res://graphics/sprites/characters/MainCharacterSystem.gd")
	if MainCharacterSystem:
		var env_type = _string_to_main_character_environment(current_environment)
		_apply_environmental_adaptations_from_main_system(character, env_type)
	
	return character

# Aplicar adaptações ambientais usando lógica do MainCharacterSystem
static func _apply_environmental_adaptations_from_main_system(sprite: AnimatedSprite2D, environment_type: int):
	if not sprite:
		return
	
	# Aplicar modificações baseadas no ambiente (usando enum do MainCharacterSystem)
	match environment_type:
		0: # CITY
			sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)  # Normal
		1: # FOREST
			sprite.modulate = Color(0.9, 1.0, 0.9, 1.0)  # Leve tom verde
		2: # SWAMP
			sprite.modulate = Color(0.8, 0.9, 0.8, 1.0)  # Tom mais sombrio
		3: # CAVE
			sprite.modulate = Color(0.7, 0.7, 0.8, 1.0)  # Tom azulado escuro
		4: # DESERT
			sprite.modulate = Color(1.0, 0.95, 0.8, 1.0)  # Tom amarelado
		5: # DUNGEON
			sprite.modulate = Color(0.6, 0.6, 0.7, 1.0)  # Bem escuro
		6: # MOUNTAIN
			sprite.modulate = Color(0.9, 0.9, 1.0, 1.0)  # Tom azulado claro
		7: # SNOW
			sprite.modulate = Color(1.0, 1.0, 1.0, 1.0)  # Branco puro
		8: # LAVA
			sprite.modulate = Color(1.0, 0.8, 0.6, 1.0)  # Tom laranja/vermelho
