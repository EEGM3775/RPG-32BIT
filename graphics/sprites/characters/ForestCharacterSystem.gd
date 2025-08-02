# ===== SISTEMA DE PERSONAGENS DE FLORESTA =====
# Personagens específicos para ambientes florestais com comportamentos naturais

extends Node
class_name ForestCharacterSystem

# ===== TIPOS DE PERSONAGENS DE FLORESTA =====
enum ForestCharacterType {
	ELF_RANGER,
	ELF_DRUID,
	ELF_ARCHER,
	FOREST_BANDIT,
	WOODSMAN,
	HERMIT,
	
	# Criaturas Grandes
	BEAR,
	FOREST_TROLL,
	TREANT,
	UNICORN,
	
	# Criaturas Médias
	WOLF,
	DEER,
	GIANT_SPIDER,
	
	# Criaturas Pequenas
	RABBIT,
	BIRD,
	OWL,
	SQUIRREL,
	
	# Seres Mágicos
	FAIRY,
	FOREST_SPRITE
}

# ===== PALETAS DE CORES DA FLORESTA =====
const ELF_COLORS = {
	"skin": Color("#F0E68C"),      # Pele élfica dourada
	"hair": Color("#228B22"),      # Cabelo verde-floresta
	"tunic": Color("#32CD32"),     # Túnica verde-lima
	"leather": Color("#8B4513"),   # Couro marrom
	"cloak": Color("#006400")      # Capa verde-escuro
}

const NATURE_COLORS = {
	"bark": Color("#8B4513"),      # Casca de árvore
	"leaf": Color("#228B22"),      # Verde-folha
	"moss": Color("#9ACD32"),      # Verde-musgo
	"earth": Color("#A0522D"),     # Terra
	"stone": Color("#696969")      # Pedra
}

const ANIMAL_COLORS = {
	"wolf_fur": Color("#778899"),     # Pelagem de lobo
	"bear_fur": Color("#8B4513"),     # Pelagem de urso
	"deer_fur": Color("#DEB887"),     # Pelagem de cervo
	"fairy_glow": Color("#FFB6C1")    # Brilho de fada
}

# ===== CRIAÇÃO DE PERSONAGENS DE FLORESTA =====

