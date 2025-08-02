# ===== SISTEMA DE PERSONAGENS DE CAVERNA =====
# Personagens específicos para ambientes subterrâneos e cavernas

extends Node
class_name CaveCharacterSystem

# ===== TIPOS DE PERSONAGENS DE CAVERNA =====
enum CaveCharacterType {
	# Humanoides
	DWARF_WARRIOR,
	DWARF_MINER,
	DWARF_SMITH,
	CAVE_GOBLIN,
	CAVE_ORC,
	CAVE_TROLL,
	UNDERGROUND_ELF,
	HERMIT_MAGE,
	
	# Criaturas Médias
	GIANT_BAT,
	CAVE_SPIDER,
	CRYSTAL_GOLEM,
	CAVE_WORM,
	SALAMANDER,
	CAVE_BEAR,
	BLIND_FISH,
	
	# Criaturas Pequenas
	CAVE_SLIME,
	MUSHROOM_MAN,
	
	# Espíritos/Místicas
	CRYSTAL_SPIRIT,
	
	# Chefes de Caverna
	GOBLIN_KING,
	CRYSTAL_DRAGON,
	DRAGON,  # Alias para compatibilidade
	EARTH_ELEMENTAL
}

# ===== PALETAS DE CORES DE CAVERNA =====
const DWARF_COLORS = {
	"skin": Color("#D4AF8C"),       # Pele anã
	"beard": Color("#8B4513"),      # Barba marrom
	"armor": Color("#4A5568"),      # Armadura metálica
	"leather": Color("#744210"),    # Couro escuro
	"gems": Color("#9F7AEA")        # Gemas
}

const GOBLIN_COLORS = {
	"skin": Color("#8FBC8F"),       # Pele verde
	"eyes": Color("#FF6347"),       # Olhos vermelhos
	"cloth": Color("#2D2D2D"),      # Roupas escuras
	"teeth": Color("#FFFACD")       # Dentes amarelados
}

const CRYSTAL_COLORS = {
	"crystal": Color("#E6E6FA"),    # Cristal base
	"glow": Color("#98FB98"),       # Brilho verde
	"core": Color("#4169E1"),       # Núcleo azul
	"shard": Color("#FFB6C1")       # Fragmentos
}

const CAVE_ENVIRONMENT = {
	"stone": Color("#696969"),      # Pedra
	"moss": Color("#556B2F"),       # Musgo
	"shadow": Color("#2F2F2F"),     # Sombras profundas
	"mineral": Color("#B0C4DE")     # Veios minerais
}

# ===== CRIAÇÃO DE PERSONAGENS DE CAVERNA =====

