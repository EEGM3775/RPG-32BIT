extends Area2D
class_name BaseItem
# Classe base para todos os itens coletáveis

@export var item_id: String = ""
@export var item_name: String = ""
@export var description: String = ""
@export var value: int = 0
@export var rarity: String = "common"  # common, rare, epic, legendary
@export var stackable: bool = true
@export var max_stack: int = 99

var collected: bool = false

signal item_collected(item: BaseItem, collector: Node)

func _ready():
	setup_item()
	body_entered.connect(_on_body_entered)

func setup_item():
	# Configuração básica do item
	collision_layer = 8  # Layer de itens
	collision_mask = 0

func setup_visual(sprite_texture: Texture2D, sprite_color: Color, sprite_scale: Vector2):
	var sprite = Sprite2D.new()
	sprite.texture = sprite_texture
	sprite.modulate = sprite_color
	sprite.scale = sprite_scale
	add_child(sprite)

func setup_collision(collision_size: Vector2):
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = collision_size
	collision.shape = shape
	add_child(collision)

func _on_body_entered(body: Node2D):
	if not collected and body.name == "Player":
		collect_item(body)

func collect_item(collector: Node):
	if collected:
		return
		
	collected = true
	item_collected.emit(self, collector)
	
	# Efeito visual de coleta
	create_collection_effect()
	
	# Processar coleta específica
	on_collected(collector)
	
	# Remover item do mundo
	await get_tree().create_timer(0.3).timeout
	queue_free()

func create_collection_effect():
	var sprite = get_child(0) if get_child_count() > 0 else null
	if sprite:
		var tween = create_tween()
		tween.parallel().tween_property(sprite, "scale", Vector2.ZERO, 0.3)
		tween.parallel().tween_property(sprite, "modulate:a", 0.0, 0.3)

func on_collected(_collector: Node):
	# Override em classes filhas
	print("Item coletado: ", item_name)

func get_item_data() -> Dictionary:
	return {
		"id": item_id,
		"name": item_name,
		"description": description,
		"value": value,
		"rarity": rarity,
		"stackable": stackable,
		"max_stack": max_stack
	}
