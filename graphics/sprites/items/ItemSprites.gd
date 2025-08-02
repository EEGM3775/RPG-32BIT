# Um script utilitário para gerar programaticamente sprites de itens no estilo 16/32-bit.
# Este script funciona como uma biblioteca estática e não precisa de ser anexado a um nó.
# Use class_name para o tornar globalmente acessível.

extends Node
class_name ItemSpriteGenerator

# --- Constantes de Estilo Gráfico ---
# Paletas de cores e dimensões baseadas no guia de estilo.
const PALETTE_METALS_GOLD = [Color("#FFB300"), Color("#FFC107"), Color("#FFD54F"), Color("#FFE082")]
const PALETTE_METALS_SILVER = [Color("#78909C"), Color("#90A4AE"), Color("#B0BEC5"), Color("#CFD8DC")]
const PALETTE_METALS_IRON = [Color("#455A64"), Color("#607D8B"), Color("#90A4AE"), Color("#B0BEC5")]
const PALETTE_GEMS_RUBY = [Color("#C62828"), Color("#D32F2F"), Color("#E53935"), Color("#EF5350")]
const PALETTE_GEMS_EMERALD = [Color("#2E7D32"), Color("#388E3C"), Color("#43A047"), Color("#66BB6A")]
const PALETTE_LIQUIDS_HEALTH = [Color("#B71C1C"), Color("#D32F2F"), Color("#E53935"), Color("#EF5350")]
const PALETTE_WOOD = [Color("#4E342E"), Color("#5D4037"), Color("#6D4C41"), Color("#795548")]
const PALETTE_SCROLL = [Color("#A1887F"), Color("#BCAAA4"), Color("#D7CCC8"), Color("#EFEBE9")]
const COLOR_OUTLINE = Color("#212121")

const SPRITE_WIDTH = 16
const SPRITE_HEIGHT = 16

## --- Funções Públicas da Fábrica de Sprites ---

# Função estática principal para criar sprite de item do tipo especificado
static func create_item_sprite(item_type: String = "sword") -> ImageTexture:
	match item_type:
		"sword":
			return create_sword_sprite()
		"potion_health":
			return create_health_potion_sprite()
		"key_gold":
			return create_gold_key_sprite()
		"gem_ruby":
			return create_ruby_gem_sprite()
		"scroll":
			return create_scroll_sprite()
		_:
			return create_sword_sprite()  # Fallback

# Função estática principal para criar o sprite de uma espada.
static func create_sword_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_sword_blade(image)
	_draw_sword_guard(image)
	_draw_sword_handle(image)
	_apply_sword_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de espada 16x16 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de poção de vida
