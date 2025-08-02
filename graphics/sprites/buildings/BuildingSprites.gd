# BuildingSpriteSystem - Fábrica de sprites de construções no estilo 16/32-bit
# Sistema especializado para gerar programaticamente sprites de edifícios, estruturas e construções
# Atualizado com foco em proporções adequadas para RPG 32-bit

extends Node
class_name BuildingSpriteSystem

# Paletas de cores para construções autênticas 16/32-bit otimizadas
const PALETTE_WOOD = [
	Color("#3E2723"),  # Marrom muito escuro
	Color("#5D4037"),  # Marrom escuro
	Color("#6D4C41"),  # Marrom médio
	Color("#8D6E63"),  # Marrom claro
	Color("#A1887F")   # Marrom highlight
]

const PALETTE_STONE_BUILDING = [
	Color("#37474F"),  # Cinza muito escuro
	Color("#455A64"),  # Cinza escuro
	Color("#546E7A"),  # Cinza médio
	Color("#607D8B"),  # Cinza claro
	Color("#78909C")   # Cinza highlight
]

const PALETTE_ROOF = [
	Color("#BF360C"),  # Vermelho escuro
	Color("#D84315"),  # Vermelho médio
	Color("#FF5722"),  # Vermelho claro
	Color("#FF7043"),  # Vermelho highlight
	Color("#FF8A65")   # Vermelho muito claro
]

const PALETTE_METAL = [
	Color("#263238"),  # Metal muito escuro
	Color("#37474F"),  # Metal escuro
	Color("#455A64"),  # Metal médio
	Color("#546E7A"),  # Metal claro
	Color("#607D8B")   # Metal highlight
]

const COLOR_OUTLINE = Color("#212121")
const SPRITE_WIDTH = 32
const SPRITE_HEIGHT = 48

## --- Funções Estáticas Principais ---

# Função principal para criar sprites de construções
static func create_building_sprite(building_type: String = "cottage") -> ImageTexture:
	match building_type:
		"cottage":
			return create_cottage_sprite()
		"house":
			return create_house_sprite()
		"tower":
			return create_tower_sprite()
		"windmill":
			return create_windmill_sprite()
		"barn":
			return create_barn_sprite()
		"blacksmith":
			return create_blacksmith_sprite()
		"inn":
			return create_inn_sprite()
		"church":
			return create_church_sprite()
		_:
			return create_cottage_sprite()  # Fallback

# Função para criar sprites de estruturas menores
static func create_structure_sprite(structure_type: String = "fence") -> ImageTexture:
	match structure_type:
		"fence":
			return create_fence_sprite()
		"well":
			return create_well_sprite()
		"bridge":
			return create_bridge_sprite()
		"gate":
			return create_gate_sprite()
		"pillar":
			return create_pillar_sprite()
		"statue":
			return create_statue_sprite()
		_:
			return create_fence_sprite()  # Fallback

## --- Sprites de Construções Principais ---

# Casa de campo simples
static func create_cottage_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura base da casa
	_draw_cottage_base(image)
	_draw_cottage_roof(image)
	_draw_cottage_door(image)
	_draw_cottage_windows(image)
	_apply_cottage_details(image)
	
	return ImageTexture.create_from_image(image)

# Casa maior de dois andares
static func create_house_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura base da casa
	_draw_house_base(image)
	_draw_house_roof(image)
	_draw_house_door(image)
	_draw_house_windows(image)
	_apply_house_details(image)
	
	return ImageTexture.create_from_image(image)

# Torre de pedra medieval
static func create_tower_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da torre
	_draw_tower_base(image)
	_draw_tower_top(image)
	_draw_tower_windows(image)
	_apply_tower_details(image)
	
	return ImageTexture.create_from_image(image)

# Moinho de vento
static func create_windmill_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura do moinho
	_draw_windmill_base(image)
	_draw_windmill_blades(image)
	_draw_windmill_door(image)
	_apply_windmill_details(image)
	
	return ImageTexture.create_from_image(image)

