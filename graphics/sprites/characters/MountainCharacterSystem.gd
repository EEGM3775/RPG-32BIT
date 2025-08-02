# ===== SISTEMA DE PERSONAGENS DE MONTANHA =====
# Personagens específicos para ambientes montanhosos e rochosos

extends Node
class_name MountainCharacterSystem

# ===== TIPOS DE PERSONAGENS DE MONTANHA =====
enum MountainCharacterType {
	# Humanoides
	MOUNTAIN_CLIMBER,
	DWARF_MINER,
	MOUNTAIN_HERMIT,
	STONE_GUARDIAN,
	AVALANCHE_SHAMAN,
	
	# Criaturas Grandes
	ROCK_TROLL,
	MOUNTAIN_DRAGON,
	CRYSTAL_GOLEM,
	STONE_GIANT,
	
	# Criaturas Médias
	MOUNTAIN_GOAT,
	ROCK_EAGLE,
	MOUNTAIN_BEAR,
	CRYSTAL_SPIDER,
	
	# Criaturas Pequenas
	MOUNTAIN_RABBIT,
	STONE_BEETLE,
	CRYSTAL_BAT,
	
	# Espíritos/Místicas
	WIND_ELEMENTAL,
	MOUNTAIN_SPIRIT,
	AVALANCHE_SPIRIT,
	CRYSTAL_SPIRIT,
	GRIFFIN
}

# ===== PALETAS DE CORES DA MONTANHA =====
const MOUNTAIN_COLORS = {
	"stone_gray": Color("#696969"),       # Cinza pedra
	"granite_dark": Color("#2F4F4F"),     # Granito escuro
	"snow_white": Color("#F0F8FF"),       # Branco neve
	"crystal_blue": Color("#4169E1"),     # Azul cristal
	"iron_silver": Color("#C0C0C0"),      # Prata ferro
	"copper_brown": Color("#B87333"),     # Marrom cobre
	"sky_blue": Color("#87CEEB")          # Azul céu
}

const DWARF_COLORS = {
	"beard": Color("#8B4513"),           # Barba marrom
	"armor": Color("#4682B4"),           # Armadura azul
	"skin": Color("#DDBEA9"),            # Pele clara
	"axe": Color("#696969")              # Machado cinza
}

const CREATURE_COLORS = {
	"fur_brown": Color("#8B4513"),       # Pelagem marrom
	"feather_dark": Color("#2F4F4F"),    # Penas escuras
	"crystal_glow": Color("#E0E0E0"),    # Brilho cristal
	"stone_moss": Color("#9ACD32")       # Musgo na pedra
}

# ===== CRIAÇÃO DE PERSONAGENS DE MONTANHA =====

