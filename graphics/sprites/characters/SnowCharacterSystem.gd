# ===== SISTEMA DE PERSONAGENS DE NEVE/GELO =====
# Personagens específicos para ambientes gelados e árticos

extends Node
class_name SnowCharacterSystem

# ===== TIPOS DE PERSONAGENS DE NEVE =====
enum SnowCharacterType {
	# Humanoides
	ESKIMO_HUNTER,
	ICE_WITCH,
	FROST_WARRIOR,
	YETI_SHAMAN,
	ARCTIC_RANGER,
	
	# Criaturas Grandes
	ICE_TROLL,
	FROST_DRAGON,
	ICE_GOLEM,
	YETI,
	MAMMOTH,
	
	# Criaturas Médias
	POLAR_BEAR,
	ARCTIC_WOLF,
	SNOW_LEOPARD,
	ICE_SPIDER,
	WALRUS,
	
	# Criaturas Pequenas
	ARCTIC_FOX,
	SNOW_RABBIT,
	PENGUIN,
	SEAL,
	
	# Espíritos/Místicas
	FROST_ELEMENTAL,
	BLIZZARD_SPIRIT,
	ICE_CRYSTAL_SPIRIT,
	AURORA_SPIRIT,
	WINTER_GUARDIAN
}

# ===== PALETAS DE CORES DA NEVE =====
const SNOW_COLORS = {
	"pure_white": Color("#FFFFFF"),       # Branco puro
	"ice_blue": Color("#B0E0E6"),        # Azul gelo
	"frost_cyan": Color("#E0FFFF"),      # Ciano geada
	"arctic_gray": Color("#778899"),      # Cinza ártico
	"aurora_green": Color("#00FF7F"),     # Verde aurora
	"aurora_purple": Color("#9370DB"),    # Roxo aurora
	"deep_blue": Color("#191970")         # Azul profundo
}

const ESKIMO_COLORS = {
	"fur_parka": Color("#8B4513"),       # Parka de pele
	"fur_trim": Color("#FFFFFF"),        # Acabamento de pele
	"skin": Color("#DDBEA9"),            # Pele clara
	"tools": Color("#696969")            # Ferramentas cinza
}

const CREATURE_COLORS = {
	"white_fur": Color("#F8F8FF"),       # Pelagem branca
	"ice_crystal": Color("#B0E0E6"),     # Cristal de gelo
	"frost_breath": Color("#E0FFFF"),    # Respiração gelada
	"aurora_glow": Color("#00BFFF")      # Brilho aurora
}

# ===== CRIAÇÃO DE PERSONAGENS DE NEVE =====

