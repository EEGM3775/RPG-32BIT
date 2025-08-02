# ===== DEMO DE EFEITOS RETRO =====
# Demo para testar sistemas de fogo e neblina com RetroHero
# Controles: Mouse para posição dos efeitos, scroll para seleção

extends Node2D
class_name EffectsDemo

# Importar sistemas necessários
const RetroFireSystemScript = preload("res://graphics/effects/particles/RetroFireSystem.gd")
const RetroFogSystemScript = preload("res://graphics/effects/particles/RetroFogSystem.gd")
const RetroHeroScript = preload("res://examples/RetroHero.gd")

# ===== REFERÊNCIAS DOS SISTEMAS =====
var fire_system: RetroFireSystem
var fog_system: RetroFogSystem
var hero: RetroHero
var background: Node2D

# ===== CONTROLES DA DEMO =====
var current_fire_effect: int = 0
var current_fog_type: int = 0
var mouse_position: Vector2

# ===== UI DA DEMO =====
var ui_layer: CanvasLayer
var fire_label: Label
var fog_label: Label
var instructions_label: Label
var fire_listbox: ItemList
var fog_listbox: ItemList
var ui_panel_right: Panel

# ===== CONFIGURAÇÕES =====
const FIRE_EFFECT_NAMES = [
	"FIRE_BURST",
	"FIRE_TRAIL", 
	"FIRE_BREATH",
	"FIRE_SPARK",
	"FIRE_EXPLOSION",
	"FIRE_FLAME"
]

const FOG_TYPE_NAMES = [
	"Neblina Leve",
	"Neblina Pesada",
	"Sem Neblina"
]

func _ready():
	print("🎮 Demo de Efeitos Retro iniciada!")
	setup_demo()
	create_ui()
	spawn_hero()

func setup_demo():
	# Configurar background de cidade
	background = create_city_background()
	add_child(background)
	
	# Configurar sistemas de efeitos
	fire_system = RetroFireSystemScript.setup_fire_system(self)
	fire_system.z_index = 5  # Efeitos de fogo acima do background mas abaixo do herói
	
	fog_system = RetroFogSystemScript.new()
	fog_system.name = "RetroFogSystem"
	fog_system.z_index = 20  # Neblina acima de tudo para criar efeito atmosférico
	add_child(fog_system)
	
	# Configurar área de neblina para cobrir a tela
	fog_system.fog_area = Rect2(0, 0, 1024, 600)
	fog_system.auto_start_fog = false

func create_city_background() -> Node2D:
	var bg = Node2D.new()
	bg.name = "CityBackground"
	bg.z_index = -100  # Garantir que fique atrás de tudo
	
	# Criar um piso de cidade simples usando tiles
	var tile_size = 32
	var screen_width = 1024
	var screen_height = 600
	
	for x in range(0, screen_width, tile_size):
		for y in range(0, screen_height, tile_size):
			var tile = create_city_tile(Vector2(x, y))
			bg.add_child(tile)
	
	return bg

func create_city_tile(pos: Vector2) -> Sprite2D:
	var sprite = Sprite2D.new()
	sprite.position = pos + Vector2(16, 16)  # Centralizar tile
	sprite.texture = create_city_tile_texture()
	sprite.z_index = -50  # Garantir que os tiles fiquem atrás
	return sprite

func create_city_tile_texture() -> ImageTexture:
	var image = Image.create(32, 32, false, Image.FORMAT_RGBA8)
	
	# Cores para piso de cidade
	var stone_color = Color(0.4, 0.4, 0.45)
	var stone_dark = Color(0.3, 0.3, 0.35)
	var line_color = Color(0.2, 0.2, 0.25)
	
	# Preencher base
	image.fill(stone_color)
	
	# Adicionar variação aleatória
	for x in range(32):
		for y in range(32):
			if randf() < 0.1:
				image.set_pixel(x, y, stone_dark)
	
	# Adicionar linhas de junção
	for x in range(32):
		image.set_pixel(x, 0, line_color)
		image.set_pixel(x, 31, line_color)
	
	for y in range(32):
		image.set_pixel(0, y, line_color)
		image.set_pixel(31, y, line_color)
	
	# Adicionar alguns detalhes de cidade
	add_city_details(image)
	
	var texture = ImageTexture.new()
	texture.set_image(image)
	return texture

