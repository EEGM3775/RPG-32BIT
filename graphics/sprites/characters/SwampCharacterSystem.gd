# ===== SISTEMA DE PERSONAGENS DE PÂNTANO =====
# Personagens específicos para ambientes pantanosos e úmidos

extends Node
class_name SwampCharacterSystem

# ===== TIPOS DE PERSONAGENS DE PÂNTANO =====
enum SwampCharacterType {
	# Humanoides
	SWAMP_WITCH,
	SWAMP_SHAMAN,
	SWAMP_LIZARDMAN,
	SWAMP_MUDMAN,
	
	# Criaturas Grandes
	SWAMP_TROLL,
	SWAMP_BOG_BEAST,
	SWAMP_HYDRA,
	
	# Criaturas Médias
	SWAMP_CROCODILE,
	GIANT_FROG,
	SWAMP_FROG,
	SWAMP_SNAKE,
	POISON_FROG,
	
	# Criaturas Pequenas
	SWAMP_SLIME,
	
	# Espíritos/Místicas
	WILL_O_WISP,
	SWAMP_WILL_O_WISP,
	GAS_SPIRIT,
	SWAMP_GAS_SPIRIT,
	BOG_PHANTOM
}

# ===== PALETAS DE CORES DO PÂNTANO =====
const SWAMP_COLORS = {
	"mud_brown": Color("#654321"),      # Lama marrom
	"swamp_green": Color("#556B2F"),    # Verde-pântano
	"moss_green": Color("#8FBC8F"),     # Verde-musgo
	"bog_water": Color("#2F4F4F"),      # Água do pântano
	"decay_yellow": Color("#BDB76B"),   # Amarelo de decomposição
	"poison_purple": Color("#800080"),   # Roxo venenoso
	"mist_gray": Color("#708090")       # Cinza névoa
}

const WITCH_COLORS = {
	"robe": Color("#2F2F2F"),          # Robe escuro
	"skin": Color("#9ACD32"),          # Pele esverdeada
	"hair": Color("#696969"),          # Cabelo cinza
	"poison": Color("#9370DB")         # Veneno roxo
}

const CREATURE_COLORS = {
	"lizard_scales": Color("#32CD32"),  # Escamas de lagarto
	"troll_skin": Color("#556B2F"),     # Pele de troll
	"slime_glow": Color("#ADFF2F"),     # Brilho de slime
	"frog_skin": Color("#228B22")       # Pele de sapo
}

# ===== CRIAÇÃO DE PERSONAGENS DE PÂNTANO =====

