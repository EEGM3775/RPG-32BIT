extends Node
class_name WorldObjectFactory
# Factory para criar objetos do mundo com gráficos 16-bit autênticos

# Preload dos sistemas de sprites existentes
const TreeSprites = preload("res://graphics/sprites/nature/TreeSprites.gd")
const RockSprites = preload("res://graphics/sprites/objects/RockSprites.gd")
const BuildingSprites = preload("res://graphics/sprites/buildings/BuildingSprites.gd")
const ItemSprites = preload("res://graphics/sprites/items/ItemSprites.gd")

enum ObjectType {
	TREE_OAK,
	TREE_PINE,
	TREE_BIRCH,
	TREE_WILLOW,
	ROCK,
	HOUSE,
	CHEST,
	CRYSTAL,
	SHRINE
}

# Configurações dos objetos
const OBJECT_CONFIGS = {
	ObjectType.TREE_OAK: {
		"name": "Carvalho",
		"color": Color.FOREST_GREEN,
		"scale": Vector2(1.8, 2.2),
		"collision": Vector2(40, 60),
		"destructible": false,
		"sprite_type": "tree_oak"
	},
	ObjectType.TREE_PINE: {
		"name": "Pinheiro",
		"color": Color.DARK_GREEN,
		"scale": Vector2(1.6, 2.4),
		"collision": Vector2(35, 65),
		"destructible": false,
		"sprite_type": "tree_pine"
	},
	ObjectType.TREE_BIRCH: {
		"name": "Bétula",
		"color": Color.LIME_GREEN,
		"scale": Vector2(1.4, 2.0),
		"collision": Vector2(30, 55),
		"destructible": false,
		"sprite_type": "tree_birch"
	},
	ObjectType.TREE_WILLOW: {
		"name": "Salgueiro",
		"color": Color.GREEN_YELLOW,
		"scale": Vector2(2.0, 2.2),
		"collision": Vector2(45, 60),
		"destructible": false,
		"sprite_type": "tree_willow"
	},
	ObjectType.ROCK: {
		"name": "Pedra",
		"color": Color.GRAY,
		"scale": Vector2(0.4, 0.3),
		"collision": Vector2(30, 20),
		"destructible": true,
		"sprite_type": "rock"
	},
	ObjectType.HOUSE: {
		"name": "Casa",
		"color": Color.SADDLE_BROWN,
		"scale": Vector2(1.0, 1.2),
		"collision": Vector2(80, 100),
		"destructible": false,
		"sprite_type": "house"
	},
	ObjectType.CHEST: {
		"name": "Baú",
		"color": Color.GOLDENROD,
		"scale": Vector2(0.5, 0.4),
		"collision": Vector2(32, 24),
		"destructible": false,
		"sprite_type": "chest"
	},
	ObjectType.CRYSTAL: {
		"name": "Cristal",
		"color": Color.CYAN,
		"scale": Vector2(0.7, 0.9),
		"collision": Vector2(35, 45),
		"destructible": true,
		"sprite_type": "gem"
	},
	ObjectType.SHRINE: {
		"name": "Santuário",
		"color": Color.PURPLE,
		"scale": Vector2(0.8, 1.0),
		"collision": Vector2(50, 60),
		"destructible": false
	}
}

static func create_object(type: ObjectType, pos: Vector2) -> WorldObject:
	var config = OBJECT_CONFIGS[type]
	var obj: WorldObject
	
	if config.destructible:
		obj = preload("res://objects/obstacles/Obstacle.gd").new()
		(obj as Obstacle).can_be_destroyed = true
		(obj as Obstacle).destruction_health = 50
	else:
		obj = preload("res://objects/WorldObject.gd").new()
	
	# Configurar propriedades básicas
	obj.object_name = config.name
	obj.object_id = "%s_%d" % [config.name.to_lower(), randi()]
	obj.position = pos
	
	# Setup visual com sprites 16-bit
	var sprite = Sprite2D.new()
	sprite.texture = get_retro_sprite_texture(config.sprite_type)
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST  # Manter pixels nítidos
	sprite.scale = config.scale
	obj.add_child(sprite)
	
	# Setup colisão
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = config.collision
	collision.shape = shape
	obj.add_child(collision)
	
	# Adicionar ao grupo apropriado
	obj.add_to_group("obstacles")
	
	return obj

static func create_tree(pos: Vector2, tree_type: String = "oak") -> WorldObject:
	match tree_type:
		"oak":
			return create_object(ObjectType.TREE_OAK, pos)
		"pine":
			return create_object(ObjectType.TREE_PINE, pos)
		"birch":
			return create_object(ObjectType.TREE_BIRCH, pos)
		"willow":
			return create_object(ObjectType.TREE_WILLOW, pos)
		_:
			return create_object(ObjectType.TREE_OAK, pos)

static func create_oak_tree(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.TREE_OAK, pos)

