# Um script utilitário para gerar programaticamente sprites de rochas no estilo 16/32-bit.
# Este script funciona como uma biblioteca estática e não precisa de ser anexado a um nó.
# Use class_name para o tornar globalmente acessível.

extends Node
class_name RockSpriteGenerator

# --- Constantes de Estilo Gráfico ---
# Paletas de cores e dimensões baseadas no guia de estilo.
const PALETTE_STONE = [Color("#2C3E50"), Color("#34495E"), Color("#5D6D7E"), Color("#85929E")]
const PALETTE_CRYSTAL = [Color("#1A237E"), Color("#3949AB"), Color("#5C6BC0"), Color("#9FA8DA")]
const PALETTE_GRANITE = [Color("#37474F"), Color("#455A64"), Color("#607D8B"), Color("#90A4AE")]
const COLOR_OUTLINE = Color("#212121")

const SPRITE_WIDTH = 24
const SPRITE_HEIGHT = 20

## --- Funções Públicas da Fábrica de Sprites ---

# Função estática principal para criar sprite de rocha do tipo especificado
static func create_rock_sprite(rock_type: String = "boulder") -> ImageTexture:
	match rock_type:
		"boulder":
			return create_boulder_sprite()
		"crystal":
			return create_crystal_sprite()
		"small":
			return create_small_rock_sprite()
		"granite":
			return create_granite_sprite()
		_:
			return create_boulder_sprite()  # Fallback

# Função estática principal para criar o sprite de uma rocha tipo "Boulder".
static func create_boulder_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_boulder_base(image)
	_add_boulder_cracks(image)
	_apply_boulder_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de rocha 24x20 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de cristal
static func create_crystal_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_crystal_base(image)
	_add_crystal_highlights(image)
	_apply_crystal_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de cristal 24x20 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de pedra pequena
static func create_small_rock_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_small_rock_base(image)
	_apply_small_rock_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de pedra pequena 24x20 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de granito
