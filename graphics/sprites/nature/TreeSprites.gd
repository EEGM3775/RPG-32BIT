# Um script utilitário para gerar programaticamente sprites de árvores no estilo 16/32-bit.
# Este script funciona como uma biblioteca estática e não precisa de ser anexado a um nó.
# Use class_name para o tornar globalmente acessível.

extends Node
class_name TreeSpriteGenerator

# --- Constantes de Estilo Gráfico ---
# Paletas de cores e dimensões baseadas no guia de estilo.
const PALETTE_TRUNK = [Color("#3E2723"), Color("#5D4037"), Color("#795548"), Color("#8D6E63")]
const PALETTE_FOLIAGE_GREEN = [Color("#2D5016"), Color("#3F6B2B"), Color("#5A8F3A"), Color("#7BB05C")]
const PALETTE_FOLIAGE_DARK = [Color("#1A2F0E"), Color("#2D5016"), Color("#3F6B2B"), Color("#527A35")]
const PALETTE_FOLIAGE_BROWN = [Color("#5D4037"), Color("#8D6E63"), Color("#A1887F"), Color("#BCAAA4")]
const COLOR_OUTLINE = Color("#1A2F0E")

const SPRITE_WIDTH = 48
const SPRITE_HEIGHT = 64

## --- Funções Públicas da Fábrica de Sprites ---

# Função estática principal para criar sprite de árvore do tipo especificado
static func create_tree_sprite(tree_type: String = "oak") -> ImageTexture:
	match tree_type:
		"oak":
			return create_oak_sprite()
		"pine":
			return create_pine_sprite()
		"birch":
			return create_birch_sprite()
		"willow":
			return create_willow_sprite()
		_:
			return create_oak_sprite()  # Fallback

# Função estática principal para criar o sprite de uma árvore tipo "Carvalho".
# Retorna um ImageTexture que pode ser aplicado a um nó Sprite2D.
static func create_oak_sprite() -> ImageTexture:
	# Cria uma imagem em branco para desenhar.
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	# Desenha as componentes da árvore na ordem correta (de trás para a frente).
	_draw_oak_trunk(image)
	_draw_oak_foliage(image)
	_apply_dithering_oak(image)
	_draw_outline(image)
	
	print("🎨 Sprite de carvalho 48x64 renderizado processualmente.")

	# Converte o objeto Image final num ImageTexture para uso no motor.
	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de pinheiro
static func create_pine_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_pine_trunk(image)
	_draw_pine_foliage(image)
	_apply_dithering_pine(image)
	_draw_outline(image)
	
	print("🎨 Sprite de pinheiro 48x64 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de bétula
static func create_birch_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_birch_trunk(image)
	_draw_birch_foliage(image)
	_apply_dithering_birch(image)
	_draw_outline(image)
	
	print("🎨 Sprite de bétula 48x64 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Função para criar sprite de salgueiro
static func create_willow_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)

	_draw_willow_trunk(image)
	_draw_willow_foliage(image)
	_apply_dithering_willow(image)
	_draw_outline(image)
	
	print("🎨 Sprite de salgueiro 48x64 renderizado processualmente.")

	var texture = ImageTexture.create_from_image(image)
	return texture

# Mantém compatibilidade com o sistema antigo
func create_detailed_tree_sprite(tree_type: String = "oak") -> ImageTexture:
	return TreeSpriteGenerator.create_tree_sprite(tree_type)
## --- Funções de Desenho Privadas ---

# Desenha o tronco do carvalho com textura detalhada
static func _draw_oak_trunk(image: Image) -> void:
	var trunk_width = 8
	var trunk_height = 24
	var start_x = (SPRITE_WIDTH - trunk_width) / 2
	var start_y = SPRITE_HEIGHT - trunk_height

	for y in range(start_y, SPRITE_HEIGHT):
		for x in range(start_x, start_x + trunk_width):
			# Padrão de casca realista para carvalho
			var color_index = (x + y * 2) % 3
			if x == start_x or x == start_x + trunk_width - 1:
				image.set_pixel(x, y, PALETTE_TRUNK[0])  # Outline
			else:
				image.set_pixel(x, y, PALETTE_TRUNK[color_index + 1])

# Desenha a copa (folhagem) do carvalho com forma orgânica
static func _draw_oak_foliage(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = (SPRITE_HEIGHT - 20) / 2
	var radius_x = 18
	var radius_y = 20

	for y in range(SPRITE_HEIGHT - 24):
		for x in range(SPRITE_WIDTH):
			var dx = x - center_x
			var dy = y - center_y
			var ellipse_value = (dx*dx) / float(radius_x*radius_x) + (dy*dy) / float(radius_y*radius_y)
			
			# Adiciona variação orgânica
			var noise = sin(x * 0.3) * cos(y * 0.2) * 0.2
			if ellipse_value + noise < 1.0:
				# Sombreamento baseado na posição
				if y < center_y - 8:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[3]) # Highlight
				elif y < center_y + 4:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[2]) # Tom médio
				else:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[1]) # Sombra

# Desenha o tronco do pinheiro (mais estreito e alto)
static func _draw_pine_trunk(image: Image) -> void:
	var trunk_width = 6
	var trunk_height = 28
	var start_x = (SPRITE_WIDTH - trunk_width) / 2
	var start_y = SPRITE_HEIGHT - trunk_height

	for y in range(start_y, SPRITE_HEIGHT):
		for x in range(start_x, start_x + trunk_width):
			var color_index = (x + y) % 2
			if x == start_x or x == start_x + trunk_width - 1:
				image.set_pixel(x, y, PALETTE_TRUNK[0])
			else:
				image.set_pixel(x, y, PALETTE_TRUNK[color_index + 1])

