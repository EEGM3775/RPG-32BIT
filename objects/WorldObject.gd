extends StaticBody2D
class_name WorldObject
# Classe base para todos os objetos do mundo

@export var object_id: String = ""
@export var object_name: String = ""
@export var description: String = ""
@export var is_interactive: bool = false
@export var collision_enabled: bool = true

signal object_interacted(object: WorldObject)

func _ready():
	setup_object()

func setup_object():
	# Configuração básica do objeto
	if not collision_enabled:
		collision_layer = 0
		collision_mask = 0

func interact():
	if is_interactive:
		object_interacted.emit(self)
		on_interact()

func on_interact():
	# Override em classes filhas
	print("Interagindo com: ", object_name)

func get_info() -> Dictionary:
	return {
		"id": object_id,
		"name": object_name,
		"description": description,
		"interactive": is_interactive
	}
