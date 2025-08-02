# ===== SISTEMA DE SPRITES DO PERSONAGEM PRINCIPAL =====
# Sistema completo de animações 2.5D para o protagonista
# Estilo 16/32 bits dos anos 90/2000 com movimentação vertical e contextual
# Designer: Sistema adaptativo para múltiplos ambientes

extends Node
class_name MainCharacterSystem

# ===== CONFIGURAÇÕES RETRO =====
const SPRITE_WIDTH = 32
const SPRITE_HEIGHT = 48
const FRAMES_PER_ANIMATION = 6
const ANIMATION_SPEED = 8.0
const RETRO_DITHERING = true
const PIXEL_PERFECT = true

# ===== TIPOS DE MOVIMENTO 2.5D =====
enum MovementType {
	GROUND_WALK,      # Caminhada normal no chão
	GROUND_RUN,       # Corrida no chão
	STAIR_UP,         # Subindo escadas
	STAIR_DOWN,       # Descendo escadas
	LADDER_CLIMB_UP,  # Escalando para cima
	LADDER_CLIMB_DOWN,# Escalando para baixo
	SLOPE_UP,         # Subindo rampa
	SLOPE_DOWN,       # Descendo rampa
	JUMP,             # Pulo (para pequenas elevações)
	CRAWL,            # Rastejando (dungeons)
	SWIM,             # Nadando (pantano/cavernas)
	SLIDE,            # Deslizando (neve/gelo)
	CLIFF_CLIMB,      # Escalada em rochas (montanha)
	ROPE_SWING,       # Balanço em cordas (floresta)
	LAVA_WALK,        # Caminhada cuidadosa (lava)
	SAND_WALK         # Caminhada na areia (deserto)
}

# ===== DIREÇÕES 2.5D (8 direções) =====
enum Direction {
	SOUTH,      # Para baixo (mais próximo)
	SOUTH_WEST, # Diagonal inferior esquerda
	WEST,       # Esquerda
	NORTH_WEST, # Diagonal superior esquerda
	NORTH,      # Para cima (mais distante)
	NORTH_EAST, # Diagonal superior direita
	EAST,       # Direita
	SOUTH_EAST  # Diagonal inferior direita
}

# ===== ESTADOS DE AÇÃO =====
enum ActionState {
	IDLE,           # Parado
	MOVING,         # Em movimento
	ATTACKING,      # Atacando
	CASTING,        # Conjurando
	INTERACTING,    # Interagindo
	CLIMBING,       # Escalando
	FALLING,        # Caindo
	SWIMMING,       # Nadando
	SPECIAL_ACTION  # Ação especial por ambiente
}

# ===== AMBIENTES E ADAPTAÇÕES =====
enum EnvironmentType {
	CITY,      # Cidade - movimentos urbanos
	FOREST,    # Floresta - movimentos naturais
	SWAMP,     # Pântano - movimentos lentos/úmidos
	CAVE,      # Caverna - movimentos cautelosos
	DESERT,    # Deserto - movimentos na areia
	DUNGEON,   # Dungeon - movimentos táticos
	MOUNTAIN,  # Montanha - escalada e equilíbrio
	SNOW,      # Neve - movimentos escorregadios
	LAVA       # Lava - movimentos cuidadosos
}

