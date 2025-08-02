# UI Overlay - Godot Engine
# Substitui components/UIOverlay.tsx por UI nativa

extends Control
class_name UIOverlay

var health_label: Label
var level_label: Label
var region_label: Label

var player_reference: Node = null

func _ready():
	print("UIOverlay inicializada - UI nativa Godot!")
	setup_ui_references()
	setup_ui_layout()
	connect_player_signals()

func setup_ui_references():
	# Busca nós de forma segura, sem gerar erros se não existirem
	if has_node("TopBar/LeftInfo/HealthBox/HealthLabel"):
		health_label = $TopBar/LeftInfo/HealthBox/HealthLabel
	else:
		print("HealthLabel não encontrado - criando UI dinamicamente")
	
	if has_node("TopBar/LeftInfo/LevelBox/LevelLabel"):
		level_label = $TopBar/LeftInfo/LevelBox/LevelLabel
	else:
		print("LevelLabel não encontrado - criando UI dinamicamente")
	
	if has_node("TopBar/RightInfo/RegionBox/RegionLabel"):
		region_label = $TopBar/RightInfo/RegionBox/RegionLabel
	else:
		print("RegionLabel não encontrado - criando UI dinamicamente")

func setup_ui_layout():
	# Configura layout da UI (equivalente ao CSS do React)
	name = "UIOverlay"
	anchors_preset = Control.PRESET_FULL_RECT
	
	# Cria estrutura hierárquica da UI
	create_top_bar()
	create_dialog_system()
	create_minimap()
	create_controls_info()

func create_top_bar():
	var top_bar = HBoxContainer.new()
	top_bar.name = "TopBar"
	top_bar.anchors_preset = Control.PRESET_TOP_WIDE
	top_bar.custom_minimum_size.y = 60
	add_child(top_bar)
	
	# Fundo semi-transparente
	var bg_panel = Panel.new()
	bg_panel.anchors_preset = Control.PRESET_FULL_RECT
	var style_box = StyleBoxFlat.new()
	style_box.bg_color = Color(0, 0, 0, 0.8)
	style_box.border_color = Color(0.4, 0.4, 0.7, 1.0)
	style_box.border_width_top = 2
	style_box.border_width_bottom = 2
	bg_panel.add_theme_stylebox_override("panel", style_box)
	top_bar.add_child(bg_panel)
	top_bar.move_child(bg_panel, 0)  # Coloca o fundo atrás
	
	# Info esquerda (Health, Level)
	var left_info = HBoxContainer.new()
	left_info.name = "LeftInfo"
	left_info.custom_minimum_size.x = 200
	top_bar.add_child(left_info)
	
	# Health Box
	var health_box = create_info_box("HealthBox", "❤️", "100", Color.RED)
	left_info.add_child(health_box)
	
	# Level Box  
	var level_box = create_info_box("LevelBox", "⭐", "LVL 1", Color.YELLOW)
	left_info.add_child(level_box)
	
	# Spacer
	var spacer = Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)
	
	# Info direita (Region)
	var right_info = HBoxContainer.new()
	right_info.name = "RightInfo"
	right_info.custom_minimum_size.x = 200
	top_bar.add_child(right_info)
	
	var region_box = create_info_box("RegionBox", "📍", "Cidade Central", Color.CYAN)
	right_info.add_child(region_box)

func create_info_box(box_name: String, icon: String, text: String, color: Color) -> Control:
	var box = Panel.new()
	box.name = box_name
	box.custom_minimum_size = Vector2(120, 40)
	
	# Estilo da caixa
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.7)
	style.border_color = Color(0.4, 0.4, 0.7, 1.0)
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.corner_radius_top_left = 5
	style.corner_radius_top_right = 5
	style.corner_radius_bottom_left = 5
	style.corner_radius_bottom_right = 5
	box.add_theme_stylebox_override("panel", style)
	
	# Container interno
	var hbox = HBoxContainer.new()
	hbox.anchors_preset = Control.PRESET_FULL_RECT
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(hbox)
	
	# Ícone
	var icon_label = Label.new()
	icon_label.text = icon
	icon_label.add_theme_font_size_override("font_size", 16)
	hbox.add_child(icon_label)
	
	# Texto
	var text_label = Label.new()
	text_label.name = box_name.replace("Box", "Label")
	text_label.text = text
	text_label.add_theme_color_override("font_color", color)
	text_label.add_theme_font_size_override("font_size", 14)
	hbox.add_child(text_label)
	
	return box