static func create_pine_tree(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.TREE_PINE, pos)

static func create_birch_tree(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.TREE_BIRCH, pos)

static func create_willow_tree(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.TREE_WILLOW, pos)

static func create_rock(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.ROCK, pos)

static func create_house(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.HOUSE, pos)

static func create_chest(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.CHEST, pos)

static func create_crystal(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.CRYSTAL, pos)

static func create_shrine(pos: Vector2) -> WorldObject:
	return create_object(ObjectType.SHRINE, pos)

# Função para criar múltiplos objetos com variedade
static func create_forest_area(center: Vector2, radius: float, tree_count: int) -> Array[WorldObject]:
	var trees: Array[WorldObject] = []
	var tree_types = ["oak", "pine", "birch", "willow"]
	
	for i in range(tree_count):
		var angle = (i * PI * 2) / tree_count + randf_range(-0.3, 0.3)  # Variação no ângulo
		var distance = randf_range(radius * 0.3, radius)
		var pos = center + Vector2(cos(angle), sin(angle)) * distance
		
		# Escolher tipo de árvore aleatoriamente
		var tree_type = tree_types[randi() % tree_types.size()]
		trees.append(create_tree(pos, tree_type))
	
	return trees

static func create_mixed_vegetation(center: Vector2, radius: float, object_count: int) -> Array[WorldObject]:
	var objects: Array[WorldObject] = []
	var tree_types = ["oak", "pine", "birch", "willow"]
	
	for i in range(object_count):
		var random_pos = center + Vector2(
			randf_range(-radius, radius),
			randf_range(-radius, radius)
		)
		
		# 80% chance de árvore, 20% chance de rocha
		if randf() < 0.8:
			var tree_type = tree_types[randi() % tree_types.size()]
			objects.append(create_tree(random_pos, tree_type))
		else:
			objects.append(create_rock(random_pos))
	
	return objects

static func create_rocky_area(center: Vector2, radius: float, rock_count: int) -> Array[WorldObject]:
	var rocks: Array[WorldObject] = []
	
	for i in range(rock_count):
		var random_pos = center + Vector2(
			randf_range(-radius, radius),
			randf_range(-radius, radius)
		)
		
		rocks.append(create_rock(random_pos))
	
	return rocks

# Obter textura sprite 16-bit avançada
static func get_retro_sprite_texture(sprite_type: String) -> ImageTexture:
	# Criar sprites avançados usando os sistemas especializados
	match sprite_type:
		"tree_oak":
			return TreeSprites.create_tree_sprite("oak")
		"tree_pine":
			return TreeSprites.create_tree_sprite("pine")
		"tree_birch":
			return TreeSprites.create_tree_sprite("birch")
		"tree_willow":
			return TreeSprites.create_tree_sprite("willow")
		"rock": 
			return RockSprites.create_rock_sprite("boulder")
		"gem":
			return create_detailed_gem_texture()
		"house":
			return create_detailed_house_texture("cottage")
		"chest":
			return create_detailed_chest_texture()
		_:
			# Sprite padrão se não encontrado
			return RockSprites.create_rock_sprite("boulder")

static func create_detailed_tree_texture(_tree_type: String = "oak") -> ImageTexture:
	var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Paleta de árvore
	var tree_green = [Color("#228B22"), Color("#006400"), Color("#32CD32"), Color("#90EE90")]
	var tree_brown = [Color("#8B4513"), Color("#654321"), Color("#A0522D"), Color("#D2691E")]
	
	# Copa da árvore - formato natural irregular
	var crown_pattern = [
		[0,0,0,1,1,1,1,0,0,0],
		[0,0,1,2,2,2,2,1,0,0],
		[0,1,2,3,3,3,3,2,1,0],
		[1,2,3,3,2,2,3,3,2,1],
		[1,2,3,2,1,1,2,3,2,1],
		[0,1,2,2,2,2,2,2,1,0],
		[0,0,1,1,1,1,1,1,0,0]
	]
	
	for y in range(crown_pattern.size()):
		for x in range(crown_pattern[y].size()):
			var shade = crown_pattern[y][x]
			if shade > 0:
				var color = tree_green[shade - 1]
				image.set_pixel(x + 11, y + 5, color)
	
	# Tronco com textura detalhada
	for y in range(28, 45):
		for x in range(14, 18):
			var shade = (y + x) % 4
			image.set_pixel(x, y, tree_brown[min(shade, 3)])
	
	# Raízes visíveis
	for y in range(43, 48):
		for x in range(12, 20):
			if (x + y) % 3 == 0:
				image.set_pixel(x, y, tree_brown[2])
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