static func create_health_potion_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_potion_bottle(image)
	_draw_potion_liquid(image)
	_draw_potion_cork(image)
	_apply_potion_highlights(image)
	_draw_outline(image)
	
	print("🎨 Sprite de poção de vida 16x16 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de chave dourada
static func create_gold_key_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_key_head(image)
	_draw_key_shaft(image)
	_draw_key_teeth(image)
	_apply_key_highlights(image)
	_draw_outline(image)
	
	print("🎨 Sprite de chave dourada 16x16 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de gema rubi
static func create_ruby_gem_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_gem_base(image)
	_apply_gem_highlights(image)
	_apply_gem_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de gema rubi 16x16 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de pergaminho
static func create_scroll_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_scroll_paper(image)
	_draw_scroll_seal(image)
	_draw_scroll_ribbon(image)
	_apply_scroll_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de pergaminho 16x16 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Mantém compatibilidade com o sistema antigo
func create_item_sprite_legacy(item_type: String) -> ImageTexture:
	return ItemSpriteGenerator.create_item_sprite(item_type)
## --- Funções de Desenho Privadas ---

# Desenha a lâmina da espada
static func _draw_sword_blade(image: Image) -> void:
	# Lâmina central
	for y in range(2, 12):
		image.set_pixel(7, y, PALETTE_METALS_IRON[2])
		image.set_pixel(8, y, PALETTE_METALS_IRON[1])
	
	# Ponta da espada
	image.set_pixel(7, 1, PALETTE_METALS_IRON[1])
	image.set_pixel(8, 1, PALETTE_METALS_IRON[1])

# Desenha a guarda da espada
static func _draw_sword_guard(image: Image) -> void:
	# Guarda horizontal
	for x in range(5, 11):
		image.set_pixel(x, 11, PALETTE_METALS_GOLD[1])
	for x in range(6, 10):
		image.set_pixel(x, 12, PALETTE_METALS_GOLD[2])

# Desenha o cabo da espada
static func _draw_sword_handle(image: Image) -> void:
	for y in range(13, 15):
		image.set_pixel(7, y, PALETTE_WOOD[1])
		image.set_pixel(8, y, PALETTE_WOOD[1])

# Desenha a garrafa da poção
static func _draw_potion_bottle(image: Image) -> void:
	# Contorno da garrafa
	for y in range(3, 13):
		for x in range(5, 11):
			if x == 5 or x == 10 or y == 3 or y == 12:
				continue  # Será preenchido pelo outline
			image.set_pixel(x, y, PALETTE_METALS_SILVER[2])

# Desenha o líquido da poção
static func _draw_potion_liquid(image: Image) -> void:
	for y in range(8, 12):
		for x in range(6, 10):
			image.set_pixel(x, y, PALETTE_LIQUIDS_HEALTH[0])

# Desenha a rolha da poção
static func _draw_potion_cork(image: Image) -> void:
	for y in range(2, 4):
		for x in range(6, 10):
			image.set_pixel(x, y, PALETTE_WOOD[1])

# Desenha a cabeça da chave
static func _draw_key_head(image: Image) -> void:
	# Círculo da cabeça
	var center_x = 8
	var center_y = 5
	var radius = 3
	
	for y in range(center_y - radius, center_y + radius + 1):
		for x in range(center_x - radius, center_x + radius + 1):
			var dx = x - center_x
			var dy = y - center_y
			if dx*dx + dy*dy <= radius*radius:
				image.set_pixel(x, y, PALETTE_METALS_GOLD[1])
	
	# Buraco no meio
	image.set_pixel(center_x, center_y, PALETTE_METALS_GOLD[2])

# Desenha a haste da chave
static func _draw_key_shaft(image: Image) -> void:
	for y in range(8, 14):
		image.set_pixel(7, y, PALETTE_METALS_GOLD[1])

# Desenha os dentes da chave
static func _draw_key_teeth(image: Image) -> void:
	# Dentes da chave
	image.set_pixel(8, 9, PALETTE_METALS_GOLD[1])
	image.set_pixel(8, 11, PALETTE_METALS_GOLD[1])

# Desenha a base da gema
static func _draw_gem_base(image: Image) -> void:
	var center_x = 8
	var center_y = 8
	
	# Forma hexagonal da gema
	var _gem_points = [
		[center_x, center_y - 3],     # Topo
		[center_x - 2, center_y - 1], # Esquerda superior
		[center_x + 2, center_y - 1], # Direita superior
		[center_x - 2, center_y + 1], # Esquerda inferior
		[center_x + 2, center_y + 1], # Direita inferior
		[center_x, center_y + 3]      # Base
	]
	
	# Preenche a forma da gema
	for y in range(center_y - 3, center_y + 4):
		for x in range(center_x - 3, center_x + 4):
			if _point_in_gem(x, y, center_x, center_y):
				var face = _get_gem_face(x, y, center_x, center_y)
				image.set_pixel(x, y, PALETTE_GEMS_RUBY[face])

# Verifica se um ponto está dentro da gema
static func _point_in_gem(x: int, y: int, center_x: int, center_y: int) -> bool:
	var dx = abs(x - center_x)
	var dy = abs(y - center_y)
	return (dx + dy) < 4

# Determina a face da gema
static func _get_gem_face(x: int, y: int, center_x: int, center_y: int) -> int:
	if y < center_y - 1:
		return 3  # Face superior
	elif x < center_x:
		return 1  # Face esquerda
	else:
		return 2  # Face direita

# Desenha o papel do pergaminho
static func _draw_scroll_paper(image: Image) -> void:
	for y in range(2, 14):
		for x in range(3, 13):
			image.set_pixel(x, y, PALETTE_SCROLL[1])

# Desenha o selo do pergaminho
static func _draw_scroll_seal(image: Image) -> void:
	for y in range(7, 11):
		for x in range(6, 10):
			image.set_pixel(x, y, PALETTE_LIQUIDS_HEALTH[0])

# Desenha a fita do pergaminho
static func _draw_scroll_ribbon(image: Image) -> void:
	for x in range(2, 14):
		image.set_pixel(x, 6, PALETTE_WOOD[1])
		image.set_pixel(x, 8, PALETTE_WOOD[1])

# Aplica highlights específicos para diferentes itens
static func _apply_sword_dithering(image: Image) -> void:
	# Brilho na lâmina
	image.set_pixel(7, 4, PALETTE_METALS_IRON[3])
	image.set_pixel(7, 8, PALETTE_METALS_IRON[3])

static func _apply_potion_highlights(image: Image) -> void:
	# Brilho na garrafa
	image.set_pixel(7, 5, PALETTE_METALS_SILVER[3])

static func _apply_key_highlights(image: Image) -> void:
	# Brilho na chave
	image.set_pixel(7, 4, PALETTE_METALS_GOLD[3])

static func _apply_gem_highlights(image: Image) -> void:
	# Brilho na gema
	image.set_pixel(7, 7, PALETTE_GEMS_RUBY[3])

static func _apply_gem_dithering(image: Image) -> void:
	# Dithering na gema
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_GEMS_RUBY[2]:
				if (x + y) % 3 == 0:
					image.set_pixel(x, y, PALETTE_GEMS_RUBY[1])

static func _apply_scroll_dithering(image: Image) -> void:
	# Textura no papel
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_SCROLL[1]:
				if (x * 2 + y) % 5 == 0:
					image.set_pixel(x, y, PALETTE_SCROLL[2])

# Desenha um outline escuro à volta de toda a forma do item
static func _draw_outline(image: Image) -> void:
	var outline_points: Array[Vector2i] = []

	for y in range(image.get_height()):
		for x in range(image.get_width()):
			# Se o pixel atual for transparente...
			if image.get_pixel(x, y).a == 0:
				# ...mas tiver um vizinho com cor, então este é um ponto de outline.
				if (x > 0 and image.get_pixel(x - 1, y).a > 0) or \
				   (x < image.get_width() - 1 and image.get_pixel(x + 1, y).a > 0) or \
				   (y > 0 and image.get_pixel(x, y - 1).a > 0) or \
				   (y < image.get_height() - 1 and image.get_pixel(x, y + 1).a > 0):
					outline_points.append(Vector2i(x, y))

	# Desenha todos os pontos do outline de uma vez para evitar interferências.
	for point in outline_points:
		image.set_pixelv(point, COLOR_OUTLINE)