# Celeiro de fazenda
static func create_barn_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura do celeiro
	_draw_barn_base(image)
	_draw_barn_roof(image)
	_draw_barn_doors(image)
	_apply_barn_details(image)
	
	return ImageTexture.create_from_image(image)

# Ferraria
static func create_blacksmith_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da ferraria
	_draw_blacksmith_base(image)
	_draw_blacksmith_chimney(image)
	_draw_blacksmith_anvil(image)
	_apply_blacksmith_details(image)
	
	return ImageTexture.create_from_image(image)

# Taverna/Estalagem
static func create_inn_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da taverna
	_draw_inn_base(image)
	_draw_inn_sign(image)
	_draw_inn_windows(image)
	_apply_inn_details(image)
	
	return ImageTexture.create_from_image(image)

# Igreja pequena
static func create_church_sprite() -> ImageTexture:
	var image = Image.create(SPRITE_WIDTH, SPRITE_HEIGHT, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da igreja
	_draw_church_base(image)
	_draw_church_tower(image)
	_draw_church_cross(image)
	_apply_church_details(image)
	
	return ImageTexture.create_from_image(image)

## --- Sprites de Estruturas Menores ---

# Cerca de madeira
static func create_fence_sprite() -> ImageTexture:
	var image = Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da cerca
	_draw_fence_posts(image)
	_draw_fence_rails(image)
	
	return ImageTexture.create_from_image(image)

# Poço de água
static func create_well_sprite() -> ImageTexture:
	var image = Image.create(24, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura do poço
	_draw_well_base(image)
	_draw_well_roof(image)
	_draw_well_bucket(image)
	
	return ImageTexture.create_from_image(image)

# Ponte pequena
static func create_bridge_sprite() -> ImageTexture:
	var image = Image.create(32, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da ponte
	_draw_bridge_planks(image)
	_draw_bridge_supports(image)
	
	return ImageTexture.create_from_image(image)

# Portão
static func create_gate_sprite() -> ImageTexture:
	var image = Image.create(24, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura do portão
	_draw_gate_posts(image)
	_draw_gate_doors(image)
	
	return ImageTexture.create_from_image(image)

# Pilar decorativo
static func create_pillar_sprite() -> ImageTexture:
	var image = Image.create(16, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura do pilar
	_draw_pillar_base(image)
	_draw_pillar_shaft(image)
	_draw_pillar_capital(image)
	
	return ImageTexture.create_from_image(image)

# Estátua decorativa
static func create_statue_sprite() -> ImageTexture:
	var image = Image.create(16, 24, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	# Estrutura da estátua
	_draw_statue_base(image)
	_draw_statue_figure(image)
	
	return ImageTexture.create_from_image(image)

## --- Funções de Desenho Específicas ---

# Cottage (Casa de Campo)
static func _draw_cottage_base(image: Image) -> void:
	# Paredes principais
	for y in range(20, 40):
		for x in range(8, 24):
			image.set_pixel(x, y, PALETTE_WOOD[2])
	
	# Outline das paredes
	for y in range(19, 41):
		image.set_pixel(7, y, COLOR_OUTLINE)
		image.set_pixel(24, y, COLOR_OUTLINE)
	for x in range(7, 25):
		image.set_pixel(x, 19, COLOR_OUTLINE)
		image.set_pixel(x, 40, COLOR_OUTLINE)

static func _draw_cottage_roof(image: Image) -> void:
	# Telhado triangular
	for y in range(8, 20):
		var width = (y - 8) * 2 + 4
		var start_x = 16 - int(width * 0.5)
		for x in range(int(start_x), int(start_x + width)):
			if x >= 0 and x < SPRITE_WIDTH:
				image.set_pixel(x, y, PALETTE_ROOF[1])
	
	# Outline do telhado
	for y in range(8, 20):
		var width = (y - 8) * 2 + 4
		var start_x = 16 - int(width * 0.5)
		if start_x >= 0:
			image.set_pixel(int(start_x), y, COLOR_OUTLINE)
		if start_x + width < SPRITE_WIDTH:
			image.set_pixel(int(start_x + width), y, COLOR_OUTLINE)

static func _draw_cottage_door(image: Image) -> void:
	# Porta
	for y in range(32, 40):
		for x in range(14, 18):
			image.set_pixel(x, y, PALETTE_WOOD[0])
	
	# Maçaneta
	image.set_pixel(17, 36, PALETTE_METAL[3])

static func _draw_cottage_windows(image: Image) -> void:
	# Janela esquerda
	for y in range(24, 28):
		for x in range(10, 13):
			image.set_pixel(x, y, Color("#87CEEB"))  # Azul claro para vidro
	
	# Janela direita
	for y in range(24, 28):
		for x in range(19, 22):
			image.set_pixel(x, y, Color("#87CEEB"))

static func _apply_cottage_details(image: Image) -> void:
	# Detalhes decorativos nas janelas
	for x in range(9, 14):
		image.set_pixel(x, 23, PALETTE_WOOD[0])
		image.set_pixel(x, 28, PALETTE_WOOD[0])
	for x in range(18, 23):
		image.set_pixel(x, 23, PALETTE_WOOD[0])
		image.set_pixel(x, 28, PALETTE_WOOD[0])

# House (Casa Maior)
static func _draw_house_base(image: Image) -> void:
	# Paredes do primeiro andar
	for y in range(25, 42):
		for x in range(6, 26):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[2])
	
	# Paredes do segundo andar
	for y in range(15, 25):
		for x in range(8, 24):
			image.set_pixel(x, y, PALETTE_WOOD[2])

static func _draw_house_roof(image: Image) -> void:
	# Telhado do segundo andar
	for y in range(5, 15):
		var width = (y - 5) * 2 + 6
		var start_x = 16 - int(width * 0.5)
		for x in range(int(start_x), int(start_x + width)):
			if x >= 0 and x < SPRITE_WIDTH:
				image.set_pixel(x, y, PALETTE_ROOF[2])

static func _draw_house_door(image: Image) -> void:
	# Porta principal
	for y in range(35, 42):
		for x in range(13, 19):
			image.set_pixel(x, y, PALETTE_WOOD[0])

static func _draw_house_windows(image: Image) -> void:
	# Janelas do primeiro andar
	for y in range(28, 32):
		for x in range(9, 12):
			image.set_pixel(x, y, Color("#87CEEB"))
	for y in range(28, 32):
		for x in range(20, 23):
			image.set_pixel(x, y, Color("#87CEEB"))
	
	# Janelas do segundo andar
	for y in range(18, 22):
		for x in range(11, 14):
			image.set_pixel(x, y, Color("#87CEEB"))
	for y in range(18, 22):
		for x in range(18, 21):
			image.set_pixel(x, y, Color("#87CEEB"))

static func _apply_house_details(image: Image) -> void:
	# Chaminé
	for y in range(2, 8):
		for x in range(20, 23):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[0])

# Implementações básicas para as outras estruturas
static func _draw_tower_base(image: Image) -> void:
	for y in range(15, 45):
		for x in range(10, 22):
			var dist_from_center = abs(x - 16)
			if dist_from_center <= 6:
				image.set_pixel(x, y, PALETTE_STONE_BUILDING[1])

static func _draw_tower_top(image: Image) -> void:
	for y in range(8, 15):
		for x in range(12, 20):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[2])

static func _draw_tower_windows(image: Image) -> void:
	for y in range(20, 23):
		image.set_pixel(16, y, Color("#87CEEB"))

static func _apply_tower_details(_image: Image) -> void:
	pass

static func _draw_windmill_base(image: Image) -> void:
	for y in range(20, 42):
		for x in range(12, 20):
			image.set_pixel(x, y, PALETTE_WOOD[1])

static func _draw_windmill_blades(image: Image) -> void:
	var center_x = 16
	var center_y = 15
	for x in range(center_x - 8, center_x + 8):
		if x >= 0 and x < SPRITE_WIDTH:
			image.set_pixel(x, center_y, PALETTE_WOOD[0])
	for y in range(center_y - 8, center_y + 8):
		if y >= 0 and y < SPRITE_HEIGHT:
			image.set_pixel(center_x, y, PALETTE_WOOD[0])

static func _draw_windmill_door(image: Image) -> void:
	for y in range(35, 40):
		for x in range(14, 18):
			image.set_pixel(x, y, PALETTE_WOOD[0])

static func _apply_windmill_details(image: Image) -> void:
	image.set_pixel(16, 15, PALETTE_METAL[2])

# Implementações básicas das outras funções
static func _draw_barn_base(image: Image) -> void:
	for y in range(20, 42):
		for x in range(8, 24):
			image.set_pixel(x, y, PALETTE_WOOD[1])

static func _draw_barn_roof(image: Image) -> void:
	for y in range(10, 20):
		var width = 16
		var start_x = 8
		for x in range(start_x, start_x + width):
			image.set_pixel(x, y, PALETTE_ROOF[1])

static func _draw_barn_doors(image: Image) -> void:
	for y in range(30, 42):
		for x in range(12, 20):
			image.set_pixel(x, y, PALETTE_WOOD[0])

static func _apply_barn_details(_image: Image) -> void:
	pass

static func _draw_blacksmith_base(image: Image) -> void:
	for y in range(25, 42):
		for x in range(8, 24):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[1])

static func _draw_blacksmith_chimney(image: Image) -> void:
	for y in range(5, 20):
		for x in range(20, 23):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[0])

static func _draw_blacksmith_anvil(image: Image) -> void:
	image.set_pixel(12, 38, PALETTE_METAL[2])
	image.set_pixel(13, 38, PALETTE_METAL[2])

static func _apply_blacksmith_details(_image: Image) -> void:
	pass

static func _draw_inn_base(image: Image) -> void:
	for y in range(20, 42):
		for x in range(6, 26):
			image.set_pixel(x, y, PALETTE_WOOD[2])

static func _draw_inn_sign(image: Image) -> void:
	for y in range(15, 18):
		for x in range(10, 22):
			image.set_pixel(x, y, PALETTE_WOOD[1])

static func _draw_inn_windows(image: Image) -> void:
	for y in range(25, 29):
		for x in range(9, 12):
			image.set_pixel(x, y, Color("#FFFF00"))

static func _apply_inn_details(_image: Image) -> void:
	pass

static func _draw_church_base(image: Image) -> void:
	for y in range(25, 42):
		for x in range(8, 24):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[2])

