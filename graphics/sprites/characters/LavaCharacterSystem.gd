# ===== SISTEMA DE PERSONAGENS DE LAVA/VULCÃO =====
# Personagens específicos para ambientes vulcânicos e de fogo

extends Node
class_name LavaCharacterSystem

# ===== TIPOS DE PERSONAGENS DE LAVA =====
enum LavaCharacterType {
	# Humanoides
	FIRE_MAGE,
	LAVA_SHAMAN,
	VOLCANO_CULTIST,
	SALAMANDER_WARRIOR,
	FLAME_PRIEST,
	
	# Criaturas Grandes
	LAVA_DRAGON,
	MAGMA_GOLEM,
	FIRE_GIANT,
	VOLCANO_SPIRIT,
	MOLTEN_TITAN,
	
	# Criaturas Médias
	FIRE_SALAMANDER,
	LAVA_HOUND,
	MAGMA_WORM,
	CINDER_BEAST,
	FLAME_SPIDER,
	
	# Criaturas Pequenas
	MOLTEN_SLIME,
	FIRE_BAT,
	LAVA_BEETLE,
	FLAME_SPRITE,
	EMBER_WISP,
	
	# Espíritos/Místicas
	FIRE_ELEMENTAL,
	LAVA_ELEMENTAL,
	FLAME_SPIRIT,
	OBSIDIAN_GUARDIAN,
	PHOENIX
}

# ===== PALETAS DE CORES DA LAVA =====
const LAVA_COLORS = {
	"molten_red": Color("#FF4500"),       # Vermelho derretido
	"lava_orange": Color("#FF8C00"),      # Laranja lava
	"fire_yellow": Color("#FFD700"),      # Amarelo fogo
	"magma_dark": Color("#8B0000"),       # Magma escuro
	"obsidian_black": Color("#2F2F2F"),   # Preto obsidiana
	"ember_glow": Color("#FF6347"),       # Brilho brasa
	"volcano_brown": Color("#8B4513")     # Marrom vulcão
}

const FIRE_MAGE_COLORS = {
	"robe": Color("#DC143C"),            # Robe vermelho
	"flame": Color("#FF4500"),           # Chama laranja
	"skin": Color("#CD853F"),            # Pele bronzeada
	"staff": Color("#8B0000")            # Cajado vermelho escuro
}

const CREATURE_COLORS = {
	"scales_red": Color("#B22222"),      # Escamas vermelhas
	"molten_glow": Color("#FF6347"),     # Brilho derretido
	"fire_breath": Color("#FF4500"),     # Respiração de fogo
	"lava_flow": Color("#FF8C00")        # Fluxo de lava
}

# ===== CRIAÇÃO DE PERSONAGENS DE LAVA =====