# ===== PALETAS DE CORES AMBIENTAIS =====
const ENVIRONMENT_PALETTES = {
	EnvironmentType.CITY: {
		"primary": Color("#4A90E2"),     # Azul urbano
		"secondary": Color("#2C3E50"),   # Cinza escuro
		"accent": Color("#F39C12"),      # Dourado
		"shadow": Color("#34495E")
	},
	EnvironmentType.FOREST: {
		"primary": Color("#27AE60"),     # Verde floresta
		"secondary": Color("#8B4513"),   # Marrom terra
		"accent": Color("#F1C40F"),      # Amarelo folhas
		"shadow": Color("#1E4D2B")
	},
	EnvironmentType.SWAMP: {
		"primary": Color("#5D8A66"),     # Verde pantanoso
		"secondary": Color("#4A5D23"),   # Verde escuro
		"accent": Color("#9B59B6"),      # Roxo místico
		"shadow": Color("#2C3E2D")
	},
	EnvironmentType.CAVE: {
		"primary": Color("#7F8C8D"),     # Cinza pedra
		"secondary": Color("#2C3E50"),   # Azul escuro
		"accent": Color("#E67E22"),      # Laranja cristal
		"shadow": Color("#1C2833")
	},
	EnvironmentType.DESERT: {
		"primary": Color("#F4D03F"),     # Amarelo areia
		"secondary": Color("#D68910"),   # Dourado queimado
		"accent": Color("#E74C3C"),      # Vermelho sol
		"shadow": Color("#6E2C00")
	},
	EnvironmentType.DUNGEON: {
		"primary": Color("#566573"),     # Cinza pedra
		"secondary": Color("#212F3D"),   # Azul muito escuro
		"accent": Color("#C0392B"),      # Vermelho sangue
		"shadow": Color("#0B0C10")
	},
	EnvironmentType.MOUNTAIN: {
		"primary": Color("#85929E"),     # Cinza montanha
		"secondary": Color("#5D6D7E"),   # Azul acinzentado
		"accent": Color("#3498DB"),      # Azul céu
		"shadow": Color("#2E4057")
	},
	EnvironmentType.SNOW: {
		"primary": Color("#EBF5FB"),     # Branco neve
		"secondary": Color("#AED6F1"),   # Azul gelo
		"accent": Color("#5DADE2"),      # Azul cristal
		"shadow": Color("#5499C7")
	},
	EnvironmentType.LAVA: {
		"primary": Color("#E74C3C"),     # Vermelho lava
		"secondary": Color("#922B21"),   # Vermelho escuro
		"accent": Color("#F39C12"),      # Laranja fogo
		"shadow": Color("#641E16")
	}
}

# ===== FUNÇÕES PRINCIPAIS =====

# Criar personagem principal completo com todas as animações
static func create_main_character(environment: EnvironmentType = EnvironmentType.CITY) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	# Configurar para pixel art retro
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Criar todas as animações para todos os tipos de movimento
	_create_all_character_animations(sprite_frames, environment)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

# Criar todas as animações do personagem principal
static func _create_all_character_animations(sprite_frames: SpriteFrames, environment: EnvironmentType):
	var palette = ENVIRONMENT_PALETTES[environment]
	
	# Para cada tipo de movimento
	for movement in MovementType.values():
		var movement_name = MovementType.keys()[movement].to_lower()
		
		# Para cada direção (8 direções 2.5D)
		for dir in Direction.values():
			var dir_name = Direction.keys()[dir].to_lower()
			var animation_name = movement_name + "_" + dir_name
			
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, ANIMATION_SPEED)
			
			# Definir se a animação faz loop
			var should_loop = movement not in [MovementType.JUMP, MovementType.SLIDE]
			sprite_frames.set_animation_loop(animation_name, should_loop)
			
			# Criar frames da animação
			var frames = _generate_movement_frames(movement, dir, environment, palette)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)
	
	# Adicionar animações especiais por ambiente
	_add_environment_specific_animations(sprite_frames, environment, palette)

# Gerar frames para um tipo específico de movimento
static func _generate_movement_frames(movement: MovementType, direction: Direction, environment: EnvironmentType, palette: Dictionary) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	
	# Definir número de frames baseado no tipo de movimento
	var frame_count = _get_frame_count_for_movement(movement)
	
	for i in frame_count:
		var image = _create_character_frame(movement, direction, i, frame_count, environment, palette)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

# Obter número de frames por tipo de movimento
static func _get_frame_count_for_movement(movement: MovementType) -> int:
	match movement:
		MovementType.GROUND_WALK, MovementType.SAND_WALK:
			return 6  # Ciclo completo de caminhada
		MovementType.GROUND_RUN:
			return 4  # Corrida mais rápida
		MovementType.STAIR_UP, MovementType.STAIR_DOWN:
			return 8  # Movimento de escada detalhado
		MovementType.LADDER_CLIMB_UP, MovementType.LADDER_CLIMB_DOWN:
			return 6  # Escalada em ladder
		MovementType.SLOPE_UP, MovementType.SLOPE_DOWN:
			return 6  # Movimento em rampa
		MovementType.JUMP:
			return 8  # Pulo completo (preparação, voo, aterrissagem)
		MovementType.CRAWL:
			return 4  # Rastejamento
		MovementType.SWIM:
			return 6  # Natação
		MovementType.SLIDE:
			return 4  # Deslizamento
		MovementType.CLIFF_CLIMB:
			return 8  # Escalada em rocha
		MovementType.ROPE_SWING:
			return 6  # Balanço em corda
		MovementType.LAVA_WALK:
			return 4  # Caminhada cuidadosa
		_:
			return 4