func add_city_details(image: Image):
	# Adicionar alguns pixels de detalhes urbanos aleatórios
	var detail_color = Color(0.5, 0.5, 0.6)
	
	# Manchas e rachaduras ocasionais
	if randf() < 0.3:
		var x = randi() % 30 + 1
		var y = randi() % 30 + 1
		image.set_pixel(x, y, detail_color)
		image.set_pixel(x + 1, y, detail_color)
	
	# Pequenas pedras
	if randf() < 0.2:
		var x = randi() % 28 + 2
		var y = randi() % 28 + 2
		image.set_pixel(x, y, detail_color.lightened(0.2))

func spawn_hero():
	hero = RetroHeroScript.new()
	hero.position = Vector2(512, 300)  # Centro da tela
	hero.z_index = 10  # Garantir que fique acima do background
	add_child(hero)

func create_ui():
	ui_layer = CanvasLayer.new()
	ui_layer.name = "UI"
	ui_layer.layer = 100  # Garantir que a UI fique acima de tudo
	add_child(ui_layer)
	
	# Painel de instruções (lado esquerdo)
	var panel_left = Panel.new()
	panel_left.position = Vector2(10, 10)
	panel_left.size = Vector2(400, 140)
	panel_left.modulate = Color(0, 0, 0, 0.7)
	ui_layer.add_child(panel_left)
	
	# Label de instruções
	instructions_label = Label.new()
	instructions_label.position = Vector2(20, 20)
	instructions_label.size = Vector2(380, 120)
	instructions_label.text = """🎮 DEMO DE EFEITOS RETRO 🎮

🖱️ MOUSE: Posicionar efeitos
🎯 CLIQUE ESQ: Criar efeito de fogo
🌫️ CLIQUE DIR: Alternar neblina
📋 LISTAS: Selecionar efeitos
🔢 TECLAS 1-6: Efeitos de fogo
ESPAÇO: Criar efeito na posição do mouse"""
	instructions_label.modulate = Color.WHITE
	ui_layer.add_child(instructions_label)
	
	# Painel do lado direito para as listas
	ui_panel_right = Panel.new()
	ui_panel_right.position = Vector2(824, 10)  # Lado direito da tela
	ui_panel_right.size = Vector2(190, 580)
	ui_panel_right.modulate = Color(0, 0, 0, 0.8)
	ui_layer.add_child(ui_panel_right)
	
	# Título do painel direito
	var title_label = Label.new()
	title_label.position = Vector2(834, 20)
	title_label.size = Vector2(170, 30)
	title_label.text = "🎛️ CONTROLES DE EFEITOS"
	title_label.modulate = Color.WHITE
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_layer.add_child(title_label)
	
	# Label para efeitos de fogo
	fire_label = Label.new()
	fire_label.position = Vector2(834, 60)
	fire_label.size = Vector2(170, 25)
	fire_label.text = "🔥 EFEITOS DE FOGO"
	fire_label.modulate = Color.ORANGE
	fire_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_layer.add_child(fire_label)
	
	# Lista de efeitos de fogo
	fire_listbox = ItemList.new()
	fire_listbox.position = Vector2(834, 90)
	fire_listbox.size = Vector2(170, 120)
	fire_listbox.modulate = Color.WHITE
	
	# Adicionar itens da lista de fogo com ícones
	for i in range(FIRE_EFFECT_NAMES.size()):
		var effect_name = FIRE_EFFECT_NAMES[i]
		var display_name = get_fire_effect_display_name(effect_name)
		fire_listbox.add_item(display_name)
	
	fire_listbox.select(0)  # Selecionar primeiro item
	fire_listbox.item_selected.connect(_on_fire_effect_selected)
	ui_layer.add_child(fire_listbox)
	
	# Label para efeitos de neblina
	fog_label = Label.new()
	fog_label.position = Vector2(834, 230)
	fog_label.size = Vector2(170, 25)
	fog_label.text = "🌫️ EFEITOS DE NEBLINA"
	fog_label.modulate = Color.CYAN
	fog_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_layer.add_child(fog_label)
	
	# Lista de efeitos de neblina
	fog_listbox = ItemList.new()
	fog_listbox.position = Vector2(834, 260)
	fog_listbox.size = Vector2(170, 80)
	fog_listbox.modulate = Color.WHITE
	
	# Adicionar itens da lista de neblina com ícones
	var fog_display_names = [
		"🌤️ Neblina Leve",
		"🌫️ Neblina Pesada",
		"☀️ Sem Neblina"
	]
	
	for fog_name in fog_display_names:
		fog_listbox.add_item(fog_name)
	
	fog_listbox.select(2)  # Selecionar "Sem Neblina" por padrão
	fog_listbox.item_selected.connect(_on_fog_effect_selected)
	ui_layer.add_child(fog_listbox)
	
	# Botões adicionais
	create_control_buttons()
	
	update_ui_labels()