func create_dialog_system():
	# Sistema de diálogo (substitui DialogBox.tsx)
	var dialog_container = Panel.new()
	dialog_container.name = "DialogContainer"
	dialog_container.anchors_preset = Control.PRESET_BOTTOM_WIDE
	dialog_container.anchor_top = 0.7
	dialog_container.visible = false
	add_child(dialog_container)
	
	# Estilo do diálogo
	var dialog_style = StyleBoxFlat.new()
	dialog_style.bg_color = Color(0, 0, 0, 0.9)
	dialog_style.border_color = Color(0.4, 0.4, 0.7, 1.0)
	dialog_style.border_width_left = 2
	dialog_style.border_width_right = 2
	dialog_style.border_width_top = 2
	dialog_style.border_width_bottom = 2
	dialog_container.add_theme_stylebox_override("panel", dialog_style)
	
	var dialog_vbox = VBoxContainer.new()
	dialog_vbox.anchors_preset = Control.PRESET_FULL_RECT
	dialog_vbox.add_theme_constant_override("separation", 10)
	dialog_container.add_child(dialog_vbox)
	
	# Texto do diálogo
	var dialog_text = RichTextLabel.new()
	dialog_text.name = "DialogText"
	dialog_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialog_text.bbcode_enabled = true
	dialog_text.fit_content = true
	dialog_vbox.add_child(dialog_text)
	
	# Botão de fechar
	var close_button = Button.new()
	close_button.name = "CloseButton"
	close_button.text = "FECHAR"
	close_button.custom_minimum_size.y = 30
	close_button.pressed.connect(_on_dialog_close_pressed)
	dialog_vbox.add_child(close_button)

func create_minimap():
	# Minimap nativo (substitui Minimap.tsx)
	var minimap_panel = Panel.new()
	minimap_panel.name = "MinimapPanel"
	minimap_panel.custom_minimum_size = Vector2(160, 160)
	minimap_panel.anchor_left = 1.0
	minimap_panel.anchor_right = 1.0
	minimap_panel.anchor_top = 0.0
	minimap_panel.anchor_bottom = 0.0
	minimap_panel.offset_left = -180
	minimap_panel.offset_top = 20
	minimap_panel.offset_right = -20
	minimap_panel.offset_bottom = 180
	add_child(minimap_panel)
	
	# Canvas para desenhar o mapa
	var minimap_canvas = Control.new()
	minimap_canvas.name = "MinimapCanvas"
	minimap_canvas.anchors_preset = Control.PRESET_FULL_RECT
	minimap_panel.add_child(minimap_canvas)

func create_controls_info():
	# Info dos controles (substitui ControlsInfo.tsx)
	var controls_panel = Panel.new()
	controls_panel.name = "ControlsPanel"
	controls_panel.custom_minimum_size = Vector2(200, 80)
	controls_panel.anchor_left = 0.0
	controls_panel.anchor_right = 0.0
	controls_panel.anchor_top = 1.0
	controls_panel.anchor_bottom = 1.0
	controls_panel.offset_left = 20
	controls_panel.offset_top = -100
	controls_panel.offset_right = 220
	controls_panel.offset_bottom = -20
	add_child(controls_panel)
	
	var controls_label = RichTextLabel.new()
	controls_label.anchors_preset = Control.PRESET_FULL_RECT
	controls_label.bbcode_enabled = true
	controls_label.text = "[b]Controles:[/b]\n[color=yellow]WASD[/color] ou [color=yellow]Setas[/color] - Mover\n[color=yellow]ESPAÇO[/color] - Interagir"
	controls_label.add_theme_font_size_override("normal_font_size", 12)
	controls_panel.add_child(controls_label)

func connect_player_signals():
	# Conecta aos sinais do player para atualizar UI
	var player = get_tree().get_first_node_in_group("player")
	if player:
		player_reference = player
		if player.has_signal("health_changed"):
			player.health_changed.connect(_on_player_health_changed)
		if player.has_signal("level_up"):
			player.level_up.connect(_on_player_level_up)

func update_player_info(health: int, level: int):
	if health_label:
		health_label.text = str(health)
	if level_label:
		level_label.text = "LVL " + str(level)

func update_region_info(region_name: String):
	if region_label:
		region_label.text = region_name

func show_dialog(text: String):
	var dialog_container = get_node("DialogContainer")
	var dialog_text = get_node("DialogContainer/VBoxContainer/DialogText")
	if dialog_container and dialog_text:
		dialog_text.text = text
		dialog_container.visible = true

func hide_dialog():
	var dialog_container = get_node("DialogContainer")
	if dialog_container:
		dialog_container.visible = false

# Signal callbacks
func _on_player_health_changed(new_health: int):
	if health_label:
		health_label.text = str(new_health)

func _on_player_level_up(new_level: int):
	if level_label:
		level_label.text = "LVL " + str(new_level)

func _on_dialog_close_pressed():
	hide_dialog()