static func create_mountain_character(char_type: MountainCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	_create_mountain_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_mountain_character_animations(sprite_frames: SpriteFrames, char_type: MountainCharacterType):
	var animations = _get_mountain_character_animations(char_type)
	var directions = ["south", "north", "east", "west"]
	
	# Criaturas voadoras têm direções adicionais
	if char_type in [MountainCharacterType.ROCK_EAGLE, MountainCharacterType.WIND_ELEMENTAL, MountainCharacterType.GRIFFIN, MountainCharacterType.CRYSTAL_BAT]:
		directions.append_array(["up", "down"])
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			var speed = _get_mountain_animation_speed(animation, char_type)
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_mountain_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _get_mountain_character_animations(char_type: MountainCharacterType) -> Array[String]:
	match char_type:
		MountainCharacterType.MOUNTAIN_CLIMBER:
			return ["idle", "walk", "climb", "rappel", "rest", "death"]
		MountainCharacterType.DWARF_MINER:
			return ["idle", "walk", "mine", "carry_ore", "drink_ale", "sing", "death"]
		MountainCharacterType.MOUNTAIN_HERMIT:
			return ["idle", "walk", "meditate", "tend_fire", "study", "death"]
		MountainCharacterType.ROCK_TROLL:
			return ["idle", "stomp", "throw_boulder", "pound_chest", "roar", "death"]
		MountainCharacterType.CRYSTAL_GOLEM:
			return ["idle", "walk", "crystal_beam", "resonate", "shatter", "reform", "death"]
		MountainCharacterType.MOUNTAIN_GOAT:
			return ["idle", "walk", "leap", "graze", "headbutt", "death"]
		MountainCharacterType.ROCK_EAGLE:
			return ["idle", "fly", "soar", "dive", "perch", "screech", "death"]
		MountainCharacterType.MOUNTAIN_BEAR:
			return ["idle", "walk", "run", "swipe", "rear_up", "hibernate", "death"]
		MountainCharacterType.WIND_ELEMENTAL:
			return ["idle", "whirl", "gust", "tornado", "disperse"]
		MountainCharacterType.GRIFFIN:
			return ["idle", "fly", "land", "pounce", "screech", "majesty", "death"]
		_:
			return ["idle", "walk", "attack", "death"]

static func _get_mountain_animation_speed(animation: String, char_type: MountainCharacterType) -> float:
	match animation:
		"climb", "rappel":
			return 4.0   # Escalada lenta
		"soar", "whirl":
			return 8.0   # Movimento aéreo
		"resonate", "meditate":
			return 3.0   # Ações concentradas
		"tornado", "shatter":
			return 15.0  # Efeitos intensos
		"hibernate":
			return 1.0   # Muito lento
		_:
			return 6.0

static func _create_mountain_character_frames(char_type: MountainCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_mountain_frame_count(animation, char_type)
	
	for i in frame_count:
		var image = _create_mountain_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_mountain_frame_count(animation: String, char_type: MountainCharacterType) -> int:
	match animation:
		"idle", "perch":
			return 3
		"tornado", "crystal_beam":
			return 12  # Efeitos mágicos longos
		"climb", "rappel":
			return 8   # Movimentos de escalada
		"reform", "shatter":
			return 10  # Transformação de cristal
		"majesty":
			return 6   # Pose majestosa do grifo
		_:
			return 4

static func _create_mountain_frame(char_type: MountainCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	match char_type:
		MountainCharacterType.MOUNTAIN_CLIMBER:
			_draw_mountain_climber(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.DWARF_MINER:
			_draw_dwarf_miner(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.ROCK_TROLL:
			_draw_rock_troll(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.CRYSTAL_GOLEM:
			_draw_crystal_golem(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.MOUNTAIN_GOAT:
			_draw_mountain_goat(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.ROCK_EAGLE:
			_draw_rock_eagle(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.MOUNTAIN_BEAR:
			_draw_mountain_bear(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.WIND_ELEMENTAL:
			_draw_wind_elemental(image, center_x, center_y, animation, direction, frame_index, total_frames)
		MountainCharacterType.GRIFFIN:
			_draw_griffin(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_mountain_creature(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos atmosféricos da montanha
	_apply_mountain_atmosphere(image, char_type, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Alpinista
static func _draw_mountain_climber(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var climber_color = Color("#8B4513")
	var gear_color = Color("#C0C0C0")
	
	# Corpo com equipamento de escalada
	_draw_climber_body(image, x, y + 6, climber_color, gear_color)
	
	# Cabeça com capacete
	_draw_climber_head(image, x, y - 8, Color("#DDBEA9"), gear_color)
	
	# Equipamentos
	_draw_climbing_gear(image, x, y, gear_color)
	
	# Animações específicas
	if animation == "climb":
		_draw_climbing_animation(image, x, y, frame, total_frames, direction)
	elif animation == "rappel":
		_draw_rappelling_animation(image, x, y, frame, total_frames)
	elif animation == "rest":
		_draw_resting_animation(image, x, y, frame, total_frames)

# Desenhar Anão Minerador
static func _draw_dwarf_miner(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = DWARF_COLORS
	
	# Corpo anão robusto
	_draw_dwarf_body(image, x, y + 8, colors.armor)
	
	# Cabeça com barba
	_draw_dwarf_head(image, x, y - 6, colors.skin, colors.beard)
	
	# Machado ou picareta
	if animation == "mine":
		_draw_mining_animation(image, x, y, colors.axe, frame, total_frames)
	elif animation == "carry_ore":
		_draw_ore_carrying_animation(image, x, y, frame, total_frames)
	else:
		_draw_dwarf_axe(image, x + 8, y, colors.axe)
	
	# Animações específicas
	if animation == "drink_ale":
		_draw_ale_drinking_animation(image, x, y, frame, total_frames)
	elif animation == "sing":
		_draw_singing_animation(image, x, y - 6, frame, total_frames)

# Desenhar Troll das Rochas
static func _draw_rock_troll(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = MOUNTAIN_COLORS
	
	# Corpo massivo de pedra
	_draw_stone_body(image, x, y + 4, colors.granite_dark, colors.stone_gray)
	
	# Cabeça de pedra
	_draw_stone_head(image, x, y - 12, colors.granite_dark)
	
	# Musgo e cristais incrustados
	_draw_rock_formations(image, x, y, colors.crystal_blue, CREATURE_COLORS.stone_moss)
	
	# Animações específicas
	if animation == "throw_boulder":
		_draw_boulder_throw_animation(image, x, y, frame, total_frames, direction)
	elif animation == "pound_chest":
		_draw_chest_pounding_animation(image, x, y, frame, total_frames)
	elif animation == "roar":
		_draw_troll_roar_animation(image, x, y - 12, frame, total_frames)

# Desenhar Golem de Cristal
static func _draw_crystal_golem(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = MOUNTAIN_COLORS
	
	# Corpo cristalino
	_draw_crystal_body(image, x, y + 4, colors.crystal_blue, colors.snow_white)
	
	# Cabeça de cristal
	_draw_crystal_head(image, x, y - 12, colors.crystal_blue)
	
	# Energia cristalina
	_draw_crystal_energy(image, x, y, colors.crystal_blue, frame, total_frames)
	
	# Animações específicas
	if animation == "crystal_beam":
		_draw_beam_attack_animation(image, x, y, colors.crystal_blue, frame, total_frames, direction)
	elif animation == "resonate":
		_draw_resonance_animation(image, x, y, frame, total_frames)
	elif animation == "shatter":
		_draw_shattering_animation(image, x, y, frame, total_frames)
	elif animation == "reform":
		_draw_crystal_reform_animation(image, x, y, frame, total_frames)

# Desenhar Cabra da Montanha
static func _draw_mountain_goat(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo da cabra
	_draw_goat_body(image, x, y + 8, colors.fur_brown, Color.WHITE)
	
	# Cabeça com chifres
	_draw_goat_head(image, x, y - 4, colors.fur_brown, Color.BLACK)
	
	# Pernas ágeis
	_draw_goat_legs(image, x, y + 12, colors.fur_brown, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "leap":
		_draw_leaping_animation(image, x, y, frame, total_frames)
	elif animation == "graze":
		_draw_grazing_animation(image, x, y, frame, total_frames)
	elif animation == "headbutt":
		_draw_headbutt_animation(image, x, y, frame, total_frames, direction)

# Desenhar Águia das Rochas
static func _draw_rock_eagle(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo da águia
	_draw_eagle_body(image, x, y + 4, colors.feather_dark, Color.WHITE)
	
	# Cabeça com bico
	_draw_eagle_head(image, x, y - 8, colors.feather_dark, Color.YELLOW)
	
	# Asas poderosas
	_draw_eagle_wings(image, x, y, colors.feather_dark, animation, frame, total_frames)
	
	# Garras
	_draw_eagle_talons(image, x, y + 12, Color.YELLOW)
	
	# Animações específicas
	if animation == "fly":
		_draw_eagle_flying_animation(image, x, y, frame, total_frames)
	elif animation == "dive":
		_draw_dive_animation(image, x, y, frame, total_frames, direction)
	elif animation == "screech":
		_draw_screeching_animation(image, x, y - 8, frame, total_frames)

# Desenhar Urso da Montanha
static func _draw_mountain_bear(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo do urso
	_draw_bear_body(image, x, y + 6, colors.fur_brown)
	
	# Cabeça do urso
	_draw_bear_head(image, x, y - 6, colors.fur_brown)
	
	# Patas poderosas
	_draw_bear_paws(image, x, y + 14, colors.fur_brown, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "swipe":
		_draw_swipe_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "rear_up":
		_draw_rearing_animation(image, x, y, frame, total_frames)
	elif animation == "hibernate":
		_draw_hibernation_animation(image, x, y, frame, total_frames)

# Desenhar Elemental do Vento
static func _draw_wind_elemental(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = MOUNTAIN_COLORS
	
	# Forma etérea de vento
	_draw_wind_form(image, x, y, colors.sky_blue, frame, total_frames)
	
	# Espirais de ar
	_draw_air_spirals(image, x, y, Color.WHITE, frame, total_frames)
	
	# Efeito de transparência
	_draw_ethereal_effect(image, x, y, frame, total_frames)
	
	# Animações específicas
	if animation == "whirl":
		_draw_whirling_animation(image, x, y, frame, total_frames)
	elif animation == "gust":
		_draw_gust_animation(image, x, y, frame, total_frames, direction)
	elif animation == "tornado":
		_draw_tornado_animation(image, x, y, frame, total_frames)
	elif animation == "disperse":
		_draw_dispersing_animation(image, x, y, frame, total_frames)

# Desenhar Grifo
static func _draw_griffin(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var feather_color = Color("#8B4513")
	var beak_color = Color("#FFD700")
	var lion_color = Color("#DEB887")
	
	# Corpo de leão
	_draw_lion_body(image, x, y + 6, lion_color)
	
	# Cabeça e bico de águia
	_draw_griffin_head(image, x, y - 8, feather_color, beak_color)
	
	# Asas de águia
	_draw_griffin_wings(image, x, y, feather_color, animation, frame, total_frames)
	
	# Garras dianteiras de águia
	_draw_griffin_front_talons(image, x, y + 2, Color.YELLOW)
	
	# Patas traseiras de leão
	_draw_griffin_rear_paws(image, x, y + 14, lion_color)
	
	# Animações específicas
	if animation == "pounce":
		_draw_pouncing_animation(image, x, y, frame, total_frames, direction)
	elif animation == "majesty":
		_draw_majestic_pose_animation(image, x, y, frame, total_frames)

# ===== EFEITOS ATMOSFÉRICOS DA MONTANHA =====

# Aplicar atmosfera montanhosa
static func _apply_mountain_atmosphere(image: Image, char_type: MountainCharacterType, animation: String, frame: int, total_frames: int):
	# Ar rarefeito
	_add_thin_air_effect(image, frame, total_frames)
	
	# Cristais de gelo
	_add_ice_crystals(image, frame, total_frames)
	
	# Ecos e reverberação
	_add_echo_effects(image, char_type, animation, frame, total_frames)

# Adicionar efeito de ar rarefeito
static func _add_thin_air_effect(image: Image, frame: int, total_frames: int):
	var transparency_factor = 0.95 + sin(frame * PI / total_frames) * 0.03
	
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Ligeira transparência adicional
				var thin_air = Color(pixel.r, pixel.g, pixel.b, pixel.a * transparency_factor)
				image.set_pixel(x, y, thin_air)

# Adicionar cristais de gelo
static func _add_ice_crystals(image: Image, frame: int, total_frames: int):
	var crystal_intensity = sin(frame * PI * 2 / total_frames) * 0.5 + 0.5
	var crystal_color = MOUNTAIN_COLORS.snow_white
	
	# Cristais flutuando
	for i in 4:  # 4 cristais
		var crystal_x = int(4 + i * 8 + crystal_intensity * 2) % 32
		var crystal_y = int(10 + sin(frame + i * 2) * 3) % 48
		
		if crystal_x >= 0 and crystal_x < 32 and crystal_y >= 0 and crystal_y < 48:
			var current = image.get_pixel(crystal_x, crystal_y)
			if current.a < 0.2:
				image.set_pixel(crystal_x, crystal_y, Color(crystal_color.r, crystal_color.g, crystal_color.b, 0.6))

# Adicionar efeitos de eco
static func _add_echo_effects(image: Image, char_type: MountainCharacterType, animation: String, frame: int, total_frames: int):
	# Efeitos especiais para sons que ecoam
	if animation in ["roar", "screech", "sing"]:
		var echo_intensity = sin(frame * PI / total_frames) * 0.1
		var echo_color = MOUNTAIN_COLORS.sky_blue
		
		# Ondas sonoras visuais
		for radius in range(8, 16, 2):
			var angle_step = PI / 8
			for angle in range(0, 16):
				var echo_x = 16 + int(cos(angle * angle_step) * radius)
				var echo_y = 24 + int(sin(angle * angle_step) * radius)
				
				if echo_x >= 0 and echo_x < 32 and echo_y >= 0 and echo_y < 48:
					var current = image.get_pixel(echo_x, echo_y)
					if current.a < 0.1:
						var echo_alpha = echo_intensity * (1.0 - radius / 16.0)
						image.set_pixel(echo_x, echo_y, Color(echo_color.r, echo_color.g, echo_color.b, echo_alpha))

# ===== PLACEHOLDER FUNCTIONS =====
# Implementar conforme necessário durante o desenvolvimento

static func _draw_climber_body(image: Image, x: int, y: int, color: Color, gear: Color): pass
static func _draw_climber_head(image: Image, x: int, y: int, skin: Color, helmet: Color): pass
static func _draw_climbing_gear(image: Image, x: int, y: int, color: Color): pass
static func _draw_climbing_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_rappelling_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_resting_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_dwarf_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_dwarf_head(image: Image, x: int, y: int, skin: Color, beard: Color): pass
static func _draw_mining_animation(image: Image, x: int, y: int, tool: Color, frame: int, total: int): pass
static func _draw_ore_carrying_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_dwarf_axe(image: Image, x: int, y: int, color: Color): pass
static func _draw_ale_drinking_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_singing_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_generic_mountain_creature(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# Continuar com todas as outras funções específicas...