static func _draw_church_tower(image: Image) -> void:
	for y in range(10, 25):
		for x in range(14, 18):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[1])

static func _draw_church_cross(image: Image) -> void:
	image.set_pixel(16, 8, PALETTE_METAL[3])
	image.set_pixel(15, 9, PALETTE_METAL[3])
	image.set_pixel(17, 9, PALETTE_METAL[3])

static func _apply_church_details(_image: Image) -> void:
	pass

## --- Estruturas Menores ---

static func _draw_fence_posts(image: Image) -> void:
	for y in range(4, 12):
		image.set_pixel(2, y, PALETTE_WOOD[1])
		image.set_pixel(8, y, PALETTE_WOOD[1])
		image.set_pixel(14, y, PALETTE_WOOD[1])

static func _draw_fence_rails(image: Image) -> void:
	for x in range(2, 15):
		image.set_pixel(x, 6, PALETTE_WOOD[2])
		image.set_pixel(x, 9, PALETTE_WOOD[2])

static func _draw_well_base(image: Image) -> void:
	for y in range(20, 28):
		for x in range(8, 16):
			var dist = sqrt((x - 12) * (x - 12) + (y - 24) * (y - 24))
			if dist <= 4:
				image.set_pixel(x, y, PALETTE_STONE_BUILDING[1])