func update_ui_labels():
	# As labels agora são atualizadas através das listas
	pass

# ===== CALLBACKS DAS LISTAS =====

func get_fire_effect_display_name(effect_name: String) -> String:
	match effect_name:
		"FIRE_BURST":
			return "💥 Explosão"
		"FIRE_TRAIL":
			return "🔥 Rastro"
		"FIRE_BREATH":
			return "🌬️ Baforada"
		"FIRE_SPARK":
			return "⚡ Faíscas"
		"FIRE_EXPLOSION":
			return "💣 Grande Explosão"
		"FIRE_FLAME":
			return "🕯️ Chamas"
		_:
			return effect_name

func _on_fire_effect_selected(index: int):
	current_fire_effect = index
	var effect_name = FIRE_EFFECT_NAMES[index]
	var display_name = get_fire_effect_display_name(effect_name)
	print("🔥 Efeito de fogo selecionado: %s" % display_name)
	
	# Atualizar label de status
	update_status_label(display_name, "fogo")
	
	# Criar um pequeno efeito de preview na posição do mouse se estiver na área de jogo
	if mouse_position.x < 800 and mouse_position != Vector2.ZERO:
		fire_system.emit_fire_effect(index as RetroFireSystemScript.FireEffect, mouse_position, 0.5)

func _on_fog_effect_selected(index: int):
	current_fog_type = index
	var fog_name = FOG_TYPE_NAMES[index]
	
	match current_fog_type:
		0:  # Neblina Leve
			fog_system.create_light_atmospheric_fog()
		1:  # Neblina Pesada
			fog_system.create_heavy_atmospheric_fog()
			# Configurar posição do herói para visibilidade
			fog_system.set_player_position(hero.position)
		2:  # Sem Neblina
			fog_system.clear_fog()
	
	# Atualizar label de status
	update_status_label(fog_name, "neblina")
	print("🌫️ Neblina alterada para: %s" % fog_name)

func update_status_label(effect_name: String, effect_type: String):
	var status_label = ui_layer.get_node("StatusLabel")
	if status_label:
		var icon = "🔥" if effect_type == "fogo" else "🌫️"
		status_label.text = "💡 Clique na área de jogo\npara criar efeitos!\n\n%s Atual: %s" % [icon, effect_name]