# Criar frame individual do personagem
static func _create_character_frame(movement: MovementType, direction: Direction, frame_index: int, total_frames: int, environment: EnvironmentType, palette: Dictionary) -> Image:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Calcular transformações 2.5D baseadas na direção
	var depth_scale = _get_depth_scale(direction)
	var perspective_offset = _get_perspective_offset(direction)
	var shadow_intensity = _get_shadow_intensity(direction)
	
	# Desenhar corpo base do personagem
	_draw_character_base(image, palette, depth_scale, perspective_offset)
	
	# Aplicar movimento específico
	_apply_movement_animation(image, movement, direction, frame_index, total_frames, palette)
	
	# Aplicar adaptações ambientais
	_apply_environment_adaptations(image, environment, palette)
	
	# Adicionar sombra 2.5D
	_add_25d_shadow(image, direction, shadow_intensity)
	
	# Aplicar efeitos retro
	if RETRO_DITHERING:
		_apply_retro_effects(image)
	
	return image

# ===== FUNÇÕES DE EFEITOS 2.5D =====

# Calcular escala de profundidade baseada na direção
static func _get_depth_scale(direction: Direction) -> float:
	match direction:
		Direction.NORTH:
			return 0.85  # Menor quando indo para o fundo
		Direction.NORTH_WEST, Direction.NORTH_EAST:
			return 0.9
		Direction.WEST, Direction.EAST:
			return 1.0   # Tamanho normal nas laterais
		Direction.SOUTH_WEST, Direction.SOUTH_EAST:
			return 1.05
		Direction.SOUTH:
			return 1.1   # Maior quando vindo para frente
		_:
			return 1.0

# Calcular offset de perspectiva
static func _get_perspective_offset(direction: Direction) -> Vector2:
	match direction:
		Direction.NORTH:
			return Vector2(0, -3)
		Direction.NORTH_WEST:
			return Vector2(-1, -2)
		Direction.NORTH_EAST:
			return Vector2(1, -2)
		Direction.SOUTH:
			return Vector2(0, 3)
		Direction.SOUTH_WEST:
			return Vector2(-1, 2)
		Direction.SOUTH_EAST:
			return Vector2(1, 2)
		_:
			return Vector2.ZERO

# Calcular intensidade da sombra baseada na direção
static func _get_shadow_intensity(direction: Direction) -> float:
	match direction:
		Direction.NORTH:
			return 0.3  # Sombra mais fraca quando longe
		Direction.SOUTH:
			return 0.7  # Sombra mais forte quando perto
		_:
			return 0.5

# ===== FUNÇÕES DE DESENHO DO CORPO BASE =====

# Desenhar corpo base do personagem principal
static func _draw_character_base(image: Image, palette: Dictionary, scale: float, offset: Vector2):
	var center_x = SPRITE_WIDTH / 2 + offset.x
	var center_y = SPRITE_HEIGHT / 2 + offset.y
	
	# Cores base do personagem
	var skin_color = Color("#DEB887")  # Tom de pele neutro
	var hair_color = Color("#8B4513")  # Cabelo castanho
	var tunic_color = palette.primary   # Cor principal do ambiente
	var accent_color = palette.accent   # Cor de destaque
	
	# Desenhar corpo (túnica/armadura leve)
	_draw_tunic_body(image, center_x, center_y, tunic_color, accent_color, scale)
	
	# Desenhar cabeça e cabelo
	_draw_character_head(image, center_x, center_y - 12 * scale, skin_color, hair_color, scale)
	
	# Desenhar braços
	_draw_character_arms(image, center_x, center_y, skin_color, tunic_color, scale)
	
	# Desenhar pernas
	_draw_character_legs(image, center_x, center_y + 8 * scale, tunic_color, scale)
	
	# Desenhar equipamento básico (espada na cintura)
	_draw_basic_equipment(image, center_x, center_y, accent_color, scale)

