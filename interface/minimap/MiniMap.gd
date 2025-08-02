extends Control
class_name MiniMap
# Sistema de mini-mapa modular

@export var map_size: Vector2 = Vector2(150, 120)
@export var world_size: Vector2 = Vector2(1600, 1200)
@export var show_player: bool = true
@export var show_npcs: bool = true
@export var show_items: bool = true
@export var show_obstacles: bool = false

var player_node: Node2D
var world_node: Node2D
var scale_factor: Vector2

@onready var map_background: ColorRect = $MapBackground
@onready var content_container: Control = $Content

func _ready():
	setup_minimap()
	find_world_references()

func setup_minimap():
	# Configurar tamanho
	custom_minimum_size = map_size
	size = map_size
	
	# Calcular fator de escala
	scale_factor = map_size / world_size
	
	# Configurar background
	if not map_background:
		map_background = ColorRect.new()
		map_background.name = "MapBackground"
		add_child(map_background)
	
	map_background.size = map_size
	map_background.color = Color(0, 0, 0, 0.7)
	
	# Container para conteúdo
	if not content_container:
		content_container = Control.new()
		content_container.name = "Content"
		add_child(content_container)
	
	content_container.size = map_size

func find_world_references():
	# Encontrar player
	player_node = get_tree().get_first_node_in_group("player")
	if not player_node:
		# Fallback: procurar por nome
		player_node = get_tree().get_nodes_in_group("player")[0] if get_tree().get_nodes_in_group("player").size() > 0 else null
	
	# Encontrar mundo
	world_node = get_tree().get_first_node_in_group("world")
	if not world_node:
		world_node = get_node_or_null("/root/Main/World")

func _process(_delta):
	if player_node and world_node:
		update_minimap()

func update_minimap():
	# Limpar conteúdo anterior
	for child in content_container.get_children():
		child.queue_free()
	
	# Mostrar player
	if show_player and player_node:
		create_map_dot(player_node.global_position, Color.CYAN, 3)
	
	# Mostrar NPCs
	if show_npcs:
		var npcs = get_tree().get_nodes_in_group("npcs")
		for npc in npcs:
			create_map_dot(npc.global_position, Color.PURPLE, 2)
	
	# Mostrar itens
	if show_items:
		var items = get_tree().get_nodes_in_group("items")
		for item in items:
			if not item.collected:
				create_map_dot(item.global_position, Color.GOLD, 2)
	
	# Mostrar obstáculos
	if show_obstacles:
		var obstacles = get_tree().get_nodes_in_group("obstacles")
		for obstacle in obstacles:
			create_map_dot(obstacle.global_position, Color.GRAY, 1)

func create_map_dot(world_pos: Vector2, color: Color, dot_size: int):
	var dot = ColorRect.new()
	dot.color = color
	dot.size = Vector2(dot_size, dot_size)
	
	# Converter posição do mundo para posição do mapa
	var map_pos = world_pos * scale_factor
	map_pos.x = clamp(map_pos.x, 0, map_size.x - dot_size)
	map_pos.y = clamp(map_pos.y, 0, map_size.y - dot_size)
	
	dot.position = map_pos
	content_container.add_child(dot)

func toggle_visibility():
	visible = not visible

func set_world_size(new_size: Vector2):
	world_size = new_size
	scale_factor = map_size / world_size

func set_map_size(new_size: Vector2):
	map_size = new_size
	custom_minimum_size = map_size
	size = map_size
	scale_factor = map_size / world_size
	
	if map_background:
		map_background.size = map_size
	if content_container:
		content_container.size = map_size