static func create_forest_character(char_type: ForestCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Criar animações específicas para personagens de floresta
	_create_forest_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

static func _create_forest_character_animations(sprite_frames: SpriteFrames, char_type: ForestCharacterType):
	var animations = _get_character_animations(char_type)
	var directions = ["south", "north", "east", "west", "south_east", "south_west", "north_east", "north_west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			
			# Velocidade baseada no tipo de animação
			var speed = 6.0
			if animation == "run":
				speed = 10.0
			elif animation in ["attack", "cast"]:
				speed = 8.0
			elif animation == "death":
				speed = 4.0
			
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_forest_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

# Determinar animações baseadas no tipo de personagem
static func _get_character_animations(char_type: ForestCharacterType) -> Array[String]:
	match char_type:
		ForestCharacterType.ELF_RANGER, ForestCharacterType.ELF_ARCHER, ForestCharacterType.ELF_DRUID:
			return ["idle", "walk", "run", "attack", "cast", "climb_tree", "hide", "death"]
		ForestCharacterType.FOREST_BANDIT, ForestCharacterType.WOODSMAN:
			return ["idle", "walk", "run", "attack", "work", "hide", "death"]
		ForestCharacterType.WOLF, ForestCharacterType.BEAR:
			return ["idle", "walk", "run", "attack", "howl", "sniff", "death"]
		ForestCharacterType.DEER, ForestCharacterType.RABBIT:
			return ["idle", "walk", "run", "graze", "alert", "flee", "death"]
		ForestCharacterType.FAIRY, ForestCharacterType.FOREST_SPRITE:
			return ["idle", "fly", "hover", "cast", "twirl", "vanish"]
		ForestCharacterType.TREANT:
			return ["idle", "walk", "attack", "root", "grow", "wither"]
		_:
			return ["idle", "walk", "run", "attack", "death"]

static func _create_forest_character_frames(char_type: ForestCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = _get_frame_count_for_animation(animation)
	
	for i in frame_count:
		var image = _create_forest_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _get_frame_count_for_animation(animation: String) -> int:
	match animation:
		"idle", "hover":
			return 3
		"walk", "fly":
			return 4
		"run", "flee":
			return 6
		"attack", "howl", "cast":
			return 8
		"climb_tree", "root", "grow":
			return 10
		"death", "wither":
			return 12
		_:
			return 4

static func _create_forest_frame(char_type: ForestCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	# Desenhar baseado no tipo de personagem
	match char_type:
		ForestCharacterType.ELF_RANGER:
			_draw_elf_ranger(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.ELF_DRUID:
			_draw_elf_druid(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.ELF_ARCHER:
			_draw_elf_archer(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.FOREST_BANDIT:
			_draw_forest_bandit(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.WOLF:
			_draw_wolf(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.BEAR:
			_draw_bear(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.DEER:
			_draw_deer(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.RABBIT:
			_draw_rabbit(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.BIRD:
			_draw_bird(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.OWL:
			_draw_owl(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.SQUIRREL:
			_draw_squirrel(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.FAIRY:
			_draw_fairy(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.TREANT:
			_draw_treant(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.FOREST_SPRITE:
			_draw_forest_sprite(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.UNICORN:
			_draw_unicorn(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.GIANT_SPIDER:
			_draw_giant_spider(image, center_x, center_y, animation, direction, frame_index, total_frames)
		ForestCharacterType.FOREST_TROLL:
			_draw_forest_troll(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_forest_character(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos de floresta (luz filtrada, sombras das árvores)
	_apply_forest_lighting_effects(image, animation, frame_index, total_frames)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Elfo Ranger
static func _draw_elf_ranger(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ELF_COLORS
	
	# Corpo élfico ágil
	_draw_elven_body(image, x, y + 6, colors.tunic, colors.leather)
	
	# Cabeça élfica com orelhas pontiagudas
	_draw_elven_head(image, x, y - 10, colors.skin, colors.hair)
	
	# Capa que balança com movimento
	if animation in ["walk", "run"]:
		_draw_animated_cloak(image, x, y, colors.cloak, frame, total_frames)
	else:
		_draw_ranger_cloak(image, x, y + 4, colors.cloak)
	
	# Arco e aljava
	_draw_elven_bow(image, x - 8, y - 2, direction)
	_draw_quiver(image, x + 10, y - 5)
	
	# Animações específicas
	if animation == "attack":
		_draw_bow_shooting_animation(image, x, y, frame, total_frames, direction)
	elif animation == "climb_tree":
		_draw_tree_climbing_animation(image, x, y, frame, total_frames)
	elif animation == "hide":
		_apply_camouflage_effect(image, frame, total_frames)
	
	# Pernas élficas
	_draw_elven_legs(image, x, y + 16, colors.leather, animation, frame, total_frames)

# Desenhar Elfo Druida
static func _draw_elf_druid(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ELF_COLORS
	var nature_colors = NATURE_COLORS
	
	# Vestes naturais com elementos orgânicos
	_draw_druid_robes(image, x, y + 6, nature_colors.leaf, nature_colors.bark)
	
	# Cabeça com elementos naturais (folhas no cabelo)
	_draw_druid_head(image, x, y - 10, colors.skin, nature_colors.leaf)
	
	# Cajado druídico
	_draw_druid_staff(image, x - 10, y - 8, nature_colors.bark)
	
	# Animações druídicas
	if animation == "cast":
		_draw_nature_magic_animation(image, x, y, frame, total_frames)
		_draw_floating_leaves(image, x, y, frame, total_frames)
	elif animation == "root":
		_draw_root_connection_animation(image, x, y + 20, frame, total_frames)
	
	_draw_druid_legs(image, x, y + 16, nature_colors.earth, animation, frame, total_frames)

# Desenhar Elfo Arqueiro
static func _draw_elf_archer(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ELF_COLORS
	
	# Corpo élfico com armadura leve
	_draw_elven_body(image, x, y + 6, colors.tunic, colors.leather)
	
	# Cabeça élfica
	_draw_elven_head(image, x, y - 10, colors.skin, colors.hair)
	
	# Arco élfico (sempre visível)
	_draw_elven_bow(image, x - 8, y - 2, direction)
	
	# Aljava nas costas
	_draw_quiver(image, x + 10, y - 5)
	
	# Braçadeiras de couro
	_draw_archer_bracers(image, x, y, colors.leather)
	
	# Animações específicas do arqueiro
	if animation == "attack":
		_draw_bow_shooting_animation(image, x, y, frame, total_frames, direction)
		_draw_arrow_in_flight(image, x, y, frame, total_frames, direction)
	elif animation == "run":
		_draw_archer_running_pose(image, x, y, frame, total_frames)
	
	# Pernas élficas com botas
	_draw_elven_legs(image, x, y + 16, colors.leather, animation, frame, total_frames)

# Desenhar Bandido da Floresta
static func _draw_forest_bandit(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ELF_COLORS
	var dark_colors = {
		"leather": Color("#654321"),    # Couro escuro
		"cloth": Color("#2F4F2F"),      # Tecido verde-escuro
		"metal": Color("#696969")       # Metal enferrujado
	}
	
	# Corpo com roupas escuras e remendadas
	_draw_bandit_body(image, x, y + 6, dark_colors.cloth, dark_colors.leather)
	
	# Cabeça com capuz ou cabelo desgrenhado
	_draw_bandit_head(image, x, y - 10, colors.skin, Color("#8B4513"))
	
	# Armas: adaga e arco improvisado
	_draw_bandit_weapons(image, x, y, dark_colors.metal, direction)
	
	# Capa rasgada
	_draw_tattered_cloak(image, x, y + 4, dark_colors.cloth)
	
	# Animações específicas
	if animation == "attack":
		_draw_bandit_attack_animation(image, x, y, frame, total_frames, direction)
	elif animation == "hide":
		_apply_camouflage_effect(image, frame, total_frames)
		_draw_stealth_pose(image, x, y, frame, total_frames)
	elif animation == "work":
		_draw_bandit_working_animation(image, x, y, frame, total_frames)
	
	# Pernas com botas gastas
	_draw_bandit_legs(image, x, y + 16, dark_colors.leather, animation, frame, total_frames)

# Desenhar Cervo
static func _draw_deer(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ANIMAL_COLORS
	
	# Corpo de cervo gracioso
	_draw_deer_body(image, x, y + 8, colors.deer_fur)
	
	# Cabeça com chifres (se macho) ou sem (se fêmea)
	_draw_deer_head(image, x, y - 8, colors.deer_fur, direction)
	
	# Chifres (variação aleatória)
	if randf() > 0.5:  # 50% chance de ter chifres
		_draw_deer_antlers(image, x, y - 12, Color("#F5DEB3"))
	
	# Cauda pequena
	_draw_deer_tail(image, x + 8, y + 6, colors.deer_fur)
	
	# Animações específicas
	if animation == "graze":
		_draw_grazing_animation(image, x, y, frame, total_frames)
	elif animation == "alert":
		_draw_alert_deer_animation(image, x, y, frame, total_frames)
	elif animation == "flee":
		_draw_deer_fleeing_animation(image, x, y, frame, total_frames)
	elif animation == "run":
		_draw_deer_galloping_animation(image, x, y, frame, total_frames)
	
	# Pernas elegantes
	_draw_deer_legs(image, x, y + 16, colors.deer_fur, animation, frame, total_frames)

# Desenhar Lobo
static func _draw_wolf(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ANIMAL_COLORS
	
	# Corpo de lobo
	_draw_wolf_body(image, x, y + 8, colors.wolf_fur)
	
	# Cabeça de lobo com focinho
	_draw_wolf_head(image, x, y - 8, colors.wolf_fur, direction)
	
	# Cauda que balança
	_draw_wolf_tail(image, x, y + 12, colors.wolf_fur, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "howl":
		_draw_howling_animation(image, x, y - 8, frame, total_frames)
		_draw_howl_effect(image, x, y - 15, frame, total_frames)
	elif animation == "sniff":
		_draw_sniffing_animation(image, x, y - 8, frame, total_frames)
	elif animation == "attack":
		_draw_wolf_attack_animation(image, x, y, frame, total_frames, direction)
	
	# Pernas de lobo
	_draw_wolf_legs(image, x, y + 16, colors.wolf_fur, animation, frame, total_frames)

# Desenhar Urso
static func _draw_bear(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ANIMAL_COLORS
	
	# Corpo de urso (maior que lobo)
	_draw_bear_body(image, x, y + 6, colors.bear_fur)
	
	# Cabeça de urso
	_draw_bear_head(image, x, y - 12, colors.bear_fur, direction)
	
	# Movimento pesado e lento
	if animation in ["walk", "run"]:
		_draw_heavy_movement(image, x, y, frame, total_frames)
	
	if animation == "attack":
		_draw_bear_swipe_animation(image, x, y, frame, total_frames, direction)
	
	_draw_bear_legs(image, x, y + 18, colors.bear_fur, animation, frame, total_frames)

# Desenhar Fada
static func _draw_fairy(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = ANIMAL_COLORS
	
	# Corpo pequeno e delicado
	_draw_fairy_body(image, x, y + 4, colors.fairy_glow)
	
	# Cabeça pequena
	_draw_fairy_head(image, x, y - 8, colors.fairy_glow)
	
	# Asas que batem
	_draw_fairy_wings(image, x, y, animation, frame, total_frames)
	
	# Efeitos mágicos
	_draw_fairy_sparkles(image, x, y, frame, total_frames)
	
	# Animações de voo
	if animation == "fly":
		_draw_flying_motion(image, x, y, frame, total_frames)
	elif animation == "cast":
		_draw_fairy_magic_animation(image, x, y, frame, total_frames)
	elif animation == "twirl":
		_draw_fairy_twirl_animation(image, x, y, frame, total_frames)

# Desenhar Treant
static func _draw_treant(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = NATURE_COLORS
	
	# Corpo de árvore
	_draw_tree_trunk_body(image, x, y + 8, colors.bark)
	
	# Galhos como braços
	_draw_tree_branches(image, x, y, colors.bark, animation, frame, total_frames)
	
	# Rosto na casca
	_draw_tree_face(image, x, y - 8, colors.bark)
	
	# Folhagem
	_draw_tree_foliage(image, x, y - 12, colors.leaf, animation, frame, total_frames)
	
	# Animações específicas
	if animation == "root":
		_draw_root_growth_animation(image, x, y + 20, frame, total_frames)
	elif animation == "grow":
		_draw_growth_animation(image, x, y, frame, total_frames)
	elif animation == "attack":
		_draw_branch_attack_animation(image, x, y, frame, total_frames, direction)
	
	# Raízes como pernas
	_draw_tree_roots(image, x, y + 16, colors.bark, animation, frame, total_frames)

# ===== EFEITOS ESPECIAIS DE FLORESTA =====

# Aplicar efeitos de iluminação da floresta
static func _apply_forest_lighting_effects(image: Image, animation: String, frame: int, total_frames: int):
	# Luz filtrada através das folhas (manchas de luz)
	var light_spots = [Vector2(8, 12), Vector2(24, 8), Vector2(16, 32)]
	
	for spot in light_spots:
		var x = int(spot.x)
		var y = int(spot.y)
		var radius = 4
		
		for i in range(-radius, radius + 1):
			for j in range(-radius, radius + 1):
				var px = x + i
				var py = y + j
				if px >= 0 and px < 32 and py >= 0 and py < 48:
					var dist = sqrt(i*i + j*j)
					if dist < radius:
						var pixel = image.get_pixel(px, py)
						if pixel.a > 0:
							var brightness = 1.0 + (1.0 - dist/radius) * 0.2
							var brightened = Color(pixel.r * brightness, pixel.g * brightness, pixel.b * brightness, pixel.a)
							image.set_pixel(px, py, brightened)
	
	# Adicionar movimento de sombras das folhas
	if animation in ["idle", "walk"]:
		_add_leaf_shadow_movement(image, frame, total_frames)

# Adicionar movimento de sombras das folhas
static func _add_leaf_shadow_movement(image: Image, frame: int, total_frames: int):
	var shadow_offset = sin(frame * PI * 2 / total_frames) * 1.0
	
	# Aplicar ligeira variação de sombra que simula movimento das folhas
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var shadow_factor = 0.95 + sin((x + y + shadow_offset) * 0.3) * 0.05
				var shadowed = Color(pixel.r * shadow_factor, pixel.g * shadow_factor, pixel.b * shadow_factor, pixel.a)
				image.set_pixel(x, y, shadowed)

# ===== FUNÇÕES AUXILIARES ESPECÍFICAS =====

# Desenhar corpo élfico
static func _draw_elven_body(image: Image, x: int, y: int, tunic_color: Color, leather_color: Color):
	# Torso élfico (mais esguio)
	for i in range(-4, 5):
		for j in range(-6, 8):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				if abs(i) < 4 and abs(j) < 6:
					image.set_pixel(px, py, tunic_color)
					# Detalhes em couro
					if abs(i) == 3 or j == 6:
						image.set_pixel(px, py, leather_color)

# Desenhar cabeça élfica
static func _draw_elven_head(image: Image, x: int, y: int, skin_color: Color, hair_color: Color):
	# Cabeça base
	for i in range(-4, 5):
		for j in range(-5, 4):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 4:
					image.set_pixel(px, py, skin_color)
	
	# Orelhas pontiagudas
	_draw_pointed_ears(image, x, y, skin_color)
	
	# Cabelo élfico
	_draw_elven_hair(image, x, y - 4, hair_color)

# Desenhar orelhas pontiagudas
static func _draw_pointed_ears(image: Image, x: int, y: int, skin_color: Color):
	# Orelha esquerda
	for i in range(-6, -4):
		for j in range(-2, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, skin_color)
	
	# Orelha direita
	for i in range(5, 7):
		for j in range(-2, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, skin_color)

# Placeholder para funções específicas que serão implementadas conforme necessário
static func _draw_animated_cloak(image: Image, x: int, y: int, color: Color, frame: int, total: int): pass
static func _draw_ranger_cloak(image: Image, x: int, y: int, color: Color): pass
static func _draw_elven_bow(image: Image, x: int, y: int, direction: String): pass
static func _draw_quiver(image: Image, x: int, y: int): pass
static func _draw_bow_shooting_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_tree_climbing_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _apply_camouflage_effect(image: Image, frame: int, total: int): pass
static func _draw_elven_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_druid_robes(image: Image, x: int, y: int, leaf: Color, bark: Color): pass
static func _draw_druid_head(image: Image, x: int, y: int, skin: Color, leaf: Color): pass
static func _draw_druid_staff(image: Image, x: int, y: int, bark: Color): pass
static func _draw_nature_magic_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_floating_leaves(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_root_connection_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_druid_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_wolf_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_wolf_head(image: Image, x: int, y: int, color: Color, direction: String): pass
static func _draw_wolf_tail(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_howling_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_howl_effect(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_sniffing_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_wolf_attack_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_wolf_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_elven_hair(image: Image, x: int, y: int, color: Color): pass
static func _draw_generic_forest_character(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# ===== PLACEHOLDER FUNCTIONS PARA NOVOS PERSONAGENS =====
static func _draw_rabbit(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_bird(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_owl(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_squirrel(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_forest_sprite(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_unicorn(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_giant_spider(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
static func _draw_forest_troll(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass

# ===== FUNÇÕES AUXILIARES PARA ARQUEIRO =====
static func _draw_archer_bracers(image: Image, x: int, y: int, color: Color):
	# Braçadeiras nos braços
	for i in range(-2, 3):
		for j in range(2, 4):
			var px = x + i + 8  # Braço direito
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

static func _draw_arrow_in_flight(image: Image, x: int, y: int, frame: int, total: int, direction: String):
	if frame > total / 2:  # Só desenha a flecha na segunda metade da animação
		var arrow_x = x
		var arrow_y = y
		
		# Posição da flecha baseada na direção
		match direction:
			"east":
				arrow_x += 12
			"west":
				arrow_x -= 12
			"north":
				arrow_y -= 8
			"south":
				arrow_y += 8
		
		# Desenhar flecha simples
		if arrow_x >= 0 and arrow_x < 32 and arrow_y >= 0 and arrow_y < 48:
			image.set_pixel(arrow_x, arrow_y, Color("#8B4513"))

static func _draw_archer_running_pose(image: Image, x: int, y: int, frame: int, total: int):
	# Pose dinâmica de corrida com arco
	pass

# ===== FUNÇÕES AUXILIARES PARA BANDIDO =====
static func _draw_bandit_body(image: Image, x: int, y: int, cloth_color: Color, leather_color: Color):
	# Torso com roupas remendadas
	for i in range(-4, 5):
		for j in range(-6, 8):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				if abs(i) < 4 and abs(j) < 6:
					# Alternar cores para efeito remendado
					if (i + j) % 3 == 0:
						image.set_pixel(px, py, leather_color)
					else:
						image.set_pixel(px, py, cloth_color)

static func _draw_bandit_head(image: Image, x: int, y: int, skin_color: Color, hair_color: Color):
	# Cabeça com cicatrizes
	_draw_elven_head(image, x, y, skin_color, hair_color)
	
	# Adicionar cicatriz
	for i in range(-1, 2):
		var px = x + i
		var py = y + 1
		if px >= 0 and px < 32 and py >= 0 and py < 48:
			image.set_pixel(px, py, Color("#8B0000"))  # Cicatriz vermelha

static func _draw_bandit_weapons(image: Image, x: int, y: int, metal_color: Color, direction: String):
	# Adaga na cintura
	for i in range(-1, 2):
		var px = x + i + 6
		var py = y + 8
		if px >= 0 and px < 32 and py >= 0 and py < 48:
			image.set_pixel(px, py, metal_color)

static func _draw_tattered_cloak(image: Image, x: int, y: int, color: Color):
	# Capa rasgada com buracos
	for i in range(-6, 7):
		for j in range(2, 12):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				# Criar efeito de rasgos
				if (i + j) % 4 != 0 and abs(i) < 6:
					image.set_pixel(px, py, color)

static func _draw_bandit_attack_animation(image: Image, x: int, y: int, frame: int, total: int, direction: String):
	# Animação de ataque furtivo
	pass

static func _draw_stealth_pose(image: Image, x: int, y: int, frame: int, total: int):
	# Pose agachada/furtiva
	pass

static func _draw_bandit_working_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Animação trabalhando (saqueando, etc.)
	pass

static func _draw_bandit_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int):
	# Pernas com botas gastas
	_draw_elven_legs(image, x, y, color, anim, frame, total)

# ===== FUNÇÕES AUXILIARES PARA CERVO =====
static func _draw_deer_body(image: Image, x: int, y: int, color: Color):
	# Corpo alongado de cervo
	for i in range(-3, 4):
		for j in range(-8, 10):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + (j*0.7)*(j*0.7))  # Corpo mais alongado
				if dist < 4:
					image.set_pixel(px, py, color)

static func _draw_deer_head(image: Image, x: int, y: int, color: Color, direction: String):
	# Cabeça alongada com focinho
	for i in range(-3, 4):
		for j in range(-4, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 3:
					image.set_pixel(px, py, color)
	
	# Focinho
	match direction:
		"south", "south_east", "south_west":
			for j in range(2, 4):
				var px = x
				var py = y + j
				if px >= 0 and px < 32 and py >= 0 and py < 48:
					image.set_pixel(px, py, color)

static func _draw_deer_antlers(image: Image, x: int, y: int, color: Color):
	# Chifres ramificados
	var antler_points = [
		Vector2(-4, -2), Vector2(-3, -4), Vector2(-2, -3),
		Vector2(4, -2), Vector2(3, -4), Vector2(2, -3)
	]
	
	for point in antler_points:
		var px = x + int(point.x)
		var py = y + int(point.y)
		if px >= 0 and px < 32 and py >= 0 and py < 48:
			image.set_pixel(px, py, color)

static func _draw_deer_tail(image: Image, x: int, y: int, color: Color):
	# Cauda pequena
	for i in range(-1, 2):
		for j in range(-1, 2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

static func _draw_grazing_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Cabeça se movendo para baixo
	pass

static func _draw_alert_deer_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Orelhas levantadas, postura ereta
	pass

static func _draw_deer_fleeing_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Postura de fuga
	pass

static func _draw_deer_galloping_animation(image: Image, x: int, y: int, frame: int, total: int):
	# Galope gracioso
	pass

static func _draw_deer_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int):
	# Pernas finas e elegantes
	for leg_offset in [Vector2(-4, 0), Vector2(4, 0), Vector2(-2, 4), Vector2(2, 4)]:
		var leg_x = x + int(leg_offset.x)
		var leg_y = y + int(leg_offset.y)
		
		for j in range(0, 8):
			var px = leg_x
			var py = leg_y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

# Continuar com todas as outras funções específicas...
static func _draw_bear_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_bear_head(image: Image, x: int, y: int, color: Color, direction: String): pass
static func _draw_heavy_movement(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_bear_swipe_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_bear_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_fairy_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_fairy_head(image: Image, x: int, y: int, color: Color): pass
static func _draw_fairy_wings(image: Image, x: int, y: int, anim: String, frame: int, total: int): pass
static func _draw_fairy_sparkles(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_flying_motion(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_fairy_magic_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_fairy_twirl_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_tree_trunk_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_tree_branches(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_tree_face(image: Image, x: int, y: int, color: Color): pass
static func _draw_tree_foliage(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_root_growth_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_growth_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_branch_attack_animation(image: Image, x: int, y: int, frame: int, total: int, dir: String): pass
static func _draw_tree_roots(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