static func create_granite_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_granite_base(image)
	_add_granite_texture(image)
	_apply_granite_dithering(image)
	_draw_outline(image)
	
	print("🎨 Sprite de granito 24x20 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Mantém compatibilidade com o sistema antigo
func create_detailed_rock_sprite(rock_type: String = "boulder") -> ImageTexture:
	return RockSpriteGenerator.create_rock_sprite(rock_type)
## --- Funções de Desenho Privadas ---

# Desenha a base da rocha boulder com forma irregular
static func _draw_boulder_base(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = SPRITE_HEIGHT / 2
	
	for y in range(SPRITE_HEIGHT):
		for x in range(SPRITE_WIDTH):
			var dx = x - center_x
			var dy = y - center_y
			var distance = sqrt(dx*dx + dy*dy)
			
			# Forma irregular de boulder
			var noise = sin(x * 0.8) * cos(y * 0.6) * 2
			if distance + noise < 8:
				# Sombreamento baseado na posição
				if y < center_y - 2:
					image.set_pixel(x, y, PALETTE_STONE[3])  # Highlight
				elif y < center_y + 2:
					image.set_pixel(x, y, PALETTE_STONE[2])  # Tom médio
				else:
					image.set_pixel(x, y, PALETTE_STONE[1])  # Sombra

# Adiciona rachaduras ao boulder
static func _add_boulder_cracks(image: Image) -> void:
	# Rachadura diagonal
	var crack_points = [
		Vector2i(9, 8), Vector2i(10, 9), Vector2i(11, 10),
		Vector2i(14, 7), Vector2i(14, 8), Vector2i(14, 9)
	]
	
	for point in crack_points:
		if point.x >= 0 and point.x < SPRITE_WIDTH and point.y >= 0 and point.y < SPRITE_HEIGHT:
			image.set_pixel(point.x, point.y, PALETTE_STONE[0])

# Desenha a base do cristal com forma angular
static func _draw_crystal_base(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = SPRITE_HEIGHT / 2
	
	# Forma cristalina angular
	var _crystal_points = [
		[center_x, center_y - 6],     # Topo
		[center_x - 5, center_y - 2], # Esquerda superior
		[center_x + 5, center_y - 2], # Direita superior
		[center_x - 6, center_y + 3], # Esquerda inferior
		[center_x + 6, center_y + 3], # Direita inferior
		[center_x, center_y + 6]      # Base
	]
	
	# Desenha faces do cristal
	for y in range(center_y - 6, center_y + 7):
		for x in range(center_x - 6, center_x + 7):
			if _point_in_crystal(x, y, center_x, center_y):
				var face = _get_crystal_face(x, y, center_x, center_y)
				image.set_pixel(x, y, PALETTE_CRYSTAL[face])

# Verifica se um ponto está dentro da forma do cristal
static func _point_in_crystal(x: int, y: int, center_x: int, center_y: int) -> bool:
	var dx = abs(x - center_x)
	var dy = abs(y - center_y)
	return (dx + dy * 0.8) < 7

# Determina qual face do cristal um ponto pertence
static func _get_crystal_face(x: int, y: int, center_x: int, center_y: int) -> int:
	if y < center_y - 2:
		return 3  # Face superior (mais clara)
	elif x < center_x:
		return 1  # Face esquerda (sombra)
	else:
		return 2  # Face direita (tom médio)

# Adiciona highlights ao cristal
static func _add_crystal_highlights(image: Image) -> void:
	var highlights = [
		Vector2i(12, 8), Vector2i(13, 9), Vector2i(11, 7)
	]
	
	for highlight in highlights:
		if highlight.x >= 0 and highlight.x < SPRITE_WIDTH and highlight.y >= 0 and highlight.y < SPRITE_HEIGHT:
			image.set_pixel(highlight.x, highlight.y, Color.WHITE)

# Desenha a base da pedra pequena
static func _draw_small_rock_base(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = SPRITE_HEIGHT / 2
	var radius = 3
	
	for y in range(center_y - radius, center_y + radius + 1):
		for x in range(center_x - radius, center_x + radius + 1):
			var dx = x - center_x
			var dy = y - center_y
			var distance = sqrt(dx*dx + dy*dy)
			
			if distance <= radius:
				if y < center_y:
					image.set_pixel(x, y, PALETTE_STONE[3])  # Highlight
				elif y == center_y:
					image.set_pixel(x, y, PALETTE_STONE[2])  # Tom médio
				else:
					image.set_pixel(x, y, PALETTE_STONE[1])  # Sombra

# Desenha a base do granito
static func _draw_granite_base(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = SPRITE_HEIGHT / 2
	
	for y in range(center_y - 5, center_y + 6):
		for x in range(center_x - 6, center_x + 7):
			var dx = abs(x - center_x)
			var dy = abs(y - center_y)
			
			if (dx + dy) < 8:
				# Padrão de granito baseado em posição
				var pattern = (x * 3 + y * 2) % 4
				image.set_pixel(x, y, PALETTE_GRANITE[pattern])

# Adiciona textura pontilhada ao granito
static func _add_granite_texture(image: Image) -> void:
	var texture_points = [
		Vector2i(9, 8), Vector2i(11, 9), Vector2i(13, 8),
		Vector2i(10, 10), Vector2i(12, 11), Vector2i(15, 10)
	]
	
	for point in texture_points:
		if point.x >= 0 and point.x < SPRITE_WIDTH and point.y >= 0 and point.y < SPRITE_HEIGHT:
			image.set_pixel(point.x, point.y, PALETTE_GRANITE[0])

# Aplica dithering específico para boulder
static func _apply_boulder_dithering(image: Image) -> void:
	var dither_pattern = [[true, false], [false, true]]
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_STONE[2]:
				if dither_pattern[y % 2][x % 2]:
					image.set_pixel(x, y, PALETTE_STONE[1])

# Aplica dithering específico para cristal
static func _apply_crystal_dithering(image: Image) -> void:
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_CRYSTAL[2]:
				if (x + y) % 3 == 0:
					image.set_pixel(x, y, PALETTE_CRYSTAL[1])

# Aplica dithering específico para pedra pequena
static func _apply_small_rock_dithering(image: Image) -> void:
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_STONE[2]:
				if (x * 2 + y) % 4 == 0:
					image.set_pixel(x, y, PALETTE_STONE[3])

# Aplica dithering específico para granito
static func _apply_granite_dithering(image: Image) -> void:
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_GRANITE[2]:
				if (x + y * 2) % 5 == 0:
					image.set_pixel(x, y, PALETTE_GRANITE[1])

# Desenha um outline escuro à volta de toda a forma da rocha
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