static func create_cave_character(char_type: CaveCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	_create_cave_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_cave_character_animations(sprite_frames: SpriteFrames, char_type: CaveCharacterType):
	var animations = _get_cave_character_animations(char_type)
	var directions = ["south", "north", "east", "west"]
	
	# Criaturas voadoras têm direções 3D adicionais
	if char_type in [CaveCharacterType.GIANT_BAT, CaveCharacterType.CRYSTAL_SPIRIT]:
		directions.append_array(["up", "down"])
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			var speed = _get_animation_speed(animation, char_type)
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_cave_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _get_cave_character_animations(char_type: CaveCharacterType) -> Array[String]:
	match char_type:
		CaveCharacterType.DWARF_WARRIOR:
			return ["idle", "walk", "run", "attack", "defend", "drink", "death"]
		CaveCharacterType.DWARF_MINER:
			return ["idle", "walk", "mine", "carry", "rest", "death"]
		CaveCharacterType.DWARF_SMITH:
			return ["idle", "walk", "hammer", "forge", "inspect", "death"]
		CaveCharacterType.CAVE_GOBLIN, CaveCharacterType.CAVE_ORC:
			return ["idle", "walk", "run", "attack", "sneak", "screech", "death"]
		CaveCharacterType.GIANT_BAT:
			return ["idle", "fly", "dive", "hang", "screech", "death"]
		CaveCharacterType.CAVE_SPIDER:
			return ["idle", "crawl", "jump", "web", "poison", "death"]
		CaveCharacterType.CRYSTAL_GOLEM, CaveCharacterType.EARTH_ELEMENTAL:
			return ["idle", "walk", "smash", "crystal_beam", "form", "shatter"]
		_:
			return ["idle", "walk", "attack", "death"]

static func _get_animation_speed(animation: String, char_type: CaveCharacterType) -> float:
	match animation:
		"mine", "hammer", "forge":
			return 4.0  # Trabalho rítmico mais lento
		"fly", "dive":
			return 12.0  # Voo rápido
		"crawl":
			return 3.0   # Movimento lento de aranha
		"screech", "poison":
			return 8.0   # Ações rápidas
		_:
			return 6.0

static func _create_cave_character_frames(char_type: CaveCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_cave_frame_count(animation)
	
	for i in frame_count:
		var image = _create_cave_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_cave_frame_count(animation: String) -> int:
	match animation:
		"idle", "hang":
			return 2
		"mine", "hammer", "forge":
			return 8  # Ciclo de trabalho completo
		"web", "crystal_beam":
			return 10 # Efeitos especiais
		"screech":
			return 6
		"death", "shatter":
			return 12
		_:
			return 4

static func _create_cave_frame(char_type: CaveCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	match char_type:
		CaveCharacterType.DWARF_WARRIOR:
			_draw_dwarf_warrior(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.DWARF_MINER:
			_draw_dwarf_miner(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.DWARF_SMITH:
			_draw_dwarf_smith(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.CAVE_GOBLIN:
			_draw_cave_goblin(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.CAVE_ORC:
			_draw_cave_orc(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.GIANT_BAT:
			_draw_giant_bat(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.CAVE_SPIDER:
			_draw_cave_spider(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.CRYSTAL_GOLEM:
			_draw_crystal_golem(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.CAVE_SLIME:
			_draw_cave_slime(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CaveCharacterType.MUSHROOM_MAN:
			_draw_mushroom_man(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_cave_character(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos de ambiente de caverna
	_apply_cave_lighting_effects(image, char_type, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Anão Guerreiro
static func _draw_dwarf_warrior(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = DWARF_COLORS
	
	# Corpo robusto com armadura pesada
	_draw_dwarven_armor(image, x, y + 6, colors.armor)
	
	# Cabeça com barba característica
	_draw_dwarven_head(image, x, y - 8, colors.skin, colors.beard)
	
	# Capacete anão
	_draw_dwarven_helmet(image, x, y - 10, colors.armor)
	
	# Arma baseada na animação
	if animation == "attack":
		_draw_dwarven_axe_attack(image, x, y, frame, total_frames, direction)
	elif animation == "defend":
		_draw_dwarven_shield_defense(image, x, y, frame, total_frames)
	else:
		_draw_dwarven_axe(image, x + 8, y - 2, direction)
		_draw_dwarven_shield(image, x - 8, y + 2)
	
	# Pernas robustas
	_draw_dwarven_legs(image, x, y + 16, colors.armor, animation, frame, total_frames)

# Desenhar Anão Minerador
static func _draw_dwarf_miner(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = DWARF_COLORS
	
	# Roupas de trabalho
	_draw_miner_clothes(image, x, y + 6, colors.leather)
	
	# Cabeça suja de trabalho
	_draw_dirty_dwarven_head(image, x, y - 8, colors.skin, colors.beard)
	
	# Capacete de minerador com lanterna
	_draw_miner_helmet(image, x, y - 10, colors.armor)
	_draw_helmet_lamp(image, x, y - 12, frame, total_frames)
	
	# Picareta
	if animation == "mine":
		_draw_mining_animation(image, x, y, frame, total_frames, direction)
	else:
		_draw_pickaxe(image, x + 6, y - 4, direction)
	
	# Saco de minerais
	if animation == "carry":
		_draw_ore_sack(image, x - 10, y + 8, frame, total_frames)
	
	_draw_work_boots(image, x, y + 16, colors.leather, animation, frame, total_frames)

# Desenhar Goblin de Caverna
static func _draw_cave_goblin(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = GOBLIN_COLORS
	
	# Corpo pequeno e ágil
	_draw_goblin_body(image, x, y + 8, colors.skin, colors.cloth)
	
	# Cabeça com características goblin
	_draw_goblin_head(image, x, y - 6, colors.skin, colors.eyes)
	
	# Orelhas grandes
	_draw_goblin_ears(image, x, y - 6, colors.skin)
	
	# Arma primitiva
	if animation == "attack":
		_draw_goblin_weapon_attack(image, x, y, frame, total_frames, direction)
	elif animation == "sneak":
		_apply_stealth_effect(image, frame, total_frames)
	else:
		_draw_crude_weapon(image, x + 6, y, direction)
	
	# Movimento ágil
	_draw_goblin_legs(image, x, y + 16, colors.skin, animation, frame, total_frames)

# Desenhar Morcego Gigante
static func _draw_giant_bat(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var bat_color = Color("#2F2F2F")
	var wing_color = Color("#1C1C1C")
	
	# Corpo de morcego
	_draw_bat_body(image, x, y + 4, bat_color)
	
	# Cabeça com orelhas
	_draw_bat_head(image, x, y - 6, bat_color)
	
	# Asas baseadas na animação
	if animation == "fly":
		_draw_flying_bat_wings(image, x, y, wing_color, frame, total_frames)
	elif animation == "hang":
		_draw_hanging_bat_wings(image, x, y, wing_color)
	elif animation == "dive":
		_draw_diving_bat_wings(image, x, y, wing_color, frame, total_frames)
	else:
		_draw_folded_bat_wings(image, x, y, wing_color)
	
	# Efeito de eco-localização
	if animation == "screech":
		_draw_echolocation_effect(image, x, y, frame, total_frames)

# Desenhar Aranha de Caverna
static func _draw_cave_spider(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var spider_color = Color("#8B0000")
	var leg_color = Color("#2F2F2F")
	
	# Corpo da aranha
	_draw_spider_body(image, x, y + 2, spider_color)
	
	# Oito pernas
	_draw_spider_legs(image, x, y, leg_color, animation, frame, total_frames)
	
	# Olhos múltiplos
	_draw_spider_eyes(image, x, y - 2, Color.RED)
	
	# Animações específicas
	if animation == "web":
		_draw_web_spinning_animation(image, x, y, frame, total_frames)
	elif animation == "jump":
		_draw_spider_jump_animation(image, x, y, frame, total_frames)
	elif animation == "poison":
		_draw_poison_spit_animation(image, x, y, frame, total_frames, direction)

# Desenhar Golem de Cristal
static func _draw_crystal_golem(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = CRYSTAL_COLORS
	
	# Corpo cristalino
	_draw_crystal_body(image, x, y + 6, colors.crystal, colors.core)
	
	# Cabeça cristalina
	_draw_crystal_head(image, x, y - 8, colors.crystal, colors.glow)
	
	# Braços cristalinos
	_draw_crystal_arms(image, x, y, colors.crystal, animation, frame, total_frames)
	
	# Efeitos de cristal
	_draw_crystal_glow_effect(image, x, y, colors.glow, frame, total_frames)
	
	# Animações específicas
	if animation == "crystal_beam":
		_draw_crystal_beam_animation(image, x, y, colors.glow, frame, total_frames, direction)
	elif animation == "form":
		_draw_crystal_formation_animation(image, x, y, colors.crystal, frame, total_frames)
	elif animation == "shatter":
		_draw_crystal_shatter_animation(image, x, y, colors.shard, frame, total_frames)
	
	# Pernas cristalinas
	_draw_crystal_legs(image, x, y + 16, colors.crystal, animation, frame, total_frames)

# ===== EFEITOS ESPECIAIS DE CAVERNA =====

# Aplicar efeitos de iluminação de caverna
static func _apply_cave_lighting_effects(image: Image, char_type: CaveCharacterType, animation: String, frame: int, total_frames: int):
	# Iluminação dramaticamente reduzida (ambiente escuro)
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Escurecer tudo significativamente
				var darkened = Color(pixel.r * 0.6, pixel.g * 0.6, pixel.b * 0.6, pixel.a)
				image.set_pixel(x, y, darkened)
	
	# Adicionar fontes de luz específicas
	_add_cave_light_sources(image, char_type, frame, total_frames)
	
	# Efeito de umidade das cavernas
	_add_cave_moisture_effect(image, frame, total_frames)

# Adicionar fontes de luz específicas de caverna
static func _add_cave_light_sources(image: Image, char_type: CaveCharacterType, frame: int, total_frames: int):
	match char_type:
		CaveCharacterType.DWARF_MINER:
			# Luz da lanterna do capacete
			_add_helmet_light(image, 16, 12, frame, total_frames)
		CaveCharacterType.CRYSTAL_GOLEM, CaveCharacterType.CRYSTAL_SPIRIT:
			# Brilho dos cristais
			_add_crystal_light(image, 16, 24, frame, total_frames)
		CaveCharacterType.CAVE_SPIDER:
			# Reflexo dos olhos
			_add_eye_shine(image, 16, 18, frame, total_frames)

# Adicionar luz da lanterna do capacete
static func _add_helmet_light(image: Image, x: int, y: int, frame: int, total_frames: int):
	var light_intensity = 1.0 + sin(frame * PI * 2 / total_frames) * 0.1
	var light_radius = 6
	
	for i in range(-light_radius, light_radius + 1):
		for j in range(-light_radius, light_radius + 1):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < light_radius:
					var pixel = image.get_pixel(px, py)
					if pixel.a > 0:
						var brightness = (1.0 - dist/light_radius) * 0.8 * light_intensity
						var lit = Color(
							min(pixel.r + brightness, 1.0),
							min(pixel.g + brightness * 0.9, 1.0),
							min(pixel.b + brightness * 0.7, 1.0),
							pixel.a
						)
						image.set_pixel(px, py, lit)

# Adicionar brilho de cristal
static func _add_crystal_light(image: Image, x: int, y: int, frame: int, total_frames: int):
	var glow_intensity = 0.8 + sin(frame * PI * 2 / total_frames) * 0.3
	var glow_color = Color(0.6, 0.8, 1.0)  # Azul cristalino
	
	for i in range(-4, 5):
		for j in range(-4, 5):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 4:
					var pixel = image.get_pixel(px, py)
					if pixel.a > 0:
						var glow_factor = (1.0 - dist/4) * 0.4 * glow_intensity
						var glowing = Color(
							min(pixel.r + glow_color.r * glow_factor, 1.0),
							min(pixel.g + glow_color.g * glow_factor, 1.0),
							min(pixel.b + glow_color.b * glow_factor, 1.0),
							pixel.a
						)
						image.set_pixel(px, py, glowing)

# Adicionar efeito de umidade
static func _add_cave_moisture_effect(image: Image, frame: int, total_frames: int):
	# Ligeiro brilho de umidade em algumas áreas
	var moisture_factor = sin(frame * PI / total_frames) * 0.05
	
	for x in range(0, 32, 4):  # Sampling pattern
		for y in range(0, 48, 4):
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var moist = Color(
					min(pixel.r + moisture_factor, 1.0),
					min(pixel.g + moisture_factor, 1.0),
					min(pixel.b + moisture_factor * 0.8, 1.0),
					pixel.a
				)
				image.set_pixel(x, y, moist)

# ===== PLACEHOLDER FUNCTIONS =====
# Implementar conforme necessário durante o desenvolvimento

static func _draw_dwarven_armor(image: Image, x: int, y: int, color: Color): pass
static func _draw_dwarven_head(image: Image, x: int, y: int, skin: Color, beard: Color): pass
static func _draw_dwarven_helmet(image: Image, x: int, y: int, color: Color): pass
static func _draw_dwarven_axe_attack(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_dwarven_shield_defense(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_dwarven_axe(image: Image, x: int, y: int, direction: String): pass
static func _draw_dwarven_shield(image: Image, x: int, y: int): pass
static func _draw_dwarven_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_miner_clothes(image: Image, x: int, y: int, color: Color): pass
static func _draw_dirty_dwarven_head(image: Image, x: int, y: int, skin: Color, beard: Color): pass
static func _draw_miner_helmet(image: Image, x: int, y: int, color: Color): pass
static func _draw_helmet_lamp(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_mining_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_pickaxe(image: Image, x: int, y: int, direction: String): pass
static func _draw_ore_sack(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_work_boots(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_goblin_body(image: Image, x: int, y: int, skin: Color, cloth: Color): pass
static func _draw_goblin_head(image: Image, x: int, y: int, skin: Color, eyes: Color): pass
static func _draw_goblin_ears(image: Image, x: int, y: int, skin: Color): pass
static func _draw_goblin_weapon_attack(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _apply_stealth_effect(image: Image, frame: int, total: int): pass
static func _draw_crude_weapon(image: Image, x: int, y: int, direction: String): pass
static func _draw_goblin_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass

# Desenhar Anão Ferreiro
static func _draw_dwarf_smith(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = DWARF_COLORS
	
	# Roupas de trabalho com avental de couro
	_draw_smith_apron(image, x, y + 6, colors.leather)
	
	# Cabeça com barba suja de fuligem
	_draw_dirty_dwarven_head(image, x, y - 8, colors.skin, colors.beard)
	
	# Capacete de ferreiro simples
	_draw_smith_cap(image, x, y - 10, colors.leather)
	
	# Ferramentas baseadas na animação
	if animation == "hammer":
		_draw_smithing_animation(image, x, y, frame, total_frames, direction)
	elif animation == "forge":
		_draw_forging_animation(image, x, y, frame, total_frames)
	else:
		_draw_smith_hammer(image, x + 8, y - 2, direction)
		_draw_smith_tongs(image, x - 6, y + 4)
	
	# Pernas robustas de trabalhador
	_draw_work_boots(image, x, y + 16, colors.leather, animation, frame, total_frames)

# Desenhar Orc de Caverna
static func _draw_cave_orc(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var orc_skin = Color("#2F4F2F")  # Verde escuro
	var orc_armor = Color("#8B4513")  # Armadura rústica
	
	# Corpo grande e musculoso
	_draw_orc_body(image, x, y + 8, orc_skin, orc_armor)
	
	# Cabeça com presas
	_draw_orc_head(image, x, y - 6, orc_skin)
	
	# Arma pesada
	if animation == "attack":
		_draw_orc_weapon_attack(image, x, y, frame, total_frames, direction)
	else:
		_draw_heavy_club(image, x + 10, y, direction)
	
	# Movimento pesado
	_draw_orc_legs(image, x, y + 16, orc_skin, animation, frame, total_frames)

# Funções de desenho para morcego
static func _draw_bat_body(image: Image, x: int, y: int, color: Color):
	# Corpo pequeno e compacto do morcego
	for i in range(-2, 3):
		for j in range(-3, 4):
			image.set_pixel(x + i, y + j, color)

static func _draw_bat_head(image: Image, x: int, y: int, color: Color):
	# Cabeça pequena com orelhas grandes
	for i in range(-2, 3):
		for j in range(-2, 3):
			image.set_pixel(x + i, y + j, color)
	
	# Orelhas grandes
	image.set_pixel(x - 3, y - 2, color)
	image.set_pixel(x + 3, y - 2, color)
	image.set_pixel(x - 3, y - 3, color)
	image.set_pixel(x + 3, y - 3, color)

static func _draw_flying_bat_wings(image: Image, x: int, y: int, color: Color, frame: int, total_frames: int):
	var wing_angle = sin(frame * PI * 2 / total_frames) * 0.5
	var wing_spread = 8 + int(wing_angle * 3)
	
	# Asa esquerda
	for i in range(-wing_spread, -2):
		for j in range(-1, 3):
			if x + i >= 0 and y + j >= 0:
				image.set_pixel(x + i, y + j, color)
	
	# Asa direita
	for i in range(3, wing_spread + 1):
		for j in range(-1, 3):
			if x + i < 32 and y + j >= 0:
				image.set_pixel(x + i, y + j, color)

static func _draw_hanging_bat_wings(image: Image, x: int, y: int, color: Color):
	# Asas dobradas quando pendurado
	for i in range(-1, 2):
		for j in range(2, 6):
			image.set_pixel(x + i, y + j, color)

static func _draw_diving_bat_wings(image: Image, x: int, y: int, color: Color, frame: int, total_frames: int):
	# Asas fechadas para mergulho
	var fold_factor = float(frame) / total_frames
	var wing_width = int(6 * (1.0 - fold_factor))
	
	for i in range(-wing_width, wing_width + 1):
		for j in range(-1, 2):
			image.set_pixel(x + i, y + j, color)

static func _draw_folded_bat_wings(image: Image, x: int, y: int, color: Color):
	# Asas dobradas em repouso
	for i in range(-2, 3):
		for j in range(1, 4):
			image.set_pixel(x + i, y + j, color)

static func _draw_echolocation_effect(image: Image, x: int, y: int, frame: int, total_frames: int):
	var wave_radius = int(frame * 8.0 / total_frames)
	var wave_color = Color(0.8, 0.8, 1.0, 0.5)
	
	for angle in range(0, 360, 30):
		var rad = deg_to_rad(angle)
		var wave_x = x + int(cos(rad) * wave_radius)
		var wave_y = y + int(sin(rad) * wave_radius)
		
		if wave_x >= 0 and wave_x < 32 and wave_y >= 0 and wave_y < 48:
			image.set_pixel(wave_x, wave_y, wave_color)

# Funções de desenho para aranha
static func _draw_spider_body(image: Image, x: int, y: int, color: Color):
	# Abdômen arredondado
	for i in range(-3, 4):
		for j in range(-2, 3):
			if i*i + j*j <= 9:
				image.set_pixel(x + i, y + j, color)
	
	# Cefalotórax menor
	for i in range(-2, 3):
		for j in range(-4, -1):
			if i*i + (j+2)*(j+2) <= 4:
				image.set_pixel(x + i, y + j, color)

static func _draw_spider_legs(image: Image, x: int, y: int, color: Color, animation: String, frame: int, total_frames: int):
	var leg_offset = 0
	if animation == "crawl":
		leg_offset = int(sin(frame * PI * 2 / total_frames) * 2)
	
	# 8 pernas da aranha
	var leg_positions = [
		[-6, -2], [-4, -4], [4, -4], [6, -2],  # Pernas dianteiras
		[-6, 2], [-4, 4], [4, 4], [6, 2]       # Pernas traseiras
	]
	
	for i in range(leg_positions.size()):
		var leg_x = x + leg_positions[i][0]
		var leg_y = y + leg_positions[i][1] + (leg_offset if i % 2 == frame % 2 else 0)
		
		if leg_x >= 0 and leg_x < 32 and leg_y >= 0 and leg_y < 48:
			image.set_pixel(leg_x, leg_y, color)
			image.set_pixel(leg_x, leg_y - 1, color)

static func _draw_spider_eyes(image: Image, x: int, y: int, color: Color):
	# Múltiplos olhos pequenos
	var eye_positions = [[-1, -3], [1, -3], [-2, -2], [2, -2], [0, -2], [-1, -1], [1, -1], [0, -3]]
	
	for pos in eye_positions:
		var eye_x = x + pos[0]
		var eye_y = y + pos[1]
		if eye_x >= 0 and eye_x < 32 and eye_y >= 0 and eye_y < 48:
			image.set_pixel(eye_x, eye_y, color)

static func _draw_web_spinning_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var web_color = Color(0.9, 0.9, 0.9, 0.7)
	var progress = float(frame) / total_frames
	
	# Criar padrão de teia baseado no progresso
	for i in range(int(progress * 16)):
		var angle = i * PI / 8
		var web_x = x + int(cos(angle) * 6)
		var web_y = y + int(sin(angle) * 6)
		
		if web_x >= 0 and web_x < 32 and web_y >= 0 and web_y < 48:
			image.set_pixel(web_x, web_y, web_color)

static func _draw_spider_jump_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	var jump_height = int(sin(frame * PI / total_frames) * 8)
	# Ajustar posição Y baseado no salto - implementar se necessário

static func _draw_poison_spit_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var poison_color = Color(0.4, 0.8, 0.2, 0.8)
	var spit_distance = int(frame * 12.0 / total_frames)
	
	var dir_x = 1 if direction == "east" else (-1 if direction == "west" else 0)
	var dir_y = 1 if direction == "south" else (-1 if direction == "north" else 0)
	
	var spit_x = x + dir_x * spit_distance
	var spit_y = y + dir_y * spit_distance
	
	if spit_x >= 0 and spit_x < 32 and spit_y >= 0 and spit_y < 48:
		image.set_pixel(spit_x, spit_y, poison_color)
		image.set_pixel(spit_x + 1, spit_y, poison_color)
		image.set_pixel(spit_x, spit_y + 1, poison_color)

# Funções de desenho para Golem de Cristal
static func _draw_crystal_body(image: Image, x: int, y: int, crystal_color: Color, core_color: Color):
	# Corpo cristalino angular
	var body_points = [
		[0, -4], [2, -2], [3, 0], [2, 4], [0, 6], [-2, 4], [-3, 0], [-2, -2]
	]
	
	# Desenhar forma cristalina
	for i in range(body_points.size()):
		var curr = body_points[i]
		var next = body_points[(i + 1) % body_points.size()]
		
		var steps = max(abs(next[0] - curr[0]), abs(next[1] - curr[1]))
		for step in range(steps + 1):
			var t = float(step) / steps if steps > 0 else 0
			var px = x + int(curr[0] + (next[0] - curr[0]) * t)
			var py = y + int(curr[1] + (next[1] - curr[1]) * t)
			
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, crystal_color)
	
	# Núcleo brilhante
	image.set_pixel(x, y, core_color)
	image.set_pixel(x - 1, y, core_color)
	image.set_pixel(x + 1, y, core_color)
	image.set_pixel(x, y - 1, core_color)
	image.set_pixel(x, y + 1, core_color)

static func _draw_crystal_head(image: Image, x: int, y: int, crystal_color: Color, glow_color: Color):
	# Cabeça cristalina angular
	for i in range(-3, 4):
		for j in range(-3, 4):
			if abs(i) + abs(j) <= 3:
				image.set_pixel(x + i, y + j, crystal_color)
	
	# Olhos brilhantes
	image.set_pixel(x - 1, y - 1, glow_color)
	image.set_pixel(x + 1, y - 1, glow_color)

static func _draw_crystal_arms(image: Image, x: int, y: int, crystal_color: Color, animation: String, frame: int, total_frames: int):
	var arm_offset = 0
	if animation == "smash":
		arm_offset = int(sin(frame * PI * 2 / total_frames) * 3)
	
	# Braço esquerdo
	for i in range(-8, -2):
		for j in range(-1 + arm_offset, 2 + arm_offset):
			if x + i >= 0 and y + j >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, crystal_color)
	
	# Braço direito
	for i in range(3, 9):
		for j in range(-1 + arm_offset, 2 + arm_offset):
			if x + i < 32 and y + j >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, crystal_color)

static func _draw_crystal_glow_effect(image: Image, x: int, y: int, glow_color: Color, frame: int, total_frames: int):
	var glow_intensity = 0.5 + sin(frame * PI * 2 / total_frames) * 0.3
	var glow_radius = 4
	
	for i in range(-glow_radius, glow_radius + 1):
		for j in range(-glow_radius, glow_radius + 1):
			var px = x + i
			var py = y + j
			var dist = sqrt(i*i + j*j)
			
			if px >= 0 and px < 32 and py >= 0 and py < 48 and dist < glow_radius:
				var current_pixel = image.get_pixel(px, py)
				if current_pixel.a > 0:  # Só aplicar brilho onde já há pixel
					var brightness = (1.0 - dist/glow_radius) * 0.3 * glow_intensity
					var glowing = Color(
						min(current_pixel.r + glow_color.r * brightness, 1.0),
						min(current_pixel.g + glow_color.g * brightness, 1.0),
						min(current_pixel.b + glow_color.b * brightness, 1.0),
						current_pixel.a
					)
					image.set_pixel(px, py, glowing)

static func _draw_crystal_beam_animation(image: Image, x: int, y: int, beam_color: Color, frame: int, total_frames: int, direction: String):
	var beam_length = int(frame * 16.0 / total_frames)
	var beam_width = 2
	
	var dir_x = 1 if direction == "east" else (-1 if direction == "west" else 0)
	var dir_y = 1 if direction == "south" else (-1 if direction == "north" else 0)
	
	for i in range(beam_length):
		for w in range(-beam_width, beam_width + 1):
			var beam_x = x + dir_x * i
			var beam_y = y + dir_y * i + w
			
			if beam_x >= 0 and beam_x < 32 and beam_y >= 0 and beam_y < 48:
				var intensity = 1.0 - float(i) / beam_length
				var beam_pixel = Color(beam_color.r * intensity, beam_color.g * intensity, beam_color.b * intensity, beam_color.a)
				image.set_pixel(beam_x, beam_y, beam_pixel)

static func _draw_crystal_formation_animation(image: Image, x: int, y: int, crystal_color: Color, frame: int, total_frames: int):
	var formation_progress = float(frame) / total_frames
	var crystal_height = int(formation_progress * 8)
	
	for i in range(-2, 3):
		for j in range(crystal_height):
			var py = y - j
			if py >= 0 and py < 48:
				var alpha = crystal_color.a * (1.0 - float(j) / 8)
				var forming_crystal = Color(crystal_color.r, crystal_color.g, crystal_color.b, alpha)
				image.set_pixel(x + i, py, forming_crystal)

static func _draw_crystal_shatter_animation(image: Image, x: int, y: int, shard_color: Color, frame: int, total_frames: int):
	var shatter_progress = float(frame) / total_frames
	var num_shards = 8
	
	for i in range(num_shards):
		var angle = i * PI * 2 / num_shards
		var shard_distance = int(shatter_progress * 12)
		var shard_x = x + int(cos(angle) * shard_distance)
		var shard_y = y + int(sin(angle) * shard_distance)
		
		if shard_x >= 0 and shard_x < 32 and shard_y >= 0 and shard_y < 48:
			var alpha = shard_color.a * (1.0 - shatter_progress)
			var shattering_shard = Color(shard_color.r, shard_color.g, shard_color.b, alpha)
			image.set_pixel(shard_x, shard_y, shattering_shard)

static func _draw_crystal_legs(image: Image, x: int, y: int, crystal_color: Color, animation: String, frame: int, total_frames: int):
	var leg_offset = 0
	if animation == "walk":
		leg_offset = int(sin(frame * PI * 2 / total_frames) * 2)
	
	# Perna esquerda cristalina
	for i in range(-3, -1):
		for j in range(8 + leg_offset, 12 + leg_offset):
			if x + i >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, crystal_color)
	
	# Perna direita cristalina
	for i in range(2, 4):
		for j in range(8 - leg_offset, 12 - leg_offset):
			if x + i < 32 and y + j < 48:
				image.set_pixel(x + i, y + j, crystal_color)

static func _add_eye_shine(image: Image, x: int, y: int, frame: int, total_frames: int):
	var shine_intensity = 0.8 + sin(frame * PI * 2 / total_frames) * 0.2
	var shine_color = Color(1.0, 0.8, 0.8, shine_intensity)
	
	# Adicionar brilho nos olhos
	image.set_pixel(x - 1, y - 1, shine_color)
	image.set_pixel(x + 1, y - 1, shine_color)
	
	# Reflexo adicional
	image.set_pixel(x - 2, y - 2, Color(shine_color.r, shine_color.g, shine_color.b, shine_color.a * 0.5))
	image.set_pixel(x + 2, y - 2, Color(shine_color.r, shine_color.g, shine_color.b, shine_color.a * 0.5))

# Funções auxiliares para anão ferreiro
static func _draw_smith_apron(image: Image, x: int, y: int, color: Color):
	# Avental de couro do ferreiro
	for i in range(-4, 5):
		for j in range(-2, 6):
			if abs(i) <= 3 and j >= -1:
				image.set_pixel(x + i, y + j, color)

static func _draw_smith_cap(image: Image, x: int, y: int, color: Color):
	# Chapéu simples de trabalho
	for i in range(-3, 4):
		for j in range(-2, 1):
			image.set_pixel(x + i, y + j, color)

static func _draw_smith_hammer(image: Image, x: int, y: int, direction: String):
	var handle_color = Color("#8B4513")  # Marrom madeira
	var head_color = Color("#708090")    # Cinza metal
	
	# Cabo do martelo
	for j in range(-6, 2):
		image.set_pixel(x, y + j, handle_color)
	
	# Cabeça do martelo
	for i in range(-2, 3):
		image.set_pixel(x + i, y - 6, head_color)

static func _draw_smith_tongs(image: Image, x: int, y: int):
	var metal_color = Color("#708090")
	
	# Garras da tenaz
	image.set_pixel(x, y, metal_color)
	image.set_pixel(x + 1, y, metal_color)
	image.set_pixel(x, y + 1, metal_color)
	image.set_pixel(x + 1, y + 1, metal_color)

static func _draw_smithing_animation(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var hammer_swing = int(sin(frame * PI * 2 / total_frames) * 4)
	_draw_smith_hammer(image, x + 8, y - 2 + hammer_swing, direction)
	
	# Faíscas durante martelada
	if frame == total_frames / 2:
		_draw_sparks(image, x + 6, y + 4)

static func _draw_forging_animation(image: Image, x: int, y: int, frame: int, total_frames: int):
	# Brilho da forja
	var glow_intensity = 0.8 + sin(frame * PI / total_frames) * 0.2
	var forge_glow = Color(1.0, 0.5, 0.2, glow_intensity)
	
	for i in range(-2, 3):
		for j in range(2, 5):
			image.set_pixel(x + i, y + j, forge_glow)

static func _draw_sparks(image: Image, x: int, y: int):
	var spark_color = Color(1.0, 1.0, 0.5, 0.8)
	var spark_positions = [[0, -1], [1, 0], [-1, 0], [0, 1], [2, -1], [-2, 1]]
	
	for pos in spark_positions:
		var spark_x = x + pos[0]
		var spark_y = y + pos[1]
		if spark_x >= 0 and spark_x < 32 and spark_y >= 0 and spark_y < 48:
			image.set_pixel(spark_x, spark_y, spark_color)

# Funções auxiliares para orc de caverna
static func _draw_orc_body(image: Image, x: int, y: int, skin_color: Color, armor_color: Color):
	# Corpo musculoso
	for i in range(-5, 6):
		for j in range(-4, 8):
			if abs(i) <= 4 and j >= -3:
				image.set_pixel(x + i, y + j, skin_color)
	
	# Armadura rústica no peito
	for i in range(-3, 4):
		for j in range(-2, 3):
			image.set_pixel(x + i, y + j, armor_color)

static func _draw_orc_head(image: Image, x: int, y: int, skin_color: Color):
	# Cabeça grande
	for i in range(-3, 4):
		for j in range(-4, 2):
			if i*i + j*j <= 12:
				image.set_pixel(x + i, y + j, skin_color)
	
	# Presas características
	var tusk_color = Color("#FFFACD")
	image.set_pixel(x - 1, y + 1, tusk_color)
	image.set_pixel(x + 1, y + 1, tusk_color)
	image.set_pixel(x - 1, y + 2, tusk_color)
	image.set_pixel(x + 1, y + 2, tusk_color)
	
	# Olhos vermelhos
	var eye_color = Color("#FF0000")
	image.set_pixel(x - 1, y - 1, eye_color)
	image.set_pixel(x + 1, y - 1, eye_color)

static func _draw_orc_weapon_attack(image: Image, x: int, y: int, frame: int, total_frames: int, direction: String):
	var swing_angle = sin(frame * PI / total_frames) * PI / 4
	var club_length = 8
	
	var club_x = x + int(cos(swing_angle) * club_length)
	var club_y = y + int(sin(swing_angle) * club_length)
	
	_draw_heavy_club(image, club_x, club_y, direction)

static func _draw_heavy_club(image: Image, x: int, y: int, direction: String):
	var wood_color = Color("#8B4513")
	var metal_color = Color("#696969")
	
	# Cabo da clava
	for j in range(-8, 0):
		if y + j >= 0:
			image.set_pixel(x, y + j, wood_color)
	
	# Cabeça da clava com pregos
	for i in range(-2, 3):
		for j in range(-10, -6):
			if y + j >= 0:
				image.set_pixel(x + i, y + j, wood_color)
	
	# Pregos de metal
	image.set_pixel(x - 1, y - 9, metal_color)
	image.set_pixel(x + 1, y - 9, metal_color)
	image.set_pixel(x, y - 8, metal_color)

static func _draw_orc_legs(image: Image, x: int, y: int, skin_color: Color, animation: String, frame: int, total_frames: int):
	var leg_offset = 0
	if animation == "walk":
		leg_offset = int(sin(frame * PI * 2 / total_frames) * 3)
	
	# Pernas grossas
	for i in range(-4, -1):
		for j in range(8 + leg_offset, 16 + leg_offset):
			if x + i >= 0 and y + j < 48:
				image.set_pixel(x + i, y + j, skin_color)
	
	for i in range(2, 5):
		for j in range(8 - leg_offset, 16 - leg_offset):
			if x + i < 32 and y + j < 48:
				image.set_pixel(x + i, y + j, skin_color)

# Novos personagens adicionados
static func _draw_cave_slime(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Cave Slime - Gosma de caverna com reflexos cristalinos
	var base_color = Color(0.3, 0.5, 0.4, 0.8)  # Verde-azul translúcido
	var highlight_color = Color(0.6, 0.8, 0.7, 1.0)
	# TODO: Implementar animação de slime com movimento viscoso e partículas
	pass

static func _draw_mushroom_man(image: Image, center_x: int, center_y: int, animation: String, direction: String, frame_index: int, total_frames: int):
	# Mushroom Man - Homem cogumelo bioluminescente
	var cap_color = Color(0.6, 0.3, 0.2, 1.0)  # Marrom do chapéu
	var stem_color = Color(0.9, 0.8, 0.7, 1.0)  # Corpo claro
	var glow_color = Color(0.4, 0.7, 0.9, 0.6)  # Brilho azul
	# TODO: Implementar cogumelo com bioluminescência e esporos
	pass
static func _draw_generic_cave_character(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# Continuar com todas as outras funções de desenho específicas...
