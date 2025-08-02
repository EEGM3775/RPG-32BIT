# ===== SISTEMA UNIFICADO DE PERSONAGENS 2.5D =====
# Sistema principal que coordena todos os ambientes e tipos de personagem

extends Node
class_name CharacterSystemManager

# ===== ENUMS PRINCIPAIS =====
enum Environment {
	CITY,
	FOREST,
	SWAMP,
	CAVE,
	DESERT,
	DUNGEON,
	MOUNTAIN,
	SNOW,
	LAVA
}

enum CharacterRole {
	PLAYER,
	NPC_FRIENDLY,
	NPC_NEUTRAL,
	NPC_HOSTILE,
	CREATURE_PASSIVE,
	CREATURE_AGGRESSIVE,
	BOSS,
	ENVIRONMENTAL  # Personagens que fazem parte do cenário
}

# ===== CONFIGURAÇÕES GLOBAIS =====
const CHARACTER_SCALE = Vector2(1.5, 1.5)  # Escala padrão para personagens
const ANIMATION_SPEED_MULTIPLIER = 1.0
const LIGHTING_ENABLED = true

# Cache de personagens criados
static var character_cache: Dictionary = {}

# ===== FUNÇÃO PRINCIPAL DE CRIAÇÃO =====

# Criar qualquer personagem baseado em ambiente e tipo
static func create_character(environment: Environment, character_id: String, role: CharacterRole = CharacterRole.NPC_NEUTRAL) -> AnimatedSprite2D:
	# Verificar cache primeiro
	var cache_key = str(environment) + "_" + character_id + "_" + str(role)
	if character_cache.has(cache_key):
		return character_cache[cache_key].duplicate()
	
	var animated_sprite: AnimatedSprite2D
	
	match environment:
		Environment.CITY:
			animated_sprite = _create_city_character(character_id, role)
		Environment.FOREST:
			animated_sprite = _create_forest_character(character_id, role)
		Environment.SWAMP:
			animated_sprite = _create_swamp_character(character_id, role)
		Environment.CAVE:
			animated_sprite = _create_cave_character(character_id, role)
		Environment.DESERT:
			animated_sprite = _create_desert_character(character_id, role)
		Environment.DUNGEON:
			animated_sprite = _create_dungeon_character(character_id, role)
		Environment.MOUNTAIN:
			animated_sprite = _create_mountain_character(character_id, role)
		Environment.SNOW:
			animated_sprite = _create_snow_character(character_id, role)
		Environment.LAVA:
			animated_sprite = _create_lava_character(character_id, role)
		_:
			animated_sprite = _create_default_character()
	
	# Configurações globais
	animated_sprite.scale = CHARACTER_SCALE
	animated_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	
	# Adicionar ao cache
	character_cache[cache_key] = animated_sprite
	
	return animated_sprite

# ===== CRIAÇÃO POR AMBIENTE =====

static func _create_city_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_city_character_type(character_id, role)
	return CityCharacterSystem.create_city_character(char_type)

static func _create_forest_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_forest_character_type(character_id, role)
	return ForestCharacterSystem.create_forest_character(char_type)

static func _create_cave_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_cave_character_type(character_id, role)
	return CaveCharacterSystem.create_cave_character(char_type)

# Criar personagens de pântano
static func _create_swamp_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_swamp_character_type(character_id, role)
	return SwampCharacterSystem.create_swamp_character(char_type)
	
	# Criar animações básicas de pântano
	_create_basic_swamp_animations(sprite_frames, character_id)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

# Criar personagens de deserto
static func _create_desert_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_desert_character_type(character_id, role)
	return DesertCharacterSystem.create_desert_character(char_type)

# Criar personagens de dungeon (chefes)
static func _create_dungeon_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var animated_sprite = AnimatedSprite2D.new()
	var sprite_frames = SpriteFrames.new()
	
	_create_boss_animations(sprite_frames, character_id)
	
	animated_sprite.sprite_frames = sprite_frames
	animated_sprite.animation = "idle_south"
	animated_sprite.play()
	
	return animated_sprite

# Criar personagens de montanha
static func _create_mountain_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_mountain_character_type(character_id, role)
	return MountainCharacterSystem.create_mountain_character(char_type)

# Criar personagens de neve
static func _create_snow_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_snow_character_type(character_id, role)
	return SnowCharacterSystem.create_snow_character(char_type)

static func _create_lava_character(character_id: String, role: CharacterRole) -> AnimatedSprite2D:
	var char_type = _get_lava_character_type(character_id, role)
	return LavaCharacterSystem.create_lava_character(char_type)