# Desenhar túnica/corpo do personagem
static func _draw_tunic_body(image: Image, x: float, y: float, primary_color: Color, accent_color: Color, scale: float):
	var body_width = int(14 * scale)
	var body_height = int(20 * scale)
	
	# Corpo principal
	for i in body_width:
		for j in body_height:
			var px = int(x - body_width/2 + i)
			var py = int(y - body_height/2 + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				# Criar gradiente sutil no corpo
				var gradient_factor = float(j) / body_height
				var body_color = primary_color.lerp(primary_color.darkened(0.2), gradient_factor * 0.3)
				image.set_pixel(px, py, body_color)
	
	# Adicionar detalhes da túnica
	_add_tunic_details(image, x, y, accent_color, scale)

# Desenhar cabeça do personagem
static func _draw_character_head(image: Image, x: float, y: float, skin_color: Color, hair_color: Color, scale: float):
	var head_radius = int(6 * scale)
	
	# Cabeça circular
	for i in range(-head_radius, head_radius + 1):
		for j in range(-head_radius, head_radius + 1):
			var distance = sqrt(i * i + j * j)
			if distance <= head_radius:
				var px = int(x + i)
				var py = int(y + j)
				
				if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
					# Aplicar sombreamento na cabeça
					var shade_factor = distance / head_radius * 0.1
					var final_skin = skin_color.darkened(shade_factor)
					image.set_pixel(px, py, final_skin)
	
	# Cabelo
	_draw_character_hair(image, x, y - head_radius, hair_color, scale)
	
	# Características faciais simples (estilo pixel art)
	_draw_simple_face(image, x, y, scale)

# Desenhar cabelo do personagem
static func _draw_character_hair(image: Image, x: float, y: float, color: Color, scale: float):
	var hair_width = int(12 * scale)
	var hair_height = int(8 * scale)
	
	# Cabelo cobrindo o topo da cabeça
	for i in hair_width:
		for j in hair_height:
			var px = int(x - hair_width/2 + i)
			var py = int(y - j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				# Criar textura no cabelo
				var texture_factor = (i + j) % 3 == 0
				var hair_shade = color if not texture_factor else color.darkened(0.1)
				image.set_pixel(px, py, hair_shade)

# Desenhar características faciais simples
static func _draw_simple_face(image: Image, x: float, y: float, scale: float):
	var eye_color = Color("#2C3E50")
	var eye_size = max(1, int(scale))
	
	# Olhos
	var left_eye_x = int(x - 3 * scale)
	var right_eye_x = int(x + 3 * scale)
	var eyes_y = int(y - 1 * scale)
	
	for i in eye_size:
		for j in eye_size:
			# Olho esquerdo
			var px1 = left_eye_x + i
			var py1 = eyes_y + j
			if px1 >= 0 and px1 < SPRITE_WIDTH and py1 >= 0 and py1 < SPRITE_HEIGHT:
				image.set_pixel(px1, py1, eye_color)
			
			# Olho direito
			var px2 = right_eye_x + i
			var py2 = eyes_y + j
			if px2 >= 0 and px2 < SPRITE_WIDTH and py2 >= 0 and py2 < SPRITE_HEIGHT:
				image.set_pixel(px2, py2, eye_color)

# ===== FUNÇÕES DE MOVIMENTO ESPECÍFICAS =====

# Aplicar animação específica do movimento
static func _apply_movement_animation(image: Image, movement: MovementType, direction: Direction, frame: int, total_frames: int, palette: Dictionary):
	match movement:
		MovementType.GROUND_WALK:
			_apply_walk_animation(image, direction, frame, total_frames)
		MovementType.GROUND_RUN:
			_apply_run_animation(image, direction, frame, total_frames)
		MovementType.STAIR_UP:
			_apply_stair_up_animation(image, frame, total_frames)
		MovementType.STAIR_DOWN:
			_apply_stair_down_animation(image, frame, total_frames)
		MovementType.LADDER_CLIMB_UP:
			_apply_ladder_climb_animation(image, frame, total_frames, true)
		MovementType.LADDER_CLIMB_DOWN:
			_apply_ladder_climb_animation(image, frame, total_frames, false)
		MovementType.SLOPE_UP:
			_apply_slope_animation(image, frame, total_frames, true)
		MovementType.SLOPE_DOWN:
			_apply_slope_animation(image, frame, total_frames, false)
		MovementType.JUMP:
			_apply_jump_animation(image, frame, total_frames)
		MovementType.CRAWL:
			_apply_crawl_animation(image, direction, frame, total_frames)
		MovementType.SWIM:
			_apply_swim_animation(image, direction, frame, total_frames)
		MovementType.SLIDE:
			_apply_slide_animation(image, direction, frame, total_frames)
		MovementType.CLIFF_CLIMB:
			_apply_cliff_climb_animation(image, frame, total_frames)
		MovementType.ROPE_SWING:
			_apply_rope_swing_animation(image, frame, total_frames)
		MovementType.LAVA_WALK:
			_apply_careful_walk_animation(image, direction, frame, total_frames)
		MovementType.SAND_WALK:
			_apply_sand_walk_animation(image, direction, frame, total_frames)

# Animação de caminhada normal
static func _apply_walk_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	var walk_cycle = float(frame) / total_frames * PI * 2
	var bob_offset = sin(walk_cycle) * 1.5  # Movimento vertical sutil
	var sway_offset = cos(walk_cycle) * 0.5  # Balanço lateral sutil
	
	# Aplicar transformação de caminhada
	_transform_image_position(image, Vector2(sway_offset, bob_offset))

# Animação de corrida
static func _apply_run_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	var run_cycle = float(frame) / total_frames * PI * 4  # Ciclo mais rápido
	var bob_offset = sin(run_cycle) * 2.5   # Movimento mais acentuado
	var lean_forward = cos(run_cycle) * 1.0  # Inclinação para frente
	
	_transform_image_position(image, Vector2(lean_forward, bob_offset))

# Animação de subida de escada
static func _apply_stair_up_animation(image: Image, frame: int, total_frames: int):
	var step_progress = float(frame) / total_frames
	var lift_leg = sin(step_progress * PI * 2) * 2.0
	var lean_back = cos(step_progress * PI) * 0.5  # Ligeira inclinação para trás
	
	_transform_image_position(image, Vector2(lean_back, -lift_leg))

# Animação de descida de escada
static func _apply_stair_down_animation(image: Image, frame: int, total_frames: int):
	var step_progress = float(frame) / total_frames
	var careful_step = sin(step_progress * PI * 2) * 1.5
	var lean_forward = cos(step_progress * PI) * 0.3  # Inclinação cuidadosa
	
	_transform_image_position(image, Vector2(lean_forward, careful_step))

# Animação de escalada em ladder
static func _apply_ladder_climb_animation(image: Image, frame: int, total_frames: int, going_up: bool):
	var climb_cycle = float(frame) / total_frames * PI * 2
	var arm_reach = sin(climb_cycle) * 2.0
	var body_pull = cos(climb_cycle) * 1.0
	
	var direction_multiplier = 1.0 if going_up else -1.0
	_transform_image_position(image, Vector2(arm_reach, body_pull * direction_multiplier))

# Animação em rampa
static func _apply_slope_animation(image: Image, frame: int, total_frames: int, going_up: bool):
	var slope_cycle = float(frame) / total_frames * PI * 2
	var lean_angle = sin(slope_cycle) * 0.5
	var effort_bob = cos(slope_cycle) * 1.0
	
	var lean_direction = -0.5 if going_up else 0.3
	_transform_image_position(image, Vector2(lean_direction + lean_angle, effort_bob))

# Animação de pulo
static func _apply_jump_animation(image: Image, frame: int, total_frames: int):
	var jump_progress = float(frame) / total_frames
	var arc_height = sin(jump_progress * PI) * 8.0  # Parábola do pulo
	var lean_forward = (jump_progress - 0.5) * 2.0  # Inclinação durante o pulo
	
	_transform_image_position(image, Vector2(lean_forward, -arc_height))

# Animação de rastejamento
static func _apply_crawl_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	var crawl_cycle = float(frame) / total_frames * PI * 2
	var low_profile = 3.0  # Manter perfil baixo
	var crawl_motion = sin(crawl_cycle) * 1.0
	
	_transform_image_position(image, Vector2(crawl_motion, low_profile))

# ===== FUNÇÕES AUXILIARES =====

# Transformar posição da imagem (simular movimento)
static func _transform_image_position(image: Image, offset: Vector2):
	# Esta função simula transformação de posição
	# Em uma implementação real, você moveria os pixels da imagem
	pass

# Adicionar detalhes na túnica
static func _add_tunic_details(image: Image, x: float, y: float, color: Color, scale: float):
	# Adicionar linha central decorativa
	var detail_width = int(2 * scale)
	var detail_height = int(16 * scale)
	
	for i in detail_width:
		for j in detail_height:
			var px = int(x - detail_width/2 + i)
			var py = int(y - detail_height/2 + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				image.set_pixel(px, py, color)

# Desenhar braços do personagem
static func _draw_character_arms(image: Image, x: float, y: float, skin_color: Color, sleeve_color: Color, scale: float):
	var arm_length = int(12 * scale)
	var arm_width = int(4 * scale)
	
	# Braço esquerdo
	for i in arm_width:
		for j in arm_length:
			var px = int(x - 8 * scale + i)
			var py = int(y - arm_length/2 + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				var color = sleeve_color if j < arm_length * 0.7 else skin_color
				image.set_pixel(px, py, color)
	
	# Braço direito
	for i in arm_width:
		for j in arm_length:
			var px = int(x + 4 * scale + i)
			var py = int(y - arm_length/2 + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				var color = sleeve_color if j < arm_length * 0.7 else skin_color
				image.set_pixel(px, py, color)

# Desenhar pernas do personagem
static func _draw_character_legs(image: Image, x: float, y: float, color: Color, scale: float):
	var leg_width = int(6 * scale)
	var leg_height = int(16 * scale)
	
	# Perna esquerda
	for i in leg_width:
		for j in leg_height:
			var px = int(x - leg_width - 1 + i)
			var py = int(y + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				image.set_pixel(px, py, color)
	
	# Perna direita
	for i in leg_width:
		for j in leg_height:
			var px = int(x + 1 + i)
			var py = int(y + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				image.set_pixel(px, py, color)

# Desenhar equipamento básico
static func _draw_basic_equipment(image: Image, x: float, y: float, color: Color, scale: float):
	# Espada na cintura (bainha)
	var sword_width = int(2 * scale)
	var sword_height = int(8 * scale)
	
	for i in sword_width:
		for j in sword_height:
			var px = int(x + 6 * scale + i)
			var py = int(y + 2 * scale + j)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				image.set_pixel(px, py, color.darkened(0.3))

# ===== ADAPTAÇÕES AMBIENTAIS =====

# Aplicar adaptações específicas do ambiente
static func _apply_environment_adaptations(image: Image, environment: EnvironmentType, palette: Dictionary):
	match environment:
		EnvironmentType.SNOW:
			_add_snow_effects(image)
		EnvironmentType.DESERT:
			_add_heat_shimmer(image)
		EnvironmentType.SWAMP:
			_add_moisture_effects(image)
		EnvironmentType.LAVA:
			_add_heat_glow(image)
		EnvironmentType.CAVE:
			_add_darkness_adaptation(image)

# Adicionar efeitos de neve
static func _add_snow_effects(image: Image):
	# Adicionar pequenos pontos de neve
	for i in range(0, SPRITE_WIDTH, 4):
		for j in range(0, SPRITE_HEIGHT, 6):
			if randf() < 0.3:
				if i < SPRITE_WIDTH and j < SPRITE_HEIGHT:
					image.set_pixel(i, j, Color.WHITE)

# Adicionar tremulação de calor
static func _add_heat_shimmer(image: Image):
	# Efeito visual sutil de calor
	pass

# Adicionar efeitos de umidade
static func _add_moisture_effects(image: Image):
	# Dar uma tonalidade mais úmida
	for x in SPRITE_WIDTH:
		for y in SPRITE_HEIGHT:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0.5:
				var humid_tint = pixel.lerp(Color("#5D8A66"), 0.1)
				image.set_pixel(x, y, humid_tint)

# Adicionar brilho de calor
static func _add_heat_glow(image: Image):
	# Adicionar brilho laranja/vermelho sutil
	for x in SPRITE_WIDTH:
		for y in SPRITE_HEIGHT:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0.5:
				var heat_tint = pixel.lerp(Color("#FF4500"), 0.05)
				image.set_pixel(x, y, heat_tint)

# Adicionar adaptação à escuridão
static func _add_darkness_adaptation(image: Image):
	# Escurecer ligeiramente para simular baixa luz
	for x in SPRITE_WIDTH:
		for y in SPRITE_HEIGHT:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0.5:
				image.set_pixel(x, y, pixel.darkened(0.15))

# ===== EFEITOS 2.5D E RETRO =====

# Adicionar sombra 2.5D
static func _add_25d_shadow(image: Image, direction: Direction, intensity: float):
	var shadow_color = Color(0, 0, 0, intensity * 0.4)
	var shadow_offset = _get_perspective_offset(direction) + Vector2(3, 5)
	
	# Criar sombra oval no chão
	var shadow_width = 8
	var shadow_height = 4
	
	for i in shadow_width:
		for j in shadow_height:
			var px = int(SPRITE_WIDTH/2 - shadow_width/2 + i + shadow_offset.x)
			var py = int(SPRITE_HEIGHT - shadow_height + j + shadow_offset.y)
			
			if px >= 0 and px < SPRITE_WIDTH and py >= 0 and py < SPRITE_HEIGHT:
				var current_pixel = image.get_pixel(px, py)
				if current_pixel.a < 0.1:  # Só em áreas transparentes
					var distance_factor = 1.0 - (Vector2(i - shadow_width/2, j - shadow_height/2).length() / (shadow_width/2))
					if distance_factor > 0:
						var final_shadow = Color(0, 0, 0, shadow_color.a * distance_factor)
						image.set_pixel(px, py, final_shadow)

# Aplicar efeitos retro (dithering, limitação de cores)
static func _apply_retro_effects(image: Image):
	# Dithering pattern estilo 16-bit
	for x in SPRITE_WIDTH:
		for y in SPRITE_HEIGHT:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0.5:
				# Aplicar padrão de dithering ordenado
				if (x + y) % 4 == 0:
					var dithered = pixel * 0.95
					image.set_pixel(x, y, dithered)
				elif (x + y) % 4 == 2:
					var dithered = pixel * 1.05
					dithered.r = min(dithered.r, 1.0)
					dithered.g = min(dithered.g, 1.0)
					dithered.b = min(dithered.b, 1.0)
					image.set_pixel(x, y, dithered)

# ===== ANIMAÇÕES ESPECIAIS POR AMBIENTE =====

# Adicionar animações específicas do ambiente
static func _add_environment_specific_animations(sprite_frames: SpriteFrames, environment: EnvironmentType, palette: Dictionary):
	match environment:
		EnvironmentType.FOREST:
			_add_tree_swing_animation(sprite_frames, palette)
		EnvironmentType.MOUNTAIN:
			_add_rock_climbing_animation(sprite_frames, palette)
		EnvironmentType.SNOW:
			_add_skiing_animation(sprite_frames, palette)
		EnvironmentType.SWAMP:
			_add_wading_animation(sprite_frames, palette)
		EnvironmentType.DESERT:
			_add_sand_surfing_animation(sprite_frames, palette)
		EnvironmentType.LAVA:
			_add_heat_protection_animation(sprite_frames, palette)
		EnvironmentType.CAVE:
			_add_torch_holding_animation(sprite_frames, palette)
		EnvironmentType.DUNGEON:
			_add_stealth_animation(sprite_frames, palette)

# Placeholder para animações especiais
static func _add_tree_swing_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_rock_climbing_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_skiing_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_wading_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_sand_surfing_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_heat_protection_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_torch_holding_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

static func _add_stealth_animation(sprite_frames: SpriteFrames, palette: Dictionary):
	pass

# Outras animações de movimento específicas...
static func _apply_swim_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	pass

static func _apply_slide_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	pass

static func _apply_cliff_climb_animation(image: Image, frame: int, total_frames: int):
	pass

static func _apply_rope_swing_animation(image: Image, frame: int, total_frames: int):
	pass

static func _apply_careful_walk_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	pass

static func _apply_sand_walk_animation(image: Image, direction: Direction, frame: int, total_frames: int):
	pass