# Desenha a folhagem cônica do pinheiro
static func _draw_pine_foliage(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var base_y = SPRITE_HEIGHT - 28
	var _height = 35
	
	# Desenha camadas cónicas sobrepostas
	for layer in range(3):
		var layer_base = base_y - layer * 12
		var layer_height = 18 - layer * 2
		var layer_width = 20 - layer * 4
		
		for y in range(layer_base - layer_height, layer_base):
			var width_at_y = int(layer_width * (layer_base - y) / float(layer_height))
			for x in range(center_x - width_at_y/2, center_x + width_at_y/2):
				if x >= 0 and x < SPRITE_WIDTH and y >= 0:
					var shade_index = min(2, (y - (layer_base - layer_height)) / 6)
					image.set_pixel(x, y, PALETTE_FOLIAGE_DARK[shade_index])

# Desenha o tronco da bétula (mais claro)
static func _draw_birch_trunk(image: Image) -> void:
	var trunk_width = 7
	var trunk_height = 22
	var start_x = (SPRITE_WIDTH - trunk_width) / 2
	var start_y = SPRITE_HEIGHT - trunk_height

	for y in range(start_y, SPRITE_HEIGHT):
		for x in range(start_x, start_x + trunk_width):
			if x == start_x or x == start_x + trunk_width - 1:
				image.set_pixel(x, y, PALETTE_TRUNK[0])
			else:
				# Padrão de casca de bétula com listras
				if (y + x) % 4 == 0:
					image.set_pixel(x, y, PALETTE_TRUNK[3])  # Mais claro
				else:
					image.set_pixel(x, y, PALETTE_TRUNK[2])

# Desenha a folhagem delicada da bétula
static func _draw_birch_foliage(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = (SPRITE_HEIGHT - 18) / 2
	var radius_x = 14
	var radius_y = 16

	for y in range(SPRITE_HEIGHT - 22):
		for x in range(SPRITE_WIDTH):
			var dx = x - center_x
			var dy = y - center_y
			var ellipse_value = (dx*dx) / float(radius_x*radius_x) + (dy*dy) / float(radius_y*radius_y)
			
			# Folhagem mais esparsa
			if ellipse_value < 1.0 and (x + y) % 3 != 0:
				if y < center_y - 4:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[3])
				elif y < center_y + 2:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[2])
				else:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[1])

# Desenha o tronco do salgueiro
static func _draw_willow_trunk(image: Image) -> void:
	var trunk_width = 9
	var trunk_height = 26
	var start_x = (SPRITE_WIDTH - trunk_width) / 2
	var start_y = SPRITE_HEIGHT - trunk_height

	for y in range(start_y, SPRITE_HEIGHT):
		for x in range(start_x, start_x + trunk_width):
			var color_index = (x * y) % 3
			if x == start_x or x == start_x + trunk_width - 1:
				image.set_pixel(x, y, PALETTE_TRUNK[0])
			else:
				image.set_pixel(x, y, PALETTE_TRUNK[color_index + 1])

# Desenha a folhagem pendente do salgueiro
static func _draw_willow_foliage(image: Image) -> void:
	var center_x = SPRITE_WIDTH / 2
	var center_y = (SPRITE_HEIGHT - 22) / 2
	
	# Copa principal
	for y in range(SPRITE_HEIGHT - 26):
		for x in range(SPRITE_WIDTH):
			var dx = x - center_x
			var dy = y - center_y
			var distance = sqrt(dx*dx + dy*dy)
			
			if distance < 16 + sin(x * 0.5) * 2:
				image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[2])
	
	# Galhos pendentes
	for i in range(5):
		var branch_x = center_x - 12 + i * 6
		var branch_length = 15 + (i % 3) * 3
		for j in range(branch_length):
			var y_pos = center_y + 10 + j
			if y_pos < SPRITE_HEIGHT - 26:
				image.set_pixel(branch_x + (j % 3) - 1, y_pos, PALETTE_FOLIAGE_GREEN[1])

# Aplica dithering específico para carvalho
static func _apply_dithering_oak(image: Image) -> void:
	var dither_pattern = [[true, false], [false, true]]
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_FOLIAGE_GREEN[2]:
				if dither_pattern[y % 2][x % 2]:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[1])

# Aplica dithering específico para pinheiro
static func _apply_dithering_pine(image: Image) -> void:
	var dither_pattern = [[true, false, true], [false, true, false], [true, false, true]]
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_FOLIAGE_DARK[1]:
				if dither_pattern[y % 3][x % 3]:
					image.set_pixel(x, y, PALETTE_FOLIAGE_DARK[0])

# Aplica dithering específico para bétula
static func _apply_dithering_birch(image: Image) -> void:
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_FOLIAGE_GREEN[2]:
				if (x + y) % 4 == 0:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[3])

# Aplica dithering específico para salgueiro
static func _apply_dithering_willow(image: Image) -> void:
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x, y) == PALETTE_FOLIAGE_GREEN[2]:
				if (x * 2 + y) % 5 == 0:
					image.set_pixel(x, y, PALETTE_FOLIAGE_GREEN[1])

# Desenha um outline escuro à volta de toda a forma da árvore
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