# ===== MAPEAMENTO DE TIPOS POR AMBIENTE =====

static func _get_city_character_type(character_id: String, role: CharacterRole) -> CityCharacterSystem.CityCharacterType:
	match character_id:
		"guard": return CityCharacterSystem.CityCharacterType.GUARD
		"merchant": return CityCharacterSystem.CityCharacterType.MERCHANT
		"noble": return CityCharacterSystem.CityCharacterType.NOBLE
		"priest": return CityCharacterSystem.CityCharacterType.PRIEST
		"blacksmith": return CityCharacterSystem.CityCharacterType.BLACKSMITH
		"child": return CityCharacterSystem.CityCharacterType.CHILD
		"elder": return CityCharacterSystem.CityCharacterType.ELDER
		"beggar": return CityCharacterSystem.CityCharacterType.BEGGAR
		_: return CityCharacterSystem.CityCharacterType.GUARD

static func _get_forest_character_type(character_id: String, role: CharacterRole) -> ForestCharacterSystem.ForestCharacterType:
	match character_id:
		"elf_ranger": return ForestCharacterSystem.ForestCharacterType.ELF_RANGER
		"elf_druid": return ForestCharacterSystem.ForestCharacterType.ELF_DRUID
		"elf_archer": return ForestCharacterSystem.ForestCharacterType.ELF_ARCHER
		"bandit": return ForestCharacterSystem.ForestCharacterType.FOREST_BANDIT
		"wolf": return ForestCharacterSystem.ForestCharacterType.WOLF
		"bear": return ForestCharacterSystem.ForestCharacterType.BEAR
		"deer": return ForestCharacterSystem.ForestCharacterType.DEER
		"fairy": return ForestCharacterSystem.ForestCharacterType.FAIRY
		"treant": return ForestCharacterSystem.ForestCharacterType.TREANT
		_: return ForestCharacterSystem.ForestCharacterType.ELF_RANGER

static func _get_cave_character_type(character_id: String, role: CharacterRole) -> CaveCharacterSystem.CaveCharacterType:
	match character_id:
		"dwarf_warrior": return CaveCharacterSystem.CaveCharacterType.DWARF_WARRIOR
		"dwarf_miner": return CaveCharacterSystem.CaveCharacterType.DWARF_MINER
		"dwarf_smith": return CaveCharacterSystem.CaveCharacterType.DWARF_SMITH
		"goblin": return CaveCharacterSystem.CaveCharacterType.CAVE_GOBLIN
		"orc": return CaveCharacterSystem.CaveCharacterType.CAVE_ORC
		"bat": return CaveCharacterSystem.CaveCharacterType.GIANT_BAT
		"spider": return CaveCharacterSystem.CaveCharacterType.CAVE_SPIDER
		"crystal_golem": return CaveCharacterSystem.CaveCharacterType.CRYSTAL_GOLEM
		_: return CaveCharacterSystem.CaveCharacterType.DWARF_WARRIOR

static func _get_swamp_character_type(character_id: String, role: CharacterRole) -> SwampCharacterSystem.SwampCharacterType:
	match character_id:
		"swamp_witch": return SwampCharacterSystem.SwampCharacterType.SWAMP_WITCH
		"swamp_shaman": return SwampCharacterSystem.SwampCharacterType.SWAMP_SHAMAN
		"lizardman": return SwampCharacterSystem.SwampCharacterType.SWAMP_LIZARDMAN
		"swamp_troll": return SwampCharacterSystem.SwampCharacterType.SWAMP_TROLL
		"crocodile": return SwampCharacterSystem.SwampCharacterType.SWAMP_CROCODILE
		"giant_frog": return SwampCharacterSystem.SwampCharacterType.GIANT_FROG
		"swamp_slime": return SwampCharacterSystem.SwampCharacterType.SWAMP_SLIME
		"will_o_wisp": return SwampCharacterSystem.SwampCharacterType.WILL_O_WISP
		_: return SwampCharacterSystem.SwampCharacterType.SWAMP_WITCH