static func create_lava_character(char_type: LavaCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	_create_lava_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_lava_character_animations(sprite_frames: SpriteFrames, char_type: LavaCharacterType):
	var animations = _get_lava_character_animations(char_type)
	var directions = ["south", "north", "east", "west"]
	
	# Criaturas voadoras têm direções adicionais
	if char_type in [LavaCharacterType.LAVA_DRAGON, LavaCharacterType.FIRE_BAT, LavaCharacterType.PHOENIX, LavaCharacterType.FLAME_SPRITE]:
		directions.append_array(["up", "down"])
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			var speed = _get_lava_animation_speed(animation, char_type)
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_lava_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _get_lava_character_animations(char_type: LavaCharacterType) -> Array[String]:
	match char_type:
		LavaCharacterType.FIRE_MAGE:
			return ["idle", "walk", "cast_fireball", "flame_burst", "fire_shield", "meteor", "death"]
		LavaCharacterType.LAVA_SHAMAN:
			return ["idle", "walk", "lava_ritual", "summon_fire", "molten_dance", "commune", "death"]
		LavaCharacterType.VOLCANO_CULTIST:
			return ["idle", "walk", "worship", "sacrifice", "chant", "offering", "death"]
		LavaCharacterType.LAVA_DRAGON:
			return ["idle", "fly", "fire_breath", "lava_breath", "land", "wing_attack", "roar", "death"]
		LavaCharacterType.MAGMA_GOLEM:
			return ["idle", "walk", "lava_punch", "molten_slam", "heat_aura", "reform", "death"]
		LavaCharacterType.FIRE_GIANT:
			return ["idle", "walk", "fire_stomp", "flame_throw", "molten_rage", "roar", "death"]
		LavaCharacterType.FIRE_SALAMANDER:
			return ["idle", "walk", "swim_lava", "fire_spit", "heat_camouflage", "death"]
		LavaCharacterType.LAVA_HOUND:
			return ["idle", "walk", "run", "bite", "howl", "track", "death"]
		LavaCharacterType.MAGMA_WORM:
			return ["idle", "burrow", "emerge", "lava_spray", "tunnel", "death"]
		LavaCharacterType.MOLTEN_SLIME:
			return ["idle", "ooze", "split", "melt", "solidify", "absorb"]
		LavaCharacterType.FIRE_BAT:
			return ["idle", "fly", "dive", "screech", "flame_trail", "death"]
		LavaCharacterType.FIRE_ELEMENTAL:
			return ["idle", "dance", "flame_whirl", "inferno", "flicker"]
		LavaCharacterType.PHOENIX:
			return ["idle", "fly", "rebirth", "flame_dive", "healing_fire", "majestic", "death"]
		_:
			return ["idle", "walk", "attack", "death"]

static func _get_lava_animation_speed(animation: String, char_type: LavaCharacterType) -> float:
	match animation:
		"burrow", "emerge":
			return 4.0   # Movimentos subterrâneos
		"dance", "flicker":
			return 12.0  # Movimentos de fogo
		"inferno", "meteor":
			return 18.0  # Efeitos intensos
		"rebirth":
			return 8.0   # Renascimento da fênix
		"commune", "worship":
			return 3.0   # Ações rituais
		_:
			return 6.0

static func _create_lava_character_frames(char_type: LavaCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_lava_frame_count(animation, char_type)
	
	for i in frame_count:
		var image = _create_lava_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_lava_frame_count(animation: String, char_type: LavaCharacterType) -> int:
	match animation:
		"idle", "dance":
			return 4
		"inferno", "meteor":
			return 15  # Efeitos mágicos longos
		"rebirth":
			return 20  # Renascimento da fênix
		"lava_ritual", "molten_dance":
			return 12  # Rituais xamânicos
		"reform", "solidify":
			return 10  # Transformações
		"majestic":
			return 8   # Pose majestosa
		_:
			return 4

static func _create_lava_frame(char_type: LavaCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	match char_type:
		LavaCharacterType.FIRE_MAGE:
			_draw_fire_mage(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.LAVA_SHAMAN:
			_draw_lava_shaman(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.LAVA_DRAGON:
			_draw_lava_dragon(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.MAGMA_GOLEM:
			_draw_magma_golem(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.FIRE_GIANT:
			_draw_fire_giant(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.FIRE_SALAMANDER:
			_draw_fire_salamander(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.LAVA_HOUND:
			_draw_lava_hound(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.MAGMA_WORM:
			_draw_magma_worm(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.MOLTEN_SLIME:
			_draw_molten_slime(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.FIRE_BAT:
			_draw_fire_bat(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.FIRE_ELEMENTAL:
			_draw_fire_elemental(image, center_x, center_y, animation, direction, frame_index, total_frames)
		LavaCharacterType.PHOENIX:
			_draw_phoenix(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_lava_creature(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos atmosféricos da lava
	_apply_lava_atmosphere(image, char_type, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Mago do Fogo
static func _draw_fire_mage(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = FIRE_MAGE_COLORS
	
	# Robe flamejante
	_draw_flame_robe(image, x, y + 6, colors.robe, colors.flame, frame, total_frames)
	
	# Cabeça com cabelo flamejante
	_draw_fire_mage_head(image, x, y - 8, colors.skin, colors.flame)
	
	# Cajado de fogo
	_draw_fire_staff(image, x - 8, y, colors.staff, colors.flame)
	
	# Animações específicas
	if animation == "cast_fireball":
		_draw_fireball_cast_animation(image, x, y, colors.flame, frame, total_frames, direction)
	elif animation == "flame_burst":
		_draw_flame_burst_animation(image, x, y, frame, total_frames)
	elif animation == "fire_shield":
		_draw_fire_shield_animation(image, x, y, frame, total_frames)
	elif animation == "meteor":
		_draw_meteor_animation(image, x, y, frame, total_frames)

# Desenhar Xamã da Lava
static func _draw_lava_shaman(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = LAVA_COLORS
	
	# Vestimenta tribal
	_draw_tribal_outfit(image, x, y + 6, colors.volcano_brown, colors.obsidian_black)
	
	# Cabeça com pintura ritual
	_draw_shaman_head(image, x, y - 8, Color("#8B4513"), colors.molten_red)
	
	# Bastão totêmico
	_draw_totem_staff(image, x + 8, y, colors.volcano_brown, colors.ember_glow)
	
	# Animações específicas
	if animation == "lava_ritual":
		_draw_lava_ritual_animation(image, x, y, frame, total_frames)
	elif animation == "summon_fire":
		_draw_fire_summon_animation(image, x, y, frame, total_frames)
	elif animation == "molten_dance":
		_draw_molten_dance_animation(image, x, y, frame, total_frames)

# Desenhar Dragão de Lava
static func _draw_lava_dragon(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo dragônico
	_draw_dragon_body(image, x, y + 4, colors.scales_red, colors.molten_glow)
	
	# Cabeça com chifres
	_draw_dragon_head(image, x, y - 12, colors.scales_red, colors.fire_breath)
	
	# Asas ígneas
	_draw_flame_wings(image, x, y, colors.fire_breath, animation, frame, total_frames)
	
	# Lava escorrendo do corpo
	_draw_lava_drips(image, x, y, colors.lava_flow, frame, total_frames)
	
	# Animações específicas
	if animation == "fire_breath":
		_draw_dragon_fire_breath_animation(image, x, y, colors.fire_breath, frame, total_frames, direction)
	elif animation == "lava_breath":
		_draw_dragon_lava_breath_animation(image, x, y, colors.lava_flow, frame, total_frames, direction)
	elif animation == "wing_attack":
		_draw_wing_attack_animation(image, x, y, frame, total_frames)

# Desenhar Golem de Magma
static func _draw_magma_golem(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = LAVA_COLORS
	
	# Corpo rochoso com lava
	_draw_magma_body(image, x, y + 4, colors.obsidian_black, colors.molten_red)
	
	# Cabeça de pedra derretida
	_draw_magma_head(image, x, y - 12, colors.obsidian_black, colors.lava_orange)
	
	# Fissuras brilhantes
	_draw_magma_fissures(image, x, y, colors.molten_red, frame, total_frames)
	
	# Animações específicas
	if animation == "lava_punch":
		_draw_lava_punch_animation(image, x, y, frame, total_frames, direction)
	elif animation == "molten_slam":
		_draw_molten_slam_animation(image, x, y, frame, total_frames)
	elif animation == "heat_aura":
		_draw_heat_aura_animation(image, x, y, frame, total_frames)
	elif animation == "reform":
		_draw_magma_reform_animation(image, x, y, frame, total_frames)

# Desenhar Salamandra de Fogo
static func _draw_fire_salamander(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo de salamandra
	_draw_salamander_body(image, x, y + 8, colors.scales_red, colors.molten_glow)
	
	# Cabeça reptiliana
	_draw_salamander_head(image, x, y - 4, colors.scales_red, Color.YELLOW)
	
	# Cauda flamejante
	_draw_flame_tail(image, x, y + 12, colors.fire_breath, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "swim_lava":
		_draw_lava_swimming_animation(image, x, y, frame, total_frames)
	elif animation == "fire_spit":
		_draw_fire_spit_animation(image, x, y, frame, total_frames, direction)
	elif animation == "heat_camouflage":
		_draw_heat_camouflage_animation(image, x, y, frame, total_frames)

# Desenhar Cão da Lava
static func _draw_lava_hound(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo canino flamejante
	_draw_hound_body(image, x, y + 8, colors.scales_red, colors.molten_glow)
	
	# Cabeça com presas
	_draw_hound_head(image, x, y - 4, colors.scales_red, colors.fire_breath)
	
	# Patas deixando pegadas de fogo
	_draw_fire_paws(image, x, y + 12, colors.fire_breath, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "howl":
		_draw_fire_howl_animation(image, x, y - 4, frame, total_frames)
	elif animation == "track":
		_draw_tracking_animation(image, x, y, frame, total_frames)

# Desenhar Verme de Magma
static func _draw_magma_worm(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo segmentado derretido
	_draw_molten_worm_body(image, x, y, colors.molten_glow, colors.lava_flow, animation, frame, total_frames)
	
	# Cabeça com mandíbulas flamejantes
	_draw_molten_worm_head(image, x, y - 12, colors.scales_red, colors.fire_breath)
	
	# Animações específicas
	if animation == "lava_spray":
		_draw_lava_spray_animation(image, x, y, frame, total_frames, direction)
	elif animation == "tunnel":
		_draw_tunneling_animation(image, x, y, frame, total_frames)

# Desenhar Slime Derretido
static func _draw_molten_slime(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo gelatinoso de lava
	_draw_molten_slime_body(image, x, y + 8, colors.molten_glow, colors.lava_flow, frame, total_frames)
	
	# Núcleo incandescente
	_draw_molten_core(image, x, y + 4, colors.fire_breath, frame, total_frames)
	
	# Efeito de calor
	_draw_slime_heat_effect(image, x, y, frame, total_frames)
	
	# Animações específicas
	if animation == "melt":
		_draw_melting_animation(image, x, y, frame, total_frames)
	elif animation == "solidify":
		_draw_solidifying_animation(image, x, y, frame, total_frames)

# Desenhar Morcego de Fogo
static func _draw_fire_bat(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Corpo do morcego
	_draw_bat_body(image, x, y + 4, colors.scales_red)
	
	# Cabeça com olhos flamejantes
	_draw_bat_head(image, x, y - 8, colors.scales_red, colors.fire_breath)
	
	# Asas flamejantes
	_draw_fire_wings(image, x, y, colors.fire_breath, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "flame_trail":
		_draw_flame_trail_animation(image, x, y, frame, total_frames)

# Desenhar Elemental de Fogo
static func _draw_fire_elemental(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CREATURE_COLORS
	
	# Forma ígnea
	_draw_flame_form(image, x, y, colors.fire_breath, colors.molten_glow, frame, total_frames)
	
	# Aura de calor
	_draw_fire_aura(image, x, y, colors.lava_flow, frame, total_frames)
	
	# Animações específicas
	if animation == "flame_whirl":
		_draw_flame_whirl_animation(image, x, y, frame, total_frames)
	elif animation == "inferno":
		_draw_inferno_animation(image, x, y, frame, total_frames)

# Desenhar Fênix
static func _draw_phoenix(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var phoenix_color = Color("#DC143C")
	var flame_color = Color("#FFD700")
	
	# Corpo da fênix
	_draw_phoenix_body(image, x, y + 4, phoenix_color, flame_color)
	
	# Cabeça majestosa
	_draw_phoenix_head(image, x, y - 8, phoenix_color, flame_color)
	
	# Asas de fogo
	_draw_phoenix_wings(image, x, y, flame_color, animation, frame, total_frames)
	
	# Cauda flamejante
	_draw_phoenix_tail(image, x, y + 12, flame_color, frame, total_frames)
	
	# Animações específicas
	if animation == "rebirth":
		_draw_rebirth_animation(image, x, y, frame, total_frames)
	elif animation == "flame_dive":
		_draw_flame_dive_animation(image, x, y, frame, total_frames, direction)
	elif animation == "healing_fire":
		_draw_healing_fire_animation(image, x, y, frame, total_frames)
	elif animation == "majestic":
		_draw_phoenix_majesty_animation(image, x, y, frame, total_frames)

# ===== EFEITOS ATMOSFÉRICOS DA LAVA =====

# Aplicar atmosfera vulcânica
static func _apply_lava_atmosphere(image: Image, char_type: LavaCharacterType, animation: String, frame: int, total_frames: int):
	# Calor intenso
	_add_heat_distortion(image, frame, total_frames)
	
	# Faíscas e brasas
	_add_sparks_and_embers(image, frame, total_frames)
	
	# Brilho de lava
	_add_lava_glow(image, frame, total_frames)

# Adicionar distorção de calor
static func _add_heat_distortion(image: Image, frame: int, total_frames: int):
	var distortion_factor = sin(frame * PI * 4 / total_frames) * 0.1
	
	for x in 32:
		for y in range(30, 48):  # Parte inferior
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Ondulação de calor
				var distorted = Color(
					min(pixel.r + distortion_factor, 1.0),
					pixel.g,
					max(pixel.b - distortion_factor * 0.5, 0.0),
					pixel.a
				)
				image.set_pixel(x, y, distorted)

# Adicionar faíscas e brasas
static func _add_sparks_and_embers(image: Image, frame: int, total_frames: int):
	var ember_intensity = sin(frame * PI / total_frames) * 0.7 + 0.3
	var ember_color = LAVA_COLORS.ember_glow
	
	# Faíscas subindo
	for i in 6:  # 6 faíscas
		var spark_x = int(4 + i * 5 + ember_intensity * 2) % 32
		var spark_y = int(40 - ember_intensity * 15 - i * 2) % 48
		
		if spark_x >= 0 and spark_x < 32 and spark_y >= 0 and spark_y < 48:
			var current = image.get_pixel(spark_x, spark_y)
			if current.a < 0.3:
				image.set_pixel(spark_x, spark_y, Color(ember_color.r, ember_color.g, ember_color.b, 0.8))

# Adicionar brilho de lava
static func _add_lava_glow(image: Image, frame: int, total_frames: int):
	var glow_intensity = sin(frame * PI * 2 / total_frames) * 0.2 + 0.3
	var lava_color = LAVA_COLORS.lava_orange
	
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Brilho laranja-avermelhado
				var glowing = Color(
					min(pixel.r + glow_intensity * 0.3, 1.0),
					min(pixel.g + glow_intensity * 0.2, 1.0),
					pixel.b,
					pixel.a
				)
				image.set_pixel(x, y, glowing)

# ===== PLACEHOLDER FUNCTIONS =====
# Implementar conforme necessário durante o desenvolvimento

static func _draw_flame_robe(image: Image, x: int, y: int, robe: Color, flame: Color, frame: int, total: int): pass
static func _draw_fire_mage_head(image: Image, x: int, y: int, skin: Color, flame: Color): pass
static func _draw_fire_staff(image: Image, x: int, y: int, staff: Color, flame: Color): pass
static func _draw_fireball_cast_animation(image: Image, x: int, y: int, flame: Color, frame: int, total: int, dir: String): pass
static func _draw_flame_burst_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_fire_shield_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_meteor_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_tribal_outfit(image: Image, x: int, y: int, brown: Color, black: Color): pass
static func _draw_shaman_head(image: Image, x: int, y: int, skin: Color, paint: Color): pass
static func _draw_totem_staff(image: Image, x: int, y: int, wood: Color, glow: Color): pass
static func _draw_lava_ritual_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_fire_summon_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_molten_dance_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_generic_lava_creature(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# Continuar com todas as outras funções específicas...
