# ===== SISTEMA DE PERSONAGENS DE DESERTO =====
# Personagens específicos para ambientes áridos e desérticos

extends Node
class_name DesertCharacterSystem

# ===== TIPOS DE PERSONAGENS DE DESERTO =====
enum DesertCharacterType {
	# Humanoides
	DESERT_NOMAD,
	DESERT_SULTAN,
	DESERT_BANDIT,
	DESERT_CAMEL_RIDER,
	DESERT_MUMMY,
	DESERT_CACTUS_MAN,
	SAND_WARRIOR,
	CACTUS_MAN,
	
	# Criaturas Grandes
	DESERT_SAND_GOLEM,
	DESERT_SAND_WORM,
	DESERT_DJINN,
	SAND_GOLEM,
	SAND_WORM,
	
	# Criaturas Médias
	DESERT_VULTURE,
	DESERT_SCORPION,
	DESERT_SNAKE,
	GIANT_SCORPION,
	
	# Espíritos/Místicas
	DESERT_MIRAGE_SPIRIT,
	MIRAGE_SPIRIT,
	SUN_SPRITE
}

# ===== PALETAS DE CORES DO DESERTO =====
const DESERT_COLORS = {
	"sand_beige": Color("#F4A460"),       # Areia bege
	"dune_brown": Color("#DEB887"),       # Marrom duna
	"cactus_green": Color("#228B22"),     # Verde cacto
	"sun_orange": Color("#FF8C00"),       # Laranja do sol
	"sunset_red": Color("#DC143C"),       # Vermelho pôr do sol
	"oasis_blue": Color("#4682B4"),       # Azul oásis
	"bone_white": Color("#F5F5DC")        # Branco osso
}

const NOMAD_COLORS = {
	"robe": Color("#8B4513"),            # Robe marrom
	"turban": Color("#DAA520"),          # Turbante dourado
	"skin": Color("#DEB887"),            # Pele bronzeada
	"weapon": Color("#CD853F")           # Arma de bronze
}

const CREATURE_COLORS = {
	"scale_gold": Color("#FFD700"),       # Escamas douradas
	"chitin_brown": Color("#8B4513"),     # Quitina marrom
	"fire_orange": Color("#FF4500"),      # Laranja fogo
	"spirit_blue": Color("#87CEEB")       # Azul espírito
}

# ===== CRIAÇÃO DE PERSONAGENS DE DESERTO =====

