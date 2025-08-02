# ===== SISTEMA DE PERSONAGENS DE CIDADE =====
# Personagens específicos para ambientes urbanos com comportamentos únicos

extends Node
class_name CityCharacterSystem

# ===== TIPOS DE PERSONAGENS DE CIDADE =====
enum CityCharacterType {
	GUARD,
	MERCHANT,
	NOBLE,
	BEGGAR,
	CHILD,
	ELDER,
	BLACKSMITH,
	PRIEST,
	BAKER,
	TAVERN_KEEPER,
	SCRIBE,
	TOWN_CRIER
}

# ===== PALETAS DE CORES ESPECÍFICAS =====
const GUARD_COLORS = {
	"armor": Color("#1E3A8A"),
	"tunic": Color("#3B82F6"),
	"skin": Color("#C68642"),
	"hair": Color("#8B4513")
}

const MERCHANT_COLORS = {
	"robe": Color("#DC2626"),
	"belt": Color("#92400E"),
	"skin": Color("#C68642"),
	"hair": Color("#059669")
}

const NOBLE_COLORS = {
	"velvet": Color("#7C2D12"),
	"gold": Color("#F59E0B"),
	"skin": Color("#FDE68A"),
	"hair": Color("#1F2937")
}

const PRIEST_COLORS = {
	"robe": Color("#F3F4F6"),
	"sash": Color("#EAB308"),
	"skin": Color("#C68642"),
	"hair": Color("#6B7280")
}

# ===== CRIAÇÃO DE PERSONAGENS =====

# Criar personagem de cidade específico
static func create_city_character(char_type: CityCharacterType) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Criar animações específicas para personagens de cidade
	_create_city_character_animations(sprite_frames, char_type)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