func create_control_buttons():
	# Botão para limpar efeitos
	var clear_button = Button.new()
	clear_button.position = Vector2(834, 360)
	clear_button.size = Vector2(170, 30)
	clear_button.text = "🧹 LIMPAR EFEITOS"
	clear_button.pressed.connect(clear_all_effects)
	ui_layer.add_child(clear_button)
	
	# Botão para demo automática
	var auto_demo_button = Button.new()
	auto_demo_button.position = Vector2(834, 400)
	auto_demo_button.size = Vector2(170, 30)
	auto_demo_button.text = "🤖 DEMO AUTOMÁTICA"
	auto_demo_button.pressed.connect(start_auto_demo)
	ui_layer.add_child(auto_demo_button)
	
	# Botão para círculo de fogo
	var circle_button = Button.new()
	circle_button.position = Vector2(834, 440)
	circle_button.size = Vector2(170, 30)
	circle_button.text = "⭕ CÍRCULO DE FOGO"
	circle_button.pressed.connect(create_fire_circle)
	ui_layer.add_child(circle_button)
	
	# Botão para linha de fogo
	var line_button = Button.new()
	line_button.position = Vector2(834, 480)
	line_button.size = Vector2(170, 30)
	line_button.text = "📏 LINHA DE FOGO"
	line_button.pressed.connect(create_fire_line)
	ui_layer.add_child(line_button)
	
	# Botão para explosão mega
	var mega_explosion_button = Button.new()
	mega_explosion_button.position = Vector2(834, 520)
	mega_explosion_button.size = Vector2(170, 30)
	mega_explosion_button.text = "💥 MEGA EXPLOSÃO"
	mega_explosion_button.pressed.connect(create_mega_explosion)
	ui_layer.add_child(mega_explosion_button)
	
	# Label de status
	var status_label = Label.new()
	status_label.position = Vector2(834, 560)
	status_label.size = Vector2(170, 30)
	status_label.text = "💡 Clique na área de jogo\npara criar efeitos!\n\n📊 Efeito atual: Explosão"
	status_label.modulate = Color.YELLOW
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.name = "StatusLabel"
	ui_layer.add_child(status_label)

func _input(event):
	# Capturar posição do mouse
	if event is InputEventMouseMotion:
		mouse_position = event.position
	
	# Clique esquerdo - criar efeito de fogo (apenas na área de jogo)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT and mouse_position.x < 800:  # Não interferir com UI
			create_fire_effect_at_mouse()
		elif event.button_index == MOUSE_BUTTON_RIGHT and mouse_position.x < 800:
			# Alternar para próximo tipo de neblina na lista
			var next_fog = (current_fog_type + 1) % FOG_TYPE_NAMES.size()
			fog_listbox.select(next_fog)
			_on_fog_effect_selected(next_fog)
	
	# Teclas adicionais
	if event is InputEventKey and event.pressed:
		match event.keycode:
			KEY_F:
				# Alternar neblina com teclado
				var next_fog = (current_fog_type + 1) % FOG_TYPE_NAMES.size()
				fog_listbox.select(next_fog)
				_on_fog_effect_selected(next_fog)
			KEY_C:
				clear_all_effects()
			KEY_SPACE:
				if mouse_position.x < 800:  # Apenas na área de jogo
					create_fire_effect_at_mouse()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
				# Selecionar efeito de fogo com números
				var effect_index = event.keycode - KEY_1
				if effect_index < FIRE_EFFECT_NAMES.size():
					fire_listbox.select(effect_index)
					_on_fire_effect_selected(effect_index)

func create_fire_effect_at_mouse():
	var effect_type = current_fire_effect as RetroFireSystemScript.FireEffect
	var intensity = randf_range(1.2, 2.5)  # Intensidade aumentada para explosões mais dramáticas
	
	fire_system.emit_fire_effect(effect_type, mouse_position, intensity)
	
	print("🔥 Efeito de fogo criado: %s em %s" % [FIRE_EFFECT_NAMES[current_fire_effect], mouse_position])

func toggle_fog_effect():
	# Função mantida para compatibilidade, mas agora usa a lista
	var next_fog = (current_fog_type + 1) % FOG_TYPE_NAMES.size()
	fog_listbox.select(next_fog)
	_on_fog_effect_selected(next_fog)