static func _get_desert_character_type(character_id: String, role: CharacterRole) -> DesertCharacterSystem.DesertCharacterType:
	match character_id:
		"nomad": return DesertCharacterSystem.DesertCharacterType.DESERT_NOMAD
		"sand_warrior": return DesertCharacterSystem.DesertCharacterType.SAND_WARRIOR
		"sand_golem": return DesertCharacterSystem.DesertCharacterType.SAND_GOLEM
		"scorpion": return DesertCharacterSystem.DesertCharacterType.GIANT_SCORPION
		"vulture": return DesertCharacterSystem.DesertCharacterType.DESERT_VULTURE
		"sand_worm": return DesertCharacterSystem.DesertCharacterType.SAND_WORM
		"mirage_spirit": return DesertCharacterSystem.DesertCharacterType.MIRAGE_SPIRIT
		"cactus_man": return DesertCharacterSystem.DesertCharacterType.CACTUS_MAN
		_: return DesertCharacterSystem.DesertCharacterType.DESERT_NOMAD

static func _get_mountain_character_type(character_id: String, role: CharacterRole) -> MountainCharacterSystem.MountainCharacterType:
	match character_id:
		"climber": return MountainCharacterSystem.MountainCharacterType.MOUNTAIN_CLIMBER
		"dwarf_miner": return MountainCharacterSystem.MountainCharacterType.DWARF_MINER
		"rock_troll": return MountainCharacterSystem.MountainCharacterType.ROCK_TROLL
		"crystal_golem": return MountainCharacterSystem.MountainCharacterType.CRYSTAL_GOLEM
		"mountain_goat": return MountainCharacterSystem.MountainCharacterType.MOUNTAIN_GOAT
		"rock_eagle": return MountainCharacterSystem.MountainCharacterType.ROCK_EAGLE
		"mountain_bear": return MountainCharacterSystem.MountainCharacterType.MOUNTAIN_BEAR
		"wind_elemental": return MountainCharacterSystem.MountainCharacterType.WIND_ELEMENTAL
		"griffin": return MountainCharacterSystem.MountainCharacterType.GRIFFIN
		_: return MountainCharacterSystem.MountainCharacterType.MOUNTAIN_CLIMBER

static func _get_snow_character_type(character_id: String, role: CharacterRole) -> SnowCharacterSystem.SnowCharacterType:
	match character_id:
		"eskimo": return SnowCharacterSystem.SnowCharacterType.ESKIMO_HUNTER
		"ice_witch": return SnowCharacterSystem.SnowCharacterType.ICE_WITCH
		"frost_warrior": return SnowCharacterSystem.SnowCharacterType.FROST_WARRIOR
		"ice_troll": return SnowCharacterSystem.SnowCharacterType.ICE_TROLL
		"frost_dragon": return SnowCharacterSystem.SnowCharacterType.FROST_DRAGON
		"polar_bear": return SnowCharacterSystem.SnowCharacterType.POLAR_BEAR
		"arctic_wolf": return SnowCharacterSystem.SnowCharacterType.ARCTIC_WOLF
		"penguin": return SnowCharacterSystem.SnowCharacterType.PENGUIN
		"yeti": return SnowCharacterSystem.SnowCharacterType.YETI
		"frost_elemental": return SnowCharacterSystem.SnowCharacterType.FROST_ELEMENTAL
		_: return SnowCharacterSystem.SnowCharacterType.ESKIMO_HUNTER

static func _get_lava_character_type(character_id: String, role: CharacterRole) -> LavaCharacterSystem.LavaCharacterType:
	match character_id:
		"fire_mage": return LavaCharacterSystem.LavaCharacterType.FIRE_MAGE
		"lava_shaman": return LavaCharacterSystem.LavaCharacterType.LAVA_SHAMAN
		"lava_dragon": return LavaCharacterSystem.LavaCharacterType.LAVA_DRAGON
		"magma_golem": return LavaCharacterSystem.LavaCharacterType.MAGMA_GOLEM
		"fire_salamander": return LavaCharacterSystem.LavaCharacterType.FIRE_SALAMANDER
		"lava_hound": return LavaCharacterSystem.LavaCharacterType.LAVA_HOUND
		"molten_slime": return LavaCharacterSystem.LavaCharacterType.MOLTEN_SLIME
		"fire_bat": return LavaCharacterSystem.LavaCharacterType.FIRE_BAT
		"fire_elemental": return LavaCharacterSystem.LavaCharacterType.FIRE_ELEMENTAL
		"phoenix": return LavaCharacterSystem.LavaCharacterType.PHOENIX
		_: return LavaCharacterSystem.LavaCharacterType.FIRE_MAGE

# ===== ANIMAÇÕES BÁSICAS PARA AMBIENTES NÃO IMPLEMENTADOS =====