# Criar animações para personagens de cidade
static func _create_city_character_animations(sprite_frames: SpriteFrames, char_type: CityCharacterType):
	# Animações básicas (todos os personagens de cidade)
	var basic_animations = [
		"idle", "walk", "interact", "work"
	]
	
	# Direções (personagens de cidade usam 4 direções principais)
	var directions = ["south", "north", "east", "west"]
	
	for animation in basic_animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 6.0)
			sprite_frames.set_animation_loop(animation_name, true)
			
			# Criar frames específicos para cada tipo de personagem
			var frames = _create_city_character_frames(char_type, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

# Criar frames específicos para personagens de cidade
static func _create_city_character_frames(char_type: CityCharacterType, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 4
	
	if animation == "idle":
		frame_count = 2
	elif animation == "work":
		frame_count = 6
	
	for i in frame_count:
		var image = _create_city_character_frame(char_type, animation, direction, i, frame_count)
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

# Criar frame individual de personagem de cidade
static func _create_city_character_frame(char_type: CityCharacterType, animation: String, direction: String, frame_index: int, total_frames: int) -> Image:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var center_x = 16
	var center_y = 24
	
	# Desenhar baseado no tipo de personagem
	match char_type:
		CityCharacterType.GUARD:
			_draw_guard(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CityCharacterType.MERCHANT:
			_draw_merchant(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CityCharacterType.NOBLE:
			_draw_noble(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CityCharacterType.PRIEST:
			_draw_priest(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CityCharacterType.BLACKSMITH:
			_draw_blacksmith(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CityCharacterType.CHILD:
			_draw_child(image, center_x, center_y, animation, direction, frame_index, total_frames)
		CityCharacterType.ELDER:
			_draw_elder(image, center_x, center_y, animation, direction, frame_index, total_frames)
		_:
			_draw_generic_citizen(image, center_x, center_y, animation, direction, frame_index, total_frames)
	
	# Aplicar efeitos visuais de cidade (sombras de prédios, etc.)
	_apply_city_lighting_effects(image)
	
	return image

# ===== DESENHO DE PERSONAGENS ESPECÍFICOS =====

# Desenhar Guarda da Cidade
static func _draw_guard(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = GUARD_COLORS
	
	# Corpo com armadura
	_draw_armored_torso(image, x, y + 8, colors.armor, colors.tunic)
	
	# Cabeça com capacete
	_draw_head_with_helmet(image, x, y - 8, colors.skin, colors.hair)
	
	# Arma baseada na animação
	if animation == "work":  # Guarda patrulhando
		_draw_spear(image, x + (6 if direction == "east" else -6), y, frame, total_frames)
	else:
		_draw_sheathed_sword(image, x + 8, y + 12)
	
	# Pernas com movimento
	_draw_legs_with_animation(image, x, y + 16, colors.armor, animation, frame, total_frames)

# Desenhar Comerciante
static func _draw_merchant(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = MERCHANT_COLORS
	
	# Corpo com roupas de comerciante
	_draw_merchant_robes(image, x, y + 8, colors.robe)
	
	# Cabeça
	_draw_civilian_head(image, x, y - 8, colors.skin, colors.hair)
	
	# Acessórios de comerciante
	_draw_money_pouch(image, x + 10, y + 12)
	
	# Animação específica de trabalho (contando moedas)
	if animation == "work":
		_draw_counting_coins_animation(image, x, y, frame, total_frames)
	
	# Pernas
	_draw_civilian_legs(image, x, y + 16, colors.robe, animation, frame, total_frames)

# Desenhar Nobre
static func _draw_noble(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = NOBLE_COLORS
	
	# Corpo com roupas luxuosas
	_draw_noble_attire(image, x, y + 8, colors.velvet, colors.gold)
	
	# Cabeça com estilo elaborado
	_draw_noble_head(image, x, y - 8, colors.skin, colors.hair)
	
	# Acessórios de nobre
	_draw_jewelry(image, x, y - 8)
	_draw_noble_cape(image, x, y + 8, colors.velvet)
	
	# Movimento mais refinado
	_draw_refined_legs(image, x, y + 16, colors.velvet, animation, frame, total_frames)

# Desenhar Padre
static func _draw_priest(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = PRIEST_COLORS
	
	# Corpo com vestes religiosas
	_draw_religious_robes(image, x, y + 8, colors.robe, colors.sash)
	
	# Cabeça com aura de santidade
	_draw_priest_head(image, x, y - 8, colors.skin, colors.hair)
	
	# Símbolo religioso
	_draw_holy_symbol(image, x, y + 4)
	
	if animation == "work":  # Benzendo/orando
		_draw_blessing_animation(image, x, y, frame, total_frames)
	
	_draw_robed_legs(image, x, y + 16, colors.robe, animation, frame, total_frames)

# Desenhar Ferreiro
static func _draw_blacksmith(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = {"leather": Color("#8B4513"), "skin": Color("#A0522D"), "hair": Color("#2F4F4F")}
	
	# Corpo musculoso com avental de couro
	_draw_blacksmith_body(image, x, y + 8, colors.leather)
	
	# Cabeça com músculos definidos
	_draw_muscular_head(image, x, y - 8, colors.skin, colors.hair)
	
	if animation == "work":  # Martelando
		_draw_hammering_animation(image, x, y, frame, total_frames)
		_draw_hammer(image, x + 8, y - 4, frame, total_frames)
	
	_draw_strong_legs(image, x, y + 16, colors.leather, animation, frame, total_frames)

# Desenhar Criança
static func _draw_child(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = {"cloth": Color("#22C55E"), "skin": Color("#F3E8FF"), "hair": Color("#FCD34D")}
	
	# Corpo menor
	_draw_child_body(image, x, y + 12, colors.cloth)  # Mais baixo
	
	# Cabeça proporcionalmente maior
	_draw_child_head(image, x, y - 4, colors.skin, colors.hair)
	
	# Brinquedo ou algo na mão
	if animation == "work":  # Criança brincando
		_draw_toy(image, x + 6, y + 8)
	
	# Movimento mais saltitante
	_draw_child_legs(image, x, y + 20, colors.cloth, animation, frame, total_frames)

# Desenhar Ancião
static func _draw_elder(image: Image, x: int, y: int, animation: String, direction: String, frame: int, total_frames: int):
	var colors = {"robe": Color("#6B7280"), "skin": Color("#D1D5DB"), "hair": Color("#F3F4F6")}
	
	# Corpo curvado
	_draw_elder_body(image, x, y + 10, colors.robe)
	
	# Cabeça com rugas e cabelo branco
	_draw_elder_head(image, x, y - 6, colors.skin, colors.hair)
	
	# Bengala
	_draw_walking_stick(image, x - 8, y + 8, frame, total_frames)
	
	# Movimento mais lento
	_draw_elder_legs(image, x, y + 18, colors.robe, animation, frame, total_frames)

# ===== FUNÇÕES AUXILIARES DE DESENHO =====

# Desenhar torso com armadura
static func _draw_armored_torso(image: Image, x: int, y: int, armor_color: Color, tunic_color: Color):
	# Torso base
	for i in range(-6, 7):
		for j in range(-8, 9):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				if abs(i) < 5 and abs(j) < 7:
					image.set_pixel(px, py, tunic_color)
					# Adicionar detalhes da armadura
					if abs(i) == 4 or abs(j) == 6 or (i == 0 and abs(j) < 6):
						image.set_pixel(px, py, armor_color)

# Desenhar cabeça com capacete
static func _draw_head_with_helmet(image: Image, x: int, y: int, skin_color: Color, hair_color: Color):
	# Cabeça base
	_draw_basic_head(image, x, y, skin_color)
	
	# Capacete
	var helmet_color = Color("#718096")
	for i in range(-5, 6):
		for j in range(-6, -2):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + (j+4)*(j+4))
				if dist < 4:
					image.set_pixel(px, py, helmet_color)

# Desenhar cabeça básica
static func _draw_basic_head(image: Image, x: int, y: int, skin_color: Color):
	for i in range(-4, 5):
		for j in range(-5, 4):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 4:
					image.set_pixel(px, py, skin_color)

# Desenhar pernas com animação
static func _draw_legs_with_animation(image: Image, x: int, y: int, color: Color, animation: String, frame: int, total_frames: int):
	var leg_offset = 0
	if animation == "walk":
		leg_offset = int(sin(frame * PI / total_frames) * 2)
	
	# Perna esquerda
	for i in range(-3, -1):
		for j in range(0, 12):
			var px = x + i
			var py = y + j + (leg_offset if i < -1 else -leg_offset)
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)
	
	# Perna direita
	for i in range(2, 4):
		for j in range(0, 12):
			var px = x + i
			var py = y + j + (-leg_offset if i > 1 else leg_offset)
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				image.set_pixel(px, py, color)

# Desenhar lança
static func _draw_spear(image: Image, x: int, y: int, frame: int, total_frames: int):
	var shaft_color = Color("#8B4513")
	var point_color = Color("#C0C0C0")
	
	# Haste da lança
	for j in range(-12, 13):
		var px = x
		var py = y + j
		if px >= 0 and px < 32 and py >= 0 and py < 48:
			image.set_pixel(px, py, shaft_color)
	
	# Ponta da lança
	for j in range(-15, -12):
		var px = x
		var py = y + j
		if px >= 0 and px < 32 and py >= 0 and py < 48:
			image.set_pixel(px, py, point_color)

# Aplicar efeitos de iluminação urbana
static func _apply_city_lighting_effects(image: Image):
	# Sombras mais suaves (luz difusa dos prédios)
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				# Ligeiro ajuste de contraste para simular luz urbana
				var adjusted = Color(pixel.r * 0.95, pixel.g * 0.95, pixel.b * 1.05, pixel.a)
				image.set_pixel(x, y, adjusted)

# Placeholders para funções específicas (implementar conforme necessário)
static func _draw_sheathed_sword(image: Image, x: int, y: int): pass
static func _draw_merchant_robes(image: Image, x: int, y: int, color: Color): pass
static func _draw_civilian_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_money_pouch(image: Image, x: int, y: int): pass
static func _draw_counting_coins_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_civilian_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_noble_attire(image: Image, x: int, y: int, velvet: Color, gold: Color): pass
static func _draw_noble_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_jewelry(image: Image, x: int, y: int): pass
static func _draw_noble_cape(image: Image, x: int, y: int, color: Color): pass
static func _draw_refined_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_religious_robes(image: Image, x: int, y: int, robe: Color, sash: Color): pass
static func _draw_priest_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_holy_symbol(image: Image, x: int, y: int): pass
static func _draw_blessing_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_robed_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_blacksmith_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_muscular_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_hammering_animation(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_hammer(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_strong_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_child_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_child_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_toy(image: Image, x: int, y: int): pass
static func _draw_child_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_elder_body(image: Image, x: int, y: int, color: Color): pass
static func _draw_elder_head(image: Image, x: int, y: int, skin: Color, hair: Color): pass
static func _draw_walking_stick(image: Image, x: int, y: int, frame: int, total: int): pass
static func _draw_elder_legs(image: Image, x: int, y: int, color: Color, anim: String, frame: int, total: int): pass
static func _draw_generic_citizen(image: Image, x: int, y: int, anim: String, dir: String, frame: int, total: int): pass