static func _draw_well_roof(image: Image) -> void:
	for y in range(8, 15):
		var width = (15 - y) * 2
		var start_x = 12 - int(width * 0.5)
		for x in range(int(start_x), int(start_x + width)):
			if x >= 0 and x < 24:
				image.set_pixel(x, y, PALETTE_ROOF[1])

static func _draw_well_bucket(image: Image) -> void:
	image.set_pixel(12, 22, PALETTE_METAL[2])

static func _draw_bridge_planks(image: Image) -> void:
	for y in range(6, 10):
		for x in range(0, 32):
			image.set_pixel(x, y, PALETTE_WOOD[2])

static func _draw_bridge_supports(image: Image) -> void:
	for y in range(4, 12):
		image.set_pixel(4, y, PALETTE_WOOD[1])
		image.set_pixel(28, y, PALETTE_WOOD[1])

static func _draw_gate_posts(image: Image) -> void:
	for y in range(0, 32):
		image.set_pixel(2, y, PALETTE_WOOD[1])
		image.set_pixel(22, y, PALETTE_WOOD[1])

static func _draw_gate_doors(image: Image) -> void:
	for y in range(8, 24):
		for x in range(6, 10):
			image.set_pixel(x, y, PALETTE_WOOD[2])
		for x in range(14, 18):
			image.set_pixel(x, y, PALETTE_WOOD[2])

