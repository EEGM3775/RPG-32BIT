# ===== BACKGROUND DE PISO RETRO SIMPLES PARA VISTA DE CIMA =====
# Background parallax com visual de cruzamento simples para câmera top-down
# Apenas: grama, concreto e um cruzamento de ruas

extends ParallaxBackground
class_name RetroCityBackground

# Camadas do parallax simplificadas
var ground_layer: ParallaxLayer           # Piso base (grama)
var concrete_layer: ParallaxLayer         # Áreas de concreto
var street_layer: ParallaxLayer           # Cruzamento de ruas

# Configurações básicas
@export var scroll_speed: float = 50.0
@export var time_of_day: float = 0.0  # 0.0 = manhã, 1.0 = noite

# Cores simples
var grass_color = Color(0.2, 0.6, 0.2)      # Verde da grama
var concrete_color = Color(0.6, 0.6, 0.6)   # Cinza do concreto
var asphalt_color = Color(0.3, 0.3, 0.35)   # Cinza escuro do asfalto
var line_color = Color(1.0, 0.9, 0.0)       # Amarelo das linhas

func _ready():
	name = "RetroCityBackground"
	
	# Configurar cor de fundo (grama)
	var background_color = ColorRect.new()
	background_color.name = "BackgroundColor"
	background_color.size = Vector2(1600, 1200)
	background_color.position = Vector2(-400, -300)
	background_color.color = grass_color
	background_color.z_index = -100
	add_child(background_color)
	
	create_simple_layers()
	generate_simple_ground()

func create_simple_layers():
	# Camada base (grama)
	ground_layer = ParallaxLayer.new()
	ground_layer.name = "GroundLayer"
	ground_layer.motion_scale = Vector2(0.3, 0.3)
	add_child(ground_layer)
	
	# Camada de concreto
	concrete_layer = ParallaxLayer.new()
	concrete_layer.name = "ConcreteLayer"
	concrete_layer.motion_scale = Vector2(0.7, 0.7)
	add_child(concrete_layer)
	
	# Camada das ruas
	street_layer = ParallaxLayer.new()
	street_layer.name = "StreetLayer"
	street_layer.motion_scale = Vector2(1.0, 1.0)
	add_child(street_layer)

func generate_simple_ground():
	create_grass_base()
	create_concrete_areas()
	create_street_intersection()

func create_grass_base():
	var grass_sprite = Sprite2D.new()
	grass_sprite.name = "GrassBase"
	grass_sprite.texture = create_grass_texture()
	grass_sprite.position = Vector2(0, 0)
	ground_layer.add_child(grass_sprite)

func create_grass_texture() -> ImageTexture:
	var image = Image.create(800, 600, false, Image.FORMAT_RGBA8)
	
	# Preencher com grama simples
	for x in range(800):
		for y in range(600):
			var color = grass_color
			
			# Adicionar variação sutil na grama
			var variation = sin(x * 0.1) * cos(y * 0.1) * 0.05
			color = color.lightened(variation)
			
			# Pequenas manchas de grama mais escura
			if randf() < 0.02:
				color = grass_color.darkened(0.3)
			
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func create_concrete_areas():
	# Área de concreto 1 (canto superior esquerdo)
	var concrete1 = Sprite2D.new()
	concrete1.name = "ConcreteArea1"
	concrete1.texture = create_concrete_texture(200, 150)
	concrete1.position = Vector2(-300, -200)
	concrete_layer.add_child(concrete1)
	
	# Área de concreto 2 (canto inferior direito)
	var concrete2 = Sprite2D.new()
	concrete2.name = "ConcreteArea2"
	concrete2.texture = create_concrete_texture(180, 120)
	concrete2.position = Vector2(250, 180)
	concrete_layer.add_child(concrete2)
	
	# Área de concreto 3 (lateral esquerda)
	var concrete3 = Sprite2D.new()
	concrete3.name = "ConcreteArea3"
	concrete3.texture = create_concrete_texture(120, 100)
	concrete3.position = Vector2(-250, 100)
	concrete_layer.add_child(concrete3)

