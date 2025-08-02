extends Node
class_name Component

# ===== CLASSE BASE PARA COMPONENTES =====
# Sistema modular para adicionar funcionalidades às entidades

var entity: Entity
var component_type: String = ""
var enabled: bool = true

signal component_enabled()
signal component_disabled()

func _ready():
	setup_component()

func setup_component():
	# Override em componentes específicos
	pass

func enable():
	if not enabled:
		enabled = true
		set_process(true)
		set_physics_process(true)
		component_enabled.emit()

func disable():
	if enabled:
		enabled = false
		set_process(false)
		set_physics_process(false)
		component_disabled.emit()

func set_enabled(value: bool):
	if enabled != value:
		enabled = value
		set_process(enabled)
		set_physics_process(enabled)
		
		if enabled:
			component_enabled.emit()
		else:
			component_disabled.emit()

func get_entity() -> Entity:
	return entity

func set_entity(new_entity: Entity):
	entity = new_entity

# Método virtual para ser sobrescrito
func on_entity_ready():
	pass

# Método virtual para ser sobrescrito
func on_entity_died():
	pass

# Método virtual para cleanup
func cleanup():
	pass

# Métodos virtuais para save/load
func get_save_data() -> Dictionary:
	return {
		"component_type": component_type,
		"enabled": enabled
	}

func load_save_data(data: Dictionary):
	if data.has("enabled"):
		enabled = data["enabled"]