static func create_desert_character(char_type: DesertCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	_create_desert_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_desert_character_animations(sprite_frames: SpriteFrames, char_type: DesertCharacterType):
	var animations = _get_desert_character_animations(char_type)
	var directions = ["south", "north", "east", "west"]
	
	# Criaturas voadoras têm direções adicionais
	if char_type in [DesertCharacterType.DESERT_VULTURE, DesertCharacterType.MIRAGE_SPIRIT, DesertCharacterType.SUN_SPRITE]:
		directions.append_array(["up", "down"])
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			var speed = _get_desert_animation_speed(animation, char_type)
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_desert_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _get_desert_character_animations(char_type: DesertCharacterType) -> Array[String]:
	match char_type:
		DesertCharacterType.DESERT_NOMAD:
			return ["idle", "walk", "ride_camel", "meditate", "drink", "death"]
		DesertCharacterType.SAND_WARRIOR:
			return ["idle", "walk", "run", "scimitar_attack", "shield_block", "sandstorm", "death"]
		DesertCharacterType.DESERT_BANDIT:
			return ["idle", "walk", "run", "ambush", "steal", "escape", "death"]
		DesertCharacterType.SAND_GOLEM:
			return ["idle", "stomp", "sandstorm", "reform", "crumble", "death"]
		DesertCharacterType.GIANT_SCORPION:
			return ["idle", "walk", "sting_attack", "claw_attack", "burrow", "death"]
		DesertCharacterType.DESERT_VULTURE:
			return ["idle", "fly", "soar", "dive_attack", "peck", "death"]
		DesertCharacterType.SAND_WORM:
			return ["idle", "burrow", "emerge", "lunge", "sand_spray", "death"]
		DesertCharacterType.MIRAGE_SPIRIT:
			return ["idle", "float", "shimmer", "illusion", "vanish"]
		DesertCharacterType.CACTUS_MAN:
			return ["idle", "walk", "spike_shoot", "root", "bloom", "death"]
		_:
			return ["idle", "walk", "attack", "death"]

static func _get_desert_animation_speed(animation: String, char_type: DesertCharacterType) -> float:
	match animation:
		"burrow", "emerge":
			return 4.0   # Movimentos subterrâneos
		"shimmer", "illusion":
			return 10.0  # Efeitos de miragem
		"soar", "float":
			return 8.0   # Movimento aéreo
		"meditate", "root":
			return 2.0   # Ações contemplativas
		"sandstorm":
			return 15.0  # Tempestade de areia
		_:
			return 6.0

static func _create_desert_character_frames(char_type: DesertCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_desert_frame_count(animation, char_type)
	
	for i in frame_count:
		var image = _create_desert_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_desert_frame_count(animation: String, char_type: DesertCharacterType) -> int:
	match animation:
		"idle", "float":
			return 3
		"sandstorm", "illusion":
			return 12  # Efeitos longos
		"burrow", "emerge":
			return 8   # Movimentos subterrâneos
		"reform", "crumble":
			return 10  # Transformação de golem
		"dive_attack":
			return 6   # Ataque em mergulho
		_:
			return 4

static func _create_desert_frame(char_type: DesertCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	match char_type:
		DesertCharacterType.DESERT_NOMAD:
			_draw_desert_nomad(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_SULTAN:
			_draw_desert_sultan(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_BANDIT:
			_draw_desert_bandit(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_CAMEL_RIDER:
			_draw_desert_camel_rider(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_MUMMY:
			_draw_desert_mummy(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_CACTUS_MAN, DesertCharacterType.CACTUS_MAN:
			_draw_cactus_man(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_SAND_GOLEM, DesertCharacterType.SAND_GOLEM:
			_draw_sand_golem(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_SAND_WORM, DesertCharacterType.SAND_WORM:
			_draw_sand_worm(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_DJINN:
			_draw_desert_djinn(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_VULTURE:
			_draw_desert_vulture(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_SCORPION, DesertCharacterType.GIANT_SCORPION:
			_draw_giant_scorpion(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_SNAKE:
			_draw_desert_snake(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.DESERT_MIRAGE_SPIRIT, DesertCharacterType.MIRAGE_SPIRIT:
			_draw_mirage_spirit(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.SAND_WARRIOR:
			_draw_sand_warrior(image, center_x, center_y, animation, direction, frame_index, total_frames)
		DesertCharacterType.SUN_SPRITE:
			_draw_sun_sprite(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_desert_creature(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos atmosféricos do deserto
	_apply_desert_atmosphere(image, char_type, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Nômade do Deserto
static func _draw_desert_nomad(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = NOMAD_COLORS
	
	# Robe flutuante
	_draw_nomad_robe(image, x, y + 6, colors.robe, animation, frame, total_frames)
	
	# Cabeça com turbante
	_draw_nomad_head(image, x, y - 8, colors.skin, colors.turban)
	
	# Bengala ou bordão
	_draw_nomad_staff(image, x + 8, y, colors.weapon)
	
	# Animações específicas
	if animation == "ride_camel":
		_draw_camel_riding_animation(image, x, y, frame, total_frames)
	elif animation == "meditate":
		_draw_meditation_animation(image, x, y, frame, total_frames)
	elif animation == "drink":
		_draw_drinking_animation(image, x, y - 8, frame, total_frames)

# Desenhar Guerreiro da Areia
static func _draw_sand_warrior(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = NOMAD_COLORS
	
	# Armadura de bronze
	_draw_bronze_armor(image, x, y + 2, colors.weapon)
	
	# Cabeça com elmo
	_draw_warrior_head(image, x, y - 10, colors.skin, colors.weapon)
	
	# Cimitarra
	if animation == "scimitar_attack":
		_draw_scimitar_attack_animation(image, x, y, colors.weapon, frame, total_frames, direction)
	else:
		_draw_scimitar(image, x + 8, y - 4, colors.weapon)
	
	# Escudo
	if animation == "shield_block":
		_draw_shield_block_animation(image, x - 8, y, colors.weapon, frame, total_frames)
	else:
		_draw_round_shield(image, x - 8, y, colors.weapon)
	
	# Efeito tempestade de areia
	if animation == "sandstorm":
		_draw_warrior_sandstorm_animation(image, x, y, frame, total_frames)

# Desenhar Golem de Areia
static func _draw_sand_golem(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = DESERT_COLORS
	
	# Corpo maciço de areia
	_draw_golem_body(image, x, y + 4, colors.sand_beige, colors.dune_brown)
	
	# Cabeça robusta
	_draw_golem_head(image, x, y - 12, colors.sand_beige)
	
	# Runas brilhantes
	_draw_golem_runes(image, x, y, colors.sun_orange, frame, total_frames)
	
	# Animações específicas
	if animation == "stomp":
		_draw_ground_stomp_animation(image, x, y, frame, total_frames)
	elif animation == "reform":
		_draw_sand_reform_animation(image, x, y, frame, total_frames)
	elif animation == "crumble":
		_draw_crumbling_animation(image, x, y, frame, total_frames)

# Desenhar Escorpião Gigante
static func _draw_giant_scorpion(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo segmentado
	_draw_scorpion_body(image, x, y + 8, colors.chitin_brown)
	
	# Garras
	_draw_scorpion_claws(image, x, y, colors.chitin_brown, animation, frame, total_frames)
	
	# Cauda com ferrão
	_draw_scorpion_tail(image, x, y - 8, colors.chitin_brown, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "sting_attack":
		_draw_sting_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "claw_attack":
		_draw_claw_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "burrow":
		_draw_scorpion_burrow_animation(image, x, y, frame, total_frames)

# Desenhar Abutre do Deserto
static func _draw_desert_vulture(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var vulture_color = Color("#8B4513")
	var beak_color = Color("#FFD700")
	
	# Corpo do abutre
	_draw_vulture_body(image, x, y + 4, vulture_color)
	
	# Cabeça com bico
	_draw_vulture_head(image, x, y - 8, beak_color)
	
	# Asas
	_draw_vulture_wings(image, x, y, vulture_color, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "fly":
		_draw_flying_animation(image, x, y, frame, total_frames)
	elif animation == "soar":
		_draw_soaring_animation(image, x, y, frame, total_frames)
	elif animation == "dive_attack":
		_draw_dive_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "peck":
		_draw_pecking_animation(image, x, y - 8, frame, total_frames)

# Desenhar Verme da Areia
static func _draw_sand_worm(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var worm_color = Color("#DEB887")
	var segment_color = Color("#CD853F")
	
	# Corpo segmentado
	_draw_worm_body(image, x, y, worm_color, animation, frame, total_frames)
	
	# Cabeça com mandíbulas
	_draw_worm_head(image, x, y - 12, worm_color)
	
	# Animações específicas
	if animation == "burrow":
		_draw_worm_burrow_animation(image, x, y, frame, total_frames)
	elif animation == "emerge":
		_draw_worm_emerge_animation(image, x, y, frame, total_frames)
	elif animation == "lunge":
		_draw_worm_lunge_animation(image, x, y, frame, total_frames, direction)
	elif animation == "sand_spray":
		_draw_sand_spray_animation(image, x, y, frame, total_frames)

# Desenhar Espírito da Miragem
static func _draw_mirage_spirit(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Forma etérea
	_draw_spirit_form(image, x, y, colors.spirit_blue, frame, total_frames)
	
	# Aura cintilante
	_draw_spirit_aura(image, x, y, Color.CYAN, frame, total_frames)
	
	# Efeito de distorção
	_draw_mirage_distortion(image, x, y, frame, total_frames)
	
	# Animações específicas
	if animation == "shimmer":
		_draw_shimmering_animation(image, x, y, frame, total_frames)
	elif animation == "illusion":
		_draw_illusion_animation(image, x, y, frame, total_frames)
	elif animation == "vanish":
		_draw_spirit_vanish_animation(image, x, y, frame, total_frames)

# Desenhar Homem-Cacto
static func _draw_cactus_man(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = DESERT_COLORS
	
	# Corpo de cacto
	_draw_cactus_body(image, x, y + 6, colors.cactus_green)
	
	# Cabeça espinhosa
	_draw_cactus_head(image, x, y - 8, colors.cactus_green)
	
	# Espinhos
	_draw_cactus_spines(image, x, y, Color.WHITE, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "spike_shoot":
		_draw_spike_shooting_animation(image, x, y, frame, total_frames, direction)
	elif animation == "root":
		_draw_rooting_animation(image, x, y + 12, frame, total_frames)
	elif animation == "bloom":
		_draw_blooming_animation(image, x, y - 8, frame, total_frames)

# ===== EFEITOS ATMOSFÉRICOS DO DESERTO =====

# Aplicar atmosfera desértica
static func _apply_desert_atmosphere(image: Image, char_type: DesertCharacterType, animation: String, frame: int, total_frames: int):
	# Calor ondulante
	_add_heat_shimmer(image, frame, total_frames)
	
	# Partículas de areia
	_add_sand_particles(image, frame, total_frames)
	
	# Luz solar intensa
	_add_harsh_sunlight(image, frame, total_frames)

# Adicionar ondulação de calor
static func _add_heat_shimmer(image: Image, frame: int, total_frames: int):
	var shimmer_intensity = sin(frame * PI * 3 / total_frames) * 0.05
	
	for x in 32:
		for y in range(35, 48):  # Parte inferior
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Distorção sutil de cor
				var distorted = Color(
					pixel.r + shimmer_intensity,
					pixel.g + shimmer_intensity * 0.5,
					pixel.b,
					pixel.a
				)
				image.set_pixel(x, y, distorted)

# Adicionar partículas de areia
static func _add_sand_particles(image: Image, frame: int, total_frames: int):
	var wind_factor = sin(frame * PI * 2 / total_frames)
	var sand_color = DESERT_COLORS.sand_beige
	
	# Partículas voando
	for i in 5:  # 5 partículas
		var particle_x = int(8 + i * 6 + wind_factor * 3) % 32
		var particle_y = int(20 + sin(frame + i) * 5) % 48
		
		if particle_x >= 0 and particle_x < 32 and particle_y >= 0 and particle_y < 48:
			var current = image.get_pixel(particle_x, particle_y)
			if current.a < 0.3:
				image.set_pixel(particle_x, particle_y, Color(sand_color.r, sand_color.g, sand_color.b, 0.4))

# Adicionar luz solar intensa
static func _add_harsh_sunlight(image: Image, frame: int, total_frames: int):
	var sunlight_intensity = 0.1 + sin(frame * PI / total_frames) * 0.05
	var sun_color = DESERT_COLORS.sun_orange
	
	for x in 32:
		for y in range(0, 20):  # Parte superior
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Iluminação dourada
				var lit = Color(
					min(pixel.r + sunlight_intensity, 1.0),
					min(pixel.g + sunlight_intensity * 0.8, 1.0),
					pixel.b,
					pixel.a
				)
				image.set_pixel(x, y, lit)

# ===== PLACEHOLDER FUNCTIONS =====
# Implementar conforme necessário durante o desenvolvimento

static func _draw_nomad_robe(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_nomad_head(image: Image, x: int, y: int, skin: Color, turban: Color): pass
static func _draw_nomad_staff(image: Image, x: int, y: int, color: Color): pass
static func _draw_camel_riding_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_meditation_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_drinking_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_bronze_armor(image: Image, x: int, y: int, color: Color): pass

# Novos personagens adicionados
static func _draw_desert_sultan(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Sultan - Sultão do deserto com vestes luxuosas
	var robe_color = Color(0.8, 0.6, 0.2, 1.0)   # Robe dourado
	var turban_color = Color(0.9, 0.8, 0.3, 1.0) # Turbante dourado
	var jewel_color = Color(0.6, 0.2, 0.8, 1.0)  # Joias roxas
	# TODO: Implementar sultão com cetro e aura de riqueza
	pass

static func _draw_desert_bandit(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Bandit - Bandido do deserto com cimitarra
	var cloak_color = Color(0.4, 0.3, 0.2, 1.0)  # Manto marrom
	var blade_color = Color(0.8, 0.8, 0.9, 1.0)  # Lâmina prateada
	var scar_color = Color(0.6, 0.2, 0.2, 1.0)   # Cicatrizes
	# TODO: Implementar bandido com movimento furtivo e ataque rápido
	pass

static func _draw_desert_camel_rider(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Camel Rider - Cavaleiro de camelo
	var rider_color = Color(0.6, 0.4, 0.3, 1.0)  # Pele bronzeada
	var camel_color = Color(0.7, 0.5, 0.3, 1.0)  # Pelo do camelo
	var saddle_color = Color(0.5, 0.3, 0.2, 1.0) # Sela de couro
	# TODO: Implementar cavaleiro com camelo e lança
	pass

static func _draw_desert_mummy(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Mummy - Múmia ressuscitada
	var bandage_color = Color(0.9, 0.8, 0.6, 1.0) # Bandagens amareladas
	var shadow_color = Color(0.3, 0.2, 0.1, 0.8)  # Sombras
	var eye_color = Color(0.8, 0.6, 0.2, 1.0)     # Olhos brilhantes
	# TODO: Implementar múmia com bandagens soltas e movimento lento
	pass

static func _draw_desert_djinn(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Djinn - Gênio do deserto
	var body_color = Color(0.4, 0.6, 0.9, 0.8)   # Corpo azul translúcido
	var smoke_color = Color(0.7, 0.7, 0.8, 0.6)  # Fumaça
	var magic_color = Color(0.9, 0.8, 0.3, 1.0)  # Magia dourada
	# TODO: Implementar djinn com forma gasosa e magia
	pass

static func _draw_desert_scorpion(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Scorpion - Escorpião gigante do deserto
	var shell_color = Color(0.6, 0.4, 0.2, 1.0)  # Carapaça marrom
	var claw_color = Color(0.7, 0.5, 0.3, 1.0)   # Garras
	var stinger_color = Color(0.8, 0.6, 0.2, 1.0) # Ferrão
	# TODO: Implementar escorpião com garras e cauda venenosa
	pass

static func _draw_desert_snake(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Desert Snake - Cobra do deserto com padrões de areia
	var scale_color = Color(0.7, 0.5, 0.3, 1.0)  # Escamas arenosas
	var pattern_color = Color(0.5, 0.3, 0.2, 1.0) # Padrão escuro
	var eye_color = Color(0.9, 0.7, 0.2, 1.0)    # Olhos dourados
	# TODO: Implementar cobra com movimento sinuoso e camuflagem
	pass
static func _draw_warrior_head(image: Image, x: int, y: int, skin: Color, metal: Color): pass
static func _draw_scimitar_attack_animation(image: Image, x: int, y: int, color: Color, frame: int, total: int, dir: String): pass
static func _draw_scimitar(image: Image, x: int, y: int, color: Color): pass
static func _draw_shield_block_animation(image: Image, x: int, y: int, color: Color, frame: int, total: int): pass
static func _draw_round_shield(image: Image, x: int, y: int, color: Color): pass
static func _draw_warrior_sandstorm_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_generic_desert_creature(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# Continuar com todas as outras funções de desenho específicas...

# ===== FUNÇÕES DE DESENHO IMPLEMENTADAS =====

# Funções para Golem de Areia
static func _draw_golem_body(image: Image, x: int, y: int, sand_color: Color, shadow_color: Color):
	# Corpo maciço e robusto de areia
	for i in range(-6, 7):
		for j in range(-8, 12):
			if abs(i) <= 5 and j >= -6:
				var distance = sqrt(i*i + j*j)
				if distance <= 8:
					var color = sand_color if distance <= 6 else shadow_color
					image.set_pixel(x + i, y + j, color)

static func _draw_golem_head(image: Image, x: int, y: int, sand_color: Color):
	# Cabeça quadrada característica de golem
	for i in range(-4, 5):
		for j in range(-4, 2):
			if abs(i) <= 3 and j >= -3:
				image.set_pixel(x + i, y + j, sand_color)
	
	# Olhos brilhantes
	var eye_color = Color("#FFD700")  # Dourado
	image.set_pixel(x - 2, y - 1, eye_color)
	image.set_pixel(x + 2, y - 1, eye_color)

static func _draw_golem_runes(image: Image, x: int, y: int, rune_color: Color, frame: int, total_frames: int):
	var glow_intensity = 0.8 + sin(frame * PI * 2 / total_frames) * 0.3
	var glowing_rune = Color(rune_color.r * glow_intensity, rune_color.g * glow_intensity, rune_color.b * glow_intensity, rune_color.a)
	
	# Runas místicas no peito
	var rune_positions = [
		[0, -2], [-1, 0], [1, 0], [0, 2], [-2, -1], [2, -1]
	]
	
	for pos in rune_positions:
		var rune_x = x + pos[0]
		var rune_y = y + pos[1]
		if rune_x >= 0 and rune_x < 32 and rune_y >= 0 and rune_y < 48:
			image.set_pixel(rune_x, rune_y, glowing_rune)

static func _draw_ground_stomp_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var stomp_intensity = sin(frame * PI / total_frames)
	var dust_color = Color("#D2B48C", 0.6)  # Poeira bege
	
	# Ondas de choque no chão
	for i in range(-8, 9):
		var wave_y = y + 12 + int(stomp_intensity * 2)
		if wave_y < 48:
			image.set_pixel(x + i, wave_y, dust_color)
			if wave_y + 1 < 48:
				image.set_pixel(x + i, wave_y + 1, Color(dust_color.r, dust_color.g, dust_color.b, dust_color.a * 0.5))

static func _draw_sand_reform_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var reform_progress = float(frame) / total_frames
	var sand_particles = Color("#F4A460", 0.8)
	
	# Partículas de areia se reunindo
	for i in range(int(reform_progress * 12)):
		var angle = i * PI * 2 / 12
		var particle_x = x + int(cos(angle) * (8 - reform_progress * 6))
		var particle_y = y + int(sin(angle) * (8 - reform_progress * 6))
		
		if particle_x >= 0 and particle_x < 32 and particle_y >= 0 and particle_y < 48:
			image.set_pixel(particle_x, particle_y, sand_particles)

static func _draw_crumbling_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var crumble_progress = float(frame) / total_frames
	var crumble_color = Color("#DEB887", 1.0 - crumble_progress)
	
	# Efeito de desmoronamento
	for i in range(-4, 5):
		for j in range(-4, 8):
			if abs(i) + abs(j) <= 6:
				var fall_y = y + j + int(crumble_progress * 8)
				if fall_y < 48:
					image.set_pixel(x + i, fall_y, crumble_color)

# Funções para Escorpião Gigante
static func _draw_scorpion_body(image: Image, x: int, y: int, shell_color: Color):
	# Corpo segmentado do escorpião
	for i in range(-4, 5):
		for j in range(-2, 6):
			if i*i + j*j <= 16:
				image.set_pixel(x + i, y + j, shell_color)
	
	# Segmentos do abdômen
	for segment in range(3):
		var seg_y = y + 6 + segment * 2
		if seg_y < 48:
			for i in range(-2, 3):
				image.set_pixel(x + i, seg_y, shell_color)

static func _draw_scorpion_claws(image: Image, x: int, y: int, claw_color: Color, animation: String, frame: int, total_frames: int):
	var claw_offset = 0
	if animation == "attack":
		claw_offset = int(sin(frame * PI * 2 / total_frames) * 2)
	
	# Garra esquerda
	for i in range(-8, -4):
		for j in range(-1 + claw_offset, 2 + claw_offset):
			if x + i >= 0 and y + j >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, claw_color)
	
	# Garra direita
	for i in range(5, 9):
		for j in range(-1 + claw_offset, 2 + claw_offset):
			if x + i < 32 and y + j >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, claw_color)

static func _draw_scorpion_tail(image: Image, x: int, y: int, stinger_color: Color, animation: String, frame: int, total_frames: int):
	var tail_curve = sin(frame * PI * 2 / total_frames) * 3 if animation == "sting" else 0
	
	# Cauda curvada
	for segment in range(5):
		var seg_x = x + int(segment * 0.5)
		var seg_y = y - 8 - segment + int(tail_curve)
		
		if seg_x >= 0 and seg_x < 32 and seg_y >= 0 and seg_y < 48:
			image.set_pixel(seg_x, seg_y, stinger_color)
	
	# Ferrão venenoso
	var stinger_x = x + 2
	var stinger_y = y - 12 + int(tail_curve)
	if stinger_x < 32 and stinger_y >= 0:
		image.set_pixel(stinger_x, stinger_y, Color("#8B0000"))  # Vermelho escuro

static func _draw_sting_attack_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var attack_progress = float(frame) / total_frames
	var sting_distance = int(attack_progress * 8)
	
	var dir_x = 1 if direction == "east" else (-1 if direction == "west" else 0)
	var dir_y = 1 if direction == "south" else (-1 if direction == "north" else 0)
	
	# Trajetória do ataque
	for i in range(sting_distance):
		var attack_x = x + dir_x * i
		var attack_y = y + dir_y * i - 8
		
		if attack_x >= 0 and attack_x < 32 and attack_y >= 0 and attack_y < 48:
			image.set_pixel(attack_x, attack_y, Color("#FF0000", 0.7))

static func _draw_claw_attack_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var swipe_angle = sin(frame * PI / total_frames) * PI / 3
	
	# Efeito de garrada
	for i in range(3):
		var swipe_x = x + int(cos(swipe_angle) * (4 + i))
		var swipe_y = y + int(sin(swipe_angle) * 2)
		
		if swipe_x >= 0 and swipe_x < 32 and swipe_y >= 0 and swipe_y < 48:
			image.set_pixel(swipe_x, swipe_y, Color("#8B4513", 0.6))

static func _draw_scorpion_burrow_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var burrow_depth = int(frame * 8.0 / total_frames)
	var sand_color = Color("#F4A460", 0.8)
	
	# Areia sendo escavada
	for i in range(-3, 4):
		for j in range(burrow_depth):
			var sand_y = y + 8 + j
			if sand_y < 48:
				image.set_pixel(x + i, sand_y, sand_color)

# Funções para Abutre do Deserto
static func _draw_vulture_body(image: Image, x: int, y: int, feather_color: Color):
	# Corpo do abutre
	for i in range(-3, 4):
		for j in range(-2, 4):
			if i*i + j*j <= 9:
				image.set_pixel(x + i, y + j, feather_color)

static func _draw_vulture_head(image: Image, x: int, y: int, beak_color: Color):
	# Cabeça pequena
	for i in range(-2, 3):
		for j in range(-3, 0):
			if i*i + j*j <= 4:
				image.set_pixel(x + i, y + j, Color("#654321"))  # Marrom escuro
	
	# Bico curvado característico
	image.set_pixel(x, y - 4, beak_color)
	image.set_pixel(x + 1, y - 3, beak_color)

static func _draw_vulture_wings(image: Image, x: int, y: int, wing_color: Color, animation: String, frame: int, total_frames: int):
	var wing_spread = 6
	if animation == "fly":
		wing_spread = 8 + int(sin(frame * PI * 2 / total_frames) * 2)
	elif animation == "soar":
		wing_spread = 10  # Asas totalmente abertas
	
	# Asa esquerda
	for i in range(-wing_spread, -2):
		for j in range(-1, 2):
			if x + i >= 0 and y + j >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, wing_color)
	
	# Asa direita
	for i in range(3, wing_spread + 1):
		for j in range(-1, 2):
			if x + i < 32 and y + j >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, wing_color)

static func _draw_flying_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var altitude_bob = int(sin(frame * PI * 2 / total_frames) * 2)
	# Ajustar posição Y baseado na altitude - pode ser implementado conforme necessário

static func _draw_soaring_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	# Planagem estável - movimento mínimo
	var gentle_sway = int(sin(frame * PI / total_frames) * 1)

static func _draw_dive_attack_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var dive_distance = int(frame * 12.0 / total_frames)
	var motion_blur = Color("#8B4513", 0.4)
	
	# Rastro do mergulho
	for i in range(dive_distance):
		var blur_y = y + i
		if blur_y < 48:
			image.set_pixel(x, blur_y, motion_blur)

static func _draw_pecking_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var peck_motion = int(sin(frame * PI / total_frames) * 3)
	# Movimento de bicar - pode ajustar cabeça conforme necessário

# Funções para Verme de Areia
static func _draw_worm_body(image: Image, x: int, y: int, segment_color: Color, animation: String, frame: int, total_frames: int):
	var worm_length = 12
	var undulation = sin(frame * PI * 2 / total_frames) * 2
	
	# Corpo segmentado ondulante
	for segment in range(worm_length):
		var seg_x = x + int(sin(segment * 0.5 + frame * 0.2) * undulation)
		var seg_y = y + segment - 6
		
		if seg_x >= 0 and seg_x < 32 and seg_y >= 0 and seg_y < 48:
			# Largura varia ao longo do corpo
			var width = 3 - abs(segment - worm_length/2) / 3
			for w in range(int(-width), int(width) + 1):
				if seg_x + w >= 0 and seg_x + w < 32:
					image.set_pixel(seg_x + w, seg_y, segment_color)

static func _draw_worm_head(image: Image, x: int, y: int, mouth_color: Color):
	# Cabeça com boca circular
	for i in range(-2, 3):
		for j in range(-3, 1):
			if i*i + j*j <= 4:
				image.set_pixel(x + i, y + j, Color("#8B4513"))  # Marrom
	
	# Boca com dentes
	image.set_pixel(x, y - 1, mouth_color)
	image.set_pixel(x - 1, y, Color("#FFFACD"))  # Dente
	image.set_pixel(x + 1, y, Color("#FFFACD"))  # Dente

static func _draw_worm_burrow_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var burrow_progress = float(frame) / total_frames
	var sand_spray = Color("#F4A460", 0.7)
	
	# Areia sendo expelida
	for i in range(int(burrow_progress * 8)):
		var spray_angle = i * PI / 4
		var spray_x = x + int(cos(spray_angle) * (4 + burrow_progress * 6))
		var spray_y = y + int(sin(spray_angle) * (2 + burrow_progress * 4))
		
		if spray_x >= 0 and spray_x < 32 and spray_y >= 0 and spray_y < 48:
			image.set_pixel(spray_x, spray_y, sand_spray)

static func _draw_worm_emerge_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var emerge_height = int(frame * 16.0 / total_frames)
	
	# Verme emergindo do chão
	for i in range(emerge_height):
		var emerge_y = y + 8 - i
		if emerge_y >= 0 and emerge_y < 48:
			for w in range(-2, 3):
				image.set_pixel(x + w, emerge_y, Color("#8B4513"))

static func _draw_worm_lunge_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var lunge_distance = int(sin(frame * PI / total_frames) * 8)
	
	var dir_x = 1 if direction == "east" else (-1 if direction == "west" else 0)
	var dir_y = 1 if direction == "south" else (-1 if direction == "north" else 0)
	
	# Movimento de ataque
	var lunge_x = x + dir_x * lunge_distance
	var lunge_y = y + dir_y * lunge_distance
	
	if lunge_x >= 0 and lunge_x < 32 and lunge_y >= 0 and lunge_y < 48:
		# Rastro do movimento
		image.set_pixel(lunge_x, lunge_y, Color("#654321", 0.6))

static func _draw_sand_spray_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var spray_intensity = sin(frame * PI / total_frames)
	var sand_color = Color("#F4A460", 0.8 * spray_intensity)
	
	# Jato de areia
	for i in range(8):
		var spray_x = x + i
		var spray_y = y - 2 + int(sin(i * 0.5) * 3)
		
		if spray_x < 32 and spray_y >= 0 and spray_y < 48:
			image.set_pixel(spray_x, spray_y, sand_color)

# Funções para Espírito da Miragem
static func _draw_spirit_form(image: Image, x: int, y: int, spirit_color: Color, frame: int, total_frames: int):
	var shimmer_intensity = 0.7 + sin(frame * PI * 2 / total_frames) * 0.3
	var shimmering = Color(spirit_color.r, spirit_color.g, spirit_color.b, shimmer_intensity)
	
	# Forma etérea humanóide
	for i in range(-3, 4):
		for j in range(-8, 8):
			var distance = sqrt(i*i + j*j)
			if distance <= 6:
				var alpha = (1.0 - distance/6) * shimmer_intensity
				var ethereal = Color(spirit_color.r, spirit_color.g, spirit_color.b, alpha)
				image.set_pixel(x + i, y + j, ethereal)

static func _draw_spirit_aura(image: Image, x: int, y: int, aura_color: Color, frame: int, total_frames: int):
	var aura_radius = 8 + int(sin(frame * PI / total_frames) * 2)
	
	# Aura pulsante
	for i in range(-aura_radius, aura_radius + 1):
		for j in range(-aura_radius, aura_radius + 1):
			var distance = sqrt(i*i + j*j)
			if distance >= 4 and distance <= aura_radius:
				var px = x + i
				var py = y + j
				if px >= 0 and px < 32 and py >= 0 and py < 48:
					var intensity = (1.0 - distance/aura_radius) * 0.3
					var aura_pixel = Color(aura_color.r, aura_color.g, aura_color.b, intensity)
					image.set_pixel(px, py, aura_pixel)

static func _draw_mirage_distortion(image: Image, x: int, y: int, frame: int, total_frames: int):
	var distortion_strength = sin(frame * PI * 2 / total_frames) * 0.5
	
	# Efeito de distorção do calor
	for i in range(-6, 7):
		for j in range(-6, 7):
			var px = x + i
			var py = y + j + int(sin((i + frame) * 0.5) * distortion_strength)
			
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var distortion_color = Color(1.0, 1.0, 1.0, 0.1)
				image.set_pixel(px, py, distortion_color)

static func _draw_shimmering_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var shimmer_wave = sin(frame * PI * 2 / total_frames)
	var shimmer_color = Color(1.0, 1.0, 0.8, 0.6 * abs(shimmer_wave))
	
	# Ondas de calor cintilantes
	for i in range(-4, 5):
		var shimmer_y = y + int(sin(i * 0.8 + frame * 0.3) * 2)
		if shimmer_y >= 0 and shimmer_y < 48:
			image.set_pixel(x + i, shimmer_y, shimmer_color)

static func _draw_illusion_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var illusion_alpha = 0.8 * sin(frame * PI / total_frames)
	var illusion_color = Color(0.9, 0.9, 1.0, abs(illusion_alpha))
	
	# Múltiplas imagens fantasma
	var offsets = [[-2, -1], [2, 1], [-1, 2], [1, -2]]
	
	for offset in offsets:
		var ghost_x = x + offset[0]
		var ghost_y = y + offset[1]
		if ghost_x >= 0 and ghost_x < 32 and ghost_y >= 0 and ghost_y < 48:
			image.set_pixel(ghost_x, ghost_y, illusion_color)

static func _draw_spirit_vanish_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var vanish_progress = float(frame) / total_frames
	var fade_alpha = 1.0 - vanish_progress
	
	# Desvanecimento gradual
	for i in range(-3, 4):
		for j in range(-4, 5):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var vanish_color = Color(0.8, 0.8, 1.0, fade_alpha * 0.5)
				image.set_pixel(px, py, vanish_color)

# Funções para Homem Cacto
static func _draw_cactus_body(image: Image, x: int, y: int, cactus_color: Color):
	# Corpo cilíndrico do cacto
	for i in range(-3, 4):
		for j in range(-6, 10):
			if abs(i) <= 2 or (abs(i) == 3 and abs(j) <= 6):
				image.set_pixel(x + i, y + j, cactus_color)
	
	# Braços laterais como cactos
	for arm_j in range(-2, 4):
		image.set_pixel(x - 5, y + arm_j, cactus_color)  # Braço esquerdo
		image.set_pixel(x + 5, y + arm_j, cactus_color)  # Braço direito

static func _draw_cactus_head(image: Image, x: int, y: int, head_color: Color):
	# Cabeça em formato de cacto
	for i in range(-2, 3):
		for j in range(-4, 0):
			if abs(i) <= 1 or j >= -2:
				image.set_pixel(x + i, y + j, head_color)
	
	# Olhos simples
	image.set_pixel(x - 1, y - 2, Color("#000000"))
	image.set_pixel(x + 1, y - 2, Color("#000000"))

static func _draw_cactus_spines(image: Image, x: int, y: int, spine_color: Color, animation: String, frame: int, total_frames: int):
	var spine_intensity = 1.0
	if animation == "attack":
		spine_intensity = 1.0 + sin(frame * PI * 2 / total_frames) * 0.5
	
	# Espinhos ao redor do corpo
	var spine_positions = [
		[-4, -2], [-4, 0], [-4, 2], [4, -2], [4, 0], [4, 2],
		[-2, -7], [0, -7], [2, -7], [-1, 8], [1, 8]
	]
	
	for pos in spine_positions:
		var spine_x = x + pos[0]
		var spine_y = y + pos[1]
		if spine_x >= 0 and spine_x < 32 and spine_y >= 0 and spine_y < 48:
			var spine_pixel = Color(spine_color.r * spine_intensity, spine_color.g * spine_intensity, spine_color.b * spine_intensity, spine_color.a)
			image.set_pixel(spine_x, spine_y, spine_pixel)

static func _draw_spike_shooting_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var spike_distance = int(frame * 12.0 / total_frames)
	var spike_color = Color("#8B4513")
	
	var dir_x = 1 if direction == "east" else (-1 if direction == "west" else 0)
	var dir_y = 1 if direction == "south" else (-1 if direction == "north" else 0)
	
	# Projétil de espinho
	for i in range(spike_distance):
		var spike_x = x + dir_x * i
		var spike_y = y + dir_y * i
		
		if spike_x >= 0 and spike_x < 32 and spike_y >= 0 and spike_y < 48:
			image.set_pixel(spike_x, spike_y, spike_color)

static func _draw_rooting_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var root_growth = int(frame * 6.0 / total_frames)
	var root_color = Color("#654321")
	
	# Raízes crescendo no chão
	for i in range(-root_growth, root_growth + 1):
		var root_y = y + 10 + abs(i) / 2
		if root_y < 48:
			image.set_pixel(x + i, root_y, root_color)

static func _draw_blooming_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var bloom_progress = float(frame) / total_frames
	var flower_color = Color("#FF69B4", bloom_progress)  # Rosa
	
	# Flor desabrochando no topo
	if bloom_progress > 0.5:
		var bloom_size = int((bloom_progress - 0.5) * 6)
		for i in range(-bloom_size, bloom_size + 1):
			for j in range(-bloom_size, bloom_size + 1):
				if i*i + j*j <= bloom_size*bloom_size:
					var bloom_x = x + i
					var bloom_y = y - 8 + j
					if bloom_x >= 0 and bloom_x < 32 and bloom_y >= 0 and bloom_y < 48:
						image.set_pixel(bloom_x, bloom_y, flower_color)

# Função para Sun Sprite (Sprite do Sol)
static func _draw_sun_sprite(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var sun_core = Color("#FFD700")       # Dourado brilhante
	var sun_rays = Color("#FFA500", 0.8)  # Laranja translúcido
	var light_color = Color("#FFFF99", 0.6)  # Amarelo claro
	
	# Núcleo solar
	for i in range(-2, 3):
		for j in range(-2, 3):
			if i*i + j*j <= 4:
				image.set_pixel(x + i, y + j, sun_core)
	
	# Raios solares pulsantes
	var ray_intensity = 0.8 + sin(frame * PI * 2 / total_frames) * 0.3
	var ray_length = 6 + int(ray_intensity * 2)
	
	# 8 raios principais
	for angle in range(0, 360, 45):
		var rad = deg_to_rad(angle)
		for r in range(3, ray_length):
			var ray_x = x + int(cos(rad) * r)
			var ray_y = y + int(sin(rad) * r)
			
			if ray_x >= 0 and ray_x < 32 and ray_y >= 0 and ray_y < 48:
				var ray_alpha = (1.0 - float(r - 3) / (ray_length - 3)) * ray_intensity
				var ray_color = Color(sun_rays.r, sun_rays.g, sun_rays.b, ray_alpha)
				image.set_pixel(ray_x, ray_y, ray_color)
	
	# Aura de luz
	for i in range(-8, 9):
		for j in range(-8, 9):
			var distance = sqrt(i*i + j*j)
			if distance >= 4 and distance <= 8:
				var px = x + i
				var py = y + j
				if px >= 0 and px < 32 and py >= 0 and py < 48:
					var light_intensity = (1.0 - distance/8) * 0.3 * ray_intensity
					var light_pixel = Color(light_color.r, light_color.g, light_color.b, light_intensity)
					image.set_pixel(px, py, light_pixel)
	
	# Animações específicas
	if animation == "flare":
		# Explosão de luz
		var flare_radius = int(frame * 12.0 / total_frames)
		for i in range(-flare_radius, flare_radius + 1):
			for j in range(-flare_radius, flare_radius + 1):
				var distance = sqrt(i*i + j*j)
				if distance <= flare_radius:
					var fx = x + i
					var fy = y + j
					if fx >= 0 and fx < 32 and fy >= 0 and fy < 48:
						var flare_intensity = (1.0 - distance/flare_radius) * 0.6
						var flare_color = Color(1.0, 1.0, 0.8, flare_intensity)
						image.set_pixel(fx, fy, flare_color)