static func _create_basic_swamp_animations(sprite_frames: SpriteFrames, character_id: String):
	var animations = ["idle", "walk", "attack", "death"]
	var directions = ["south", "north", "east", "west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 6.0)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			# Criar frames placeholder para pântano
			var frames = _create_swamp_placeholder_frames(character_id, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _create_basic_desert_animations(sprite_frames: SpriteFrames, character_id: String):
	var animations = ["idle", "walk", "run", "attack", "death"]
	var directions = ["south", "north", "east", "west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 6.0)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_desert_placeholder_frames(character_id, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _create_boss_animations(sprite_frames: SpriteFrames, character_id: String):
	var animations = ["idle", "walk", "attack", "special_attack", "death"]
	var directions = ["south", "north", "east", "west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			var speed = 8.0 if animation == "special_attack" else 6.0
			sprite_frames.set_animation_speed(animation_name, speed)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_boss_placeholder_frames(character_id, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _create_mountain_animations(sprite_frames: SpriteFrames, character_id: String):
	var animations = ["idle", "walk", "climb", "attack", "death"]
	var directions = ["south", "north", "east", "west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 5.0)  # Movimento mais lento na montanha
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_mountain_placeholder_frames(character_id, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _create_snow_animations(sprite_frames: SpriteFrames, character_id: String):
	var animations = ["idle", "walk", "run", "attack", "shiver", "death"]
	var directions = ["south", "north", "east", "west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 6.0)
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_snow_placeholder_frames(character_id, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

static func _create_lava_animations(sprite_frames: SpriteFrames, character_id: String):
	var animations = ["idle", "walk", "attack", "fire_attack", "death"]
	var directions = ["south", "north", "east", "west"]
	
	for animation in animations:
		for direction in directions:
			var animation_name = animation + "_" + direction
			sprite_frames.add_animation(animation_name)
			sprite_frames.set_animation_speed(animation_name, 8.0)  # Movimento mais intenso
			sprite_frames.set_animation_loop(animation_name, animation != "death")
			
			var frames = _create_lava_placeholder_frames(character_id, animation, direction)
			for frame in frames:
				sprite_frames.add_frame(animation_name, frame)

# ===== CRIAÇÃO DE FRAMES PLACEHOLDER =====

static func _create_swamp_placeholder_frames(character_id: String, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 4
	
	for i in frame_count:
		var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		
		# Cores de pântano
		var swamp_green = Color("#556B2F")
		var mud_brown = Color("#8B4513")
		
		_draw_basic_character_frame(image, 16, 24, swamp_green, mud_brown, character_id, animation, i, frame_count)
		_apply_swamp_effects(image, i, frame_count)
		
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _create_desert_placeholder_frames(character_id: String, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 4
	
	for i in frame_count:
		var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		
		# Cores de deserto
		var sand_color = Color("#F4A460")
		var desert_cloth = Color("#DEB887")
		
		_draw_basic_character_frame(image, 16, 24, desert_cloth, sand_color, character_id, animation, i, frame_count)
		_apply_desert_effects(image, i, frame_count)
		
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _create_boss_placeholder_frames(character_id: String, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 6  # Chefes têm animações mais longas
	
	for i in frame_count:
		var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		
		# Cores de chefe
		var boss_color = Color("#8B0000")
		var accent_color = Color("#FFD700")
		
		_draw_basic_character_frame(image, 16, 24, boss_color, accent_color, character_id, animation, i, frame_count)
		_apply_boss_effects(image, i, frame_count)
		
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _create_mountain_placeholder_frames(character_id: String, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 4
	
	for i in frame_count:
		var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		
		# Cores de montanha
		var stone_color = Color("#696969")
		var earth_color = Color("#8B4513")
		
		_draw_basic_character_frame(image, 16, 24, stone_color, earth_color, character_id, animation, i, frame_count)
		_apply_mountain_effects(image, i, frame_count)
		
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _create_snow_placeholder_frames(character_id: String, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 4
	
	for i in frame_count:
		var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		
		# Cores de neve
		var snow_white = Color("#FFFAFA")
		var ice_blue = Color("#B0E0E6")
		
		_draw_basic_character_frame(image, 16, 24, ice_blue, snow_white, character_id, animation, i, frame_count)
		_apply_snow_effects(image, i, frame_count)
		
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

static func _create_lava_placeholder_frames(character_id: String, animation: String, direction: String) -> Array[ImageTexture]:
	var frames: Array[ImageTexture] = []
	var frame_count = 4
	
	for i in frame_count:
		var image = Image.create(32, 48, false, Image.FORMAT_RGBA8)
		image.fill(Color.TRANSPARENT)
		
		# Cores de lava
		var lava_red = Color("#FF4500")
		var fire_orange = Color("#FF8C00")
		
		_draw_basic_character_frame(image, 16, 24, lava_red, fire_orange, character_id, animation, i, frame_count)
		_apply_lava_effects(image, i, frame_count)
		
		var texture = ImageTexture.new()
		texture.set_image(image)
		frames.append(texture)
	
	return frames

# ===== FUNÇÕES AUXILIARES =====

static func _draw_basic_character_frame(image: Image, x: int, y: int, primary_color: Color, secondary_color: Color, character_id: String, animation: String, frame: int, total_frames: int):
	# Corpo básico
	for i in range(-4, 5):
		for j in range(-6, 8):
			var px = x + i
			var py = y + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				if abs(i) < 4 and abs(j) < 6:
					image.set_pixel(px, py, primary_color)
	
	# Cabeça
	for i in range(-3, 4):
		for j in range(-4, 2):
			var px = x + i
			var py = y - 10 + j
			if px >= 0 and px < 32 and py >= 0 and py < 48:
				var dist = sqrt(i*i + j*j)
				if dist < 3:
					image.set_pixel(px, py, secondary_color)

static func _apply_swamp_effects(image: Image, frame: int, total_frames: int):
	# Efeito de névoa do pântano
	var mist_factor = sin(frame * PI / total_frames) * 0.1
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var misty = Color(pixel.r + mist_factor, pixel.g + mist_factor, pixel.b, pixel.a)
				image.set_pixel(x, y, misty)

static func _apply_desert_effects(image: Image, frame: int, total_frames: int):
	# Efeito de calor do deserto
	var heat_shimmer = sin(frame * PI * 2 / total_frames) * 0.05
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var heated = Color(pixel.r + heat_shimmer, pixel.g + heat_shimmer * 0.7, pixel.b, pixel.a)
				image.set_pixel(x, y, heated)

static func _apply_boss_effects(image: Image, frame: int, total_frames: int):
	# Aura intimidadora de chefe
	var aura_intensity = sin(frame * PI * 2 / total_frames) * 0.2
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var intimidating = Color(pixel.r + aura_intensity, pixel.g, pixel.b, pixel.a)
				image.set_pixel(x, y, intimidating)

static func _apply_mountain_effects(image: Image, frame: int, total_frames: int):
	# Efeito de altitude (ar rarefeito)
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var elevated = Color(pixel.r, pixel.g, pixel.b + 0.1, pixel.a)
				image.set_pixel(x, y, elevated)

static func _apply_snow_effects(image: Image, frame: int, total_frames: int):
	# Efeito de frio (ligeiro azulado)
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var cold = Color(pixel.r * 0.9, pixel.g * 0.9, pixel.b + 0.1, pixel.a)
				image.set_pixel(x, y, cold)

static func _apply_lava_effects(image: Image, frame: int, total_frames: int):
	# Efeito de calor intenso
	var glow_intensity = sin(frame * PI * 2 / total_frames) * 0.3
	for x in 32:
		for y in 48:
			var pixel = image.get_pixel(x, y)
			if pixel.a > 0:
				var glowing = Color(pixel.r + glow_intensity, pixel.g + glow_intensity * 0.5, pixel.b, pixel.a)
				image.set_pixel(x, y, glowing)

static func _create_default_character() -> AnimatedSprite2D:
	# Retornar personagem padrão se algo der errado
	return CityCharacterSystem.create_city_character(CityCharacterSystem.CityCharacterType.GUARD)

# ===== FUNÇÕES UTILITÁRIAS =====

# Limpar cache (útil para recarregar personagens durante desenvolvimento)
static func clear_character_cache():
	character_cache.clear()

# Obter informações sobre um personagem
static func get_character_info(environment: Environment, character_id: String) -> Dictionary:
	return {
		"environment": Environment.keys()[environment],
		"character_id": character_id,
		"available_animations": _get_available_animations(environment, character_id)
	}

static func _get_available_animations(environment: Environment, character_id: String) -> Array[String]:
	# Retornar lista de animações disponíveis para debugging
	match environment:
		Environment.CITY:
			return ["idle", "walk", "interact", "work"]
		Environment.FOREST:
			return ["idle", "walk", "run", "attack", "cast", "climb_tree", "hide"]
		Environment.CAVE:
			return ["idle", "walk", "run", "attack", "mine", "defend"]
		_:
			return ["idle", "walk", "attack", "death"]