static func create_swamp_character(char_type: SwampCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	_create_swamp_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_swamp_character_animations(sprite_frames: SpriteFrames, char_type: SwampCharacterType):
	var animations = _get_swamp_character_animations(char_type)
	var directions = ["south", "north", "east", "west"]
	
	# Criaturas voadoras/espíritos têm direções adicionais
	if char_type in [SwampCharacterType.WILL_O_WISP, SwampCharacterType.GAS_SPIRIT, SwampCharacterType.BOG_PHANTOM]:
		directions.append_array(["up", "down"])
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			var speed = _get_swamp_animation_speed(animation, char_type)
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_swamp_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _get_swamp_character_animations(char_type: SwampCharacterType) -> Array[String]:
	match char_type:
		SwampCharacterType.SWAMP_WITCH:
			return ["idle", "walk", "cast_poison", "brew", "cackle", "death"]
		SwampCharacterType.SWAMP_SHAMAN:
			return ["idle", "walk", "ritual", "summon", "chant", "death"]
		SwampCharacterType.SWAMP_LIZARDMAN:
			return ["idle", "walk", "run", "attack", "swim", "hiss", "death"]
		SwampCharacterType.SWAMP_TROLL:
			return ["idle", "walk", "smash", "regenerate", "roar", "death"]
		SwampCharacterType.SWAMP_CROCODILE:
			return ["idle", "swim", "lunge", "snap", "death_roll", "death"]
		SwampCharacterType.GIANT_FROG:
			return ["idle", "hop", "tongue_attack", "croak", "inflate", "death"]
		SwampCharacterType.SWAMP_SLIME:
			return ["idle", "ooze", "split", "absorb", "dissolve"]
		SwampCharacterType.WILL_O_WISP:
			return ["idle", "float", "flicker", "lure", "vanish"]
		_:
			return ["idle", "walk", "attack", "death"]

static func _get_swamp_animation_speed(animation: String, char_type: SwampCharacterType) -> float:
	match animation:
		"ooze", "regenerate":
			return 3.0   # Movimentos lentos
		"flicker", "vanish":
			return 12.0  # Efeitos rápidos
		"swim", "float":
			return 8.0   # Movimento na água
		"brew", "ritual":
			return 4.0   # Ações concentradas
		_:
			return 6.0

static func _create_swamp_character_frames(char_type: SwampCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_swamp_frame_count(animation, char_type)
	
	for i in frame_count:
		var image = _create_swamp_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_swamp_frame_count(animation: String, char_type: SwampCharacterType) -> int:
	match animation:
		"idle", "float":
			return 3
		"split", "absorb":
			return 8  # Transformações de slime
		"ritual", "summon":
			return 12 # Animações mágicas longas
		"death_roll":
			return 10 # Crocodilo girando
		"regenerate":
			return 15 # Troll se regenerando
		_:
			return 4

static func _create_swamp_frame(char_type: SwampCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	match char_type:
		SwampCharacterType.SWAMP_WITCH:
			_draw_swamp_witch(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_SHAMAN:
			_draw_swamp_shaman(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_LIZARDMAN:
			_draw_lizardman(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_MUDMAN:
			_draw_swamp_mudman(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_TROLL:
			_draw_swamp_troll(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_BOG_BEAST:
			_draw_swamp_bog_beast(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_CROCODILE:
			_draw_crocodile(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_FROG:
			_draw_swamp_frog(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_SNAKE:
			_draw_swamp_snake(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_SLIME:
			_draw_swamp_slime(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_WILL_O_WISP:
			_draw_will_o_wisp(image, center_x, center_y, animation, direction, frame_index, total_frames)
		SwampCharacterType.SWAMP_GAS_SPIRIT:
			_draw_swamp_gas_spirit(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_swamp_creature(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos atmosféricos do pântano
	_apply_swamp_atmosphere(image, char_type, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Bruxa do Pântano
static func _draw_swamp_witch(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = WITCH_COLORS
	
	# Corpo com robe escuro
	_draw_witch_robe(image, x, y + 6, colors.robe)
	
	# Cabeça com pele esverdeada
	_draw_witch_head(image, x, y - 8, colors.skin, colors.hair)
	
	# Chapéu de bruxa
	_draw_witch_hat(image, x, y - 12, colors.robe)
	
	# Varinha ou caldeirão baseado na animação
	if animation == "cast_poison":
		_draw_poison_spell_animation(image, x, y, colors.poison, frame, total_frames)
	elif animation == "brew":
		_draw_cauldron_brewing(image, x + 8, y + 8, frame, total_frames)
	else:
		_draw_witch_staff(image, x - 8, y, colors.robe)
	
	# Animações específicas
	if animation == "cackle":
		_draw_evil_laugh_animation(image, x, y - 8, frame, total_frames)

# Desenhar Homem-Lagarto
static func _draw_lizardman(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo escamoso
	_draw_scaled_body(image, x, y + 6, colors.lizard_scales)
	
	# Cabeça de lagarto
	_draw_lizard_head(image, x, y - 8, colors.lizard_scales)
	
	# Cauda
	_draw_lizard_tail(image, x, y + 12, colors.lizard_scales, animation, frame, total_frames)
	
	# Arma primitiva
	if animation == "attack":
		_draw_spear_attack_animation(image, x, y, frame, total_frames, direction)
	else:
		_draw_bone_spear(image, x + 8, y - 2)
	
	# Animações específicas
	if animation == "swim":
		_draw_swimming_animation(image, x, y, frame, total_frames)
	elif animation == "hiss":
		_draw_hissing_animation(image, x, y - 8, frame, total_frames)

# Desenhar Troll do Pântano
static func _draw_swamp_troll(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo grande e musculoso
	_draw_troll_body(image, x, y + 4, colors.troll_skin)
	
	# Cabeça grande com presas
	_draw_troll_head(image, x, y - 12, colors.troll_skin)
	
	# Musgo e vegetação crescendo no corpo
	_draw_moss_growth(image, x, y, SWAMP_COLORS.moss_green, frame, total_frames)
	
	# Animações específicas
	if animation == "smash":
		_draw_ground_smash_animation(image, x, y, frame, total_frames)
	elif animation == "regenerate":
		_draw_regeneration_animation(image, x, y, frame, total_frames)
	elif animation == "roar":
		_draw_roaring_animation(image, x, y - 12, frame, total_frames)

# Desenhar Crocodilo
static func _draw_crocodile(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var croc_color = Color("#228B22")
	var belly_color = Color("#ADFF2F")
	
	# Corpo do crocodilo
	_draw_crocodile_body(image, x, y + 8, croc_color, belly_color)
	
	# Cabeça com mandíbulas
	_draw_crocodile_head(image, x, y - 4, croc_color, direction)
	
	# Cauda poderosa
	_draw_crocodile_tail(image, x, y + 16, croc_color, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "lunge":
		_draw_lunge_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "snap":
		_draw_jaw_snap_animation(image, x, y - 4, frame, total_frames)
	elif animation == "death_roll":
		_draw_death_roll_animation(image, x, y, frame, total_frames)

# Desenhar Sapo Gigante
static func _draw_giant_frog(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo do sapo
	_draw_frog_body(image, x, y + 8, colors.frog_skin)
	
	# Cabeça com olhos saltados
	_draw_frog_head(image, x, y - 4, colors.frog_skin, direction)
	
	# Pernas traseiras poderosas
	_draw_frog_legs(image, x, y + 12, colors.frog_skin, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "hop":
		_draw_hopping_animation(image, x, y, frame, total_frames)
	elif animation == "tongue_attack":
		_draw_tongue_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "croak":
		_draw_croaking_animation(image, x, y - 4, frame, total_frames)
	elif animation == "inflate":
		_draw_throat_inflation_animation(image, x, y, frame, total_frames)

# Desenhar Slime do Pântano
static func _draw_swamp_slime(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo gelatinoso
	_draw_slime_body(image, x, y + 8, colors.slime_glow, frame, total_frames)
	
	# Núcleo brilhante
	_draw_slime_core(image, x, y + 4, Color.YELLOW)
	
	# Efeito de brilho
	_draw_slime_glow_effect(image, x, y, frame, total_frames)
	
	# Animações específicas
	if animation == "split":
		_draw_slime_split_animation(image, x, y, frame, total_frames)
	elif animation == "absorb":
		_draw_absorption_animation(image, x, y, frame, total_frames)
	elif animation == "dissolve":
		_draw_dissolving_animation(image, x, y, frame, total_frames)

# Desenhar Fogo-Fátuo
static func _draw_will_o_wisp(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var wisp_color = Color("#00FFFF")
	var glow_color = Color("#87CEEB")
	
	# Núcleo do fogo-fátuo
	_draw_wisp_core(image, x, y, wisp_color, frame, total_frames)
	
	# Aura brilhante
	_draw_wisp_aura(image, x, y, glow_color, frame, total_frames)
	
	# Trilha de luz
	_draw_wisp_trail(image, x, y, frame, total_frames)
	
	# Animações específicas
	if animation == "flicker":
		_draw_flickering_animation(image, x, y, frame, total_frames)
	elif animation == "lure":
		_draw_luring_animation(image, x, y, frame, total_frames)
	elif animation == "vanish":
		_draw_vanishing_animation(image, x, y, frame, total_frames)

# ===== EFEITOS ATMOSFÉRICOS DO PÂNTANO =====

# Aplicar atmosfera pantanosa
static func _apply_swamp_atmosphere(image: Image, char_type: SwampCharacterType, animation: String, frame: int, total_frames: int):
	# Névoa do pântano
	_add_swamp_mist(image, frame, total_frames)
	
	# Umidade e reflexos
	_add_moisture_effects(image, frame, total_frames)
	
	# Gases tóxicos ocasionais
	if char_type in [SwampCharacterType.SWAMP_WITCH, SwampCharacterType.GAS_SPIRIT]:
		_add_toxic_gas_effects(image, frame, total_frames)

# Adicionar névoa do pântano
static func _add_swamp_mist(image: Image, frame: int, total_frames: int):
	var mist_intensity = sin(frame * PI / total_frames) * 0.1 + 0.05
	var mist_color = SWAMP_COLORS.mist_gray
	
	# Aplicar névoa em camadas aleatórias
	for x in range(0, 32, 2):
		for y in range(40, 48):  # Parte inferior
			var pixel = image.get_pixel(x, y)
			if pixel.a < 0.1:  # Áreas transparentes
				var mist_alpha = mist_intensity * ((48 - y) / 8.0)
				var mist = Color(mist_color.r, mist_color.g, mist_color.b, mist_alpha)
				image.set_pixel(x, y, mist)

# Adicionar efeitos de umidade
static func _add_moisture_effects(image: Image, frame: int, total_frames: int):
	var moisture_factor = sin(frame * PI * 2 / total_frames) * 0.03
	
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Ligeiro brilho de umidade
				var wet = Color(
					min(pixel.r + moisture_factor, 1.0),
					min(pixel.g + moisture_factor, 1.0),
					pixel.b,
					pixel.a
				)
				image.set_pixel(x, y, wet)

# Adicionar efeitos de gás tóxico
static func _add_toxic_gas_effects(image: Image, frame: int, total_frames: int):
	var gas_intensity = sin(frame * PI / total_frames) * 0.2
	var gas_color = SWAMP_COLORS.poison_purple
	
	# Bolhas de gás subindo
	for i in 3:  # 3 bolhas
		var bubble_x = 8 + i * 8
		var bubble_y = 40 - int(gas_intensity * 10)
		
		if bubble_x < 32 and bubble_y < 48 and bubble_y > 0:
			var current = image.get_pixel(bubble_x, bubble_y)
			if current.a < 0.5:
				image.set_pixel(bubble_x, bubble_y, Color(gas_color.r, gas_color.g, gas_color.b, 0.3))

# ===== PLACEHOLDER FUNCTIONS =====
# Implementar conforme necessário durante o desenvolvimento

static func _draw_witch_robe(image: Image, x: int, y: int, color: Color): pass
static func _draw_witch_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_witch_hat(image: Image, x: int, y: int, color: Color): pass
static func _draw_poison_spell_animation(image: Image, x: int, y: int, color: Color, frame: int, total: int): pass
static func _draw_cauldron_brewing(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_witch_staff(image: Image, x: int, y: int, color: Color): pass
static func _draw_evil_laugh_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_scaled_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_lizard_head(image: Image, x: int, y: int, color: Color): pass
static func _draw_lizard_tail(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_spear_attack_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_bone_spear(image: Image, x: int, y: int): pass
static func _draw_swimming_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_hissing_animation(image: Image, x: int, y: int, frame: int, total: int): pass

# Novos personagens adicionados
static func _draw_swamp_shaman(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Swamp Shaman - Xamã do pântano com totens e magia
	var robe_color = Color(0.3, 0.5, 0.2, 1.0)  # Verde escuro
	var staff_color = Color(0.4, 0.2, 0.1, 1.0)  # Madeira
	var glow_color = Color(0.6, 0.8, 0.3, 0.8)   # Brilho mágico
	# TODO: Implementar xamã com cajado totêmico e rituais
	pass

static func _draw_swamp_mudman(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Swamp Mudman - Homem de lama que emerge do pântano
	var mud_color = Color(0.4, 0.3, 0.2, 1.0)    # Lama escura
	var water_color = Color(0.2, 0.3, 0.3, 0.6)  # Água pantanosa
	# TODO: Implementar homem de lama com transformação e respingo
	pass

static func _draw_swamp_bog_beast(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Swamp Bog Beast - Besta gigante do pântano
	var fur_color = Color(0.3, 0.4, 0.2, 1.0)    # Pelo musgo
	var eye_color = Color(0.8, 0.6, 0.2, 1.0)    # Olhos amarelos
	var claw_color = Color(0.6, 0.5, 0.4, 1.0)   # Garras
	# TODO: Implementar besta com pelos aquáticos e rugido
	pass

static func _draw_swamp_frog(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Swamp Frog - Sapo do pântano (versão específica do giant_frog)
	var skin_color = Color(0.4, 0.6, 0.3, 1.0)   # Verde pântano
	var throat_color = Color(0.7, 0.8, 0.4, 1.0) # Garganta clara
	# TODO: Implementar sapo com coaxar e salto
	pass

static func _draw_swamp_snake(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Swamp Snake - Cobra do pântano com padrões venenosos
	var scale_color = Color(0.3, 0.5, 0.2, 1.0)  # Escamas verdes
	var pattern_color = Color(0.6, 0.4, 0.2, 1.0) # Padrão marrom
	var tongue_color = Color(0.8, 0.2, 0.3, 1.0)  # Língua vermelha
	# TODO: Implementar cobra com movimento serpenteante e bote
	pass

static func _draw_swamp_gas_spirit(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Swamp Gas Spirit - Espírito dos gases do pântano
	var gas_color = Color(0.5, 0.7, 0.3, 0.4)    # Verde gasoso
	var core_color = Color(0.7, 0.9, 0.5, 0.8)   # Núcleo brilhante
	# TODO: Implementar espírito gasoso com ondulação e toxicidade
	pass
static func _draw_troll_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_troll_head(image: Image, x: int, y: int, color: Color): pass
static func _draw_moss_growth(image: Image, x: int, y: int, color: Color, frame: int, total: int): pass
static func _draw_ground_smash_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_regeneration_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_roaring_animation(image: Image, x: int, y: int, frame: int, total: int): pass

# ===== IMPLEMENTAÇÕES DAS FUNÇÕES FALTANTES =====

# Funções para Crocodilo
static func _draw_crocodile_body(image: Image, x: int, y: int, color: Color, belly_color: Color):
	# Corpo alongado do crocodilo
	for i in range(-6, 7):
		for j in range(-4, 5):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt((i*0.5)*(i*0.5) + j*j)
				if dist < 4:
					if j > 0:  # Barriga
						image.set_pixel(px, py, belly_color)
					else:
						image.set_pixel(px, py, color)

static func _draw_crocodile_head(image: Image, x: int, y: int, color: Color, direction: String):
	# Cabeça longa com focinho
	for i in range(-3, 4):
		for j in range(-6, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + (j*0.5)*(j*0.5))
				if dist < 3:
					image.set_pixel(px, py, color)

static func _draw_crocodile_tail(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int):
	# Cauda forte do crocodilo
	var tail_offset = sin(frame * PI * 2 / total) * 2 if anim == "swim" else 0
	for i in range(-2, 3):
		for j in range(8, 16):
			var px = x + i + int(tail_offset)
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

static func _draw_lunge_attack_animation(image: Image, x: int, y: int, frame: int, total: int, direction: String):
	# Animação de bote do crocodilo
	pass

static func _draw_jaw_snap_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Animação de fechamento da mandíbula
	pass

static func _draw_death_roll_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Rolar da morte característico
	pass

# Funções para Sapo
static func _draw_frog_body(image: Image, x: int, y: int, color: Color):
	# Corpo arredondado do sapo
	for i in range(-4, 5):
		for j in range(-3, 4):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 4:
					image.set_pixel(px, py, color)

static func _draw_frog_head(image: Image, x: int, y: int, color: Color, direction: String):
	# Cabeça larga com olhos saltados
	for i in range(-3, 4):
		for j in range(-3, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 3:
					image.set_pixel(px, py, color)
	
	# Olhos saltados
	var eye_positions = [Vector2(-2, -2), Vector2(2, -2)]
	for eye_pos in eye_positions:
		var px = x + int(eye_pos.x)
		var py = y + int(eye_pos.y)
		if px >= 0 and px < 32 and py >= 0 and py < 48:
			image.set_pixel(px, py, Color.WHITE)

static func _draw_frog_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int):
	# Pernas traseiras poderosas
	var leg_positions = [Vector2(-4, 4), Vector2(4, 4)]
	var hop_offset = sin(frame * PI * 2 / total) * 2 if anim == "hop" else 0
	
	for leg_pos in leg_positions:
		for j in range(0, 6):
			var px = x + int(leg_pos.x)
			var py = y + int(leg_pos.y) + j - int(hop_offset)
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

static func _draw_hopping_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Animação de salto
	pass

static func _draw_tongue_attack_animation(image: Image, x: int, y: int, frame: int, total: int, direction: String):
	# Língua estendida para ataque
	pass

static func _draw_croaking_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Coaxar do sapo
	pass

static func _draw_throat_inflation_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Inflação da garganta
	pass

# Funções para Slime
static func _draw_slime_body(image: Image, x: int, y: int, color: Color, frame: int, total: int):
	# Corpo gelatinoso que muda de forma
	var wobble = sin(frame * PI * 2 / total) * 0.5
	var radius = 4 + wobble
	
	for i in range(-6, 7):
		for j in range(-6, 7):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < radius:
					var alpha = 1.0 - (dist / radius) * 0.3
					var slime_color = Color(color.r, color.g, color.b, alpha)
					image.set_pixel(px, py, slime_color)

static func _draw_slime_core(image: Image, x: int, y: int, color: Color):
	# Núcleo central do slime
	for i in range(-1, 2):
		for j in range(-1, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

static func _draw_slime_glow_effect(image: Image, x: int, y: int, frame: int, total: int):
	# Efeito de brilho pulsante
	pass

static func _draw_slime_split_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Divisão do slime
	pass

static func _draw_absorption_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Absorção de itens/inimigos
	pass

static func _draw_dissolving_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Dissolução ácida
	pass

# Funções para Will-o'-Wisp
static func _draw_wisp_core(image: Image, x: int, y: int, color: Color, frame: int, total: int):
	# Núcleo brilhante que pulsa
	var pulse = sin(frame * PI * 2 / total) * 0.3 + 0.7
	var bright_color = Color(color.r * pulse, color.g * pulse, color.b * pulse, color.a)
	
	for i in range(-2, 3):
		for j in range(-2, 3):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 2:
					image.set_pixel(px, py, bright_color)

static func _draw_wisp_aura(image: Image, x: int, y: int, color: Color, frame: int, total: int):
	# Aura ao redor do wisp
	var pulse = sin(frame * PI * 2 / total) * 0.2 + 0.8
	var aura_color = Color(color.r, color.g, color.b, 0.3 * pulse)
	
	for i in range(-4, 5):
		for j in range(-4, 5):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist > 2 and dist < 4:
					image.set_pixel(px, py, aura_color)

static func _draw_wisp_trail(image: Image, x: int, y: int, frame: int, total: int):
	# Rastro de luz
	pass

static func _draw_flickering_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Cintilação
	pass

static func _draw_luring_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Animação de atração
	pass

static func _draw_vanishing_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Desaparecimento
	pass
static func _draw_generic_swamp_creature(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# Continuar com todas as outras funções específicas...