static func create_snow_character(char_type: SnowCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	_create_snow_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_snow_character_animations(sprite_frames: SpriteFrames, char_type: SnowCharacterType):
	var animations = _get_snow_character_animations(char_type)
	var directions = ["south", "north", "east", "west"]
	
	# Criaturas voadoras/espíritos têm direções adicionais
	if char_type in [SnowCharacterType.FROST_DRAGON, SnowCharacterType.BLIZZARD_SPIRIT, SnowCharacterType.AURORA_SPIRIT]:
		directions.append_array(["up", "down"])
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			var speed = _get_snow_animation_speed(animation, char_type)
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_snow_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _get_snow_character_animations(char_type: SnowCharacterType) -> Array[String]:
	match char_type:
		SnowCharacterType.ESKIMO_HUNTER:
			return ["idle", "walk", "hunt", "fish", "build_igloo", "throw_harpoon", "death"]
		SnowCharacterType.ICE_WITCH:
			return ["idle", "walk", "cast_frost", "summon_blizzard", "ice_shield", "freeze", "death"]
		SnowCharacterType.FROST_WARRIOR:
			return ["idle", "walk", "run", "ice_sword_attack", "frost_breath", "ice_armor", "death"]
		SnowCharacterType.ICE_TROLL:
			return ["idle", "walk", "ice_smash", "frost_regenerate", "icicle_throw", "roar", "death"]
		SnowCharacterType.FROST_DRAGON:
			return ["idle", "fly", "ice_breath", "blizzard", "land", "ice_beam", "death"]
		SnowCharacterType.ICE_GOLEM:
			return ["idle", "walk", "ice_punch", "freeze_aura", "shatter", "reform", "death"]
		SnowCharacterType.POLAR_BEAR:
			return ["idle", "walk", "run", "swipe", "fish", "hibernate", "death"]
		SnowCharacterType.ARCTIC_WOLF:
			return ["idle", "walk", "run", "howl", "pack_hunt", "bite", "death"]
		SnowCharacterType.PENGUIN:
			return ["idle", "waddle", "slide", "swim", "huddle", "dance", "death"]
		SnowCharacterType.YETI:
			return ["idle", "walk", "pound_chest", "ice_throw", "roar", "blizzard_rage", "death"]
		SnowCharacterType.FROST_ELEMENTAL:
			return ["idle", "float", "frost_wave", "ice_storm", "crystallize", "dissolve"]
		SnowCharacterType.AURORA_SPIRIT:
			return ["idle", "float", "shimmer", "light_dance", "aurora_burst", "fade"]
		_:
			return ["idle", "walk", "attack", "death"]

static func _get_snow_animation_speed(animation: String, char_type: SnowCharacterType) -> float:
	match animation:
		"hibernate", "huddle":
			return 1.0   # Muito lento
		"slide", "swim":
			return 8.0   # Movimento rápido na água/gelo
		"blizzard", "ice_storm":
			return 15.0  # Tempestade intensa
		"shimmer", "light_dance":
			return 12.0  # Efeitos luminosos
		"build_igloo":
			return 3.0   # Construção lenta
		_:
			return 6.0

static func _create_snow_character_frames(char_type: SnowCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_snow_frame_count(animation, char_type)
	
	for i in frame_count:
		var image = _create_snow_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_snow_frame_count(animation: String, char_type: SnowCharacterType) -> int:
	match animation:
		"idle", "float":
			return 3
		"blizzard", "ice_storm":
			return 15  # Tempestades longas
		"aurora_burst", "light_dance":
			return 12  # Efeitos de aurora
		"build_igloo":
			return 20  # Construção longa
		"reform", "crystallize":
			return 10  # Transformações de gelo
		"dance":
			return 8   # Dança de pinguim
		_:
			return 4

static func _create_snow_frame(char_type: SnowCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	match char_type:
		SnowCharacterType.ESKIMO_HUNTER:
			_draw_eskimo_hunter(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.ICE_WITCH:
			_draw_ice_witch(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.FROST_WARRIOR:
			_draw_frost_warrior(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.ICE_TROLL:
			_draw_ice_troll(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.FROST_DRAGON:
			_draw_frost_dragon(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.ICE_GOLEM:
			_draw_ice_golem(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.POLAR_BEAR:
			_draw_polar_bear(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.ARCTIC_WOLF:
			_draw_arctic_wolf(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.PENGUIN:
			_draw_penguin(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.YETI:
			_draw_yeti(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.FROST_ELEMENTAL:
			_draw_frost_elemental(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SnowCharacterType.AURORA_SPIRIT:
			_draw_aurora_spirit(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_snow_creature(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos atmosféricos da neve
	_apply_snow_atmosphere(image, char_type, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Caçador Esquimó
static func _draw_eskimo_hunter(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ESKIMO_COLORS
	
	# Parka de pele
	_draw_fur_parka(image, x, y + 6, colors.fur_parka, colors.fur_trim)
	
	# Cabeça com capuz
	_draw_eskimo_head(image, x, y - 8, colors.skin, colors.fur_trim)
	
	# Arpão ou linha de pesca
	if animation == "hunt":
		_draw_hunting_animation(image, x, y, colors.tools, frame, total_frames, direction)
	elif animation == "fish":
		_draw_fishing_animation(image, x, y, colors.tools, frame, total_frames)
	elif animation == "throw_harpoon":
		_draw_harpoon_throw_animation(image, x, y, colors.tools, frame, total_frames, direction)
	else:
		_draw_harpoon(image, x + 8, y, colors.tools)
	
	# Animações específicas
	if animation == "build_igloo":
		_draw_igloo_building_animation(image, x, y, frame, total_frames)

# Desenhar Bruxa do Gelo
static func _draw_ice_witch(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var ice_color = SNOW_COLORS.ice_blue
	var frost_color = SNOW_COLORS.frost_cyan
	
	# Robe de gelo
	_draw_ice_robe(image, x, y + 6, ice_color, frost_color)
	
	# Cabeça com cabelo gélido
	_draw_ice_witch_head(image, x, y - 8, Color.PALE_TURQUOISE, Color.WHITE)
	
	# Cajado de gelo
	_draw_ice_staff(image, x - 8, y, frost_color)
	
	# Animações específicas
	if animation == "cast_frost":
		_draw_frost_spell_animation(image, x, y, frost_color, frame, total_frames, direction)
	elif animation == "summon_blizzard":
		_draw_blizzard_summon_animation(image, x, y, frame, total_frames)
	elif animation == "ice_shield":
		_draw_ice_shield_animation(image, x, y, frame, total_frames)
	elif animation == "freeze":
		_draw_freeze_spell_animation(image, x, y, frame, total_frames, direction)

# Desenhar Guerreiro do Gelo
static func _draw_frost_warrior(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var armor_color = SNOW_COLORS.ice_blue
	var metal_color = SNOW_COLORS.arctic_gray
	
	# Armadura de gelo
	_draw_ice_armor(image, x, y + 2, armor_color, metal_color)
	
	# Cabeça com elmo
	_draw_frost_warrior_head(image, x, y - 10, Color.PALE_TURQUOISE, metal_color)
	
	# Espada de gelo
	if animation == "ice_sword_attack":
		_draw_ice_sword_attack_animation(image, x, y, armor_color, frame, total_frames, direction)
	else:
		_draw_ice_sword(image, x + 8, y - 4, armor_color)
	
	# Animações específicas
	if animation == "frost_breath":
		_draw_frost_breath_animation(image, x, y, frame, total_frames, direction)
	elif animation == "ice_armor":
		_draw_ice_armor_animation(image, x, y, frame, total_frames)

# Desenhar Troll de Gelo
static func _draw_ice_troll(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var ice_color = SNOW_COLORS.ice_blue
	var crystal_color = SNOW_COLORS.frost_cyan
	
	# Corpo massivo de gelo
	_draw_ice_troll_body(image, x, y + 4, ice_color, crystal_color)
	
	# Cabeça com presas de gelo
	_draw_ice_troll_head(image, x, y - 12, ice_color, Color.WHITE)
	
	# Cristais de gelo crescendo no corpo
	_draw_ice_crystals_growth(image, x, y, crystal_color, frame, total_frames)
	
	# Animações específicas
	if animation == "ice_smash":
		_draw_ice_smash_animation(image, x, y, frame, total_frames)
	elif animation == "frost_regenerate":
		_draw_frost_regeneration_animation(image, x, y, frame, total_frames)
	elif animation == "icicle_throw":
		_draw_icicle_throw_animation(image, x, y, frame, total_frames, direction)

# Desenhar Dragão de Gelo
static func _draw_frost_dragon(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var dragon_color = SNOW_COLORS.deep_blue
	var ice_color = SNOW_COLORS.ice_blue
	
	# Corpo do dragão
	_draw_dragon_body(image, x, y + 4, dragon_color, ice_color)
	
	# Cabeça dragônica
	_draw_dragon_head(image, x, y - 12, dragon_color, Color.RED)
	
	# Asas cristalinas
	_draw_crystal_wings(image, x, y, ice_color, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "ice_breath":
		_draw_ice_breath_animation(image, x, y, ice_color, frame, total_frames, direction)
	elif animation == "blizzard":
		_draw_dragon_blizzard_animation(image, x, y, frame, total_frames)
	elif animation == "ice_beam":
		_draw_ice_beam_animation(image, x, y, ice_color, frame, total_frames, direction)

# Desenhar Urso Polar
static func _draw_polar_bear(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo do urso polar
	_draw_polar_bear_body(image, x, y + 6, colors.white_fur)
	
	# Cabeça do urso
	_draw_polar_bear_head(image, x, y - 6, colors.white_fur, Color.BLACK)
	
	# Patas poderosas
	_draw_polar_bear_paws(image, x, y + 14, colors.white_fur, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "fish":
		_draw_bear_fishing_animation(image, x, y, frame, total_frames)
	elif animation == "hibernate":
		_draw_bear_hibernation_animation(image, x, y, frame, total_frames)

# Desenhar Lobo Ártico
static func _draw_arctic_wolf(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo do lobo
	_draw_wolf_body(image, x, y + 8, colors.white_fur, Color.GRAY)
	
	# Cabeça do lobo
	_draw_wolf_head(image, x, y - 4, colors.white_fur, Color.YELLOW)
	
	# Cauda peluda
	_draw_wolf_tail(image, x, y + 12, colors.white_fur, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "howl":
		_draw_howling_animation(image, x, y - 4, frame, total_frames)
	elif animation == "pack_hunt":
		_draw_pack_hunting_animation(image, x, y, frame, total_frames)

# Desenhar Pinguim
static func _draw_penguin(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var penguin_color = Color.BLACK
	var belly_color = Color.WHITE
	
	# Corpo do pinguim
	_draw_penguin_body(image, x, y + 8, penguin_color, belly_color)
	
	# Cabeça com bico
	_draw_penguin_head(image, x, y - 4, penguin_color, Color.ORANGE)
	
	# Nadadeiras
	_draw_penguin_flippers(image, x, y, penguin_color, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "waddle":
		_draw_waddling_animation(image, x, y, frame, total_frames)
	elif animation == "slide":
		_draw_sliding_animation(image, x, y, frame, total_frames)
	elif animation == "swim":
		_draw_penguin_swimming_animation(image, x, y, frame, total_frames)
	elif animation == "huddle":
		_draw_huddling_animation(image, x, y, frame, total_frames)
	elif animation == "dance":
		_draw_penguin_dance_animation(image, x, y, frame, total_frames)

# Desenhar Yeti
static func _draw_yeti(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var yeti_color = Color.WHITE
	var ice_color = SNOW_COLORS.ice_blue
	
	# Corpo massivo do yeti
	_draw_yeti_body(image, x, y + 4, yeti_color)
	
	# Cabeça com presas
	_draw_yeti_head(image, x, y - 12, yeti_color, Color.YELLOW)
	
	# Braços longos
	_draw_yeti_arms(image, x, y, yeti_color, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "ice_throw":
		_draw_ice_boulder_throw_animation(image, x, y, frame, total_frames, direction)
	elif animation == "blizzard_rage":
		_draw_yeti_rage_animation(image, x, y, frame, total_frames)

# Desenhar Elemental de Gelo
static func _draw_frost_elemental(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Forma cristalina
	_draw_elemental_form(image, x, y, colors.ice_crystal, frame, total_frames)
	
	# Aura gelada
	_draw_frost_aura(image, x, y, colors.frost_breath, frame, total_frames)
	
	# Animações específicas
	if animation == "frost_wave":
		_draw_frost_wave_animation(image, x, y, frame, total_frames, direction)
	elif animation == "ice_storm":
		_draw_ice_storm_animation(image, x, y, frame, total_frames)
	elif animation == "crystallize":
		_draw_crystallize_animation(image, x, y, frame, total_frames)

# Desenhar Espírito da Aurora
static func _draw_aurora_spirit(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = SNOW_COLORS
	
	# Forma etérea luminosa
	_draw_aurora_form(image, x, y, colors.aurora_green, colors.aurora_purple, frame, total_frames)
	
	# Rastros de luz
	_draw_light_trails(image, x, y, colors.aurora_green, frame, total_frames)
	
	# Animações específicas
	if animation == "light_dance":
		_draw_light_dance_animation(image, x, y, frame, total_frames)
	elif animation == "aurora_burst":
		_draw_aurora_burst_animation(image, x, y, frame, total_frames)
	elif animation == "fade":
		_draw_fading_animation(image, x, y, frame, total_frames)

# ===== EFEITOS ATMOSFÉRICOS DA NEVE =====

# Aplicar atmosfera nevada
static func _apply_snow_atmosphere(image: Image, char_type: SnowCharacterType, animation: String, frame: int, total_frames: int):
	# Flocos de neve
	_add_snowflakes(image, frame, total_frames)
	
	# Vento gelado
	_add_cold_wind(image, frame, total_frames)
	
	# Cristais de gelo no ar
	_add_ice_particles(image, frame, total_frames)

# Adicionar flocos de neve
static func _add_snowflakes(image: Image, frame: int, total_frames: int):
	var snow_intensity = sin(frame * PI / total_frames) * 0.5 + 0.5
	var snow_color = SNOW_COLORS.pure_white
	
	# Flocos caindo
	for i in 8:  # 8 flocos
		var flake_x = int(i * 4 + snow_intensity * 2) % 32
		var flake_y = int(frame * 2 + i) % 48
		
		if flake_x >= 0 and flake_x < 32 and flake_y >= 0 and flake_y < 48:
			var current = image.get_pixel(flake_x, flake_y)
			if current.a < 0.3:
				image.set_pixel(flake_x, flake_y, Color(snow_color.r, snow_color.g, snow_color.b, 0.7))

# Adicionar vento gelado
static func _add_cold_wind(image: Image, frame: int, total_frames: int):
	var wind_factor = sin(frame * PI * 2 / total_frames) * 0.2
	var frost_color = SNOW_COLORS.frost_cyan
	
	for x in range(0, 32, 3):
		for y in range(20, 30):
			var pixel = image.get_pixel(x, y)
			if pixel.a < 0.1:
				var wind_alpha = abs(wind_factor) * 0.3
				image.set_pixel(x, y, Color(frost_color.r, frost_color.g, frost_color.b, wind_alpha))

# Adicionar partículas de gelo
static func _add_ice_particles(image: Image, frame: int, total_frames: int):
	var particle_intensity = sin(frame * PI * 3 / total_frames) * 0.4 + 0.3
	var ice_color = SNOW_COLORS.ice_blue
	
	# Cristais flutuando
	for i in 5:  # 5 cristais
		var crystal_x = int(6 + i * 6 + particle_intensity * 3) % 32
		var crystal_y = int(15 + sin(frame + i * 1.5) * 4) % 48
		
		if crystal_x >= 0 and crystal_x < 32 and crystal_y >= 0 and crystal_y < 48:
			var current = image.get_pixel(crystal_x, crystal_y)
			if current.a < 0.2:
				image.set_pixel(crystal_x, crystal_y, Color(ice_color.r, ice_color.g, ice_color.b, 0.5))

# ===== PLACEHOLDER FUNCTIONS =====
# Implementar conforme necessário durante o desenvolvimento

static func _draw_fur_parka(image: Image, x: int, y: int, fur: Color, trim: Color): pass
static func _draw_eskimo_head(image: Image, x: int, y: int, skin: Color, trim: Color): pass
static func _draw_hunting_animation(image: Image, x: int, y: int, tool: Color, frame: int, total: int, dir: String): pass
static func _draw_fishing_animation(image: Image, x: int, y: int, tool: Color, frame: int, total: int): pass
static func _draw_harpoon_throw_animation(image: Image, x: int, y: int, tool: Color, frame: int, total: int, dir: String): pass
static func _draw_harpoon(image: Image, x: int, y: int, color: Color): pass
static func _draw_igloo_building_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_ice_robe(image: Image, x: int, y: int, ice: Color, frost: Color): pass
static func _draw_ice_witch_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_ice_staff(image: Image, x: int, y: int, color: Color): pass
static func _draw_frost_spell_animation(image: Image, x: int, y: int, color: Color, frame: int, total: int, dir: String): pass
static func _draw_blizzard_summon_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_ice_shield_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_freeze_spell_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_generic_snow_creature(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# Continuar com todas as outras funções específicas...