static func _draw_pillar_base(image: Image) -> void:
	for y in range(28, 32):
		for x in range(4, 12):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[2])

static func _draw_pillar_shaft(image: Image) -> void:
	for y in range(4, 28):
		for x in range(6, 10):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[1])

static func _draw_pillar_capital(image: Image) -> void:
	for y in range(2, 6):
		for x in range(4, 12):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[2])

static func _draw_statue_base(image: Image) -> void:
	for y in range(20, 24):
		for x in range(4, 12):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[1])

static func _draw_statue_figure(image: Image) -> void:
	for y in range(4, 20):
		for x in range(6, 10):
			image.set_pixel(x, y, PALETTE_STONE_BUILDING[2])

## --- Funções de Compatibilidade (para ObjectSpriteSystem) ---

# Funções para manter compatibilidade com ObjectSpriteSystem
func create_detailed_house_sprite(house_type: String = "cottage") -> ImageTexture:
	return BuildingSpriteSystem.create_building_sprite(house_type)

func create_small_structure_sprite(structure_type: String = "fence") -> ImageTexture:
	return BuildingSpriteSystem.create_structure_sprite(structure_type)

func create_container_sprite(container_type: String = "barrel") -> ImageTexture:
	match container_type:
		"barrel":
			return create_barrel_sprite()
		"chest":
			return create_chest_sprite()
		"jar":
			return create_jar_sprite()
		_:
			return create_barrel_sprite()

static func create_barrel_sprite() -> ImageTexture:
	var image = Image.create(16, 20, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	for y in range(4, 18):
		for x in range(4, 12):
			image.set_pixel(x, y, PALETTE_WOOD[2])
	
	for x in range(4, 12):
		image.set_pixel(x, 7, PALETTE_METAL[1])
		image.set_pixel(x, 11, PALETTE_METAL[1])
		image.set_pixel(x, 15, PALETTE_METAL[1])
	
	return ImageTexture.create_from_image(image)

static func create_chest_sprite() -> ImageTexture:
	var image = Image.create(16, 12, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	for y in range(6, 11):
		for x in range(3, 13):
			image.set_pixel(x, y, PALETTE_WOOD[1])
	
	for y in range(3, 7):
		for x in range(3, 13):
			image.set_pixel(x, y, PALETTE_WOOD[2])
	
	image.set_pixel(8, 8, PALETTE_METAL[3])
	
	return ImageTexture.create_from_image(image)

static func create_jar_sprite() -> ImageTexture:
	var image = Image.create(12, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color.TRANSPARENT)
	
	for y in range(4, 14):
		for x in range(3, 9):
			var dist = abs(x - 6)
			if dist <= 2:
				image.set_pixel(x, y, Color("#8D6E63"))
	
	for x in range(4, 8):
		image.set_pixel(x, 3, Color("#6D4C41"))
	
	return ImageTexture.create_from_image(image)