func create_concrete_texture(width: int, height: int) -> ImageTexture:
	var image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	
	for x in range(width):
		for y in range(height):
			var color = concrete_color
			
			# Padrão de blocos de concreto
			var block_x = x / 20
			var block_y = y / 20
			if (x % 20 == 0) or (y % 20 == 0):
				color = concrete_color.darkened(0.2)  # Linhas entre blocos
			
			# Variação sutil
			var noise = randf_range(-0.05, 0.05)
			color = color.lightened(noise)
			
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func create_street_intersection():
	# Rua horizontal
	var horizontal_street = Sprite2D.new()
	horizontal_street.name = "HorizontalStreet"
	horizontal_street.texture = create_street_texture(600, 80, true)
	horizontal_street.position = Vector2(-200, 0)
	street_layer.add_child(horizontal_street)
	
	# Rua vertical
	var vertical_street = Sprite2D.new()
	vertical_street.name = "VerticalStreet"
	vertical_street.texture = create_street_texture(80, 400, false)
	vertical_street.position = Vector2(0, -150)
	street_layer.add_child(vertical_street)
	
	# Linha central horizontal
	var center_line_h = Sprite2D.new()
	center_line_h.name = "CenterLineHorizontal"
	center_line_h.texture = create_center_line_texture(600, 4, true)
	center_line_h.position = Vector2(-200, 0)
	street_layer.add_child(center_line_h)
	
	# Linha central vertical
	var center_line_v = Sprite2D.new()
	center_line_v.name = "CenterLineVertical"
	center_line_v.texture = create_center_line_texture(4, 400, false)
	center_line_v.position = Vector2(0, -150)
	street_layer.add_child(center_line_v)

func create_street_texture(width: int, height: int, is_horizontal: bool) -> ImageTexture:
	var image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	
	for x in range(width):
		for y in range(height):
			var color = asphalt_color
			
			# Variação sutil no asfalto
			var noise = randf_range(-0.02, 0.02)
			color = color.lightened(noise)
			
			# Bordas mais claras
			if is_horizontal:
				if y < 2 or y >= height - 2:
					color = color.lightened(0.1)
			else:
				if x < 2 or x >= width - 2:
					color = color.lightened(0.1)
			
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func create_center_line_texture(width: int, height: int, is_horizontal: bool) -> ImageTexture:
	var image = Image.create(width, height, false, Image.FORMAT_RGBA8)
	
	for x in range(width):
		for y in range(height):
			var color = Color.TRANSPARENT
			
			# Linha pontilhada amarela
			if is_horizontal:
				var segment = x / 30  # Segmentos de 30 pixels
				if segment % 2 == 0:  # Apenas segmentos pares
					color = line_color
			else:
				var segment = y / 30  # Segmentos de 30 pixels
				if segment % 2 == 0:  # Apenas segmentos pares
					color = line_color
			
			image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func set_time_of_day(new_time: float):
	time_of_day = clamp(new_time, 0.0, 1.0)
	
	# Atualizar cor de fundo baseada no horário
	var background_color = get_node_or_null("BackgroundColor")
	if background_color:
		var night_factor = time_of_day * 0.4  # Escurecer à noite
		var new_color = grass_color.darkened(night_factor)
		background_color.color = new_color

func clear_all_content():
	# Limpar todas as camadas
	for child in get_children():
		if is_instance_valid(child) and child.name != "BackgroundColor":
			child.queue_free()

func setup_for_demo(_demo_scene: Node2D):
	# Configuração simples para demo
	time_of_day = 0.3  # Meio da tarde
	
	if is_inside_tree():
		set_time_of_day(time_of_day)

func _process(delta):
	# Auto-scroll opcional
	if scroll_speed > 0:
		scroll_offset.x += scroll_speed * delta

func _exit_tree():
	clear_all_content()