func clear_all_effects():
	fire_system.clear_all_fire_particles()
	fog_system.clear_fog()
	# Atualizar lista para mostrar "Sem Neblina"
	fog_listbox.select(2)
	current_fog_type = 2
	print("🧹 Todos os efeitos limpos!")

func _process(_delta):
	# Atualizar posição do herói para sistema de neblina
	if fog_system.get_fog_type() == RetroFogSystemScript.FogType.HEAVY:
		fog_system.set_player_position(hero.position)
	
	# Criar efeitos de rastro quando o herói se move
	if hero.get_character_state() == "WALKING" or hero.get_character_state() == "RUNNING":
		if randf() < 0.1:  # 10% de chance por frame
			var trail_pos = hero.position + Vector2(randf_range(-10, 10), randf_range(5, 15))
			fire_system.emit_fire_effect(RetroFireSystemScript.FireEffect.FIRE_SPARK, trail_pos, 0.3)

# ===== FUNÇÕES DE DEMONSTRAÇÃO AUTOMÁTICA =====

func start_auto_demo():
	print("🤖 Iniciando demonstração automática...")
	
	var tween = create_tween()
	tween.set_loops()
	
	# Demo automática de efeitos
	for i in range(5):
		tween.tween_callback(create_random_fire_effect)
		tween.tween_interval(2.0)
	
	tween.tween_callback(func(): toggle_fog_effect())
	tween.tween_interval(3.0)

func create_random_fire_effect():
	var random_pos = Vector2(
		randf_range(100, 924),
		randf_range(100, 500)
	)
	var random_effect = randi() % FIRE_EFFECT_NAMES.size()
	var random_intensity = randf_range(1.0, 3.0)  # Intensidade aumentada para demo automática
	
	fire_system.emit_fire_effect(random_effect as RetroFireSystemScript.FireEffect, random_pos, random_intensity)

# ===== FUNÇÕES DE DEBUG =====

func debug_systems():
	print("🔍 DEBUG - Estado dos Sistemas:")
	print("  Fire System: ", fire_system != null)
	print("  Fog System: ", fog_system != null)
	print("  Hero: ", hero != null)
	print("  Partículas ativas: ", fire_system.active_fire_particles.size() if fire_system else 0)
	print("  Neblina ativa: ", fog_system.is_fog_active() if fog_system else false)

# ===== EFEITOS ESPECIAIS DA DEMO =====

func create_fire_circle():
	var center = mouse_position
	var radius = 100
	var num_points = 8
	
	for i in range(num_points):
		var angle = (TAU / num_points) * i
		var pos = center + Vector2(cos(angle), sin(angle)) * radius
		fire_system.emit_fire_effect(RetroFireSystemScript.FireEffect.FIRE_BURST, pos, 0.8)

func create_fire_line():
	var start_pos = hero.position
	var end_pos = mouse_position
	var distance = start_pos.distance_to(end_pos)
	var steps = int(distance / 20)
	
	for i in range(steps):
		var t = float(i) / float(steps)
		var pos = start_pos.lerp(end_pos, t)
		fire_system.emit_fire_effect(RetroFireSystemScript.FireEffect.FIRE_TRAIL, pos, 0.5)

# Função para criar demonstrações específicas
func demo_fire_breath():
	var direction = (mouse_position - hero.position).normalized()
	fire_system._create_fire_breath(hero.position, 1.5, direction)

func demo_fire_explosion():
	fire_system.emit_fire_effect(RetroFireSystemScript.FireEffect.FIRE_EXPLOSION, mouse_position, 2.0)

func create_mega_explosion():
	"""Cria uma explosão massiva na posição do mouse com intensidade máxima"""
	var explosion_pos = mouse_position if mouse_position.x < 800 else Vector2(400, 300)
	fire_system.emit_fire_effect(RetroFireSystemScript.FireEffect.FIRE_EXPLOSION, explosion_pos, 4.0)
	print("💥 MEGA EXPLOSÃO criada com intensidade 4.0 em %s!" % explosion_pos)