static func create_detailed_rock_texture(_rock_type: String = "boulder") -> ImageTexture:
	var image = Image.create(24, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	var stone_colors = [Color("#708090"), Color("#2F4F4F"), Color("#696969"), Color("#C0C0C0")]
	
	# Rocha grande irregular com sombreamento
	var rock_shape = [
		[0,0,1,1,1,1,1,0,0],
		[0,1,2,2,3,3,2,1,0],
		[1,2,3,3,3,3,3,2,1],
		[1,2,3,2,3,2,3,2,1],
		[1,2,2,3,3,3,2,2,1],
		[0,1,2,2,2,2,2,1,0],
		[0,0,1,1,1,1,1,0,0]
	]
	
	for y in range(rock_shape.size()):
		for x in range(rock_shape[y].size()):
			var shade = rock_shape[y][x]
			if shade > 0:
				image.set_pixel(x + 7, y + 4, stone_colors[shade - 1])
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

static func create_detailed_gem_texture() -> ImageTexture:
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Gema em formato de cristal com múltiplas facetas
	var gem_pattern = [
		[0,0,0,1,1,1,1,0,0,0],
		[0,0,1,2,3,3,2,1,0,0],
		[0,1,2,3,4,4,3,2,1,0],
		[1,2,3,4,4,4,4,3,2,1],
		[1,2,3,4,3,3,4,3,2,1],
		[0,1,2,3,3,3,3,2,1,0],
		[0,0,1,2,2,2,2,1,0,0],
		[0,0,0,1,1,1,1,0,0,0]
	]
	
	var gem_colors = [
		Color.TRANSPARENT,
		Color("#008B8B"),
		Color("#00CED1"),
		Color("#40E0D0"),
		Color("#AFEEEE"),
		Color("#F0FFFF")
	]
	
	for y in range(gem_pattern.size()):
		for x in range(gem_pattern[y].size()):
			var shade = gem_pattern[y][x]
			if shade > 0:
				image.set_pixel(x + 3, y + 4, gem_colors[min(shade, 4)])
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

static func create_detailed_house_texture(_house_type: String = "cottage") -> ImageTexture:
	var image = Image.create(48, 64, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Paletas para casa
	var wood_colors = [Color("#8B4513"), Color("#654321"), Color("#A0522D"), Color("#D2691E")]
	var roof_colors = [Color("#8B0000"), Color("#DC143C"), Color("#B22222"), Color("#CD5C5C")]
	
	# Telhado triangular detalhado
	for y in range(5, 20):
		var width = (y - 5) * 2 + 4
		var half_width = int(width * 0.5)
		for x in range(24 - half_width, 24 + half_width):
			# Padrão de telhas
			if (x + y) % 3 == 0:
				image.set_pixel(x, y, roof_colors[0])
			else:
				image.set_pixel(x, y, roof_colors[1])
	
	# Paredes de madeira com textura
	for y in range(18, 50):
		for x in range(8, 40):
			if y % 4 == 0:  # Linhas de madeira
				image.set_pixel(x, y, wood_colors[2])
			else:
				var shade = int(x * 0.125) % 3
				image.set_pixel(x, y, wood_colors[shade])
	
	# Porta ornamentada
	for y in range(35, 50):
		for x in range(20, 28):
			if x == 20 or x == 27 or y == 35:  # Moldura
				image.set_pixel(x, y, wood_colors[0])
			else:
				image.set_pixel(x, y, Color("#654321"))
	
	# Maçaneta dourada
	image.set_pixel(26, 42, Color("#FFD700"))
	
	# Janelas com moldura
	for window_x in [12, 32]:
		for y in range(25, 32):
			for x in range(window_x, window_x + 6):
				if x == window_x or x == window_x + 5 or y == 25 or y == 31:
					image.set_pixel(x, y, wood_colors[0])  # Moldura
				else:
					# Reflexo no vidro
					if (x + y) % 2 == 0:
						image.set_pixel(x, y, Color("#87CEEB"))
					else:
						image.set_pixel(x, y, Color("#B0E0E6"))
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

static func create_detailed_chest_texture() -> ImageTexture:
	var image = Image.create(24, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Corpo do baú em madeira
	for y in range(4, 16):
		for x in range(2, 22):
			if y % 2 == 0:  # Tábuas horizontais
				image.set_pixel(x, y, Color("#8B4513"))
			else:
				image.set_pixel(x, y, Color("#A0522D"))
	
	# Tampa do baú
	for y in range(0, 6):
		for x in range(2, 22):
			if y < 3:
				image.set_pixel(x, y, Color("#654321"))
			else:
				image.set_pixel(x, y, Color("#8B4513"))
	
	# Ferragens metálicas
	for x in range(4, 20):
		if x % 4 == 0:
			image.set_pixel(x, 6, Color("#C0C0C0"))  # Dobradiças
			image.set_pixel(x, 12, Color("#C0C0C0"))  # Reforços
	
	# Fechadura ornamentada
	for y in range(8, 12):
		for x in range(10, 14):
			image.set_pixel(x, y, Color("#DAA520"))
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture
